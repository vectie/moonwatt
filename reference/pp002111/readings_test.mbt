///|
fn meter(
  id : String,
  x~ : String = "0.3",
  y~ : String = "0.4",
) -> @pp002111.Reading {
  let p = @pp002111.probe_pair(id).unwrap()
  {
    a: p.a,
    b: p.b,
    lead: "0.2",
    margin: "0.5",
    forward: x,
    reverse: y,
    note: "synthetic",
  }
}

///|
fn high(id : String) -> @pp002111.Reading {
  meter(id, x="ol", y=" OL ")
}

///|
test "lead band requires positive evidence both ways, retaining raw values" {
  let r = meter("H01")
  assert_eq(r.status(), "Low Ω")
  assert_eq(meter("H01", x="0.7").status(), "Low Ω")
  assert_eq(meter("H01", x="0.71").status(), "Recheck")
  assert_eq(meter("H01", x="0.71", y="17").status(), "Above band")
  assert_eq(meter("H01", x="OL").status(), "Recheck")
  assert_eq(meter("H01", x="").status(), "One way")
  assert_eq(high("H01").status(), "OL both ways")
  assert_eq(({ ..r, lead: "2", } : @pp002111.Reading).status(), "Recheck")
  for bad in ["-1", "NaN", "1e400", "Infinity", "1k", "1,5", "01.2.3", "?"] {
    let v = { ..r, forward: bad, }
    assert_true(v.problem() != "")
  }
  for
    invalid in [
      { ..r, lead: "", },
      { ..r, margin: "-1", },
      { ..r, forward: "", reverse: "", },
      { ..r, a: r.b, },
      { ..r, a: "U2:A1", },
    ] {
    assert_eq(invalid.status(), "Invalid")
  }
}

///|
test "the log is bound to the reference and preserves the real lead order, no duplicate reverse" {
  let r = meter("H01")
  let flipped = r.orient(r.b)
  assert_eq(flipped.key(), r.key())
  assert_eq(flipped.forward, r.reverse)
  assert_true(flipped.orient(r.a) == r)
  let custom = { ..r, a: "F3:centre", b: "J1:C3", note: "sample, \"quoted\"", }
  let rows = [flipped, custom]
  let data = @pp002111.reading_log(rows)
  assert_true(@pp002111.restore_readings(data) == Some(rows))
  assert_true(
    @pp002111.restore_readings(@pp002111.reading_log([r, flipped])) is None,
  )
  assert_true(
    @pp002111.restore_readings({ "schema": "wrong", "ohms": rows }) is None,
  )
  let csv = @pp002111.probe_sheet(readings=rows)
  assert_true(
    csv.contains("\"0.2\",\"0.3\",\"0.4\",\"synthetic\",\"0.5\",\"Low Ω\""),
  )
  assert_true(csv.contains("\"sample, \"\"quoted\"\"\""))
  assert_true(csv.contains(custom.key()))
  assert_eq(
    csv.split("\r\n").to_array().length(),
    @pp002111.probe_pairs.length() + 3,
  )
}

///|
test "adjacent controls qualify the H6 escape and reject ambiguous lane evidence" {
  let target = meter("H01")
  let base = @pp002111.findings([target])
  assert_true(base["H01"].next.contains("H08"))
  assert_true(
    @pp002111.findings([target, high("H08")])["H01"].text.contains("Prioritize"),
  )
  assert_true(
    @pp002111.findings([target, meter("H08")])["H01"].text.contains(
      "common return",
    ),
  )
  assert_true(
    @pp002111.findings([high("H04"), meter("H05")])["H04"].text.contains(
      "weakens",
    ),
  )
  let hx = meter("HX1")
  assert_true(@pp002111.findings([hx])["HX1"].text.contains("Check U11"))
  let rows = [hx, meter("U11"), meter("U12"), meter("HX2")]
  assert_true(@pp002111.findings(rows)["HX1"].text.contains("H.N1"))
  assert_true(
    @pp002111.findings([..rows, meter("HX4")])["HX1"].text.contains("overlap"),
  )
  assert_true(
    @pp002111.findings([hx, high("U11")])["HX1"].text.contains("weakens"),
  )
}

///|
test "competing source paths, reversed F2 order and ambiguous header tails stay conditional" {
  let cable = meter("U5.W11-J2:B10")
  let result = @pp002111.findings([cable])[cable.key()]
  assert_true(result.next.contains("J2.A10") && result.next.contains("J2.B10"))
  let rival = meter("U5.W12-J2:B10")
  let both = @pp002111.findings([cable, rival])
  assert_true(both[cable.key()].text.contains(rival.key()))
  let b = meter("J2.B10")
  assert_true(
    @pp002111.findings([b, high("J2.A10")])["J2.B10"].text.contains("stronger"),
  )
  assert_true(
    @pp002111.findings([b, meter("J2.A10")])["J2.B10"].text.contains(
      "ambiguous",
    ),
  )
  let crossed = [high("F01"), high("F02"), meter("F03"), meter("F04")]
  assert_true(@pp002111.findings(crossed)["F01"].text.contains("crossed"))
  assert_true(
    @pp002111.findings([..crossed, meter("F08")])["F01"].text.contains(
      "ambiguous",
    ),
  )
}

///|
test "power controls distinguish the two F3 poses without tying through a bead or a winding" {
  let common = [meter("G1"), meter("G4")]
  let se = [..common, meter("G2"), meter("G3"), high("G5"), high("G6")]
  let nw = [..common, high("G2"), high("G3"), meter("G5"), meter("G6")]
  assert_true(@pp002111.findings(se)["G1"].text.contains("favors SE"))
  assert_true(@pp002111.findings(nw)["G1"].text.contains("favors NW"))
  assert_true(
    @pp002111.findings([..common, meter("G2"), meter("G5")])["G1"].text.contains(
      "ambiguous",
    ),
  )
  assert_true(
    @pp002111.findings([meter("V02")])["V02"].text.contains("ferrite"),
  )
  assert_true(
    @pp002111.findings([meter("L1A")])["L1A"].text.contains("winding"),
  )
  assert_true(
    @pp002111.findings([meter("P1"), meter("P1R")])["P1"].text.contains(
      "bypass",
    ),
  )
}

///|
test "all 296 low comparisons leave package assignments, verified nets and the baseline graph intact" {
  let rows = @pp002111.probe_pairs.map(p => meter(p.id))
  let evidence = @pp002111.findings(rows)
  assert_eq(evidence.length(), rows.length())
  for p in @pp002111.probe_pairs {
    assert_true(evidence[p.id].text != "")
    for k in @pp002111.findings([meter(p.id)])[p.id].next {
      assert_true(@pp002111.probe_pair(k) is Some(_))
    }
  }
  let result = @pp002111.manifest(readings=rows)
  assert_true(
    result
    is {
      "verified_nets": [],
      "probe_readings": { "ohms": [_, ..], .. },
      "reference_studies": {
        "h6_ball_assignments": [],
        "connector_assignments": [],
        ..
      },
      ..
    },
  )
  assert_true(
    @pp002111.manifest()
    is { "probe_readings": { "ohms": [], .. }, "verified_nets": [], .. },
  )
}

///|
test "manual probes compare against measured supply anchors without assuming a voltage" {
  let q = { ..meter("V10"), a: "U4.W11", b: "R.E3", }
  let hint = q.finding([q])
  assert_true(
    hint.text.contains("U4 SE return") && hint.text.contains("under H6"),
  )
  assert_eq(hint.next, ["V10", "V11"])
  let readings = [q, meter("V10"), meter("V11")]
  assert_true(q.finding(readings).text.contains("also read low"))
  let high_peer = q.finding([q, high("V10")])
  assert_true(high_peer.text.contains("disagrees"))
  let split = { ..q, forward: "OL", }
  assert_true(split.finding([split]).next.is_empty())
}

///|
test "a competing open contact narrows a port window without ignoring row ambiguity" {
  let q = meter("U5.W11-J2:B10")
  let nearby = high("U5.W11-J2:B11")
  let rows = [q, nearby, meter("J2.A10"), meter("J2.B10")]
  let text = q.finding(rows).text
  assert_true(text.contains("only contact") && text.contains("Both springs"))
  assert_true(nearby.finding(rows).text.contains("J2:B10"))
}
