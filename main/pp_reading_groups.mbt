///|
/// Keep the finite comparisons next to the selected measurement. Missing
/// cells open the guide. Recorded cells open the underlying meter entry.
fn pp_comparison_readings(
  emit : @rabbita.Emit[PcbMsg],
  book : ProbeBook,
  pair : @pp.ProbePair,
) -> Html {
  let id = pair.id
  let family = if pair.area == "Cable" {
    @pp.signal_groups
    .filter(g => pair.title.has_prefix(g.name + " · "))
    .map(g => g.name)
    .get(0)
    .unwrap_or("")
  } else {
    ""
  }
  let (caption, keys) = if pair.area == "Cable" {
    let port = pair.b[:2].to_owned()
    (
      port + " · " + family + " candidates",
      @pp.probe_pairs
      .filter(q => {
        q.area == "Cable" &&
        q.b.has_prefix(port) &&
        q.title.has_prefix(family + " · ")
      })
      .map(q => q.id),
    )
  } else if id.has_prefix("HX") || id is ("U11" | "U12") {
    (
      "Northwest H6 escapes",
      ["U11", "U12", "HX1", "HX3", "HX5", "HX7", "HX4", "HX2", "HX8", "HX6"],
    )
  } else if id is ("H01" | "H02" | "H03" | "H08") {
    ("West edge and controls", ["H01", "H08", "H02", "H03"])
  } else if id is ("H04" | "H05" | "H06" | "H07") {
    ("East edge and controls", ["H04", "H05", "H06", "H07"])
  } else if pair.area == "Power" {
    if id.has_prefix("G") || id == "V15" {
      ("F3 return patterns", ["G1", "G4", "G2", "G3", "G5", "G6", "V15"])
    } else if id.has_prefix("L") {
      let coil = id[:2].to_owned()
      (coil + " and adjacent terminals", [coil + "A", coil + "C", coil + "D"])
    } else if id.has_prefix("V") {
      if id is ("V01" | "V02" | "V03" | "V04" | "V05" | "V06" | "V07" | "V08") {
        (
          "U5 supply branches",
          ["V01", "V02", "V03", "V04", "V05", "V06", "V07", "V08"],
        )
      } else {
        (
          "Local returns and supplies",
          ["V09", "V10", "V11", "V12", "V13", "V14", "V15"],
        )
      }
    } else {
      (
        "F3 south bank",
        ["P1", "P1R", "P2", "P2R", "P3", "P3R", "P4", "P4R", "P5", "P5R"],
      )
    }
  } else if pair.area == "Ports" && id.has_prefix("F") {
    ("F2 fan-out", ["F01", "F02", "F03", "F04", "F08", "F09"])
  } else if id.has_prefix("J2.") {
    let n = id[4:].to_owned()
    ("Spring to tail", ["J2.A" + n, "J2.B" + n])
  } else {
    return span("")
  }
  let entries = Map(book.rows.map(row => (row.key(), row.status())))
  div(class="pp-more", [
    strong(caption),
    div(
      class="pp-compare-grid",
      [
        ..keys.map(k => {
          let q = @pp.probe_pair(k).unwrap()
          let done = entries.contains(k)
          let action = if done { "pp-log" } else { "pp-check" }
          let state = entries.get(k).unwrap_or("Measure")
          let role = if pair.area == "Cable" {
            q.title[family.length() + 3:].to_owned()
          } else {
            k
          }
          button(
            type_="button",
            class=if k == id {
              "pp-history-item chosen"
            } else {
              "pp-history-item"
            },
            on_click=emit(Field(action, k)),
            [strong(role), span(state), span(q.a + " ↔ " + q.b)],
          )
        }),
      ],
    ),
  ])
}

///|
/// Link back to measured sites even for a signal whose package end is
/// hidden. A reading carries its own photo orientation and assumptions.
fn pp_study_readings(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let s = m.desk.pp
  let rows = s.book.rows.filter(r => {
    let q = r.pair()
    match s.mode {
      "H6" => q.area is ("H6" | "Memory") || q.id is ("U11" | "U12")
      "Ports" =>
        q.area == "Cable" &&
        q.b.has_prefix(m.reference + ":") &&
        q.title.has_prefix(s.bundle + " · ") &&
        s.at_corner(s.signals().chip) == @pp.corners(s.signals().chip)[0]
      "F3" =>
        q.area == "Power" && (q.a.has_prefix("F3:") || q.b.has_prefix("F3:"))
      "Rails" => q.area == "Power"
      _ => false
    }
  })
  if rows.is_empty() {
    return span("")
  }
  details([
    summary("Surface readings · " + rows.length().to_string()),
    div(
      class="pp-lanes",
      [
        ..rows.map(r => {
          desk_btn(
            emit,
            Field("pp-log", r.key()),
            r.key() + " · " + r.status(),
            "",
          )
        }),
      ],
    ),
  ])
}
