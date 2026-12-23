///|
fn part_link(id : String) -> String {
  "<a href=\"./?source=t2-d&amp;view=board&amp;ref=" +
  safe(id) +
  "\">" +
  safe(id) +
  "</a>"
}

///|
fn sourcing_table(data : Json) -> String raise {
  guard data
    is {
      "rf": String(rf),
      "dividers": Array(pairs),
      "fitted_tbd": Number(tbd, ..),
      "dnp_tbd": Number(dnp, ..),
      "hold_specs": Number(specs, ..),
      "proposed": Number(n, ..),
      "groups": Array(groups),
      "missing": Array(missing),
      "exceptions": Array(special),
      ..
    } else {
    fail("Missing Rev D sourcing review")
  }
  let out = StringBuilder()
  out.write_string(
    (
      $|<h2 id="assembly">T2-D 装配选型</h2>
      $|<p>计划装配的 \{number(tbd)} 个 TBD 和仅有规格的 \{number(specs)} 个 HOLD 中，\{number(n)} 个位号有候选，\{missing.length()} 个待选。另有 \{number(dnp)} 个 TBD 不装配。原始 BOM 未改动，所有候选仍需审核。</p>
      $|<p><a href="./?source=t2-d&amp;view=bom">按位号、网络或料号查找</a>　<a href="./t2-d/T2.sourcing.csv" download>逐位号 CSV</a>　<a href="./t2-d/T2.candidates.csv" download>按候选料号汇总 CSV</a></p>
    ),
  )
  let state = match rf {
    "Open" => "装配开路"
    "Populated" => "计划装配，待实测"
    _ => "装配状态未知"
  }
  out.write_string(
    (
      $|<section><table><tr><th>专项复核</th><th>点击定位</th><th>下一步</th></tr>
      $|<tr><td class="hold">射频 · \{state}</td><td>\{part_link("U23")} → <a href="./?source=t2-d&amp;view=board&amp;ref=LM1&amp;pad=1&amp;net=RF_IN">LM1</a> → \{part_link("J6")}</td><td class="wrap">核查 RF_IN 与 RF_OUT 间的串联匹配器件。两段铜箔各自连通仍可能在 LM1 处断开。<a href="https://docs.espressif.com/projects/esp-hardware-design-guidelines/en/latest/esp32s3/schematic-checklist.html">射频与晶振设计指南</a></td></tr>
    ),
  )
  for
    (action, label, description) in [
      (
        "Height", "高度", "SOM12 上的 25 V 候选最大高度 1.45 mm，超出 0.95 mm 预留。复核空间或调整封装。",
      ),
      (
        "Land", "焊盘", "PCIe 交流耦合标为 100 nF，原封装标为 0402R。核对电容推荐焊盘和链路参数。",
      ),
      (
        "Clock", "时钟", "核对引脚、频差和起振。Y3 的 10 pF 负载与两颗 12 pF 电容对应约 4 pF 总杂散电容，需实测。",
      ),
      (
        "RF", "天线和供电", "核对 J6 的焊盘、机械空间和阻抗。LE1 在射频电源支路，无法接通 LM1。",
      ),
    ] {
    let refs = []
    for item in special {
      guard item is { "action": String(tag), "id": String(id), .. } else {
        fail("Invalid exception")
      }
      if tag == action {
        refs.push(part_link(id))
      }
    }
    if !refs.is_empty() {
      out.write_string(
        "<tr><td>" +
        label +
        "</td><td class=\"wrap\">" +
        refs.join("　") +
        "</td><td class=\"wrap\">" +
        description +
        "</td></tr>",
      )
    }
  }
  out.write_string("</table></section>")
  if !pairs.is_empty() {
    out.write_string(
      (
        $|<details open><summary>反馈电阻 · 两颗一起替换</summary>
        $|<p>按 <a href="https://www.ti.com/lit/ds/symlink/tlv62569.pdf">TLV62569P 数据手册</a> 的 0.588–0.612 V 反馈电压和两颗 ±0.1% 电阻估算静态范围。尚未计入偏置电流、负载、纹波和环路响应。</p>
        $|<table><tr><th>电源</th><th>上臂 / 下臂</th><th>候选 kΩ</th><th>标称 V</th><th>估算范围 V</th></tr>
      ),
    )
    for pair in pairs {
      guard pair
        is {
          "rail": String(rail),
          "upper": String(a),
          "lower": String(b),
          "top_k": Number(upper, ..),
          "bottom_k": Number(lower, ..),
          "nominal": Number(v, ..),
          "low": Number(lo, ..),
          "high": Number(hi, ..),
          ..
        } else {
        fail("Incomplete divider pair")
      }
      out.write_string(
        (
          $|<tr><td>\{safe(rail)}</td><td>\{part_link(a)} / \{part_link(b)}</td><td>\{number(upper)} / \{number(lower)}</td><td>\{number(v)}</td><td>\{number(lo)} – \{number(hi)}</td></tr>
        ),
      )
    }
    out.write_string("</table></details>")
  }
  out.write_string(
    (
      $|<details><summary>\{groups.length()} 个候选料号与来源 · HOLD</summary><table><tr><th>候选料号</th><th>封装</th><th>建议值</th><th>规格</th><th>数量</th><th>位号</th></tr>
    ),
  )
  for g in groups {
    guard g
      is {
        "mpn": String(mpn),
        "size": String(size),
        "rating": String(rating),
        "value": String(v),
        "source": String(url),
        "refs": Array(ids),
        ..
      } &&
      url.has_prefix("https://") else {
      fail("Missing candidate evidence")
    }
    let refs = []
    for site in ids {
      guard site is String(id) else { fail("Invalid site") }
      refs.push(part_link(id))
    }
    out.write_string(
      (
        $|<tr><td><a href="\{safe(url)}">\{safe(mpn)}</a></td><td>\{safe(size)}</td><td>\{safe(v)}</td><td>\{safe(rating)}</td><td>\{ids.length()}</td><td class="wrap">\{refs.join("　")}</td></tr>
      ),
    )
  }
  out.write_string("</table></details>")
  out.to_string()
}
