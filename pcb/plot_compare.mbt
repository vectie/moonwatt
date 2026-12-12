///|
fn plot_delta(expected : Plot, actual : Plot) -> Json {
  let keys : Map[String, Bool] = Map([])
  for k in expected.layers.keys() {
    keys[k] = true
  }
  for k in actual.layers.keys() {
    keys[k] = true
  }
  let rows : Array[Json] = []
  let mut differences = 0
  for key in keys.keys() {
    let a = expected.layers.get(key).unwrap_or(Map([]))
    let b = actual.layers.get(key).unwrap_or(Map([]))
    let mut matched = 0
    let mut missing = 0
    let mut extra = 0
    let removed : Array[Json] = []
    let added : Array[Json] = []
    let mut fills = 0
    for event, n in a {
      let common = n.min(b.get(event).unwrap_or(0))
      matched += common
      if event.has_prefix("fill ") {
        fills += common
      }
      missing += n - common
      if n > common && removed.length() < 8 {
        removed.push({ "event": event, "count": n - common })
      }
    }
    for event, n in b {
      let delta = (n - a.get(event).unwrap_or(0)).max(0)
      extra += delta
      if delta > 0 && added.length() < 8 {
        added.push({ "event": event, "count": delta })
      }
    }
    let order = expected.order.contains(key) &&
      expected.order.get(key) != actual.order.get(key)
    let absent = expected.layers.contains(key) != actual.layers.contains(key)
    differences += missing + extra + (if order || absent { 1 } else { 0 })
    rows.push({
      "function": key,
      "matched": matched,
      "matched_fills": fills,
      "missing": missing,
      "extra": extra,
      "missing_examples": removed,
      "extra_examples": added,
      "layer_presence_changed": absent,
      "ordered_exposures_changed": order,
    })
  }
  {
    "layers": rows,
    "difference_signals": differences,
    "expected_limits": expected.gaps,
    "actual_limits": actual.gaps,
    "baseline": expected.files,
    "candidate": actual.files,
    "release_ready": false,
    "scope": "Exact vector events on a 1 nm grid. Samples show up to eight per direction per layer. No flattened-image equivalence, mask Boolean verification or fabrication clearance.",
  }
}

///|
/// Compare two plotted packages by layer function, independent of filenames.
/// Ordering changes are retained separately from changes in the event bag.
pub fn compare_plots(
  baseline : Array[(String, String)],
  candidate : Array[(String, String)],
) -> Json raise InvestigationError {
  plot_delta(read_plot(baseline), read_plot(candidate))
}

///|
fn console_xy(j : Json, height : Double) -> Point raise InvestigationError {
  guard j is [Number(x, ..), Number(y, ..)] && x.is_finite() && y.is_finite() else {
    raise Invalid("Expected console XY")
  }
  { x, y: height - y, }
}

///|
/// Independently project MoonWatt PCB v1 geometry into the console's bottom-left
/// CAM frame. This contract has two copper layers and no paste or legend.
pub fn console_artwork(
  source : String,
  files : Array[(String, String)],
) -> Json raise InvestigationError {
  let input = @json.parse(source) catch {
    _ => raise Invalid("Invalid console JSON")
  }
  if string_field(input, "schema") != "moonwatt.pcb/v1" {
    raise Invalid("Expected moonwatt.pcb/v1")
  }
  let h = number_property(input, "height")
  let w = number_property(input, "width")
  let plot = Plot::new()
  for
    key in [
      "Copper,L1,Top", "Copper,L2,Bot", "Soldermask,Top", "Soldermask,Bot", "Profile,NP",
      "Plated", "NonPlated",
    ] {
    plot.layers[key] = Map([])
  }
  let outline = [
    xy_key(0, 0),
    xy_key(w, 0),
    xy_key(w, h),
    xy_key(0, h),
    xy_key(0, 0),
  ]
  for i in 1..<5 {
    plot.add("Profile,NP", linear_key("C50000", outline[i - 1], outline[i]))
  }
  for hole in array_property(input, "holes") {
    let a = console_xy(property(hole, "at"), h)
    plot.drill({
      a,
      b: a,
      diameter: number_property(hole, "diameter"),
      plated: bool_property(hole, "plated"),
    })
  }
  for c in array_property(input, "copper") {
    let kind = text_property(c, "kind")
    guard property(c, "size") is [Number(width, ..), Number(height, ..)] &&
      ["circle", "line", "rect"].contains(kind) else {
      raise Invalid("Unsupported console feature")
    }
    let a = console_xy(property(c, "a"), h)
    let b = console_xy(property(c, "b"), h)
    let xy = xy_key(a.x, a.y)
    for
      (side, layer, role) in [
        ("front", "Copper,L1,Top", "Top"),
        ("back", "Copper,L2,Bot", "Bot"),
      ] {
      if ![side, "both"].contains(text_property(c, "layer")) {
        continue
      }
      for mask in [false, true] {
        if mask && !bool_property(c, "mask") {
          continue
        }
        let expand = if mask { 0.1 } else { 0.0 }
        let tool = if kind == "rect" {
          "R\{nm_key(width+expand)}x\{nm_key(height+expand)}"
        } else {
          "C\{nm_key(width+expand)}"
        }
        let event = if kind == "line" {
          linear_key(tool, xy, xy_key(b.x, b.y))
        } else {
          "flash \{tool} \{xy}"
        }
        plot.add(if mask { "Soldermask," + role } else { layer }, event)
      }
    }
  }
  {
    "source": { "sha256": sha(@utf8.encode(source)) },
    "kind": "console",
    "comparison": plot_delta(plot, read_plot(files)),
  }
}
