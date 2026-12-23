///|
/// Partition the existing foil graph at pads and forks. Splitting at
/// raster points also catches taps midway along another segment.
fn g_runs(g : Geometry, n : String) -> Array[Array[@t1.Track]] {
  let nodes : Map[Int32, Array[Int32]] = Map([])
  let lock = Set([])
  let widths = Map([])
  fn edge(a : Int32, b : Int32, w : Int32) -> Unit {
    if widths.contains((a, b)) {
      return
    }
    widths[(a, b)] = w
    widths[(b, a)] = w
    nodes.get_or_init(a, () => []).push(b)
    nodes.get_or_init(b, () => []).push(a)
  }
  let pins = []
  for p in g.parts {
    for a in p.pads {
      if a.net != n {
        continue
      }
      let k = r_cell(a.x, a.y, if @opt.rear(p) { 1 } else { 0 })
      pins.push((k, a.drill > 0))
    }
  }
  for t in g.traces {
    if t.net != n || t.layer == "via" {
      continue
    }
    let z = t_layer(t.layer)
    let a = r_cell(t.x, t.y, z)
    let b = r_cell(t.u, t.v, z)
    let x = (t.x - t.u).abs()
    let y = (t.y - t.v).abs()
    if z < 0 ||
      a == b ||
      (x != 0 && y != 0 && x != y) ||
      r_xy(a) != (t.x, t.y) ||
      r_xy(b) != (t.u, t.v) {
      return []
    }
    let steps = x.max(y) / RS
    let d = (b - a) / steps
    for i in 0..<steps {
      edge(a + i * d, a + (i + 1) * d, t.width)
    }
  }
  for (k, hole) in pins {
    let mut live = false
    for z in 0..<4 {
      let xy = k % RC + z * RC
      if (k == xy || hole) && nodes.contains(xy) {
        lock.insert(xy)
        live = true
      }
    }
    if !live {
      return []
    }
  }
  for t in g.traces {
    if t.net != n || t.layer != "via" {
      continue
    }
    let k = r_cell(t.x, t.y, 0)
    let layers = [k, k + RC, k + 2 * RC, k + 3 * RC].filter(a => {
      nodes.contains(a)
    })
    guard layers is [a, b] else { return [] }
    edge(a, b, t.width)
  }
  let used = Set([])
  let paths = []
  for k, adj in nodes {
    if adj.length() != 2 {
      lock.insert(k)
    }
  }
  let starts = lock.to_array()
  starts.sort()
  for k in starts {
    for v in nodes[k] {
      if used.contains((k, v)) {
        continue
      }
      let path = []
      let mut a = k
      let mut b = v
      let mut start = a
      while true {
        used.insert((a, b))
        used.insert((b, a))
        let adj = nodes[b]
        let c = if adj[0] == a { adj.last().unwrap() } else { adj[0] }
        if lock.contains(b) ||
          b - a != c - b ||
          widths[(a, b)] != widths[(b, c)] {
          let (x, y) = r_xy(start)
          let (u, v) = r_xy(b)
          let layer = if a / RC == b / RC { r_layer(a / RC) } else { "via" }
          path.push(@t1.Track::{
            net: n,
            x,
            y,
            u,
            v,
            layer,
            width: widths[(a, b)],
          })
          start = b
        }
        if lock.contains(b) {
          break
        }
        a = b
        b = c
      }
      paths.push(path)
    }
  }
  if used.length() == widths.length() {
    paths
  } else {
    []
  }
}

///|
/// Remove a detour between two existing junctions only if both length
/// and drill count are non-increasing. No change to via widths or rails.
fn g_prune(g : Geometry) -> Geometry {
  let names = Set::from_iter(g.traces.map(t => t.net).iter()).to_array()
  names.sort()
  let mut h = g
  for n in names {
    if !g_control(n) || n.has_prefix("GMAC1_TX") {
      continue
    }
    let paths = g_runs(h, n)
    if paths.is_empty() {
      continue
    }
    let old = h.traces.filter(t => t.net == n)
    let view = f_local(h, old)
    let result = []
    for p in paths {
      if p.is_empty() ||
        p[0].layer == "via" ||
        p.last().unwrap().layer == "via" ||
        p.any(t => t.layer != "via" && t.width != 120) {
        result.append(p)
      } else {
        result.append(g_shortcut(view, p))
      }
    }
    let dv = old.filter(t => t.layer == "via").length() -
      result.filter(t => t.layer == "via").length()
    if result.any(f_rt5) ||
      dv < 0 ||
      result.length() > old.length() ||
      k_sum(result) >= k_sum(old) - 0.01 {
      continue
    }
    println(
      "trim " + n + " " + r_fmt(k_sum(old) - k_sum(result)) + " mm \{dv} holes",
    )
    h = { ..h, traces: h.traces.filter(t => t.net != n) + result, }
  }
  h
}
