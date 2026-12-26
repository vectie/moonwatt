///|
#derive(ToJson, FromJson)
struct Finding {
  domain : String
  key : String
  unit : String
  level : Int32
  rule : String
  lesson : String
  value : Double?
  limit : Double?
  state : String
}

///|
#derive(ToJson, FromJson)
struct SheetReview {
  board : String
  source : String
  checks : Array[Finding]
}

///|
/// Limits are inclusive upper bounds except for "floor". Inventory is
/// deliberately directionless. Missing evidence has no numerical default.
fn SheetReview::add(
  a : SheetReview,
  domain : String,
  key : String,
  value : Double,
  unit : String,
  level : Int32,
  rule~ : String = "inventory",
  limit? : Double,
  lesson~ : String = "",
) -> Unit {
  let state = match limit {
    None => if rule == "min" || rule == "max" { "objective" } else { "info" }
    Some(x) =>
      if (if rule == "floor" { value >= x } else { value <= x }) {
        "pass"
      } else if rule == "gate" {
        "block"
      } else {
        "review"
      }
  }
  a.checks.push({
    domain,
    key,
    value: Some(value),
    unit,
    level,
    rule,
    limit,
    lesson,
    state,
  })
}

///|
fn SheetReview::missing(
  a : SheetReview,
  domain : String,
  key : String,
  lesson~ : String = "",
) -> Unit {
  a.checks.push({
    domain,
    key,
    value: None,
    unit: "",
    level: 0,
    rule: "gate",
    limit: None,
    lesson,
    state: "unknown",
  })
}

///|
fn SheetReview::unverified(a : SheetReview) -> Unit {
  for
    (domain, key, lesson) in [
      ("电气", "接口电平与绝对最大额定值", ""),
      ("电源", "负载端实测瞬态与偏压曲线", "fp10"),
      ("信号", "实测眼图与时序", "reference"),
      ("回流", "负载与采样地间的实测噪声", "return"),
      ("电磁兼容", "传导与辐射测试", "switch"),
      ("热", "实机结温与环境边界", "loss"),
      ("时序", "反灌、预偏置和重启波形", "sequence"),
      ("可靠性", "浪涌脉冲与器件安全工作区", "soa"),
      ("故障保护", "短路、反接与单点故障试验", ""),
      ("机械", "整机碰撞与装配公差", ""),
      ("制造", "目标板厂工艺确认", ""),
      ("装配", "焊接工艺与首件验证", ""),
      ("测试", "夹具可达性与故障覆盖", ""),
      ("供应链", "有效报价、库存及替代料", ""),
      ("软硬件", "启动配置与复位联调", "sequence"),
      ("系统", "整机满载功能、功耗与寿命", ""),
    ] {
    a.missing(domain, key, lesson~)
  }
}

///|
fn SheetReview::placement(a : SheetReview, rows : Array[Json]) -> Unit raise {
  for p in rows {
    guard p
      is {
        "sw": String(net),
        "sw_pad_mm": Number(sw, ..),
        "vin_plus_pgnd_pad_mm": Number(cap, ..),
        ..
      } else {
      fail("Missing switch geometry")
    }
    a.add(
      "电磁兼容",
      net + " · SW 至电感",
      sw,
      "mm",
      3,
      rule="min",
      lesson="switch",
    )
    a.add(
      "电磁兼容",
      net + " · 输入旁路两端距离和",
      cap,
      "mm",
      3,
      rule="min",
      lesson="switch",
    )
  }
}

///|
fn SheetReview::drc(a : SheetReview, file : String, elf : Bool) -> Unit raise {
  let expected = match a.board {
    "ELF" => "elf-carrier-review.kicad_pcb"
    "T1-U" => "T1-U.kicad_pcb"
    _ => "T2.kicad_pcb"
  }
  let drc = @json.parse(@fs.read_file_to_string(file))
  guard drc
    is {
      "source": String(source),
      "violations": Array(rows),
      "unconnected_items": Array(opens),
      ..
    } &&
    source == expected else {
    fail("No matching DRC for " + a.board)
  }
  if !elf {
    guard drc is { "schematic_parity": Array(parity), .. } else {
      fail("Missing schematic comparison for " + a.board)
    }
    a.add(
      "电气",
      "原理图差异",
      parity.length().to_double(),
      "项",
      3,
      rule="gate",
      limit=0,
    )
  }
  let errors = rows.filter(r => {
    r is { "severity": "error", .. } && !(r is { "excluded": true, .. })
  })
  a.add(
    "制造",
    "当前规则 DRC 错误",
    errors.length().to_double(),
    "项",
    3,
    rule="gate",
    limit=0,
  )
  a.add(
    "电气",
    "DRC 未连接",
    opens.length().to_double(),
    "项",
    3,
    rule="gate",
    limit=0,
  )
  if elf {
    for
      t in [
        "hole_clearance", "starved_thermal", "tracks_crossing", "annular_width",
        "solder_mask_bridge",
      ] {
      a.add(
        "制造",
        t,
        errors
        .filter(r => r is { "type": String(s), .. } && s == t)
        .length()
        .to_double(),
        "项",
        3,
        rule="gate",
        limit=0,
      )
    }
    a.add(
      "制造",
      "P5 · VCC12V_DCIN 孔距",
      errors
      .filter(r => {
        r is { "type": "hole_clearance", .. } &&
        r.stringify().contains("VCC12V_DCIN") &&
        r.stringify().contains("P5 ")
      })
      .length()
      .to_double(),
      "项",
      3,
      rule="gate",
      limit=0,
    )
  }
}

///|
fn assess_elf(raw : Json, file : String) -> SheetReview raise {
  guard raw is { "source_sha256": String(sha), "placement": Array(places), .. } &&
    @json.parse(@fs.read_file_to_string("public/elf-power.json"))
    is {
      "rails": Array(rails),
      "copper": {
        "sha256": String(id),
        "reports": Object(reports),
        "reference": { "tracks": Object(tracks), .. },
        ..
      },
      ..
    } &&
    id == sha else {
    fail("Wrong ELF copper")
  }
  let a : SheetReview = { board: "ELF", source: sha, checks: [], }
  a.drc(file, true)
  a.placement(places)
  a.unverified()
  a.missing("电源", "核心板内部供电与去耦", lesson="fp10")
  a.missing("电气", "P26 实物引脚与接口负载")
  for r in rails {
    guard r is { "net": String(net), "sites": Array(sites), .. } &&
      reports[net]
      is {
        "islands": Number(islands, ..),
        "shorts": Number(shorts, ..),
        "unsupported": Number(other, ..),
        ..
      } else {
      fail("Missing ELF rail")
    }
    a.add("电气", net + " · 铜岛", islands, "个", 3, rule="gate", limit=1)
    a.add("电气", net + " · 短路", shorts, "项", 3, rule="gate", limit=0)
    a.add(
      "电气",
      net + " · 未支持几何",
      other,
      "项",
      3,
      rule="gate",
      limit=0,
    )
    let caps = sites.filter(s => {
      s is { "cap": String(c), "dnp": false, .. } && c != ""
    })
    a.add(
      "装配",
      net + " · 候选电容",
      caps.length().to_double(),
      "处",
      2,
    )
    let mut length = 0.0
    let mut narrow = 0.0
    let mut gap = 0.0
    for _, t in tracks {
      if t
        is {
          "net": String(n),
          "length": Number(l, ..),
          "width": Number(w, ..),
          "missing": Number(m, ..),
          ..
        } &&
        n == net {
        length += l
        gap += m
        if w < 0.2 {
          narrow += l
        }
      }
    }
    a.add("电源", net + " · 离散走线", length, "mm", 3)
    a.add("电源", net + " · 窄线累计", narrow, "mm", 3, rule="min")
    a.add(
      "回流",
      net + " · 投影空缺",
      gap,
      "mm",
      3,
      rule="min",
      lesson="return",
    )
  }
  a
}

///|
fn assess_t(
  raw : Json,
  prefix : String,
  spec : @compiler.Spec,
) -> (SheetReview, Array[Json]) raise {
  guard raw
    is {
      "board": String(name),
      "board_sha256": String(sha),
      "fp10": Array(cases),
      "placement": Array(places),
      "sequence": { "pads_match": seq, .. },
      "return_projection_mm": Number(gap, ..),
      "worst_return_mm": Number(worst, ..),
      "rail_flags": Array(flags),
      "supplemental_flags": Array(extra),
      ..
    } &&
    sha == review_hash(prefix + "json") &&
    @json.parse(@fs.read_file_to_string(prefix + "compare.json"))
    is {
      "rows": Array(rows),
      "channels": Object(channels),
      "connected": Number(n, ..),
      "attempted": Number(total, ..),
      "parity": 0,
      ..
    } else {
    fail("Incomplete carrier evidence")
  }
  let a : SheetReview = { board: name, source: sha, checks: [], }
  let g = i_baseline(prefix)
  if name == "T2-P" ||
    name == "T2-Q" ||
    name == "T2-R" ||
    name == "T2-S" ||
    name == "T2-T" {
    if name == "T2-Q" || name == "T2-R" || name == "T2-S" || name == "T2-T" {
      let m = rr_model(g, prefix, 25)
      let dual = name == "T2-T"
      let switching = name == "T2-S"
      let ron = if switching { 70.0 } else { 100.0 }
      let dc = if dual {
        tt_heat(m, 1, 25, Array::make(8, 10.0))
      } else {
        rr_loop(m, 1, 25, Array::make(8, 10.0), switching~, ron~)
      }
      a.add(
        "电源",
        "J33 · 1 A 局部全回路压降仿真",
        dc.mv.fold(init=0.0, (s, x) => s + x),
        "mV",
        4,
        rule="min",
      )
      a.add(
        "电源",
        "J33 · 1 A 电热迭代后供电极差",
        dc.spread_ma,
        "mA",
        4,
        rule="min",
      )
      let ground = dc.ground
      a.add(
        "回流",
        "J33 · 1 A 地针电流极差",
        1000 *
        (
          ground.fold(init=0.0, (x, y) => x.max(y)) -
          ground.fold(init=1.0, (x, y) => x.min(y))
        ),
        "mA",
        4,
        rule="min",
      )
      let mut worst = 0.0
      for i, pin in ["A4", "A9", "B4", "B9"] {
        let resistance = Array::make(8, 10.0)
        resistance[i] = 20
        let stress = if dual {
          tt_heat(m, 1, 25, resistance)
        } else {
          rr_loop(m, 1, 25, resistance, switching~, ron~)
        }
        worst = worst.max(stress.spread_ma)
        a.add(
          "电源",
          "J33 · 1 A " + pin + " 接触电阻加倍时的供电极差",
          stress.spread_ma,
          "mA",
          4,
          rule="min",
        )
      }
      a.add(
        "电源",
        "J33 · 1 A 单针加阻最差供电极差",
        worst,
        "mA",
        4,
        rule="min",
      )
      if switching {
        guard g.parts.any(p => p.id == "U215" && p.mpn == "TPS2069EDBVR") else {
          fail("Unexpected switch for Rev S")
        }
        a.add(
          "电源",
          "U215 · 关断放电支路最高阻值与 Rp 未连接态下限对照",
          0.810,
          "kΩ",
          3,
          rule="floor",
          limit=72.4,
        )
        a.add(
          "电源",
          "J33 · 若作双角色端口的未供电 VBUS 标称电容",
          ss_bulk(g.parts),
          "µF",
          3,
          rule="screen",
          limit=10,
        )
      }
      let hot = if dual {
        let port = tt_port(g.parts)
        a.add(
          "电源",
          "J33 · 若作双角色端口的未供电 VBUS 标称电容",
          port.cap_uf,
          "µF",
          3,
          rule="screen",
          limit=10,
        )
        a.add(
          "电源",
          "J33 · 未供电电容上界假设（含温漂）",
          port.full_uf,
          "µF",
          3,
          rule="screen",
          limit=10,
        )
        a.add(
          "电源",
          "J33 · 检测分压器最低阻值，未计有源漏电",
          port.passive_k,
          "kΩ",
          3,
          rule="floor",
          limit=72.4,
        )
        a.add(
          "电源",
          "J33 · 3 µA 注入的断开计时含 30 ms 控制预算",
          port.decay_ms + 30,
          "ms",
          3,
          rule="screen",
          limit=650,
        )
        a.add(
          "电源",
          "U215 · 启动高阻态假设 100 µA 注入",
          port.low_v,
          "V",
          3,
          rule="screen",
          limit=0.3,
        )
        a.add(
          "电源",
          "U215 · 驱动高电平估算",
          port.high_v,
          "V",
          3,
          rule="floor",
          limit=1.2,
        )
        a.add(
          "电源",
          "J33 · 含温漂且 2 µA 注入的断开计时含 30 ms 控制预算",
          port.full_ms + 30,
          "ms",
          3,
          rule="screen",
          limit=650,
        )
        a.add(
          "电源",
          "J33 · 含温漂且 3 µA 注入的断开计时含 30 ms 控制预算",
          port.injected_ms + 30,
          "ms",
          3,
          rule="screen",
          limit=650,
        )
        let poor = tt_heat(
          m,
          1.5,
          50,
          Array::make(8, 20.0),
          hot=true,
          cooling=1.2,
        )
        a.add(
          "热",
          "U215 · 热阻上浮 20% 的高阻角点",
          50.0 + poor.rise_k[1],
          "°C",
          4,
          rule="screen",
          limit=125,
        )
        let y = tt_heat(m, 1.5, 50, Array::make(8, 20.0), hot=true)
        a.add(
          "热",
          "J33 · 高阻角点壳温与 85 °C 保守筛查线",
          50.0 + y.rise_k[2],
          "°C",
          4,
          rule="screen",
          limit=85,
        )
        y
      } else {
        rr_loop(
          m,
          1.5,
          50,
          Array::make(8, 20.0),
          switching~,
          fixed=switching,
          ron=if switching { 105 } else { 150 },
        )
      }
      a.add(
        "热",
        "U215 · 高温高阻重载结温外推",
        hot.ambient_c + hot.rise_k[1],
        "°C",
        4,
        rule="screen",
        limit=125,
        lesson="loss",
      )
      for i, k in ["板区", "U215 结", "J33 壳体"] {
        a.add(
          "热",
          k + " · 1 A 局部温升仿真",
          dc.rise_k[i],
          "K",
          4,
          rule="min",
        )
      }
    }
    let q = q_load(q_mesh(g, 25), [10, 10, 10, 10])
    a.add(
      "电源",
      "J33 · 1 A 触点电流极差",
      1000 * q.spread,
      "mA",
      4,
      rule="min",
    )
    a.add(
      "电源",
      "J33 · 1 A 正向压降含触点",
      q.drop_mv,
      "mV",
      4,
      rule="min",
    )
    a.add("电源", "J33 · 1 A 铜损", q.copper_mw, "mW", 4, rule="min")
    a.add(
      "电源",
      "J33 · 1 A 铜损单独引起的峰值温升",
      q.rise_k,
      "K",
      4,
      rule="min",
    )
    a.add(
      "回流",
      "R309 · 换层至最近地孔",
      q_launch(g),
      "mm",
      3,
      rule="min",
    )
    let n = "TYPEC0_RX1_N"
    for
      (label, pitch) in [
        ("10 µm 采样", 10),
        ("20 µm 采样", 20),
        ("连续裁剪", 0),
      ] {
      let screen = t_reference(
        g,
        prefix + "copper.json",
        pitch_um=pitch.max(1),
        clip=pitch == 0,
        focus=Set([n]),
      )
      a.add(
        "回流",
        "RX1_N · 参考地缺口 " + label,
        screen.by_net[n],
        "mm",
        3,
        rule="min",
      )
    }
  }
  let dir = prefix.split("/").to_array()
  let basename = dir.last().unwrap().to_owned()
  let root = prefix[:prefix.length() - basename.length()].to_owned()
  let design = @compiler.index(g.parts, g.traces, g.planes)
  let paths = design.pins.values().filter(p => p.net != "").count() -
    design.nets.length()
  guard total > 0 &&
    total == paths.to_double() &&
    n <= total &&
    !channels.is_empty() else {
    fail("Incomplete route coverage for " + name)
  }
  let contacts = a.som(design, rows)
  let m = @compiler.measure(design, spec)
  a.add(
    "回流",
    "控制与候选信号过孔接地距离超 1.5 mm",
    m.return_risks.to_double(),
    "个",
    3,
    rule="screen",
    limit=0,
    lesson="return",
  )
  a.add("制造", "走线分段", m.segments.to_double(), "段", 3, rule="min")
  // Keep archived search scores reproducible. Measure physical centreline
  // coverage separately so overlapping route records cannot distort review.
  let coverage = @compiler.route_coverage(g.traces)
  let mut can_mm = 0.0
  let mut supply_mm = 0.0
  for net, mm in coverage.by_net {
    if @opt.can_control(net) {
      can_mm += mm
    }
    if spec.rails.any(r => r.0 == net) {
      supply_mm += mm
    }
  }
  a.add("制造", "走线记录总长", m.mm, "mm", 3)
  a.add(
    "制造",
    "同层同网完全重复记录",
    coverage.duplicate_records.to_double(),
    "段",
    3,
  )
  a.add("制造", "重叠中心线多计长度", coverage.overlap_mm, "mm", 3)
  a.add(
    "制造",
    "走线中心线净长",
    coverage.unique_mm,
    "mm",
    3,
    rule="min",
  )
  a.add("制造", "CAN 控制线净长", can_mm, "mm", 3, rule="min")
  a.add("电源", "电源树走线净长", supply_mm, "mm", 3, rule="min")
  a.drc(root + "drc.json", false)
  guard @json.parse(@fs.read_file_to_string(root + "erc.json"))
    is {
      "sheets": [{ "violations": Array(erc), .. }],
      "source": String(src),
      ..
    } &&
    src == basename + "kicad_sch" else {
    fail("ERC record mismatch for " + name)
  }
  a.add(
    "电气",
    "ERC 记录",
    erc.length().to_double(),
    "项",
    2,
    rule="gate",
    limit=0,
  )
  a.unverified()
  a.missing("时序", "FP10 启动浪涌与软启动实测", lesson="sequence")
  a.missing("可靠性", "实际偏压、温度与 ESR 对照", lesson="fp10")
  a.add(
    "电源",
    "FP10 输出标称电容合计",
    g.parts
    .filter(p => p.id == "CP01" || p.id == "CFB0" || p.id.has_prefix("CF0"))
    .fold(init=0.0, (sum, p) => {
      sum +
      (match p.value {
        "47u" => 47.0
        "10u" => 10.0
        "4.7u" => 4.7
        "2.2u" => 2.2
        _ => fail("Unmodelled output cap " + p.id)
      })
    }),
    "µF",
    2,
  )
  a.placement(places)
  a.add("电气", "未证实路径", total - n, "条", 3, rule="gate", limit=0)
  a.add(
    "时序",
    "PG 与 EN 引脚不匹配",
    if seq is true {
      0
    } else {
      1
    },
    "项",
    2,
    rule="gate",
    limit=0,
    lesson="sequence",
  )
  a.add(
    "回流",
    "受检高速走线投影空缺",
    gap,
    "mm",
    3,
    rule="min",
    lesson="reference",
  )
  a.add(
    "回流",
    "高速换层最远接地距离",
    worst,
    "mm",
    3,
    rule="gate",
    limit=1.5,
    lesson="return",
  )
  let bores = if name == "T2-G" ||
    name == "T2-H" ||
    name == "T2-I" ||
    name == "T2-J" ||
    name == "T2-K" ||
    name == "T2-L" ||
    name == "T2-M" ||
    name == "T2-N" ||
    name == "T2-O" ||
    name == "T2-P" ||
    name == "T2-Q" ||
    name == "T2-R" ||
    name == "T2-S" ||
    name == "T2-T" {
    g_verified_bores(prefix, g)
  } else {
    []
  }
  let mut stubs = 0
  for pair in t_pairs(g.parts) {
    stubs += t_pair(g, pair, bores~).stubs
  }
  a.add(
    "信号",
    "差分过孔残桩",
    stubs.to_double(),
    "个",
    3,
    rule="screen",
    limit=0,
    lesson="reference",
  )
  for net in ["NetC8_1", "NetL2_1"] {
    let area = g.traces
      .filter(t => t.net == net && t.layer != "via")
      .fold(init=0.0, (s, t) => s + @opt.length(t) * t.width.to_double() / 1000)
    a.add(
      "电磁兼容",
      net + " · 走线长宽乘积之和",
      area,
      "mm²",
      3,
      rule="min",
      lesson="switch",
    )
  }
  a.add(
    "电源",
    "无同网平面且有窄线",
    (flags.length() + extra.length()).to_double(),
    "网",
    3,
    rule="screen",
    limit=0,
  )
  for c in ordered_corners(cases) {
    guard c
      is {
        "margin_mv": Number(m, ..),
        "phase_deg": Number(pm, ..),
        "voltage_masks_outside": Number(v, ..),
        "loop_masks_outside": Number(l, ..),
        "retain": Number(f, ..),
        ..
      } else {
      fail("Missing corner")
    }
    let k = "FP10 " + (100.0 * f + 0.5).to_int().to_string() + "% · "
    a.add(
      "电源",
      k + "余量",
      m,
      "mV",
      4,
      rule="floor",
      limit=0,
      lesson="fp10",
    )
    a.add(
      "可靠性",
      k + "相位裕度",
      pm,
      "°",
      4,
      rule="floor",
      limit=45,
      lesson="loop",
    )
    let rule = if f == 0.5 { "gate" } else { "screen" }
    a.add(
      "电源",
      k + "电压越界",
      v,
      "/16",
      4,
      rule~,
      limit=0,
      lesson="fp10",
    )
    a.add(
      "可靠性",
      k + "环路越界",
      l,
      "/16",
      4,
      rule~,
      limit=0,
      lesson="loop",
    )
  }
  for channel, legs in channels {
    guard legs is [{ "mm": Number(x, ..), .. }, { "mm": Number(y, ..), .. }] else {
      fail("Unknown channel " + channel)
    }
    a.add(
      "信号",
      channel + " · 端到端差",
      (x - y).abs(),
      "mm",
      3,
      rule="gate",
      limit=0.25,
      lesson="reference",
    )
  }
  let nets = [
    "SW0", "SW1", "SW2", "SW3", "VCC1V2_CAM", "NetFB4_2", "VCC_1V8_CODEC", "VCC_3V3_CODEC",
  ]
  for row in rows {
    if row is { "section": "Rails", "net": String(net), .. } &&
      !nets.contains(net) {
      nets.push(net)
    }
  }
  for net in nets {
    guard power_trace(g, net)
      is {
        "track_mm": Number(mm, ..),
        "below_200um_mm": Number(thin, ..),
        "vias": Number(vias, ..),
        "track_sum_mohm": Number(res, ..),
        "refs": Array(refs),
        ..
      } &&
      !refs.is_empty() else {
      fail("Missing rail " + net)
    }
    a.add("电源", net + " · 离散走线", mm, "mm", 3)
    a.add("电源", net + " · 窄线累计", thin, "mm", 3, rule="min")
    a.add("电源", net + " · 分段阻值和", res, "mΩ", 3, rule="min")
    a.add("回流", net + " · 过孔", vias, "个", 3)
    let tp = g.parts.any(p => {
      p.id.has_prefix("TP") && p.pads.any(t => t.net == net)
    })
    a.add(
      "测试",
      net + " · 专用测试点",
      if tp {
        1
      } else {
        0
      },
      "有无",
      3,
      rule="max",
    )
  }
  for
    (category, section, state) in [
      ("信号", "Pairs", "Risk"),
      ("机械", "Fit", "Risk"),
      ("电气", "Interfaces", "Missing"),
    ] {
    let subset = rows.filter(r => {
      r is { "section": String(s), .. } && s == section
    })
    guard !subset.is_empty() else { fail("Missing section " + section) }
    let count = subset
      .filter(r => r is { "state": String(s), .. } && state == s)
      .length()
    a.add(
      category,
      section + " · " + state,
      count.to_double(),
      "项",
      3,
      rule=if state == "Risk" && section == "Pairs" { "screen" } else { "gate" },
      limit=0,
    )
  }
  let hold = g.parts.filter(p => p.fit == "HOLD")
  a.add(
    "装配",
    "HOLD",
    hold.length().to_double(),
    "处",
    2,
    rule="gate",
    limit=0,
  )
  a.population(g.parts)
  let aliases : Map[String, String] = if name == "T1-U" {
    Map([])
  } else {
    guard @json.parse(@fs.read_file_to_string(prefix + "compile.json"))
      is { "aliases": v, .. } else {
      fail("No channel map")
    }
    @json.from_json(v)
  }
  let direct = Set::from_iter(aliases.keys())
  let legs = channels.keys().collect().map(key => e_pair(g, key, direct))
  guard legs.length() == 42 else { fail("Check 42 channel endpoints") }
  let mut different = 0
  for key in channels.keys() {
    let (pos, neg, side) = e_nets(key, direct)
    if h_seq(g, pos, side) != h_seq(g, neg, side) {
      different += 1
    }
  }
  a.add(
    "信号",
    "差分换层顺序不一致",
    different.to_double(),
    "组",
    3,
    rule="screen",
    limit=0,
    lesson="reference",
  )
  a.add(
    "制造",
    "盲孔数量",
    bores.length().to_double(),
    "个",
    2,
    rule="min",
  )
  let sample = RAudit::new(g.parts, Set([]), aliases~)
  sample.pairs(g, bores~)
  a.add(
    "信号",
    "无外层平行采样的区段",
    sample.screens.values().filter(v => v.coupled == 0).count().to_double(),
    "段",
    3,
    rule="screen",
    limit=0,
    lesson="reference",
  )
  let clock = e_part(g, "X202")
  let spans = e_spans(g)
  a.add(
    "时钟",
    "X202 区域内 MIPI 铜记录包围框相交",
    g.traces.filter(t => e_keepout(clock, t, 0)).length().to_double(),
    "条",
    2,
    rule="screen",
    limit=0,
  )
  for i, key in ["U203 到 L201", "U204 到 L202", "X202 到 C256"] {
    a.add("布局", key + " 焊盘中心距", spans[i], "mm", 2, rule="min")
  }
  a.add(
    "信号",
    "两腿过孔数不同的通道",
    legs.filter(v => v.gap() > 0).length().to_double(),
    "组",
    3,
    rule="min",
  )
  a.add(
    "信号",
    "两腿过孔差绝对值之和",
    legs.fold(init=0, fn(s, v) { s + v.gap() }).to_double(),
    "个",
    3,
    rule="min",
  )
  a.add(
    "信号",
    "最大估算传播延迟差",
    legs.fold(init=0.0, fn(s, v) { s.max(v.delay()) }),
    "ps",
    4,
    rule="min",
  )
  a.add(
    "信号",
    "估算传播延迟差绝对值之和",
    legs.fold(init=0.0, fn(s, v) { s + v.delay() }),
    "ps",
    4,
    rule="min",
  )
  a.add(
    "可靠性",
    "时序关键件 HOLD",
    hold
    .filter(p => ["U30", "RP02", "U31", "RP12", "U32"].contains(p.id))
    .length()
    .to_double(),
    "处",
    2,
    rule="gate",
    limit=0,
    lesson="sequence",
  )
  a.add(
    "机械",
    "板框面积",
    (g.planes[0].polygon[2].0 + 500).to_double() *
    (g.planes[0].polygon[2].1 + 500).to_double() /
    1000000,
    "mm²",
    3,
    rule="min",
  )
  a.add(
    "制造",
    "过孔数",
    g.traces.filter(t => t.layer == "via").length().to_double(),
    "个",
    3,
    rule="min",
  )
  if name != "T1-U" {
    guard @json.parse(@fs.read_file_to_string(prefix + "compare.json"))
      is { "review": { "impedance": Number(z, ..), .. }, .. } else {
      fail("Missing impedance review")
    }
    a.add("信号", "阻抗筛查", z, "项", 3, rule="screen", limit=0)
    guard @json.parse(@fs.read_file_to_string(prefix + "compile.json"))
      is {
        "board": String(version),
        "compiled": compiled,
        "rails": Array(rails),
        ..
      } &&
      name == version &&
      rails.length() == spec.rails.length() &&
      spec.rails.all(r => {
        rails.any(v => v is { "net": String(k), .. } && k == r.0)
      }) else {
      fail("Missing or stale supply model for " + name)
    }
    let saved : @compiler.Metrics = @json.from_json(compiled)
    guard m == saved else {
      fail("Compiler metrics differ from " + name + " geometry")
    }
    a.add(
      "热",
      "各电源轨的稳态功耗估计",
      rails.length().to_double(),
      "路",
      4,
      lesson="loss",
    )
    for r in rails {
      guard r
        is {
          "driver": String(driver),
          "net": String(net),
          "ma": Number(ma, ..),
          "estimate_c": Number(temp, ..),
          "loss_w": Number(w, ..),
          ..
        } else {
        fail("Missing thermal input")
      }
      a.add(
        "热",
        driver + " · " + net + " 估温",
        temp,
        "°C",
        4,
        rule="min",
        lesson="loss",
      )
      a.add(
        "热",
        driver + " · " + net + " 损耗",
        w,
        "W",
        4,
        rule="min",
        lesson="loss",
      )
      a.add("系统", net + " · 预算电流", ma, "mA", 4)
    }
  } else {
    a.missing("热", "各电源轨的稳态功耗估计", lesson="loss")
  }
  if name == "T2-R" || name == "T2-S" || name == "T2-T" {
    let unknown = a.checks.filter(c => c.state == "unknown")
    let plan = rr_requests()
    guard unknown.length() == plan.length() &&
      plan.all(t => unknown.filter(c => c.key == t.0).length() == 1) &&
      unknown.all(c => plan.any(t => c.key == t.0)) else {
      fail("Reconcile R evidence requests with board metrics")
    }
  }
  (a, contacts)
}
