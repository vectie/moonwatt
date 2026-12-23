///|
#derive(FromJson)
struct RGap {
  pin : String
  net : String
  to : String
}

///|
#derive(FromJson)
struct RSite {
  id : String
  group : String
  edge : String
  sites : Int32
  tested : Int32
}

///|
struct RAudit {
  aliases : Map[String, String]
  removed : Array[String]
  screens : Map[String, TScreen]
  rows : Array[Json]
  parts : Map[String, @t1.Part]
  pins : Map[String, String]
  hits : Map[String, Array[String]]
  opens : Set[String]
  faults : Set[String]
}

///|
fn RAudit::new(
  parts : Array[@t1.Part],
  opens : Set[String],
  aliases~ : Map[String, String] = Map([]),
  removed~ : Array[String] = [],
) -> RAudit {
  let r : RAudit = {
    aliases,
    removed,
    screens: Map([]),
    parts: Map([]),
    pins: Map([]),
    hits: Map([]),
    rows: [],
    opens,
    faults: Set([]),
  }
  for p in parts {
    if r.parts.contains(p.id) {
      r.faults.insert(p.id)
    }
    r.parts[p.id] = p
    for a in p.pads {
      let key = p.id + ":" + a.id
      if r.pins.contains(key) {
        r.faults.insert(key)
      }
      r.pins[key] = a.net
      if a.net != "" {
        r.hits.get_or_init(a.net, () => []).push(key)
      }
    }
  }
  r
}

///|
fn RAudit::add(
  r : RAudit,
  section : String,
  name : String,
  info : String,
  state : String,
  at : String,
  net : String,
) -> Unit {
  r.rows.push({
    "section": section,
    "name": name,
    "info": info,
    "state": state,
    "at": at,
    "net": net,
  })
}

///|
fn RAudit::first(r : RAudit, n : String) -> String {
  r.hits.get(n).map(xs => xs[0]).unwrap_or("")
}

///|
fn RAudit::resources(r : RAudit, elf : Array[@t1.Part]) -> Unit {
  let assigned : Map[String, String] = Map([])
  for p in elf[:4] {
    for a in p.pads[:100] {
      let key = p.id + ":" + a.id
      let net = r.pins.get(key).unwrap_or("?")
      let alt = r_override(p.id, r_num(a.id))
      let mut state = if net == "" {
        if a.name == "" {
          "Unknown"
        } else {
          "Idle"
        }
      } else if net == "GND" || net == "SOM12" {
        "Rail"
      } else {
        "Used"
      }
      // An accidental rail tie or a dropped assignment is a conflict too.
      let expected = alt.unwrap_or(
        if a.net != "" {
          a.net
        } else {
          r_net(a.name, "SOM", p.id)
        },
      )
      let signal = net != "" && state != "Rail"
      if (signal && assigned.contains(net)) ||
        (
          net != expected &&
          (
            net != "" ||
            a.net != "" ||
            alt is Some(_) ||
            r.hits.contains(expected)
          )
        ) ||
        r.faults.contains(key) {
        state = "Conflict"
        r.faults.insert(key)
      }
      if signal {
        assigned[net] = key
      }
      let source = if state == "Unknown" &&
        @compiler.fet_idle(key, a.name, net) is Some(pin) {
        state = "Documented"
        "FET V1.6 · " + pin.label() + " · No ELF label · Carrier NC"
      } else if a.name == "" {
        "No ELF label"
      } else {
        "ELF " + a.name
      }
      r.add(
        "Pins",
        key,
        source + (if alt is Some(_) { " · FET V1.6 assignment" } else { "" }),
        state,
        key,
        net,
      )
    }
  }
  for
    (name, active, other, pin) in [
      ("PIPE 1", "PCIe 2.0 ×1 · NVMe", "SATA1", "P2:76"),
      ("HDMI0", "HDMI TX · J35", "eDP0", "P1:23"),
      ("PIPE 2", "USB 3 host · J3", "SATA2 / PCIe 2.0_2", "P2:89"),
      ("GMAC1", "RGMII 3.3 V", "GPIO3 A/B expansion", "P4:38"),
      ("USB-C 0", "USB 3 OTG · J33", "DP alternate mode", "P3:9"),
      (
        "PCIe sideband", "M1 · PERST / WAKE / CLKREQ", "Mixed M0, M1 or GPIO CLKREQ",
        "P1:64",
      ),
      ("CSI split", "CSI1 D2/D3 + CLK1 · J38", "CSI1 unified 4-lane", "P4:83"),
      (
        "Debug link", "UART9 M2 · controllers", "GPIO3 D4/D5 · verify BSP pinctrl",
        "P4:21",
      ),
    ] {
    r.add(
      "Pins",
      name,
      active + " · excludes " + other,
      "Reserved",
      pin,
      r.pins.get(pin).unwrap_or(""),
    )
  }
}

///|
fn RAudit::function_check(
  r : RAudit,
  title : String,
  at : String,
  required : String,
  signals : String,
  groups : Array[String],
) -> Unit {
  let missing = []
  let nets : Set[String] = Set([])
  let port = at.split(":").collect()[0].to_owned()
  let contract = r_contract(port)
  for contact, original in contract {
    if r.removed.contains(contact.split(":").collect()[0].to_owned()) {
      continue
    }
    let expected = r.aliases.get(original).unwrap_or(original)
    if r.pins.get(contact) != Some(expected) {
      missing.push(contact + " needs " + expected)
    }
    nets.insert(expected)
  }
  for token in required.split(" ") {
    let id = token.to_owned()
    if !r.parts.contains(id) || r.faults.contains(id) {
      missing.push(id)
    }
  }
  for token in signals.split(" ") {
    let n = token.to_owned()
    nets.insert(n)
    if r.hits.get(n).unwrap_or([]).length() < 2 {
      missing.push(n)
    }
  }
  for _, p in r.parts {
    if !groups.contains(p.group.replace_all(old="Rear ", new="")) {
      continue
    }
    for a in p.pads {
      if a.net != "" {
        nets.insert(a.net)
        if r.hits[a.net].length() < 2 || r.faults.contains(p.id + ":" + a.id) {
          missing.push(p.id + ":" + a.id)
        }
      }
    }
  }
  let open_nets = nets.to_array().filter(n => r.opens.contains(n))
  open_nets.sort()
  let state = if missing.length() > 0 {
    "Missing"
  } else if open_nets.length() > 0 {
    "Open"
  } else {
    "Review"
  }
  let info = if missing.length() > 0 {
    "Missing " + missing.join(", ")
  } else {
    "\{contract.length()} pin checks · \{nets.length()} nets · " +
    required +
    (if open_nets.length() == 0 {
      " · check level, timing and fit"
    } else {
      " · \{open_nets.length()} open nets incl. " +
      open_nets[:open_nets.length().min(3)].to_owned().join(", ")
    })
  }
  r.add("Interfaces", title, info, state, at, r.pins.get(at).unwrap_or(""))
}

///|
fn RAudit::interfaces(r : RAudit) -> Unit {
  for i in 0..<2 {
    let (parts, signals, at) = if i == 0 {
      (
        "J30 U207 U208 U209 X201 FB201 L203", "GMAC0_MDIO_M0 GMAC0_MDC_M0 ETH0_VDDIO_1.8V",
        "J30:7",
      )
    } else {
      (
        "J31 U407 U408 U409 X401 FB401 L403", "GMAC1_MDIO GMAC1_MDC IO33", "J31:7",
      )
    }
    let mut nets = signals + " GMAC\{i}_RESET GMAC\{i}_INT"
    for a in 0..<4 {
      nets += " ETH\{i}_TRX\{a}_N ETH\{i}_TRX\{a}_P"
    }
    for
      suffix in [
        "TXD3", "TXD2", "TXD1", "TXD0", "TXCLK", "TXCTL", "RXD3", "RXD2", "RXD1",
        "RXD0", "RXCLK", "RXCTL",
      ] {
      nets += " GMAC\{i}_" + suffix + (if i == 0 { "_M0" } else { "" })
    }
    r.function_check("GbE \{i} · RTL8211FSI", at, parts, nets, [
      "LAN" + i.to_string(),
    ])
  }
  r.function_check(
    "USB-A · SuperSpeed",
    "J3:9",
    "J3 F1 C8 C9 R1 R2",
    "TX_P TX_N RX_P RX_N D_P D_N VBUS",
    ["Vision"],
  )
  r.function_check(
    "USB-A · USB 2 host",
    "J32:3",
    "J32 F205 DT233 DT231",
    "HOST0_P HOST0_N VBUS_A2",
    ["Host0"],
  )
  r.function_check(
    "USB-C · OTG0",
    "J33:A2",
    "J33 U215 U216 DT218 DT220 DT221",
    "TYPEC0_CC1 TYPEC0_CC2 VBUS_TYPEC0 USB2_OTG0_VBUSDET USB3_OTG0_SSTX1_P USB3_OTG0_SSRX2_N",
    ["TypeC"],
  )
  r.function_check(
    "USB-C · service device",
    "J34:A6",
    "J34 R234 R235 DT208 R335 R336",
    "SERVICE_P SERVICE_N VBUS_SERVICE USB2_OTG1_VBUSDET",
    ["Service"],
  )
  r.function_check(
    "HDMI TX",
    "J35:1",
    "J35 U213 U214 Q215 D207",
    "HDMI_HPD_18 HDMI_SDA HDMI_SCL HDMI_TX2_P HDMI_TX3_N VCC5V_HDMI_TX0",
    ["HDMI", "HDMI bias"],
  )
  r.function_check(
    "DSI · 4 lanes",
    "J36:17",
    "J36 R201 R202",
    "I2C2_SDA I2C2_SCL DSI_INT DSI_RESET PWM5 MIPI_DPHY_DSI_TX_CLK_P",
    ["Display"],
  )
  r.function_check(
    "CSI0 · 4 lanes",
    "J37:2",
    "J37 X202 U210 U211 U212 FB203 FB204",
    "I2C3_SDA I2C3_SCL CAM1_MCLK CAM1_RST_L CAM1_PWDN",
    ["Imaging"],
  )
  r.function_check(
    "CSI1 split · 2 lanes",
    "J38:7",
    "J38 FB205",
    "I2C5_SDA I2C5_SCL CAM2_GPIO CAM2_EN MIPI_DPHY_CSI2_RX_CLK_P",
    ["Stereo"],
  )
  r.function_check(
    "NVMe · M-key 2230 ×1",
    "J39:47",
    "J39 H30 R353 R354 R356 R358 R359 R360",
    "SSD_PERST_L SSD_CLKREQ_L SSD_WAKE_L PCIE20_1_TX_P PCIE20_1_RX_P PCIE20_1_REFCLK_P IO33",
    ["Storage"],
  )
  r.function_check(
    "Audio · headset, mic, speaker",
    "J40:5",
    "U217 U218 U219 J40 J41 MK1",
    "I2S0_MCLK I2S0_SDI0 I2S0_SDO0 HP_L HP_R RMIC_P LSPKOUT RSPKOUT",
    ["Audio", "Audio bias"],
  )
  r.function_check(
    "Media rails · 12 → 5 → 3.3 / 1.8 V",
    "U203:1",
    "J1 U203 U204 U201 L201 L202",
    "SOM12 IO5 IO33 IO18 CARRIER_EN",
    ["Media power"],
  )
  r.function_check(
    "Robot · dual RT, 6 CAN, IMU",
    "P4:21",
    "U20 U21 U22 U23 J5 J6 J10 J11 J12 J13 J14 J15 J22 J25",
    "RK_TX RK_RX CTRL12 FP10 RT5",
    [
      "Link", "Control", "Realtime", "CAN0", "CAN1", "CAN2", "CAN3", "CAN4", "CAN5",
    ],
  )
}

///|
fn r_fmt(x : Double) -> String {
  ((x * 100).round() / 100).to_string()
}

///|
/// Centreline and parallel-run screening only. A missing leg never gets a
/// zero skew. Reference distances measure ground transfers, not field strength.
fn RAudit::pairs(
  r : RAudit,
  g : Geometry,
  sections? : Array[String],
  reasons~ : Bool = false,
  bores~ : Array[GBore] = [],
) -> Unit {
  let names = r.hits.keys().collect()
  names.sort()
  for pos in names {
    if !pos.has_suffix("_P") {
      continue
    }
    let root = pos[:pos.length() - 2].to_owned()
    let neg = root + "_N"
    if sections is Some(only) && !only.contains(root) {
      continue
    }
    if !r.hits.contains(neg) {
      continue
    }
    let goal = t_goal(root)
    let legs = g.traces.filter(t => t.net == pos || t.net == neg)
    let mut lp = 0.0
    let mut ln = 0.0
    let mut vias = 0
    let mut gap = 0.0
    let mut stub = 0.0
    let mut close = 0.0
    let mut paired = 0.0
    let mut worst = 0.0
    let mut inner = 0.0
    for t in legs {
      if t.layer == "via" {
        vias += 1
        gap = gap.max(@opt.reference_gap(t, g.parts, g.traces).unwrap_or(999.0))
        let mut lo = 1.6
        let mut hi = 0.0
        for seg in legs {
          if seg.layer == "via" ||
            seg.net != t.net ||
            !((seg.x, seg.y) == (t.x, t.y) || (seg.u, seg.v) == (t.x, t.y)) {
            continue
          }
          let depth = match seg.layer {
            "F.Cu" => 0.0
            "B.Cu" => 1.6
            "In2.Cu" => 0.73
            _ => 0.87
          }
          lo = lo.min(depth)
          hi = hi.max(depth)
        }
        if !bores.any(q => {
            q.net == t.net &&
            q.x == t.x &&
            q.y == t.y &&
            (
              (q.first == 1 && q.last == 3 && lo == 0.0 && hi == 0.73) ||
              (q.first == 4 && q.last == 6 && lo == 0.87 && hi == 1.6)
            )
          }) {
          stub = stub.max(lo.max(1.6 - hi))
        }
        continue
      }
      let len = @opt.length(t)
      if t.net == pos {
        lp += len
      } else {
        ln += len
      }
      if t.layer != "F.Cu" && t.layer != "B.Cu" {
        inner += len
        continue
      }
      let mut adjacent = false
      let mut matched = false
      for q in g.traces {
        if q.layer != t.layer ||
          q.net == t.net ||
          q.net == "GND" ||
          (q.u - q.x).to_int64() * (t.v - t.y).to_int64() !=
          (q.v - q.y).to_int64() * (t.u - t.x).to_int64() {
          continue
        }
        let dist = to_segment(q, (t.x + t.u) / 2, (t.y + t.v) / 2)
        let space = dist - (q.width + t.width).to_double() / 2
        if q.net == pos || q.net == neg {
          if space > 0 && space <= 400 {
            matched = true
            let z = t_z(t.width, space)
            worst = worst.max((z - goal.to_double()).abs())
          }
        } else if space < 3 * t.width.to_double() {
          adjacent = true
        }
      }
      if adjacent {
        close += len
      }
      if matched {
        paired += len
      }
    }
    let missing = lp == 0 ||
      ln == 0 ||
      r.opens.contains(pos) ||
      r.opens.contains(neg)
    let skew = if missing {
      "incomplete"
    } else {
      "Δ " + r_fmt((lp - ln).abs()) + " mm"
    }
    let z = if paired == 0 {
      "unknown"
    } else {
      "max ΔZ ~" + r_fmt(worst) + " Ω"
    }
    let flags = []
    if (lp - ln).abs() > 0.25 {
      flags.push("skew >0.25 mm")
    }
    if gap > 1.5 {
      flags.push("return >1.5 mm")
    }
    if close > 0 {
      flags.push("3W spacing")
    }
    if stub > 0.5 {
      flags.push("stub >0.5 mm")
    }
    if worst > goal.to_double() / 10 {
      flags.push("ΔZ >10%")
    }
    if paired == 0 {
      flags.push("no outer coupling sample")
    }
    r.screens[root] = { spacing: close, coupled: paired, worst, target: goal, }
    let ground = if reasons && vias == 0 {
      "no layer transfer"
    } else {
      "GND ≤\{r_fmt(gap)} mm"
    }
    let info = "\{goal} Ω · \{r_fmt(lp)} / \{r_fmt(ln)} mm · \{skew} · \{vias} vias · \{ground} · stub \{r_fmt(stub)} mm · parallel risk \{r_fmt(close)} mm · coupled \{r_fmt(paired)} mm · inner \{r_fmt(inner)} mm · \{z}" +
      (if reasons && !missing && !flags.is_empty() {
        " · Check " + flags.join(", ")
      } else {
        ""
      })
    r.add(
      "Pairs",
      root,
      info,
      if missing {
        "Open"
      } else if !flags.is_empty() {
        "Risk"
      } else {
        "Review"
      },
      r.first(pos),
      pos,
    )
  }
}

///|
fn RAudit::mechanics(r : RAudit, sites : Array[RSite]) -> Unit {
  let mouths : Array[(String, Bool, Int32, Int32, String)] = []
  let all = sites.copy()
  for id, p in r.parts {
    if id.has_prefix("J") && !sites.any(x => x.id == id) {
      all.push({
        id,
        group: p.group,
        edge: if id == "J3" {
          "N"
        } else {
          ""
        },
        sites: 0,
        tested: 0,
      })
    }
  }
  for s in all {
    let p = r.parts[s.id]
    let pin = p.pads
      .iter()
      .find_first(a => a.net != "" && a.net != "GND")
      .unwrap_or(p.pads[0])
    let side = if @opt.rear(p) { "Back" } else { "Front" }
    let at = p.id + ":" + pin.id
    if s.tested > 0 {
      r.add(
        "Layout",
        s.group + " · " + s.id,
        "\{side} · \{pos(p.x,p.y)} mm · \{s.sites} feasible of \{s.tested} local trials",
        "Placed",
        at,
        pin.net,
      )
    }
    if !p.id.has_prefix("J") {
      continue
    }
    let (dir, delta, axis, span) = match s.edge {
      "W" => ("Left", p.x - p.w / 2, p.y, p.h)
      "N" => ("Top", p.y - p.h / 2, p.x, p.w)
      "E" => ("Right", 122000 - p.x - p.w / 2, p.y, p.h)
      _ => ("Internal", 0, 0, p.w)
    }
    let blockers = []
    if s.edge != "" {
      for (edge, back, z, w, id) in mouths {
        if edge == s.edge &&
          back == @opt.rear(p) &&
          2 * (axis - z).abs() < w + span + 6000 {
          blockers.push(id)
        }
      }
      mouths.push((s.edge, @opt.rear(p), axis, span, p.id))
    }
    for id, q in r.parts {
      if id == p.id || @opt.rear(q) != @opt.rear(p) {
        continue
      }
      if r_box(p.x, p.y, p.w, p.h, q.x, q.y, q.w, q.h) ||
        (
          p.id == "J39" &&
          q.id != "H30" &&
          r_box(p.x - 15750, p.y, 28100, 22500, q.x, q.y, q.w, q.h)
        ) ||
        (
          s.edge == "" &&
          p.id != "J39" &&
          q.height >= 2000 &&
          r_box(p.x, p.y, p.w + 3000, p.h + 3000, q.x, q.y, q.w, q.h)
        ) {
        blockers.push(id)
      }
    }
    if !@opt.rear(p) && r_box(p.x, p.y, p.w, p.h, 36500, 63000, 51000, 69000) {
      blockers.push("SOM cooler")
    }
    blockers.sort()
    r.add(
      "Fit",
      p.id + " · " + p.value,
      "\{side} · \{dir} · \{pos(p.w,p.h)} mm · height \{mm(p.height)} mm · " +
      (if s.edge == "" {
        "check flex / removal"
      } else {
        "edge setback \{mm(delta)} mm"
      }) +
      (if blockers.length() > 0 {
        " · clearance " + blockers.join(", ")
      } else {
        ""
      }),
      if delta > 1000 || blockers.length() > 0 {
        "Risk"
      } else {
        "Review"
      },
      at,
      pin.net,
    )
  }
}

///|
fn r_audit(dir : String, review : String, tag~ : String = "R") -> Unit raise {
  let base = dir + "/T1-" + tag + "."
  let g = i_baseline(base)
  let q = i_baseline("public/t1-q/T1-Q.")
  let gaps : Array[RGap] = @json.from_json(
    @json.parse(@fs.read_file_to_string(base + "gaps.json")),
  )
  let sites : Array[RSite] = @json.from_json(
    @json.parse(@fs.read_file_to_string(base + "sites.json")),
  )
  let drc = @json.parse(@fs.read_file_to_string(review + "/drc.json"))
  guard drc
    is {
      "violations": Array(issues),
      "unconnected_items": Array(unwired),
      "schematic_parity": Array(parity),
      ..
    } else {
    fail("Incomplete KiCad check")
  }
  guard @fs.read_file_to_string(base + "json") ==
    @fs.read_file_to_string(review + "/T1-" + tag + ".json") else {
    fail("Mismatched review design")
  }
  guard @json.parse(@fs.read_file_to_string(base + "copper.json"))
    is {
      "nets": Object(reports),
      "connections": Number(connected, ..),
      "attempted": Number(attempted, ..),
      ..
    } &&
    reports.length() == net_ids(g.parts).length() else {
    fail("Missing " + tag + " copper readback")
  }
  let opens : Set[String] = Set([])
  for name, status in reports {
    if !(status
      is {
        "status": "connected",
        "shorts": 0,
        "unsupported": 0,
        "islands": 1,
        ..
      }) {
      opens.insert(name)
    }
  }
  let isolated = opens.length()
  for a in gaps {
    opens.insert(a.net)
  }
  for item in unwired {
    guard item is { "items": [{ "description": String(s), .. }, ..], .. } else {
      fail("No DRC description")
    }
    let ss = s.split("[").collect()
    if ss.length() > 1 {
      opens.insert(ss[1].split("]").collect()[0].to_owned())
    }
  }
  let r = RAudit::new(g.parts, opens)
  for n in reports.keys().collect() {
    if reports[n]
      is {
        "islands": Number(count, ..),
        "shorts": Number(shorts, ..),
        "unsupported": Number(other, ..),
        ..
      } {
      let contacts = r.hits[n]
      let islands = if (tag == "S" || tag == "T" || tag == "U") && count == 1 {
        "1 island"
      } else {
        "\{count.to_int()} islands"
      }
      r.add(
        "Copper",
        n,
        "\{contacts.length()} pads · \{islands} · \{shorts.to_int()} shorts · \{other.to_int()} unsupported · " +
        contacts[:contacts.length().min(5)].to_owned().join(" "),
        if opens.contains(n) {
          "Open"
        } else {
          "Connected"
        },
        contacts[0],
        n,
      )
      if opens.contains(n) && !gaps.any(a => a.net == n) {
        r.add(
          "Opens",
          n,
          "Refill split · inspect \{count.to_int()} islands",
          "Open",
          contacts[0],
          n,
        )
      }
    }
  }
  r.resources(q.parts)
  r.interfaces()
  r.mechanics(sites)
  r.pairs(g, reasons=tag == "S" || tag == "T" || tag == "U")
  r.rgmii(g)
  if tag == "S" || tag == "T" || tag == "U" {
    r.updates(g, base, tag~)
    if tag == "T" || tag == "U" {
      r.integrity(g, base, tag~)
    }
  }
  for a in gaps {
    r.add("Opens", a.net, a.pin + " → " + a.to, "Open", a.pin, a.net)
  }
  for issue in [..issues, ..parity] {
    if issue
      is {
        "description": String(msg),
        "severity": String(severity),
        "items": Array(xs),
        ..
      } {
      let why = xs
        .map(x => if x is { "description": String(s), .. } { s } else { "" })
        .join(" / ")
      r.add("Fit", "KiCad · " + severity, why + " · " + msg, "Risk", "", "")
    }
  }
  for
    rev in [
      ..if tag == "T" || tag == "U" {
        if tag == "U" {
          ["U", "T", "S"]
        } else {
          ["T", "S"]
        }
      } else if tag == "S" {
        ["S"]
      } else {
        []
      },
      "R",
      "Q",
      "P",
      "O",
      "N",
      "M",
      "L",
      "K",
      "J",
      "I",
      "H",
      "G",
      "F",
      "E",
      "D",
      "C",
      "B",
    ] {
    let prefix = "public/t1" +
      (if rev == "B" { "" } else { "-" + rev.to_lower() }) +
      "/T1-" +
      rev +
      "."
    let b = if rev == tag { g } else { i_baseline(prefix) }
    let m = b.planes[0].polygon[2]
    let vias = b.traces.filter(t => t.layer == "via").length()
    let len = r_fmt(k_sum(b.traces))
    let info = "\{mm(m.0+500)} × \{mm(m.1+500)} mm · \{b.parts.length()} parts · \{net_ids(b.parts).length()} nets · \{len} mm copper · \{vias} vias"
    r.add(
      "History",
      "Rev " + rev,
      info,
      if rev == "U" || rev == "T" || rev == "S" {
        if opens.is_empty() && issues.is_empty() && parity.is_empty() {
          "Review"
        } else {
          "Partial"
        }
      } else if rev == "R" {
        "Partial"
      } else {
        "Archive"
      },
      "",
      rev,
    )
  }
  let report : Json = {
    "rows": r.rows,
    "gaps": gaps.length(),
    "unwired": unwired.length(),
    "violations": issues.length(),
    "parity": parity.length(),
    "faults": r.faults.length(),
    "nets": opens.length(),
    "isolated": isolated,
    "total": reports.length(),
    "connected": connected,
    "attempted": attempted,
  }
  if tag == "U" && report is Object(fields) {
    fields["channels"] = u_witnesses(g)
  }
  @fs.write_string_to_file(base + "compare.json", report.stringify())
}
