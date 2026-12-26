///|
/// Four independent 1 A solves retain mutual copper resistance. Source
/// datum shunt subtracted. The cable node is unused until termination.
fn rr_ports(mesh : QMesh) -> Array[Array[Double]] raise {
  let n = mesh.cells.length()
  let sink = Array::make(n, 0.0)
  sink[0] = 1
  sink[5] = 1
  let z : Array[Array[Double]] = []
  for i in 1..<=4 {
    let source = Array::make(n, 0.0)
    source[i] = 1
    let (v, _) = q_solve(mesh.edges, sink, source)
    z.push(v[1:5].to_owned().map(x => x - v[0]))
  }
  for i in 0..<4 {
    for j in 0..<=i {
      guard (z[i][j] - z[j][i]).abs() < 1.0e-5 && z[i][i] > 0 else {
        fail("Nonreciprocal copper response")
      }
    }
  }
  z
}

///|
priv struct RPath {
  amps : Array[Double]
  heat : Array[Double]
  copper : Double
  mv : Double
  spread : Double
}

///|
/// (Z + Rc) I = V * 1. Solve for unit common voltage then scale to
/// commanded current. Check power independently using IᵀZI.
fn rr_path(
  z : Array[Array[Double]],
  res : Array[Double],
  scale : Double,
  amps : Double,
) -> RPath raise {
  guard amps > 0 && res.length() == 4 && res.all(r => r > 0) && scale > 0 else {
    fail("Invalid port conditions")
  }
  let m = z.map(r => r.map(v => v * scale))
  let a = Array::make(4, 1.0)
  for i in 0..<4 {
    m[i][i] += res[i]
  }
  for i in 0..<4 {
    let d = m[i][i]
    guard d > 0 else { fail("Nonpositive port pivot") }
    for j in i..<4 {
      m[i][j] /= d
    }
    a[i] /= d
    for k in 0..<4 {
      if i == k {
        continue
      }
      let f = m[k][i]
      for j in i..<4 {
        m[k][j] -= f * m[i][j]
      }
      a[k] -= f * a[i]
    }
  }
  let mv = amps / a.fold(init=0.0, (s, x) => s + x)
  let heat = []
  let mut copper = 0.0
  for i in 0..<4 {
    a[i] *= mv
    heat.push(a[i] * a[i] * res[i])
  }
  for i in 0..<4 {
    for j in 0..<4 {
      copper += scale * a[i] * z[i][j] * a[j]
    }
  }
  guard a.all(i => i > 0) &&
    (heat.fold(init=copper, (s, x) => s + x) - mv * amps).abs() < 1.0e-6 else {
    fail("Port power mismatch")
  }
  let spread = a.fold(init=0.0, (s, x) => s.max(x)) -
    a.fold(init=amps, (s, x) => s.min(x))
  { amps: a, heat, copper, mv, spread, }
}

///|
#derive(ToJson)
priv struct RLoop {
  amps : Double
  ambient_c : Double
  contacts : Array[Double]
  supply : Array[Double]
  ground : Array[Double]
  spread_ma : Double
  mv : Array[Double]
  losses_mw : Array[Double]
  rise_k : Array[Double]
  iterations : Int32
  residual_k : Double
}

///|
priv struct RModel {
  vbus : Array[Array[Double]]
  gnd : Array[Array[Double]]
  io5 : Double
}

///|
/// Steady state. One board, switch junction, connector body and eight
/// contacts. Thermal conductances mW/K. Use the package reference
/// θJA once as an anchor, never add θJB on top of it.
fn rr_loop(
  m : RModel,
  amps : Double,
  ambient : Double,
  contacts : Array[Double],
  ron~ : Double = 100.0,
  switching~ : Bool = false,
  fixed~ : Bool = false,
  thermal_scale~ : Double = 1.0,
  package_rth? : (Double, Double),
  board_only~ : Bool = false,
) -> RLoop raise {
  guard contacts.length() == 8 && ron > 0 && thermal_scale > 0 else {
    fail("Switch and eight contacts required")
  }
  let (ja, jb) = package_rth.unwrap_or(
    if switching {
      (184.6, 59.9)
    } else {
      (175.6, 30.0)
    },
  )
  guard ja > 0 && jb > 0 else { fail("Invalid thermal resistance") }
  let mut temp = Array::make(11, 0.0)
  let links : Array[QEdge] = [
    { a: 0, b: 1, w: 1000.0 / jb, },
    { a: 0, b: 2, w: 12, },
  ]
  let bath = Array::make(11, 0.0)
  bath[0] = 3
  bath[2] = 1.5
  for i in 3..<11 {
    links.push({ a: i, b: 0, w: 3, })
    links.push({ a: i, b: 2, w: 5, })
    bath[i] = 0.2
  }
  // Calibrate the junction shunt using unit junction dissipation with
  // the same board and connector network present.
  let unit = Array::make(11, 0.0)
  unit[1] = 1
  let (delta, _) = q_solve(links, bath, unit)
  // If the assumed board alone sinks more than θJA permits, the thermal
  // boundary is inconsistent. Do not add a negative conductance.
  // For a package whose reference board is thermally incompatible
  // with this fixture, a separate sensitivity case may explicitly
  // remove the direct air path. It does not reproduce datasheet θJA.
  bath[1] = if board_only {
    guard package_rth is Some(_) && delta[1] < ja else {
      fail("Expected incompatible reference fixture")
    }
    0.0
  } else {
    1000.0 / ja - 1 / delta[1]
  }
  guard bath[1] >= 0 else { fail("Thermal fixture overconstrained") }
  for it in 1..<=100 {
    fn factor(k : Int32, alpha : Double) {
      1.0 + alpha * (ambient + temp[k] - 25)
    }
    let cu = factor(0, 0.00393)
    let rc = Array::makei(8, i => contacts[i] * factor(i + 3, 0.00393))
    let a = rr_path(m.vbus, rc[:4].to_owned(), cu, amps)
    let b = rr_path(m.gnd, rc[4:].to_owned(), cu, amps)
    let feed = amps * amps * m.io5 * cu
    let sw = amps *
      amps *
      ron *
      (if fixed {
        1.0
      } else {
        factor(1, if switching { 17.0 / (70 * 60) } else { 0.004 })
      })
    let loss = [
      feed,
      sw,
      a.copper,
      a.heat.fold(init=0.0, (s, x) => s + x),
      b.heat.fold(init=0.0, (s, x) => s + x),
      b.copper,
    ]
    guard (loss.fold(init=0.0, (s, x) => s + x) -
      feed -
      sw -
      (a.mv + b.mv) * amps).abs() <
      1.0e-6 else {
      fail("Loop power mismatch")
    }
    // Scaling every thermal resistance is equivalent to scaling the
    // excitation for this linear solve. Report actual electrical losses.
    let watts = ([feed + a.copper + b.copper, sw, 0.0] + a.heat + b.heat).map(p => {
      p * thermal_scale
    })
    let (next, _) = q_solve(links, bath, watts)
    let mut error = 0.0
    let mut balance = 0.0
    for i, v in next {
      error = error.max((v - temp[i]).abs())
      balance += v * bath[i] - watts[i]
    }
    guard balance.abs() < 0.00001 && next.all(t => t >= 0 && t < 500) else {
      fail("Thermal imbalance")
    }
    if error < 1.0e-6 {
      return {
        amps,
        ambient_c: ambient,
        contacts,
        supply: a.amps,
        ground: b.amps,
        spread_ma: 1000 * a.spread,
        mv: loss.map(p => p / amps),
        losses_mw: loss,
        rise_k: next,
        iterations: it,
        residual_k: error,
      }
    }
    temp = next
  }
  fail("Electrothermal divergence")
}

///|
fn rr_model(g : Geometry, prefix : String, pitch : Int32) -> RModel raise {
  {
    vbus: rr_ports(q_mesh(g, pitch)),
    gnd: rr_ports(
      rr_ground(g, prefix + "copper.json", if pitch == 25 { 80 } else { 100 }),
    ),
    io5: rr_feed(g),
  }
}

///|
fn rr_report(
  b : Geometry,
  g : Geometry,
  parent : String,
  prefix : String,
  switching~ : Bool = false,
) -> Json raise {
  let x = rr_model(b, parent, 25)
  let y = rr_model(g, prefix, 25)
  let equal = Array::make(8, 10.0)
  let rows : Array[Json] = []
  fn run(
    amp : Double,
    air : Double,
    c : Array[Double],
    ron : Double,
  ) -> Unit raise {
    let first = rr_loop(x, amp, air, c, ron~)
    let resistance = if switching {
      if ron == 150 {
        105.0
      } else {
        70.0
      }
    } else {
      ron
    }
    let next = rr_loop(
      y,
      amp,
      air,
      c,
      ron=resistance,
      switching~,
      fixed=switching && ron == 150,
    )
    guard next.mv.fold(init=0.0, (s, v) => s + v) <
      first.mv.fold(init=0.0, (s, v) => s + v) &&
      next.rise_k[1] < first.rise_k[1] &&
      next.rise_k[2] < first.rise_k[2] &&
      (c != equal || next.spread_ma < first.spread_ma) else {
      fail("Loop drop, heat or sharing regression")
    }
    if switching {
      guard next.ambient_c + next.rise_k[1] < 125 &&
        next.spread_ma < first.spread_ma else {
        fail("U215 junction or VBUS sharing limit")
      }
      rows.push({
        "ron": resistance,
        "parent_ron": ron,
        "fixed_hot": ron == 150,
        "prior": first,
        "now": next,
      })
    } else {
      rows.push({ "ron": ron, "prior": first, "now": next })
    }
  }
  run(1, 25, equal, 100)
  run(0.5, 25, equal, 100)
  run(1.5, 25, equal, 100)
  run(1.5, 50, equal, 100)
  run(1, 25, Array::make(8, 20.0), 100)
  run(1, 25, equal, 150)
  for i in 0..<8 {
    let c = equal.copy()
    c[i] = 20
    run(1, 25, c, 100)
  }
  // Stack the hot assumptions as an explicit out-of-envelope screen.
  run(1.5, 50, Array::make(8, 20.0), 150)
  let xc = rr_model(b, parent, 40)
  let yc = rr_model(g, prefix, 40)
  let coarse = [
    rr_loop(xc, 1, 25, equal),
    rr_loop(yc, 1, 25, equal, switching~, ron=if switching { 70 } else { 100 }),
  ]
  guard coarse[1].spread_ma < coarse[0].spread_ma else {
    fail("Coarse sharing regression")
  }
  let report : Json = {
    "cases": rows,
    "coarse": @json.to_json(coarse),
    "pg0": rr_pg0(g.parts),
    "measured": false,
  }
  if switching && report is Object(fields) {
    fields["switch_study"] = ss_study(x, y, xc, yc)
  }
  report
}
