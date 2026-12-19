///|
/// Export a set of pad-to-pad witnesses for offline inspection, sharing copper
/// contours across paths. Each request is (net, from ref:pin, to ref:pin).
/// Labels must identify one physical land. No-route results stay empty.
/// The display contours are rounded to 1 µm only AFTER the contact search.
///
/// ```mbt check
/// test {
///   let copper = @pcb.Copper::new(
///     @pcb.Board::parse("(kicad_pcb (version 20260206))", path="demo"),
///   )
///   assert_true(copper.path_bundle([]) is { "paths": Object(_), .. })
/// }
/// ```
pub fn Copper::path_bundle(
  self : Copper,
  requests : Array[(String, String, String)],
) -> Json raise InvestigationError {
  let workspace = self.workspace()
  let pads : Map[String, Json] = Map([])
  let paths : Map[String, Json] = Map([])
  let geometry : Map[String, Json] = Map([])
  let reports : Map[String, Json] = Map([])
  let groups : Map[String, Array[(String, String)]] = Map([])
  for (net, a, b) in requests {
    groups.get_or_init(net, () => []).push((a, b))
  }
  for net, pairs in groups {
    let prepared = workspace.ready(net)
    let summary = property(prepared.report, "result")
    reports[net] = {
      "status": property(summary, "status"),
      "islands": property(summary, "island_count"),
      "shorts": array_property(summary, "shorts").length(),
      "unsupported": array_property(summary, "unsupported").length(),
    }
    let offsets : Map[String, Int32] = Map([])
    for node in array_property(property(prepared.sketch, "result"), "nodes") {
      let label = string_field(node, "reference") +
        ":" +
        string_field(node, "pin")
      let offset = number_property(node, "offset").to_int()
      if !self.objects.regions
        .get(offset)
        .unwrap_or([])
        .any(i => self.regions[i].net == Some(net)) {
        continue
      }
      offsets[label] = if offsets.get(label).unwrap_or(offset) == offset {
        offset
      } else {
        -1
      }
    }
    fn land(label : String) -> Int32 raise InvestigationError {
      let offset = offsets.get(label).unwrap_or(-1)
      guard offset >= 0 &&
        self.objects.by_offset.get(offset) is Some(obj) &&
        obj.anchor() is Some(point) &&
        obj.parent is Some(fp) else {
        raise Invalid("Missing or ambiguous land \{label} on \{net}")
      }
      if pads.get(label) is Some(old) &&
        number_property(old, "offset").to_int() != offset {
        raise Invalid("Ambiguous land \{label} across nets")
      }
      pads[label] = {
        "x": point.x,
        "y": point.y,
        "side": fp.value("layer"),
        "net": net,
        "offset": offset,
        "line": obj.node.span.line,
      }
      offset
    }
    for (a, b) in pairs {
      let key = a + ">" + b
      let start = land(a)
      let finish = land(b)
      if paths.contains(key) {
        continue
      }
      let route = self.walk(
        prepared.paths,
        prepared.sketch,
        start,
        finish,
        draw=false,
      )
      let ids : Array[Int32] = []
      if route is { "steps": Array(steps), .. } {
        // A contact to another declared net is a conflict, never a bridge.
        guard steps.all(s => string_field(field_json(s, "region"), "net") == net) else {
          paths[key] = []
          continue
        }
        for step in steps {
          let id = number_property(property(step, "region"), "id").to_int()
          ids.push(id)
          let k = id.to_string()
          if geometry.contains(k) {
            continue
          }
          let region = self.regions[id]
          let d = StringBuilder()
          for contour in [region.polygon] + region.holes {
            for i, point in contour {
              let x = (point.x * 1000).round().to_int()
              let y = (point.y * 1000).round().to_int()
              d.write_string("\{if i == 0 {"M"} else {" "}}\{x} \{y}")
            }
            d.write_string("Z")
          }
          geometry[k] = {
            "net": net,
            "layer": region.layer,
            "line": region.span.line,
            "kind": region.kind,
            "d": d.to_string(),
          }
        }
      }
      paths[key] = @json.to_json(ids)
    }
  }
  let (_, outline) = self.drawing_frame()
  // One compact registration layer for the whole board. The dots are
  // projected pad centres, never additional contacts in the graph.
  let context = StringBuilder()
  for fp in self.board.footprints {
    for pad in fp.fields("pad") {
      let (x, y, _) = anchor_nm(fp, pad)
      context.write_string(
        "M\{(mm(x)*1000).round().to_int()} \{(mm(y)*1000).round().to_int()}h1",
      )
    }
  }
  {
    "sha256": self.board.sha256,
    "layers": self.layers,
    "outline": outline,
    "pad_centres": context.to_string(),
    "pads": pads,
    "paths": paths,
    "geometry": geometry,
    "reports": reports,
  }
}
