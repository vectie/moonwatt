///|
/// Compare the optimizer's stored objective to a fresh walk over the
/// exported traces. Verify both Type-C orientations independently.
fn RAudit::u_results(
  r : RAudit,
  base : String,
  prev : Geometry,
  g : Geometry,
) -> Unit raise {
  r.coupling(prev, g)
  guard @json.parse(@fs.read_file_to_string(base + "tuning.json"))
    is { "channels": Array(rows), "widths": Number(widths, ..), .. } else {
    fail("Missing paired search")
  }
  let old = t_channels(prev)
  let fresh = t_channels(g)
  let checked : Set[String] = Set([])
  let mut total = 0
  for row in rows {
    guard row
      is {
        "channel": String(name),
        "candidates": Number(count, ..),
        "a": Number(a, ..),
        "b": Number(b, ..),
        "vias": Number(v, ..),
        "stubs": Number(stubs, ..),
        ..
      } &&
      count >= 1 else {
      fail("Invalid pair result")
    }
    total += count.to_int()
    let mut holes = 0
    let mut unused = 0
    for root in name.split(" · ").collect()[0].split(" + ") {
      let pair = t_pair(g, root.to_owned())
      holes += pair.vias
      unused += pair.stubs
    }
    guard holes == v.to_int() && unused == stubs.to_int() else {
      fail("Channel drill counts differ " + name)
    }
    let sides = if name.has_suffix(" · A") {
      [name, name[:name.length() - 1].to_owned() + "B"]
    } else {
      [name]
    }
    for i, k in sides {
      guard fresh.get(k) is Some([p, n]) &&
        old.get(k) is Some([o, q]) &&
        !checked.contains(k) &&
        p.first == o.first &&
        p.last == o.last &&
        n.first == q.first &&
        n.last == q.last else {
        fail("Channel endpoints differ " + k)
      }
      checked.insert(k)
      let d = p.length - n.length
      let prior = o.length - q.length
      guard (d - (if i == 0 { a } else { b })).abs() < 0.00001 else {
        fail("Channel score mismatch " + k)
      }
      r.add(
        "Search",
        k,
        count.to_int().to_string() +
        (if count == 1 { " joint candidate" } else { " joint candidates" }) +
        " · signed P − N " +
        r_fmt(prior) +
        " → " +
        r_fmt(d) +
        " mm · " +
        v.to_int().to_string() +
        " vias · " +
        stubs.to_int().to_string() +
        " stubbed",
        if d.abs() > 0.25 || d.abs() > prior.abs() + 0.005 {
          "Risk"
        } else {
          "Review"
        },
        p.first,
        r.pins[p.first],
      )
    }
  }
  guard checked.length() == old.length() && old.length() == fresh.length() else {
    fail("Incomplete channels")
  }
  r.add(
    "History",
    "Paired search",
    total.to_string() +
    " joint candidates · " +
    rows.length().to_string() +
    " channel groups · " +
    widths.to_int().to_string() +
    " width adjustments",
    "Review",
    "",
    "",
  )
}

///|
/// Export only the selected graph edges. Leave the gap between series pads
/// visible. Barrel depth is represented once, even when a via spans L3/L4.
fn u_witnesses(g : Geometry, direct~ : Set[String] = Set([])) -> Json raise {
  let out : Map[String, Json] = Map([])
  for key, legs in t_channels(g, direct~) {
    let words = key.split(" · ").collect()
    let side = if words.length() > 1 { words[1].to_owned() } else { "" }
    let pair : Array[Json] = []
    for i, leg in legs {
      let lines : Array[(String, Int32, Int32, Int32, Int32)] = []
      let nets = []
      let mut sum = 0.0
      let mut vertical = 0
      for root in words[0].split(" + ") {
        let name = root.to_owned() + (if i == 0 { "_P" } else { "_N" })
        if direct.contains(name) {
          continue
        }
        nets.push(name)
        let (a, b) = t_terminals(g, name, side)
        let path = []
        let positions = Map([])
        let part = t_measure(g.traces, name, a, b, witness=path, positions~)
        sum += part.length
        let mut start = path[0]
        for j in 1..<path.length() {
          let k = path[j]
          if k / RC != path[j - 1] / RC {
            let (x, y) = r_xy(k)
            let depth = [0, 1600, 730, 870]
            vertical += (depth[k / RC] - depth[path[j - 1] / RC]).abs()
            if j == 1 || path[j - 2] % RC != k % RC {
              lines.push(("via", x, y, x, y))
            }
          } else if j == path.length() - 1 || path[j + 1] - k != k - path[j - 1] {
            let (x, y) = positions[start]
            let (u, v) = positions[k]
            lines.push((r_layer(k / RC), x, y, u, v))
          } else {
            continue
          }
          start = k
        }
      }
      guard (sum - leg.length).abs() < 0.00001 else {
        fail("Path witness length " + key)
      }
      pair.push({
        "nets": nets,
        "first": leg.first,
        "last": leg.last,
        "mm": sum,
        "vertical": vertical,
        "lines": lines,
      })
    }
    out[key] = @json.to_json(pair)
  }
  @json.to_json(out)
}
