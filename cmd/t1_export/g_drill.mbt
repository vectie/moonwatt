///|
/// Independent drilling of the two three-layer halves, then lamination
/// and through drilling. Never request overlapping blind-hole depths.
/// Preserve all explicit junctions. A projected annulus is absent on the
/// remote half. Treat a same-net trace through the centre as ambiguous
/// even when its vertex is not split at the projected centre.
#derive(FromJson, ToJson, Eq)
struct GBore {
  index : Int32
  net : String
  x : Int32
  y : Int32
  first : Int32
  last : Int32
}

///|
fn g_drill_plan(g : Geometry, active : Set[String]) -> Array[GBore] raise {
  let result = []
  for i, t in g.traces {
    if t.layer != "via" || !active.contains(t.net) {
      continue
    }
    let (first, last) = t_stub_layers(t, g.traces)
    if (first, last) == (1, 6) {
      continue
    }
    guard first < last else {
      fail("Unresolved bore " + t.net + " at " + pos(t.x, t.y))
    }
    if ![(1, 3), (4, 6)].contains((first, last)) {
      continue
    }
    let mut safe = true
    for q in g.traces {
      if q.layer == "via" ||
        q.net != t.net ||
        to_segment(q, t.x, t.y) > q.width.to_double() / 2 {
        continue
      }
      guard (if first == 1 { ["F.Cu", "In2.Cu"] } else { ["In3.Cu", "B.Cu"] }).contains(
        q.layer,
      ) else {
        safe = false
        break
      }
    }
    if !safe {
      continue
    }
    result.push(GBore::{ index: i, net: t.net, x: t.x, y: t.y, first, last, })
  }
  result
}

///|
fn g_drill_map(bores : Array[GBore]) -> Map[Int32, (String, String)] {
  let spans = Map([])
  for via in bores {
    spans[via.index] = if via.first == 1 {
      ("F.Cu", "In2.Cu")
    } else {
      ("In3.Cu", "B.Cu")
    }
  }
  spans
}

///|
fn g_drill_check(
  g : Geometry,
  bores : Array[GBore],
  pcb : String,
) -> Unit raise {
  let actual = @pcb.Board::parse(@fs.read_file_to_string(pcb), path=pcb).via_barrels()
  let by_xy = Map([])
  for t in actual {
    let key = (t.x_nm, t.y_nm)
    guard !by_xy.contains(key) else { fail("Duplicate barrel") }
    by_xy[key] = t
  }
  let spans = g_drill_map(bores)
  for i, t in g.traces {
    if t.layer != "via" {
      continue
    }
    let key = (t.x.to_int64() * 1000L, t.y.to_int64() * 1000L)
    let span = spans.get(i).unwrap_or(("F.Cu", "B.Cu"))
    guard by_xy.get(key) is Some(a) &&
      a.net == t.net &&
      a.pad_nm == t.width.to_int64() * 1000L &&
      a.drill_nm == @opt.via_drill(t.width).to_int64() * 1000L &&
      (a.first, a.last) == span else {
      fail("Bore mismatch " + t.net + " at " + pos(t.x, t.y))
    }
    by_xy.remove(key)
  }
  guard by_xy.is_empty() else { fail("Unexpected holes") }
}

///|
fn g_bores(g : Geometry) -> Array[GBore] raise {
  let high = Set([])
  for n in t_pairs(g.parts) {
    high.insert(n + "_P")
    high.insert(n + "_N")
  }
  g_drill_plan(g, high)
}

///|
fn g_verified_bores(prefix : String, g : Geometry) -> Array[GBore] raise {
  let doc = @json.parse(@fs.read_file_to_string(prefix + "json"))
  guard doc is { "bores": raw, .. } else { fail("Missing bore schedule") }
  let actual : Array[GBore] = @json.from_json(raw)
  guard actual == g_bores(g) else {
    fail("Drill schedule inconsistent with routed copper")
  }
  g_drill_check(g, actual, prefix + "kicad_pcb")
  actual
}

///|
fn g_landed(t : @t1.Track, bores : Array[GBore], span : (Int32, Int32)) -> Bool {
  span == (1, 6) ||
  bores.any(q => {
    t.net == q.net && t.x == q.x && t.y == q.y && span == (q.first, q.last)
  })
}
