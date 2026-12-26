///|
/// Per-pin currents (A), dissipation (mW), total copper loss (mW),
/// common drop (mV) and peak-to-peak pin spread (A).
pub(all) struct ContactSplit {
  amps : Array[Double]
  heat : Array[Double]
  copper : Double
  mv : Double
  spread : Double
}

///|
/// (Z + Rc) I = V * 1. Solve for unit common voltage then scale to
/// commanded current. Check power independently using IᵀZI.
pub fn split_contacts(
  z : Array[Array[Double]],
  res : Array[Double],
  scale : Double,
  amps : Double,
) -> ContactSplit raise {
  guard z.length() == 4 &&
    z.all(row => row.length() == 4 && row.all(v => v.is_finite())) &&
    amps.is_finite() &&
    amps > 0 &&
    res.length() == 4 &&
    res.all(r => r.is_finite() && r > 0) &&
    scale.is_finite() &&
    scale > 0 else {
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
