///|
fn contact_table(contacts : Array[Json]) -> String raise {
  let out = StringBuilder()
  let groups : Map[String, Array[String]] = {
    "P1": [],
    "P2": [],
    "P3": [],
    "P4": [],
  }
  let mut count = 0
  for p in contacts {
    guard p
      is {
        "ref": String(port),
        "pin": Number(i, ..),
        "net": String(net),
        "elf": String(elf_name),
        "module": module_data,
        "x_mm": Number(x, ..),
        "y_mm": Number(y, ..),
        ..
      } &&
      groups.contains(port) &&
      i == i.to_int().to_double() &&
      i >= 1 &&
      i <= 100 else {
      fail("Incomplete contact evidence")
    }
    if elf_name != "" {
      continue
    }
    let (signal, ball, voltage) = match module_data {
      { "signal": String(s), "ball": String(b), "voltage": String(v), .. } =>
        (s, b, v)
      Null => ("未知", "", "")
      _ => fail("Invalid module pin")
    }
    count += 1
    let number_text = i.to_int().to_string()
    let key = port + ":" + number_text
    let url = "./?source=t2-d&amp;view=board&amp;ref=" +
      port +
      "&amp;pad=" +
      number_text
    let label = if net == "" { "未接" } else { safe(net) }
    groups[port].push(
      "<tr><td><a href=\"" +
      url +
      "\">" +
      key +
      "</a></td><td>" +
      safe(signal) +
      "</td><td>" +
      (if ball == "" { "—" } else { safe(ball) }) +
      "</td><td>" +
      (if voltage == "" { "—" } else { safe(voltage) }) +
      "</td><td>" +
      label +
      "</td><td>" +
      number(x) +
      " / " +
      number(y) +
      "</td></tr>",
    )
  }
  out.write_string(
    "<h2 id=\"pins\">T2-D 核心板触点</h2><p>已核对 " +
    contacts.length().to_string() +
    " 个触点。<a href=\"./t2-d/T2.som.csv\" download>下载完整触点表 (CSV)</a>。下表列出 ELF 未标注的 " +
    count.to_string() +
    " 个，按触点编号打开 3D 定位。信号和球位依据 <a href=\"https://docs.forlinx.net/rockchip/ok3588-c/OK3588-C_User_Hardware_Manual.html\">飞凌手册 V1.6 §2.5.2</a>。空栏表示手册未列出。载板未接的触点仍需复核模块版本、复用和悬空条件。</p>",
  )
  if contacts.any(p => {
      p
      is {
        "ref": "P3",
        "pin": 88,
        "net": "",
        "module": { "signal": "PWRON_L", .. },
        ..
      }
    }) {
    out.write_string(
      "<p><a href=\"./?source=t2-d&amp;view=board&amp;ref=P3&amp;pad=88\">P3:88 · PWRON_L</a> 是开关机按键输入。载板未接，需验证无按键时的上电与重启行为。</p>",
    )
  }
  for port in ["P1", "P2", "P3", "P4"] {
    let rows = groups[port]
    out.write_string(
      "<details><summary>" +
      port +
      "　" +
      rows.length().to_string() +
      " 个触点</summary><table><tr><th>定位</th><th>模块信号</th><th>芯片球位</th><th>手册电压</th><th>载板</th><th>顶视 X / Y (mm)</th></tr>" +
      rows.join("") +
      "</table></details>",
    )
  }
  out.to_string()
}
