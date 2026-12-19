///|
/// One-based node numbers. Zero is ground. Extra MNA rows hold source
/// currents. The workspace and solution are reused for the entire capture.
priv struct Network {
  n : Int32
  a : FixedArray[Double]
  v : FixedArray[Double]
  dt : Double
  branches : Array[Branch]
  rectifiers : Array[Rectifier]
  sources : Array[(Int32, Int32, Double)]
}

///|
priv struct Branch {
  p : Int32
  n : Int32
  mut g : Double
  l_dt : Double
  dt_c : Double
  mut charge_v : Double
  mut current : Double
}

///|
priv struct Rectifier {
  p : Int32
  n : Int32
  drop : Double
  g : Double
  mut conducting : Bool
}

///|
fn Network::new(
  nodes : Int32,
  dt : Double,
  sources~ : Array[(Int32, Int32, Double)] = [],
) -> Network {
  let n = nodes + sources.length()
  {
    n,
    dt,
    sources,
    a: FixedArray::make((n + 1) * (n + 2), 0.0),
    v: FixedArray::make(n + 1, 0.0),
    branches: [],
    rectifiers: [],
  }
}

///|
/// Backward Euler companion for a series RLC branch. Setting C=0 here
/// omits the series capacitor. An unpopulated shunt is omitted by the caller.
fn Network::branch(
  self : Network,
  p : Int32,
  n : Int32,
  r : Double,
  l~ : Double = 0.0,
  c~ : Double = 0.0,
  voltage~ : Double = 0.0,
  current~ : Double = 0.0,
) -> Branch {
  let l_dt = l / self.dt
  let dt_c = if c > 0 { self.dt / c } else { 0.0 }
  let b = {
    p,
    n,
    g: 1.0 / (r + l_dt + dt_c),
    l_dt,
    dt_c,
    charge_v: voltage,
    current,
  }
  self.branches.push(b)
  b
}

///|
fn Network::diode(
  self : Network,
  p : Int32,
  n : Int32,
  drop : Double,
  r : Double,
) -> Unit {
  self.rectifiers.push({ p, n, drop, g: 1.0 / r, conducting: false, })
}

///|
/// Fixed gate drive, bidirectional channel and separate body diode.
fn Network::fet(self : Network, drain : Int32, source : Int32) -> Branch {
  self.diode(source, drain, 0.65, 0.035)
  self.branch(drain, source, 1.0e9)
}

///|
fn Branch::gate(self : Branch, vgs : Double, ron : Double) -> Unit {
  self.g = if vgs >= 2.0 { 1.0 / ron } else { 1.0e-9 }
}

///|
fn Network::stamp(
  self : Network,
  p : Int32,
  n : Int32,
  g : Double,
  i : Double,
) -> Unit {
  let w = self.n + 2
  let a = self.a
  a[p * w + p] += g
  a[n * w + n] += g
  a[p * w + n] -= g
  a[n * w + p] -= g
  a[p * w + w - 1] -= i
  a[n * w + w - 1] += i
}

///|
fn Network::solve(self : Network) -> Unit raise {
  let w = self.n + 2
  let a = self.a
  for j = 1; j <= self.n; j = j + 1 {
    let mut pivot = j
    for k = j + 1; k <= self.n; k = k + 1 {
      if a[k * w + j].abs() > a[pivot * w + j].abs() {
        pivot = k
      }
    }
    if a[pivot * w + j].abs() < 1.0e-15 {
      raise Invalid("Floating node or conflicting voltage sources")
    }
    if j != pivot {
      for k = j; k < w; k = k + 1 {
        let tmp = a[j * w + k]
        a[j * w + k] = a[pivot * w + k]
        a[pivot * w + k] = tmp
      }
    }
    for row = j + 1; row <= self.n; row = row + 1 {
      if a[row * w + j] == 0 {
        continue
      }
      let f = a[row * w + j] / a[j * w + j]
      for k = j + 1; k < w; k = k + 1 {
        a[row * w + k] -= f * a[j * w + k]
      }
    }
  }
  for j = self.n; j > 0; j = j - 1 {
    let mut rhs = a[j * w + w - 1]
    for k = j + 1; k <= self.n; k = k + 1 {
      rhs -= a[j * w + k] * self.v[k]
    }
    let v = rhs / a[j * w + j]
    if !v.is_finite() {
      raise Invalid("Non-finite transient solution")
    }
    self.v[j] = v
  }
}

///|
/// Each iteration re-stamps from the same history. Commit inductor currents
/// and capacitor voltages exactly once, after the diode states agree.
fn Network::step(
  self : Network,
  loads : Array[(Int32, Int32, Double)],
) -> Unit raise {
  let w = self.n + 2
  for attempt = 0; attempt < 16; attempt = attempt + 1 {
    self.a.fill(0.0)
    for k, (p, n, volts) in self.sources {
      let j = self.n - self.sources.length() + k + 1
      self.a[j * w + p] += 1.0
      self.a[p * w + j] += 1.0
      self.a[j * w + n] -= 1.0
      self.a[n * w + j] -= 1.0
      self.a[j * w + w - 1] = volts
    }
    for b in self.branches {
      self.stamp(b.p, b.n, b.g, b.g * (b.l_dt * b.current - b.charge_v))
    }
    for (p, n, i) in loads {
      self.stamp(p, n, 0.0, i)
    }
    for d in self.rectifiers {
      if d.conducting {
        self.stamp(d.p, d.n, d.g, -d.g * d.drop)
      }
    }
    self.solve()
    let mut changed = false
    for d in self.rectifiers {
      let dv = self.v[d.p] - self.v[d.n] - d.drop
      if (d.conducting && dv < -1.0e-10) || (!d.conducting && dv > 1.0e-10) {
        d.conducting = !d.conducting
        changed = true
      }
    }
    if !changed {
      for b in self.branches {
        b.current = b.g *
          (self.v[b.p] - self.v[b.n] - b.charge_v + b.l_dt * b.current)
        b.charge_v += b.dt_c * b.current
      }
      return
    }
  }
  raise Invalid(
    "Rectifier states did not converge. Reduce the step load or restore defaults.",
  )
}
