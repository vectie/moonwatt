///|
test "power review uses closest SW land and same capacitor for VIN and PGND" {
  let pins = [
    ("U", "9", "SW", 0, 0),
    ("U", "9", "SW", 3000, 0),
    ("L", "1", "SW", 4000, 0),
    ("U", "1", "IN", 0, 0),
    ("U", "2", "GND", 1000, 0),
    ("U", "14", "GND", 0, 1000),
    ("C1", "1", "IN", 0, 100),
    ("C1", "2", "GND", 0, 1000),
    ("C2", "1", "IN", 0, 300),
    ("C2", "2", "GND", 1000, 200),
  ]
  let result = power_placement(pins, "U", "L", "SW", "IN", "2", "C2")
  assert_true(
    result
    is {
      "sw_pad_mm": 1,
      "matched_input_cap": "C2",
      "vin_plus_pgnd_pad_mm": 0.5,
      ..
    },
  )
  assert_true(
    (Some(power_placement(pins, "U", "L", "SW", "IN", "2", "missing")) catch {
      _ => None
    })
    is None,
  )
}

///|
test "power review links one source and rejects absent or ambiguous evidence" {
  let terms = [
    "0.9V电源的输出电容", "换个电容或者换个电感", "上电时序都会",
    "热设计", "再讲第二个,SOA安全工作区", "电机一停", "电源分割出了问题",
    "快速开关电流",
  ]
  let srt = terms
    .mapi((i, term) => "\{i+1}\r\n00:00:00,000 --> 00:00:01,000\r\n" + term)
    .join("\r\n\r\n")
  let source : Json = {
    "first_cue": 1,
    "last_cue": 8,
    "source_id": "a",
    "transcript": "a.srt",
    "moonfind": [],
  }
  let lessons = review_cues(srt, [source])
  assert_eq(lessons.length(), 8)
  assert_true(lessons[4] is { "check": "soa", "evidence": [], "cue": 5, .. })
  assert_true(
    (Some(review_cues(srt, [source, source])) catch { _ => None }) is None,
  )
  assert_true((Some(review_cues("", [source])) catch { _ => None }) is None)
  assert_true(
    (Some(review_cues(srt + "\n\n9\nx\n热设计", [source])) catch {
      _ => None
    })
    is None,
  )
}

///|
test "power review distinguishes missing parts, vias and strict narrow threshold" {
  let t : @t1.Track = {
    net: "X",
    layer: "F.Cu",
    width: 200,
    x: 0,
    y: 0,
    u: 1000,
    v: 0,
  }
  let g : Geometry = {
    parts: [],
    planes: [],
    traces: [
      t,
      { ..t, width: 120, },
      { ..t, layer: "via", },
      { ..t, net: "Y", },
    ],
  }
  assert_true(
    power_trace(g, "X")
    is {
      "track_mm": 2,
      "below_200um_mm": 1,
      "vias": 1,
      "min_um": 120,
      "has_plane": false,
      ..
    },
  )
  assert_true(power_sequence(g) is { "pads_match": false, .. })
}
