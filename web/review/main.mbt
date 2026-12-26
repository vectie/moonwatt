///|
fn safe(s : String) -> String {
  s
  .replace_all(old="&", new="&amp;")
  .replace_all(old="<", new="&lt;")
  .replace_all(old=">", new="&gt;")
  .replace_all(old="\"", new="&quot;")
}

///|
fn display_key(k : String) -> String {
  if k == "Pins · Unknown" {
    "手册未定义的触点"
  } else {
    safe(k)
  }
}

///|
fn number(v : Double) -> String {
  ((v * 10000).round() / 10000).to_string()
}

///|
fn cell(item : Json) -> String raise {
  guard item is { "state": String(state), "level": Number(l, ..), .. } else {
    fail("Missing status")
  }
  let x = if item is { "value": Number(v, ..), "unit": String(u), .. } {
    let shown = if item is { "limit": Number(t, ..), .. } &&
      v != t &&
      number(v) == number(t) {
      v.to_string()
    } else {
      number(v)
    }
    shown + " " + safe(u)
  } else {
    "待验证"
  }
  let badge = match state {
    "block" => "阻断"
    "unknown" => "未知"
    "review" => "复核"
    "pass" => "通过"
    "objective" => "目标"
    "info" => "记录"
    _ => fail("Bad state")
  }
  "<td class=\"" +
  state +
  "\">" +
  x +
  "<small>" +
  badge +
  " · L" +
  l.to_int().to_string() +
  "</small></td>"
}

///|
fn render(data : Json, build : Json) -> String raise {
  guard data
    is {
      "contract": "moonwatt.assessment.v1",
      "boards": Array(boards),
      "regression": Array(deltas),
      "lessons": Array(lessons),
      "wolong": wolong,
      "t2_d_contacts": Array(contacts),
      "t2_d_assembly": assembly,
      ..
    } &&
    build
    is {
      "board": "T2-D",
      "winner": String(winner),
      "robust": {
        "profile": {
          "floor_mv": Number(floor_mv, ..),
          "floor_deg": Number(floor_deg, ..),
          ..
        },
        "search": { "cases": Array(samples), "front": Array(front), .. },
        ..
      },
      ..
    } else {
    fail("Missing review")
  }
  let domains = []
  let keys : Map[String, Array[String]] = Map([])
  let lookup : Map[(String, String, String), Json] = Map([])
  let columns = []
  let out = StringBuilder()
  out.write_string(
    (
      #|<!doctype html><html lang="zh-CN"><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>MoonWatt · 跨版本工程评审</title>
      #|<style>
      #|*{box-sizing:border-box}body{margin:0;background:#f5f7fa;color:#152c43;font:15px/1.65 system-ui,sans-serif;font-variant-numeric:tabular-nums}
      #|main,nav{width:min(1240px,94vw);margin:auto}nav{display:flex;gap:20px;align-items:center;flex-wrap:wrap;padding:18px 0;border-bottom:1px solid #d2dce5}
      #|a{color:#006b76;text-underline-offset:4px}nav a:first-child{margin-right:auto;font-weight:700;text-decoration:none;color:#172c42}main{padding:20px 0 60px}
      #|h1{font-size:clamp(24px,3vw,34px);margin:8px 0}h2{font-size:21px;margin:28px 0 8px}p{color:#43576b;margin:5px 0 14px}
      #|section,details{background:white;border:1px solid #d7e0e9;border-radius:8px;margin:8px 0;overflow:auto}
      #|table{border-collapse:separate;border-spacing:0;width:100%;text-align:right;white-space:nowrap}td,th{padding:10px 16px;border-bottom:1px solid #e9eef4}th{background:#edf2f6;font-size:14px}
      #|th:first-child,td:first-child{position:sticky;left:0;text-align:left;max-width:42vw;white-space:normal;overflow-wrap:anywhere;background:#f7f9fb}
      #|small{display:block;color:#66788a;font-size:12px;font-weight:400}.block,.worse{color:#a52630;background:#fff2f1}.review,.lost{color:#874400;background:#fff7e5}.unknown{color:#637081;background:#f1f3f5}.pass,.better,b{color:#00665c}
      #|summary{padding:12px 16px;cursor:pointer;font-weight:600}summary:hover,a:hover{background:#e5f5f6}details p{padding:0 16px}.hold{color:#a52630}tr:last-child td{border:0}header{display:flex;align-items:baseline;gap:14px;flex-wrap:wrap}
      #|td.wrap{text-align:left;white-space:normal;min-width:15em}td.wrap a{display:inline-block}
      #|#wolong h3{font-size:16px;margin:22px 0 6px}#wolong summary span{float:right;color:#52657a;font-size:13px;font-weight:400;font-variant-numeric:tabular-nums}#wolong summary{display:flow-root list-item}#wolong details:target{outline:2px solid #00747b}#wolong p small{margin-top:10px}.topics{display:flex;gap:8px 20px;flex-wrap:wrap}#wolong details,h2,h3{scroll-margin-top:12px}@media(max-width:620px){#wolong summary span{display:block;float:none;padding-left:17px}#wolong table{width:max-content;min-width:100%}}
      #|</style>
      #|<nav><a href="./">MoonWatt　/　板卡库</a><a href="./?source=t2-e&amp;view=compare">比较 T2-D 与 T2-E</a><a href="./?source=t2-f&amp;view=compare">比较 T2-E 与 T2-F</a><a href="./?source=t2-g&amp;view=compare">比较 T2-F 与 T2-G</a><a href="./?source=t2-h&amp;view=compare">比较 T2-G 与 T2-H</a><a href="./?source=t2-i&amp;view=compare">比较 T2-H 与 T2-I</a><a href="./?source=t2-j&amp;view=compare">比较 T2-I 与 T2-J</a><a href="./?source=t2-k&amp;view=compare">比较 T2-J 与 T2-K</a><a href="./?source=t2-l&amp;view=compare">比较 T2-K 与 T2-L</a><a href="./?source=t2-m&amp;view=compare">比较 T2-L 与 T2-M</a><a href="./?source=t2-n&amp;view=compare">比较 T2-M 与 T2-N</a><a href="./?source=t2-o&amp;view=compare">比较 T2-N 与 T2-O</a><a href="./?source=t2-p&amp;view=compare">比较 T2-O 与 T2-P</a><a href="./?source=t2-q&amp;view=compare">比较 T2-P 与 T2-Q</a><a href="./?source=t2-r&amp;view=compare">比较 T2-Q 与 T2-R</a><a href="./?source=t2-s&amp;view=compare">比较 T2-R 与 T2-S</a><a href="#diff">版本变化</a><a href="#wolong">专家案例</a><a href="./?source=t2-g&amp;view=bom">T2-G 装配</a><a href="./?source=t2-h&amp;view=bom">T2-H 装配</a><a href="./?source=t2-i&amp;view=bom">T2-I 装配</a><a href="./?source=t2-j&amp;view=bom">T2-J 装配</a><a href="./?source=t2-k&amp;view=bom">T2-K 装配</a><a href="./?source=t2-l&amp;view=bom">T2-L 装配</a><a href="./?source=t2-m&amp;view=bom">T2-M 装配</a><a href="./?source=t2-n&amp;view=bom">T2-N 装配</a><a href="./?source=t2-o&amp;view=bom">T2-O 装配</a><a href="./?source=t2-p&amp;view=bom">T2-P 装配</a><a href="./?source=t2-q&amp;view=bom">T2-Q 装配</a><a href="./?source=t2-r&amp;view=bom">T2-R 装配</a><a href="./?source=t2-s&amp;view=bom">T2-S 装配</a><a href="./?source=t2-t&amp;view=compare">T2-T 对比</a><a href="./?source=t2-t&amp;view=bom">T2-T 装配</a><a href="#assembly">T2-D 选型</a><a href="#pins">核心板触点</a><a href="#bank">电容方案</a><a href="#all">逐项核查</a><a href="assessment.json">评估数据</a></nav>
      #|<main><header><h1>跨版本工程评审</h1><strong class="hold">HOLD · 仅供评审</strong></header>
      #|<p>所有版本仍有阻断项和未验证项目。计数包含逐网络记录和相关子项，不能据此给不同板卡排名。请勿据此投产或上电。</p>
      #|<section><table><tr><th>板卡</th><th>记录</th><th>阻断</th><th>待复核</th><th>未知</th><th>设计文件</th></tr>
    ),
  )
  for board in boards {
    guard board
      is {
        "board": String(name),
        "checks": Array(rows),
        "blocked": Number(b, ..),
        "unknown": Number(u, ..),
        "review": Number(r, ..),
        ..
      } else {
      fail("No board data")
    }
    columns.push(name)
    let target = match name {
      "ELF" => "elf-power.json"
      "T1-U" => "t1-u/T1-U.review.zip"
      "T2"
      | "T2-B"
      | "T2-C"
      | "T2-D"
      | "T2-E"
      | "T2-F"
      | "T2-G"
      | "T2-H"
      | "T2-I"
      | "T2-J"
      | "T2-L"
      | "T2-M"
      | "T2-P"
      | "T2-Q"
      | "T2-R"
      | "T2-S"
      | "T2-T"
      | "T2-O"
      | "T2-N"
      | "T2-K" => name.to_lower() + "/T2.review.zip"
      _ => fail("Unknown revision")
    }
    let action = if name == "ELF" { "电源记录" } else { "KiCad 评审包" }
    out.write_string(
      "<tr><td>\{name}</td><td>\{rows.length()}</td><td class=\"block\">\{b}</td><td>\{r}</td><td>\{u}</td><td><a href=\"\{target}\">\{action}</a></td></tr>",
    )
    for item in rows {
      guard item is { "domain": String(group), "key": String(k), .. } else {
        fail("Missing key")
      }
      if !keys.contains(group) {
        domains.push(group)
        keys[group] = []
      }
      if !keys[group].contains(k) {
        keys[group].push(k)
      }
      lookup[(name, group, k)] = item
    }
  }
  out.write_string(
    "</table></section><h2>设计取舍</h2><p>电压余量按负载端 0.98–1.05 V 计算。输入旁路一项取 VIN 和功率地两端的焊盘距离之和。走线分段阻值不代表端到端阻抗。走线净长按同层同网中心线的并集计算，扣除正反向重复和部分共线重叠，保留不同层或不同网络。记录总长用于复查原始搜索评分。J33 的 1 A 模型使用 25 µm 网格和四个 10 mΩ 触点。压降从 U215 输出算到插头公共端，温升只计铜损，未计开关、触点自热和回流。</p>",
  )
  out.write_string("<section><table><tr><th>指标</th>")
  for n in columns {
    out.write_string("<th>" + safe(n) + "</th>")
  }
  out.write_string("</tr>")
  for
    (group, k) in [
      ("电源", "FP10 35% · 余量"),
      ("可靠性", "FP10 35% · 相位裕度"),
      ("电源", "FP10 输出标称电容合计"),
      ("电磁兼容", "NetC8_1 · 输入旁路两端距离和"),
      ("电磁兼容", "NetL2_1 · 输入旁路两端距离和"),
      ("电源", "VBUS_A2 · 窄线累计"),
      ("制造", "走线记录总长"),
      ("制造", "同层同网完全重复记录"),
      ("制造", "重叠中心线多计长度"),
      ("制造", "走线中心线净长"),
      ("制造", "走线分段"),
      ("制造", "过孔数"),
      ("制造", "CAN 控制线净长"),
      ("电源", "电源树走线净长"),
      ("回流", "高速换层最远接地距离"),
      ("回流", "控制与候选信号过孔接地距离超 1.5 mm"),
      ("信号", "阻抗筛查"),
      ("软硬件", "手册补全且载板未接"),
      ("软硬件", "Pins · Unknown"),
    ] {
    out.write_string("<tr><td>" + display_key(k) + "</td>")
    for name in columns {
      if lookup.get((name, group, k)) is Some(item) {
        out.write_string(cell(item))
      } else {
        out.write_string("<td>—</td>")
      }
    }
    out.write_string("</tr>")
  }
  out.write_string(
    "</table></section><h2 id=\"diff\">版本变化</h2><p>同单位、方向和门槛下比较。忽略小于 0.0001 显示单位的变化，跨过门槛仍报告。ELF 仅作布局参考。</p>",
  )
  for i in 0..<deltas.length() {
    guard deltas[deltas.length() - 1 - i]
      is { "from": String(a), "to": String(b), "changes": Array(changes), .. } else {
      fail("Missing comparison")
    }
    let count = changes
      .filter(c => c is { "result": "worse" | "lost" | "downgraded", .. })
      .length()
    let stops = changes
      .filter(c => {
        c is { "state": "block", .. } && !(c is { "before_state": "block", .. })
      })
      .length()
    out.write_string(
      "<details" +
      (if i == 0 { " open" } else { "" }) +
      "><summary>" +
      safe(a) +
      " → " +
      safe(b) +
      "　" +
      count.to_string() +
      " 项退化或证据下降" +
      (if stops > 0 { " · 新增阻断 " + stops.to_string() } else { "" }) +
      "</summary><table><tr><th>指标</th><th>原值</th><th>新值</th><th>判断</th></tr>",
    )
    for
      (kind, text) in [
        ("lost", "证据缺失"),
        ("downgraded", "证据降级"),
        ("incompatible", "口径变化"),
        ("removed", "移除未核项"),
        ("available", "补充证据"),
        ("upgraded", "证据升级"),
        ("worse", "退化"),
        ("better", "改善"),
        ("changed", "变化"),
        ("new", "新增"),
      ] {
      for c in changes {
        if c is { "result": String(t), "key": String(k), .. } && t == kind {
          let values = change_values(c)
          out.write_string(
            "<tr><td>" +
            safe(k) +
            "</td><td>" +
            values +
            "</td><td class=\"" +
            kind +
            "\">" +
            text +
            "</td></tr>",
          )
        }
      }
    }
    out.write_string("</table></details>")
  }
  let backlinks = Map([])
  out.write_string(wl_section(wolong, columns, lookup, backlinks))
  out.write_string(sourcing_table(assembly))
  out.write_string(contact_table(contacts))
  out.write_string(
    "<h2 id=\"bank\">FP10 电容方案</h2><p>以 T2-C 铜面筛选。基准前沿仅预筛 50% 档。D 版要求三档各 16 组寄生参数均无电压和环路越界，余量至少 " +
    number(floor_mv) +
    " mV，相位裕度至少 " +
    number(floor_deg) +
    "°，再比较合格方案。dense 表示 CF05 与 CF06 均改为 10 µF。保留率基于模型有效容量。</p>" +
    "<section><table><tr><th>CFB0 (µF) + 负载端</th><th>50%</th><th>40%</th><th>35%</th><th>基准前沿</th><th>D 版三档筛选</th></tr>",
  )
  for s in samples {
    guard s is { "name": String(n), "cases": Array(cs), .. } else {
      fail("No bank")
    }
    out.write_string(
      "<tr><td>" +
      safe(n) +
      (if n == winner { " <b>已选</b>" } else { "" }) +
      "</td>",
    )
    let (html, passed) = bank_result(cs, floor_mv, floor_deg)
    guard n != winner || passed else { fail("Selected bank fails its profile") }
    out.write_string(html)
    out.write_string(
      "<td>" +
      (if front.any(f => f is { "name": String(label), .. } && label == n) {
        "是"
      } else {
        "否"
      }) +
      "</td><td>" +
      (if passed { "通过" } else { "未通过" }) +
      "</td></tr>",
    )
  }
  out.write_string("</table></section>")
  if data
    is {
      "layout": [
        {
          "points": Array(points),
          "front": Array(names),
          "chosen_um": String(chosen),
          ..
        },
      ],
      ..
    } {
    out.write_string(
      "<h2>供电走线方案</h2><p>比较七条指定网络。优先减少窄线长度，再比较每个网络相对原方案的分段阻值。开关节点的铜面积增量需要单独验证电磁干扰。只有选定方案经过整板回填检查。</p><section><table><tr><th>加宽目标</th><th>窄线累计</th><th>SW 长宽乘积之和</th><th>改宽段数</th><th>Pareto 前沿</th></tr>",
    )
    for point in points {
      guard point is { "name": String(n), "costs": Array(values), .. } &&
        values.length() >= 3 &&
        values[values.length() - 3:]
        is [Number(mm, ..), Number(area, ..), Number(count, ..)] else {
        fail("Missing width analysis")
      }
      let label = if n == "0" { "原线宽" } else { safe(n) + " µm" }
      let mark = if names.any(s => s is String(x) && x == n) {
        "是"
      } else {
        "否"
      }
      out.write_string(
        "<tr><td>" +
        label +
        (if chosen == n { " <b>已选</b>" } else { "" }) +
        "</td><td>" +
        number(mm) +
        " mm</td><td>" +
        number(area) +
        " mm²</td><td>" +
        number(count) +
        "</td><td>" +
        mark +
        "</td></tr>",
      )
    }
    out.write_string("</table></section>")
  }
  out.write_string(
    "<h2 id=\"all\">逐项核查</h2><p>L0 未验证，L1 经验，L2 图纸，L3 几何与铜面，L4 模型，L5 实测，L6 批量验证。横线表示未比较。字幕编号对应本地 MoonCast 合集。</p>",
  )
  let cues = Map([])
  for lesson in lessons {
    guard lesson
      is { "rule": String(id), "cue": Number(num, ..), "time": String(t), .. } else {
      fail("Missing cue")
    }
    cues[id] = "字幕 " +
      num.to_int().to_string() +
      " · " +
      safe(t.split(",").to_array()[0].to_owned())
  }
  out.write_string(
    "<details><summary>硬件何工 · 电源案例与验证方法</summary><table><tr><th>案例</th><th>核查方法</th><th>MoonCast</th></tr>",
  )
  for
    (id, topic, approach) in [
      (
        "fp10", "高温重载复位", "对照稳压器与负载端，扫描有效电容",
      ),
      ("loop", "更换输出器件", "复核单交越及相位裕度"),
      ("sequence", "时序被漏电破坏", "追踪 PG、EN、上拉与反灌"),
      (
        "loss", "损耗导致过热", "按电源轨估算损耗并标出测温需求",
      ),
      ("soa", "容性负载启动", "等待器件脉冲与温度证据"),
      ("return", "电机干扰采样", "核对回流投影与采样地噪声"),
      (
        "reference", "高速线跨分割", "对照地平面和换层接地距离",
      ),
      (
        "switch", "开关电流干扰反馈", "比较旁路和电感位置，复核反馈回路",
      ),
    ] {
    out.write_string(
      "<tr><td>" +
      topic +
      "</td><td>" +
      approach +
      "</td><td>" +
      cues[id] +
      "</td></tr>",
    )
  }
  out.write_string("</table></details>")
  for domain in domains {
    out.write_string(
      "<details><summary>" +
      safe(domain) +
      "　" +
      keys[domain].length().to_string() +
      " 项</summary><table><tr><th>检查项</th>",
    )
    for n in columns {
      out.write_string("<th>" + safe(n) + "</th>")
    }
    out.write_string("</tr>")
    for k in keys[domain] {
      let hints : Map[String, Array[String]] = Map([])
      let cells = []
      for n in columns {
        if lookup.get((n, domain, k)) is Some(item) {
          cells.push(cell(item))
          if item is { "lesson": String(id), "rule": String(rule), .. } {
            let mut hint = if item
              is { "limit": Number(l, ..), "unit": String(u), .. } {
              (if rule == "floor" { "≥ " } else { "≤ " }) +
              number(l) +
              " " +
              safe(u) +
              "　"
            } else if rule == "min" {
              "越低越好　"
            } else if rule == "max" {
              "越高越好　"
            } else {
              ""
            }
            hint += cues.get(id).unwrap_or("")
            hints.get_or_init(hint, () => []).push(n)
          }
        } else {
          cells.push("<td>—</td>")
        }
      }
      let hint = hints
        .keys()
        .filter(h => h != "")
        .map(h => {
          if hints.length() == 1 {
            h
          } else {
            safe(hints[h].join("、")) + "　" + h
          }
        })
        .collect()
        .join("<br>")
      out.write_string(
        "<tr><td>" +
        display_key(k) +
        "<small>" +
        hint +
        (if backlinks.get((domain, k)) is Some(links) {
          "<br>" + links.join(" · ")
        } else {
          ""
        }) +
        "</small></td>" +
        cells.join("") +
        "</tr>",
      )
    }
    out.write_string("</table></details>")
  }
  out.write_string("</main></html>")
  out.to_string()
}

///|
fn main {
  guard @env.args() is [_, data, build, out] else {
    fail("Expected assessment, D build and HTML output")
  }
  @fs.write_string_to_file(
    out,
    render(
      @json.parse(@fs.read_file_to_string(data)),
      @json.parse(@fs.read_file_to_string(build)),
    ),
  )
}
