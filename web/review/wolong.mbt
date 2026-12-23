///|
/// Keep all displayed board values tied to the original evidence cells.
fn wl_section(
  catalog : Json,
  columns : Array[String],
  lookup : Map[(String, String, String), Json],
  backlinks : Map[(String, String), Array[String]],
) -> String raise {
  guard catalog
    is {
      "contract": "moonwatt.wolong.v1",
      "clips": 86,
      "level": 1,
      "topics": Array(rows),
      ..
    } &&
    !rows.is_empty() else {
    fail("Missing Wolong evidence")
  }
  let groups : Array[String] = []
  let sections : Map[String, StringBuilder] = Map([])
  for i, item in rows {
    guard item
      is {
        "domain": String(domain),
        "origin": String(origin),
        "key": String(key),
        "topic": String(title),
        "decision": String(decision),
        "verify": String(verify),
        "volume": Number(v, ..),
        "chapter": Number(ch, ..),
        "cue": Number(cue, ..),
        "time": String(time),
        ..
      } &&
      (
        origin == "口述转写" ||
        origin == "屏显文字" ||
        origin == "画面观察"
      ) &&
      columns.any(name => lookup.contains((name, domain, key))) else {
      fail("Unlinked course evidence")
    }
    if !groups.contains(domain) {
      groups.push(domain)
    }
    let body = sections.get_or_init(domain, () => StringBuilder())
    let id = "wl-\{i+1}"
    let label = safe(title)
    backlinks
    .get_or_init((domain, key), () => [])
    .push("<a href=\"#\{id}\">" + label + "</a>")
    let clock = safe(time.split(",").to_array()[0].to_owned())
    body.write_string(
      "<details id=\"\{id}\"><summary>" +
      label +
      "<span>\{origin} · 第 \{v.to_int()} 卷 · 第 \{ch.to_int()} 章　" +
      clock +
      "</span></summary><p>" +
      safe(decision) +
      "</p><p><b>验证方法　</b>" +
      safe(verify) +
      "</p><table><tr><th>关联指标</th>",
    )
    for name in columns {
      body.write_string("<th>" + safe(name) + "</th>")
    }
    body.write_string("</tr><tr><td>" + display_key(key) + "</td>")
    for name in columns {
      body.write_string(
        match lookup.get((name, domain, key)) {
          Some(finding) => cell(finding)
          None => "<td>—</td>"
        },
      )
    }
    body.write_string(
      "</tr></table><p><small>MoonCast · 卧龙会IT技术　卷内字幕 \{cue.to_int()}　" +
      clock +
      "</small></p></details>",
    )
  }
  let out = StringBuilder()
  out.write_string(
    "<div id=\"wolong\"><h2>卧龙会IT技术 · PCB 评审案例</h2><p>86 段视频中整理出 \{rows.length()} 项复核建议。展开查看验证方法和各版板卡的关联数据。案例属于 L1 经验，表中等级只描述关联指标。缺少适用数据的栏位显示横线。</p><div class=\"topics\">",
  )
  for i, g in groups {
    out.write_string("<a href=\"#wg-\{i}\">" + safe(g) + "</a>")
  }
  out.write_string("</div>")
  for i, g in groups {
    out.write_string(
      "<h3 id=\"wg-\{i}\">" + safe(g) + "</h3>" + sections[g].to_string(),
    )
  }
  out.write_string("</div>")
  out.to_string()
}
