///|
priv struct DrillHit {
  a : Point
  b : Point
  diameter : Double
  plated : Bool
}

///|
fn drill_xy(s : String) -> Point raise InvestigationError {
  let parts = s.split("Y").collect()
  if parts.length() != 2 || !parts[0].has_prefix("X") {
    raise Invalid("Expected explicit decimal X/Y drill coordinates")
  }
  let x = @string.parse_double(parts[0][1:]) catch {
    _ => raise Invalid("Invalid drill X")
  }
  let y = @string.parse_double(parts[1]) catch {
    _ => raise Invalid("Invalid drill Y")
  }
  if !x.is_finite() || !y.is_finite() || x.abs() > 10000.0 || y.abs() > 10000.0 {
    raise Invalid("Drill coordinate out of range")
  }
  { x, y, }
}

///|
fn read_drill(
  text : String,
  console~ : Bool = false,
) -> Array[DrillHit] raise InvestigationError {
  let console_format = console &&
    (
      text.has_prefix("M48\n;TYPE=PLATED\nMETRIC\n") ||
      text.has_prefix("M48\n;TYPE=NON_PLATED\nMETRIC\n")
    )
  if !text.has_prefix("M48") ||
    !text.contains("METRIC") ||
    !text.contains("M30") ||
    (!console_format && !text.contains("decimal")) {
    raise Invalid("Expected complete metric decimal Excellon file")
  }
  let plated = text.contains("TF.FileFunction,Plated,") ||
    (console_format && text.contains(";TYPE=PLATED"))
  if !console_format && !plated && !text.contains("TF.FileFunction,NonPlated,") {
    raise Invalid("Drill plating function missing")
  }
  let tools : Map[String, Double] = Map([])
  let mut current = ""
  let hits = []
  for row in text.split("\n") {
    let row = row.trim().to_owned()
    if row.has_prefix("T") {
      let t = row.split("C").collect()
      if t.length() == 2 {
        let diameter = @string.parse_double(t[1]) catch {
          _ => raise Invalid("Invalid drill tool")
        }
        if !diameter.is_finite() || diameter <= 0.0 || diameter > 100.0 {
          raise Invalid("Invalid drill tool diameter")
        }
        tools[t[0].to_owned()] = diameter
      } else if t.length() == 1 {
        current = row
      } else {
        raise Invalid("Unsupported drill tool")
      }
    } else if row.has_prefix("X") {
      let d = tools
        .get(current)
        .unwrap_or_else(() => raise Invalid("Drill hit without selected tool"))
      let slot = row.split("G85").collect()
      if slot.length() > 2 {
        raise Invalid("Unsupported drill slot")
      }
      let a = drill_xy(slot[0].to_owned())
      let b = if slot.length() == 2 { drill_xy(slot[1].to_owned()) } else { a }
      hits.push({ a, b, diameter: d, plated, })
    } else if row.is_empty() ||
      row.has_prefix(";") ||
      row == "M48" ||
      row == "M95" ||
      row == "M30" ||
      row == "METRIC" ||
      row == "FMAT,2" ||
      row == "G90" ||
      row == "G05" ||
      row == "T0" ||
      row == "%" {
      ()
    } else {
      raise Invalid("Unsupported Excellon command: " + row)
    }
  }
  hits
}

///|
fn Board::expected_drills(
  self : Board,
  origins~ : Map[(String, String), Array[(String, Node)]]? = None,
) -> Array[DrillHit] raise InvestigationError {
  let hits = []
  for via in self.root.fields("via") {
    let p = node_point(via.required("at"))
    let a = { x: p.x, y: -p.y, }
    hits.push({ a, b: a, diameter: decimal(via, "drill", 0.0), plated: true, })
    if origins is Some(m) {
      m
      .get_or_init(hits[hits.length() - 1].key(), () => [])
      .push((self.net_name(via).unwrap_or(""), via))
    }
  }
  for fp in self.footprints {
    for pad in fp.fields("pad") {
      guard pad.field("drill") is Some(drill) else { continue }
      let (x, y, _) = anchor_nm(fp, pad)
      let p = { x: x.to_double() / 1000000.0, y: -y.to_double() / 1000000.0, }
      let oval = drill.word(1) == "oval"
      let w = @string.parse_double(drill.word(if oval { 2 } else { 1 })) catch {
        _ => raise Invalid("Invalid pad drill")
      }
      let h = if oval {
        @string.parse_double(drill.word(3)) catch {
          _ => raise Invalid("Invalid oval drill")
        }
      } else {
        w
      }
      let a = angle(pad.required("at")) * @math.PI / 180.0
      let r = (w - h).abs() / 2.0
      let dx = if w >= h { @math.cos(a) * r } else { @math.sin(a) * r }
      let dy = if w >= h { @math.sin(a) * r } else { -@math.cos(a) * r }
      hits.push({
        a: { x: p.x - dx, y: p.y - dy, },
        b: { x: p.x + dx, y: p.y + dy, },
        diameter: w.min(h),
        plated: pad.word(2) != "np_thru_hole",
      })
      if origins is Some(m) {
        m
        .get_or_init(hits[hits.length() - 1].key(), () => [])
        .push((self.net_name(pad).unwrap_or(""), pad))
      }
    }
  }
  // Multiple pad numbers can share a single physical hole. Deduplicate exact
  // hole geometry, not electrical identities or copper regions.
  let unique : Array[DrillHit] = []
  for h in hits {
    if !unique.any(u => {
        u.plated == h.plated &&
        (u.diameter - h.diameter).abs() < 0.000001 &&
        squared(u.a, h.a) < 1.0e-12 &&
        squared(u.b, h.b) < 1.0e-12
      }) {
      unique.push(h)
    }
  }
  unique
}

///|
/// Check required Gerber X2 layer functions and independently match every
/// Excellon hit/slot to the supplied PCB. This is not a raster CAM/DRC sign-off.
pub fn Board::check_cam(
  self : Board,
  files : Array[(String, String)],
  six_layer_top~ : Bool = false,
) -> Json raise InvestigationError {
  if files.length() > 100 {
    raise Invalid("CAM file count exceeds 100")
  }
  let expected = self.expected_drills()
  let actual : Array[DrillHit] = []
  let functions : Map[String, String] = Map([])
  let records : Array[Json] = []
  for (name, text) in files {
    if text.length() > 16000000 {
      raise Invalid("CAM file exceeds 16 million characters")
    }
    let hash = sha(@utf8.encode(text))
    if name.has_suffix(".drl") {
      let hits = read_drill(text)
      actual.append(hits)
      records.push({
        "name": name,
        "sha256": hash,
        "kind": "Excellon",
        "hits": hits.length(),
        "slots": hits.filter(h => squared(h.a, h.b) > 1.0e-12).length(),
      })
    } else {
      if !text.contains("%MOMM*%") ||
        !text.contains("%FSLAX46Y46*%") ||
        !text.trim().has_suffix("M02*") {
        raise Invalid("Expected complete metric 4.6 Gerber X2: " + name)
      }
      let mut function = ""
      for row in text.split("\n") {
        if row.has_prefix("%TF.FileFunction,") {
          function = row[17:row.length() - 2].to_owned()
        }
      }
      if function.is_empty() || functions.contains(function) {
        raise Invalid("Missing/duplicate Gerber layer function")
      }
      functions[function] = name
      records.push({
        "name": name,
        "sha256": hash,
        "kind": "Gerber X2",
        "function": function,
      })
    }
  }
  let missing : Array[String] = []
  let required_layers = if six_layer_top {
    [
      "Copper,L1,Top", "Copper,L2,Inr", "Copper,L3,Inr", "Copper,L4,Inr", "Copper,L5,Inr",
      "Copper,L6,Bot", "Soldermask,Top", "Soldermask,Bot", "Legend,Top", "Paste,Top",
      "Profile,NP",
    ]
  } else {
    [
      "Copper,L1,Top", "Copper,L2,Inr", "Copper,L3,Inr", "Copper,L4,Bot", "Soldermask,Top",
      "Soldermask,Bot", "Legend,Top", "Legend,Bot", "Paste,Top", "Paste,Bot", "Profile,NP",
    ]
  }
  for required in required_layers {
    if !functions.contains(required) {
      missing.push(required)
    }
  }
  let matched : Map[Int32, Bool] = Map([])
  let unmatched : Array[Json] = []
  let mut within_grid = 0
  let mut widest = 0.0
  for h in expected {
    let mut found = false
    for i, a in actual {
      if matched.contains(i) ||
        a.plated != h.plated ||
        (a.diameter - h.diameter).abs() > 0.0011 {
        continue
      }
      if distance(a.a.x - h.a.x, a.a.y - h.a.y).max(
          distance(a.b.x - h.b.x, a.b.y - h.b.y),
        ) <=
        0.0011 ||
        distance(a.b.x - h.a.x, a.b.y - h.a.y).max(
          distance(a.a.x - h.b.x, a.a.y - h.b.y),
        ) <=
        0.0011 {
        matched[i] = true
        fn max_axis(p : Point, q : Point) -> Double {
          (p.x - q.x).abs().max((p.y - q.y).abs())
        }
        let residual = max_axis(h.a, a.a)
          .max(max_axis(h.b, a.b))
          .min(max_axis(h.a, a.b).max(max_axis(h.b, a.a)))
          .max((a.diameter - h.diameter).abs())
        widest = widest.max(residual)
        if residual <= 0.000500001 {
          within_grid += 1
        }
        found = true
        break
      }
    }
    if !found && unmatched.length() < 100 {
      unmatched.push({
        "at_mm": [h.a.x, h.a.y],
        "end_mm": [h.b.x, h.b.y],
        "diameter_mm": h.diameter,
        "plated": h.plated,
      })
    }
  }
  self.envelope({
    "kind": "cam_check",
    "files": records,
    "missing_layer_functions": missing,
    "expected_drills": expected.length(),
    "actual_drills": actual.length(),
    "matched_drills": matched.length(),
    "within_half_micron_per_axis": within_grid,
    "max_matched_axis_or_diameter_error_mm": widest,
    "unmatched_expected_first_100": unmatched,
    "unexpected_drills": actual.length() - matched.length(),
    "drill_tolerance_mm": 0.0011,
    "structural_check_passed": missing.is_empty() &&
    functions.length() == required_layers.length() &&
    matched.length() == expected.length() &&
    actual.length() == expected.length(),
    "scope": (if six_layer_top {
      "Six-layer, top paste and legend"
    } else {
      "Four-layer, both sides"
    }) +
    ". Layer function, unit, precision and termination checks with drill/slot comparison. Artwork and fabrication constraints still require review.",
  })
}
