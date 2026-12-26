///|
/// The centreline graph has no edge between two parallel offsets.
/// Reject an unintended physical bridge over their common projection.
fn m_bridge(a : @t1.Track, b : @t1.Track) -> Bool {
  if a.layer != b.layer || a.net != b.net || a.layer == "via" {
    return false
  }
  let dx = (a.u - a.x).clamp(min=-1, max=1)
  let dy = (a.v - a.y).clamp(min=-1, max=1)
  if dx * (b.v - b.y) != dy * (b.u - b.x) {
    return false
  }
  let depth = (b.x - a.x) * dy - (b.y - a.y) * dx
  let width = (a.width + b.width).to_double() / 2
  if depth.abs().to_double() >= width * (dx * dx + dy * dy).to_double().sqrt() {
    return false
  }
  let length = dx * (a.u - a.x) + dy * (a.v - a.y)
  let left = dx * (b.x - a.x) + dy * (b.y - a.y)
  let right = dx * (b.u - a.x) + dy * (b.v - a.y)
  left.min(right).max(0) < left.max(right).min(length)
}

///|
fn m_check_forks(h : Geometry) -> Unit raise {
  for net in ["TYPEC0_OTG_P", "TYPEC0_OTG_N", "USB2_OTG0_D_P", "USB2_OTG0_D_N"] {
    let lines = h.traces.filter(t => t.net == net)
    for i, t in lines {
      for j in 0..<i {
        guard !m_bridge(t, lines[j]) else {
          fail(
            "Shared branch crosses its own copper " + net + " " + pos(t.x, t.y),
          )
        }
      }
    }
  }
}

///|
/// Replace only a complete run between explicit junctions. Reject a
/// partial match, a new diagonal off the grid or a foreign copper hit.
fn m_splice(
  g : Geometry,
  n : String,
  layer : String,
  old : Array[XY],
  next : Array[XY],
  width : Int32,
) -> Geometry raise {
  guard old.length() >= 2 &&
    next.length() >= 2 &&
    (layer == "F.Cu" || layer == "B.Cu") &&
    width >= 120 &&
    width <= 200 &&
    next.all(p => p.0 % RS == 0 && p.1 % RS == 0) else {
    fail("Invalid branch")
  }
  let keep = g.traces.copy()
  for j in 1..<old.length() {
    let a = old[j - 1]
    let b = old[j]
    let count = keep.length()
    keep.retain(t => {
      !(t.net == n &&
      t.layer == layer &&
      (
        ((t.x, t.y) == a && (t.u, t.v) == b) ||
        ((t.x, t.y) == b && (t.u, t.v) == a)
      ))
    })
    guard keep.length() == count - 1 else {
      fail("Lost run " + n + pos(a.0, a.1))
    }
  }
  // A moved end has to land on the remaining net. This permits a change
  // from one flow-through ESD land to the next, never an open stub.
  for p in [old[0], old.last().unwrap(), next[0], next.last().unwrap()] {
    if (p != old[0] && p != old.last().unwrap()) ||
      (p != next[0] && p != next.last().unwrap()) {
      guard keep.any(t => {
        t.net == n &&
        (t.layer == layer || t.layer == "via") &&
        ((t.x, t.y) == p || (t.u, t.v) == p)
      }) else {
        fail("Unattached branch")
      }
    }
  }
  for j in 1..<next.length() {
    let (x, y) = next[j - 1]
    let (u, v) = next[j]
    let t = e_track(n, x, y, u, v, width, layer~)
    guard t.layer == layer &&
      (x == u || y == v || (x - u).abs() == (y - v).abs()) &&
      e_clear(g, t) else {
      fail("Blocked run " + n + pos(x, y) + " to " + pos(u, v))
    }
    keep.push(t)
  }
  { ..g, traces: keep, }
}

///|
/// Unfold three same-net shortcuts before tuning. A same-net contact
/// passes ordinary DRC but changes the length of a path on the grid.
fn m_unfold(
  g : Geometry,
  groups : Array[FGroup],
  direct : Set[String],
  spec : Json,
) -> Geometry raise {
  guard spec is { "splices": raw, .. } &&
    groups.iter().find_first(b => b.nets.contains("TYPEC0_OTG_N")) is Some(usb) else {
    fail("No USB paths")
  }
  let splices : Array[(String, String, Array[XY], Array[XY], Int32)] = @json.from_json(
    raw,
  )
  let mut h = g
  for (n, layer, a, b, w) in splices {
    guard usb.nets.contains(n) else { fail("Wrong interface") }
    h = m_splice(h, n, layer, a, b, w)
  }
  let host = { ..usb, nets: ["USB2_OTG0_D_N", "USB2_OTG0_D_P"], }
  let result = g_window(h, host, direct, surface=true, fine=true)
  for k in usb.keys {
    let p = e_pair(result, k, direct)
    println("Rebuilt " + k + " " + p.delay().to_string() + " ps")
  }
  result
}
