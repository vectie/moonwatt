///|
#derive(FromJson)
struct Geometry {
  parts : Array[@t1.Part]
  traces : Array[@t1.Track]
  planes : Array[@t1.Zone]
}

///|
fn compare_packet(prefix : String, copper_file : String) -> Json raise {
  let g : Geometry = @json.from_json(
    @json.parse(@fs.read_file_to_string(prefix + "json")),
  )
  let copper = @json.parse(@fs.read_file_to_string(copper_file))
  guard copper
    is {
      "refilled_sha256": String(hash),
      "contours": Array(fills),
      "connections": 376,
      ..
    } else {
    fail("Missing reviewed geometry")
  }
  let ground : Map[String, String] = Map([])
  for f in fills {
    if f is { "net": "GND", "layer": String(layer), "d": String(d), .. } {
      guard !ground.contains(layer) else {
        fail("Expected one ground island on " + layer)
      }
      ground[layer] = d
    }
  }
  guard ground.get("In1.Cu") is Some(top) &&
    ground.get("In4.Cu") is Some(bottom) else {
    fail("Missing reference planes")
  }
  let coverage = @opt.coverage(g.traces, top, bottom)
  let outline = g.planes[0].polygon[2]
  let met = @opt.measure(g.parts, g.traces, outline.0 + 500, outline.1 + 500)
  println(
    "\{prefix}: \{@json.to_json(met).stringify()} uncovered \{coverage.uncovered_mm} / \{coverage.signal_mm}",
  )
  { "metrics": met, "coverage": coverage, "refilled_sha256": hash }
}

///|
fn compare_files(dir : String) -> Unit raise {
  let baseline = compare_packet("public/t1/T1-B.", "public/t1/T1-B.copper.json")
  let candidate = compare_packet(dir + "/T1-C.", dir + "/T1-C.copper.json")
  let data : Json = { "b": baseline, "c": candidate }
  @fs.write_string_to_file(
    dir + "/T1-C.compare.json",
    data.stringify(indent=2) + "\n",
  )
}
