///|
/// Truncated local return. Extract both actual pours, including voids,
/// within the window. Only copper connected to the local VSS datum
/// participates. Shield shells are excluded from the four cable pins.
fn rr_ground(g : Geometry, file : String, pitch : Int32) -> QMesh raise {
  guard [80, 100].contains(pitch) &&
    @json.parse(@fs.read_file_to_string(file))
    is { "contours": Array(fills), .. } else {
    fail("GND mesh input")
  }
  let wires = g.traces.filter(t => t.net == "GND")
  let holes = wires.filter(t => {
    t.layer == "via" &&
    t.x >= 4250 &&
    t.x <= 10150 &&
    t.y >= 64600 &&
    t.y <= 74300
  })
  let contacts = [(8560, 66560), (7360, 72400), (5600, 72240), (5520, 65520)]
  let taps = [(6800, 66400), (6800, 71840), (5520, 71600), (5520, 66160)]
  guard wires.filter(t => {
      t.layer == "F.Cu" && t.u == 6800 && t.v >= 66220 && t.v <= 66520
    })
    is [a1] else {
    fail("A1 ground tap")
  }
  taps[0] = (a1.u, a1.v)
  let index = holes.map(t => (t.x, t.y))
  let cells = Array::make(6 + 2 * holes.length(), 0)
  let edges : Array[QEdge] = []
  for layer, name in ["In1.Cu", "In4.Cu"] {
    let ds = []
    for f in fills {
      if f is { "layer": String(l), "net": "GND", "d": String(d), .. } &&
        l == name {
        ds.push(d)
      }
    }
    guard ds is [d] else { fail("Missing GND pour") }
    let fill = @opt.FillIndex::new(d)
    let nodes : Map[Int32, Int32] = Map([])
    for j in 0..<(10000 / pitch) {
      for i in 0..<(6200 / pitch) {
        let x = 4100 + i * pitch + pitch / 2
        let y = 64500 + j * pitch + pitch / 2
        let via = holes.search_by(t => {
          @opt.distance(x, y, t.x, t.y) <= t.width.to_double() / 2000
        })
        let node = if via is Some(k) {
          6 + 2 * k + layer
        } else if fill.contains(x, y) {
          cells.push(0)
          cells.length() - 1
        } else {
          continue
        }
        cells[node] += 1
        let key = j * 1024 + i
        nodes[key] = node
        for step in [1, 1024] {
          if nodes.get(key - step) is Some(b) && b != node {
            edges.push({ a: node, b, w: 15.2 / 17.24, })
          }
        }
      }
    }
  }
  // Copper centres from T2's stackup. End stub to the back face appears
  // only at the VSS datum. The load never passes through the logic pin.
  for k, t in holes {
    let a = 6 + 2 * k
    let area = 3.141592653589793 *
      20.0 *
      (@opt.via_drill(t.width).to_double() + 20)
    let lead = 124.5 * 17.24 / area
    edges.push({ a, b: a + 1, w: area / (17.24 * 1254.4), })
    if (t.x, t.y) == (9120, 73040) {
      edges.push({ a: 0, b: a + 1, w: 1 / lead, })
    }
    if contacts.search((t.x, t.y)) is Some(i) {
      let tracks = p_branch(wires, "F.Cu", contacts[i], taps[i])
      let r = tracks.fold(init=lead, (s, z) => {
        s + 17.24 * 1000 * @opt.length(z) / (35 * z.width.to_double())
      })
      edges.push({ a, b: 1 + i, w: 1 / r, })
    }
  }
  guard contacts.all(p => index.contains(p)) && index.contains((9120, 73040)) else {
    fail("Changed J33 ground escapes")
  }
  // Cut edges can leave isolated copper islands. Compact the source
  // component instead of pinning any of the floating metal to ground.
  let adj : Array[Array[Int32]] = Array::makei(cells.length(), _ => [])
  for e in edges {
    adj[e.a].push(e.b)
    adj[e.b].push(e.a)
  }
  let ids = Array::make(cells.length(), -1)
  let queue = [0]
  ids[0] = 0
  let mut n = 6
  for i = 0; i < queue.length(); i = i + 1 {
    for j in adj[queue[i]] {
      if ids[j] < 0 {
        ids[j] = if j < 5 {
          j
        } else {
          n += 1
          n - 1
        }
        queue.push(j)
      }
    }
  }
  guard ids[1:5].to_owned().all(k => k > 0) else { fail("Isolated return pin") }
  {
    edges: edges
    .filter(e => ids[e.a] >= 0)
    .map(e => { ..e, a: ids[e.a], b: ids[e.b], }),
    cells: Array::make(n, 1),
    pitch,
  }
}

///|
fn rr_feed(g : Geometry) -> Double raise {
  let ts = g.traces.filter(t => t.net == "IO5")
  let path = p_branch(ts, "B.Cu", (12480, 73920), (12480, 78720))
  path.fold(init=0.0, (s, t) => {
    s + 17.24 * 1000 * @opt.length(t) / (35 * t.width.to_double())
  })
}
