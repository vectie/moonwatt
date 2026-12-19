///|
/// Driven rail equivalent. Node 1 is an ideal feed, 2 is the load pad,
/// 3 is its local return, and 0 is the source reference. A shunt on the
/// other side of a return filter terminates at node 0, not at node 3.
fn Capture::rail(
  self : Capture,
  read : (String) -> Double raise,
  values : Map[String, Double],
  measured~ : Array[Double] = [],
) -> Unit raise {
  let v = read("drive")
  let rf = read("rf") * 1.0e-3
  let rr = read("rr") * 1.0e-3
  let lf = read("lf") * 1.0e-9
  let lr = read("lr") * 1.0e-9
  let esr = read("esr") * 1.0e-3
  let esl = read("esl") * 1.0e-9
  let idle = read("base")
  let peak = read("pulse")
  let edge = read("edge")
  guard v > 0 && rf > 0 && rr > 0 else {
    raise Invalid("Set a positive source voltage and path resistances.")
  }
  guard edge > 0 &&
    edge <= self.stop - self.start &&
    self.stop + edge <= duration.to_double() else {
    raise Invalid(
      "Keep the rise within the pulse and leave time for the falling edge.",
    )
  }
  guard v > idle * (rf + rr) && v > peak * (rf + rr) else {
    raise Invalid(
      "Load exceeds this source model. Reduce current or path resistance.",
    )
  }
  let rate = self.rate.to_double()
  let net = Network::new(3, 1.0e-6 / rate, sources=[(1, 0, v)])
  let feed = net.branch(1, 2, rf, l=lf, current=idle)
  let back = net.branch(3, 0, rr, l=lr, current=idle)
  let caps : Array[Branch] = []
  for key, _ in values {
    let remote = key.has_prefix("remote/")
    guard remote || key.has_prefix("shunt/") else { continue }
    let c = read(key) * 1.0e-6
    if c > 0 {
      let initial = v - idle * (rf + (if remote { 0.0 } else { rr }))
      caps.push(
        net.branch(
          2,
          if remote {
            0
          } else {
            3
          },
          esr,
          c~,
          l=esl,
          voltage=initial,
        ),
      )
    }
  }
  self.record(
    [
      "Rail", "Supply drop", "Ground rise", "Pad", "Source", "Return", "Load", "Cap",
      "Path loss",
    ],
    fn(k, _) raise {
      let t = k.to_double() / rate
      let factor = if t < self.start {
        0.0
      } else if t < self.start + edge {
        (t - self.start) / edge
      } else if t < self.stop {
        1.0
      } else if t < self.stop + edge {
        1.0 - (t - self.stop) / edge
      } else {
        0.0
      }
      let load = if measured.is_empty() {
        idle + (peak - idle) * factor
      } else {
        measured[k]
      }
      net.step([(2, 3, load)])
      let mut charging = 0.0
      for cap in caps {
        charging += cap.current
      }
      let loss = feed.current * feed.current * rf +
        back.current * back.current * rr
      [
        net.v[2] - net.v[3],
        v - net.v[2],
        net.v[3],
        net.v[2],
        feed.current,
        back.current,
        load,
        charging,
        loss,
      ]
    },
    0,
  )
}
