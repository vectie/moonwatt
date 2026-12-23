///|
test "Wolong review keeps missing, unknown and measured evidence distinct" {
  let data : Json = {
    "contract": "moonwatt.wolong.v1",
    "clips": 86,
    "level": 1,
    "topics": [
      {
        "domain": "回流",
        "origin": "屏显文字",
        "key": "缺口",
        "topic": "<提问>",
        "decision": "复核",
        "verify": "查叠层",
        "volume": 3,
        "chapter": 2,
        "cue": 5,
        "time": "00:01:45,000",
      },
    ],
  }
  let lookup : Map[(String, String, String), Json] = Map([])
  lookup[("B", "回流", "缺口")] = { "state": "unknown", "level": 0 }
  lookup[("C", "回流", "缺口")] = {
    "state": "objective",
    "level": 3,
    "value": 0,
    "unit": "mm",
  }
  let back = Map([])
  let page = wl_section(data, ["A", "B", "C"], lookup, back)
  for
    marker in [
      "&lt;提问&gt;", "屏显文字", "00:01:45", "<td>—</td>", "待验证",
      "0 mm",
    ] {
    assert_true(page.contains(marker))
  }
  assert_true(back[("回流", "缺口")][0].contains("#wl-1"))
  assert_true(
    (Some(wl_section(data, ["A"], lookup, Map([]))) catch { _ => None }) is None,
  )
}
