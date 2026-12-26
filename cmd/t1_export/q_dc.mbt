///|
/// Finite-volume sheet model for J33. Each occupied square belongs to
/// the union of the artwork, including same-net overlaps and pad taps.
/// Edges in 1/mΩ, currents A, voltage mV, dissipated power mW.
priv struct QEdge {
  a : Int32
  b : Int32
  w : Double
}

///|
priv struct QMesh {
  edges : Array[QEdge]
  cells : Array[Int32]
  pitch : Int32
}

///|
fn q_mesh(g : Geometry, pitch : Int32, surface~ : Bool = false) -> QMesh raise {
  guard pitch >= 10 && pitch <= 50 else { fail("Unsupported J33 mesh pitch") }
  let net = "VBUS_TYPEC0"
  let wires = g.traces.filter(t => t.net == net)
  let holes = wires.filter(t => t.layer == "via")
  guard holes.length() == (if surface { 1 } else { 7 }) else {
    fail("Expected seven VBUS barrels")
  }
  // 0 source, 1–4 contacts, 5 cable, then three rings per through via.
  let fixed = 6 + 3 * holes.length()
  let cells = Array::make(fixed, 0)
  let edges : Array[QEdge] = []
  let names = ["U215.1", "J33.A4", "J33.A9", "J33.B4", "J33.B9"]
  for layer, name in ["F.Cu", "In3.Cu", "B.Cu"] {
    if surface && layer != 0 {
      break
    }
    let nodes : Map[Int32, Int32] = Map([])
    fn stamp(
      x : Int32,
      y : Int32,
      u : Int32,
      v : Int32,
      r : Int32,
      id : Int32,
      line : @t1.Track?,
    ) -> Unit raise {
      let lo = (x.min(u) - r) / pitch
      let hi = (x.max(u) + r) / pitch
      let top = (y.min(v) - r) / pitch
      let bottom = (y.max(v) + r) / pitch
      guard lo > 0 && hi < 16383 && top > 0 && bottom < 16383 else {
        fail("J33 mesh bounds")
      }
      for j in top..<=bottom {
        for i in lo..<=hi {
          let a = i * pitch + pitch / 2
          let b = j * pitch + pitch / 2
          if line is Some(t) {
            if to_segment(t, a, b) > r.to_double() {
              continue
            }
          } else if a < x || a >= u || b < y || b >= v {
            continue
          }
          let key = j * 16384 + i
          if nodes.get(key) is Some(k) && k >= 0 && id != k {
            fail("Overlapping VBUS ideal terminals")
          }
          nodes[key] = id
        }
      }
    }
    for t in wires {
      if t.layer == name {
        stamp(t.x, t.y, t.u, t.v, t.width / 2, -1, Some(t))
      }
    }
    for p in g.parts {
      if (if @opt.rear(p) { "B.Cu" } else { "F.Cu" }) != name {
        continue
      }
      for a in p.pads {
        if a.net != net {
          continue
        }
        let id = names.search(p.id + "." + a.id).unwrap_or(-1)
        let x = a.x - a.w / 2
        let y = a.y - a.h / 2
        stamp(x, y, x + a.w, y + a.h, 0, id, None)
      }
    }
    for i, t in holes {
      stamp(t.x, t.y, t.x, t.y, t.width / 2, 6 + i * 3 + layer, Some(t))
    }
    let keys = nodes.keys().collect()
    keys.sort()
    for k in keys {
      if nodes[k] < 0 {
        nodes[k] = cells.length()
        cells.push(1)
      } else {
        cells[nodes[k]] += 1
      }
    }
    let w = (if layer == 1 { 15.2 } else { 35.0 }) / 17.24
    for k in keys {
      let a = nodes[k]
      for d in [1, 16384] {
        if nodes.get(k + d) is Some(b) && a != b {
          edges.push({ a, b, w, })
        }
      }
    }
  }
  if surface {
    return { edges, cells, pitch, }
  }
  for i, t in holes {
    let area = 3.141592653589793 *
      20.0 *
      (@opt.via_drill(t.width).to_double() + 20)
    // Copper centre-to-centre depths from the T2 stack.
    for j, d in [813.7, 689.7] {
      let a = 6 + i * 3 + j
      edges.push({ a, b: a + 1, w: area / (17.24 * d), })
    }
  }
  for i in 0..<fixed {
    guard i == 5 || cells[i] > 0 else { fail("Missing VBUS terminal") }
  }
  { edges, cells, pitch, }
}

///|
/// Diagonally preconditioned conjugate gradients on a grounded graph.
/// Resistive and thermal networks share the same graph Laplacian.
fn q_solve(
  edges : Array[QEdge],
  sink : Array[Double],
  source : Array[Double],
) -> (Array[Double], Double) raise {
  let diag = sink.copy()
  for e in edges {
    diag[e.a] += e.w
    diag[e.b] += e.w
  }
  guard diag.all(v => v > 0.0) else { fail("Floating J33 terminal") }
  let n = diag.length()
  let x = Array::make(n, 0.0)
  let r = source.copy()
  let d = Array::make(n, 0.0)
  let y = Array::make(n, 0.0)
  let mut last = 0.0
  for step in 0..<=8000 {
    let mut norm = 0.0
    let mut rho = 0.0
    for i in 0..<n {
      norm += r[i] * r[i]
      rho += r[i] * r[i] / diag[i]
    }
    if norm < 1.0e-16 {
      return (x, norm.sqrt())
    }
    let beta = if step == 0 { 0.0 } else { rho / last }
    last = rho
    for i in 0..<n {
      d[i] = r[i] / diag[i] + beta * d[i]
      y[i] = d[i] * diag[i]
    }
    for e in edges {
      y[e.a] -= e.w * d[e.b]
      y[e.b] -= e.w * d[e.a]
    }
    let mut value = 0.0
    for i in 0..<n {
      value += d[i] * y[i]
    }
    guard value > 0 else { fail("Singular J33 mesh") }
    let alpha = rho / value
    for i in 0..<n {
      x[i] += alpha * d[i]
      r[i] -= alpha * y[i]
    }
  }
  fail("J33 solve did not converge")
}

///|
#derive(ToJson)
priv struct QPointDC {
  pitch : Int32
  nodes : Int32
  contact_mohm : Array[Double]
  amperes : Array[Double]
  spread : Double
  drop_mv : Double
  copper_mw : Double
  rise_k : Double
  residual : Double
}

///|
/// 1 A normalisation. Five is an external common node after four
/// individual contact resistances. Its 1 mΩ grounding shunt sets the
/// datum only and is subtracted from the reported voltage.
fn q_load(mesh : QMesh, contacts : Array[Double]) -> QPointDC raise {
  guard contacts.length() == 4 && contacts.all(x => x > 0.0) else {
    fail("Four positive contact resistances required")
  }
  let n = mesh.cells.length()
  let electric = mesh.edges.copy()
  for i, r in contacts {
    electric.push({ a: i + 1, b: 5, w: 1.0 / r, })
  }
  let sink = Array::make(n, 0.0)
  sink[5] = 1.0
  let source = Array::make(n, 0.0)
  source[0] = 1.0
  let (v, res) = q_solve(electric, sink, source)
  let amperes : Array[Double] = []
  let mut loss = 0.0
  for i, r in contacts {
    let current = (v[i + 1] - v[5]) / r
    amperes.push(current)
    loss += r * current * current
  }
  let drop_mv = v[0] - v[5]
  let spread = amperes.fold(init=0.0, (a, b) => a.max(b)) -
    amperes.fold(init=1.0, (a, b) => a.min(b))
  let thermal : Array[QEdge] = []
  let heat = Array::make(n, 0.0)
  for e in mesh.edges {
    let dv = v[e.a] - v[e.b]
    let half = 0.5 * dv * dv * e.w
    heat[e.a] += half
    heat[e.b] += half
    thermal.push({ ..e, w: e.w * 0.390 * 17.24, })
  }
  let copper_mw = heat.fold(init=0.0, (x, y) => x + y)
  guard amperes.all(x => x > 0.0) &&
    (amperes.fold(init=0.0, (x, y) => x + y) - 1.0).abs() < 1.0e-6 &&
    (copper_mw + loss - drop_mv).abs() < 1.0e-5 else {
    fail("VBUS current or power imbalance")
  }
  // Isothermal surroundings, 1000 W/(m²·K) into board plus 1 mW/K
  // at each termination. Copper heating only. Exclude switch and cable.
  let area = (mesh.pitch * mesh.pitch).to_double()
  let bath = mesh.cells.map(c => area * c.to_double() * 1.0e-6)
  for i in 0..<=5 {
    bath[i] += 1.0
  }
  let (temp, err) = q_solve(thermal, bath, heat)
  let rise_k = temp.fold(init=0.0, (x, y) => x.max(y))
  {
    pitch: mesh.pitch,
    nodes: n,
    contact_mohm: contacts,
    amperes,
    spread,
    drop_mv,
    copper_mw,
    rise_k,
    residual: res.max(err),
  }
}

///|
fn q_report(old : Geometry, g : Geometry) -> Json raise {
  let rows : Array[Json] = []
  for pitch in [40, 25] {
    let a = q_mesh(old, pitch)
    let b = q_mesh(g, pitch)
    for
      contacts in (if pitch == 40 {
        [[10.0, 10, 10, 10]]
      } else {
        [[10.0, 10, 10, 10], [10.0, 20, 10, 10]]
      }) {
      let prior = q_load(a, contacts)
      let now = q_load(b, contacts)
      guard now.drop_mv < prior.drop_mv &&
        now.spread < prior.spread &&
        now.copper_mw < prior.copper_mw &&
        now.rise_k < prior.rise_k else {
        fail("J33 sharing, drop or thermal regression")
      }
      let row = @json.to_json([prior, now])
      println("VBUS mesh " + row.stringify())
      rows.push(row)
    }
  }
  @json.to_json(rows)
}
