///|
fn o_chain(
  n : String,
  layer : String,
  points : Array[XY],
  w : Int32,
) -> Array[@t1.Track] {
  let ts = []
  for i in 1..<points.length() {
    let (x, y) = points[i - 1]
    let (u, v) = points[i]
    if (x, y) == (u, v) {
      continue
    }
    guard x == u || y == v || (x - u).abs() == (y - v).abs() else {
      abort("bad edge")
    }
    ts.push(e_track(n, x, y, u, v, w, layer~))
  }
  ts
}

///|
fn o_via(n : String, x : Int32, y : Int32) -> @t1.Track {
  e_track(n, x, y, x, y, 400)
}

///|
/// A fixed pair of lattice endpoints preserves axial parity. Enumerate
/// achievable residuals in the timing window, never round a route to fit.
fn o_residuals(need : Int32, tolerance : Int32) -> Array[Int32] {
  let out = []
  for d in -108..<=108 {
    let diagonal = d * 113137
    let axial = ((need - diagonal).to_double() / 160000).round().to_int()
    let r = axial * 160000 + diagonal - need
    if r.abs() <= tolerance {
      out.push(r)
    }
  }
  out
}

///|
fn o_rx(g : Geometry) -> Geometry raise {
  let p = "TYPEC0_RX1_P"
  let n = "TYPEC0_RX1_N"
  let trial = o_escape(g)
  let host = "USB3_OTG0_SSRX1"
  let rx = "TYPEC0_RX1"
  let view = f_local(
    trial,
    trial.traces.filter(t => t.net.has_prefix(rx) || t.net.has_prefix(host)),
  )
  let old = Map([])
  let prev = Map([])
  for root in [host, rx] {
    old[root] = n_measure(g.traces, root)
    prev[root] = o_screen(g, root)
  }
  fn pass(t : Geometry, root : String) {
    let a = o_screen(t, root)
    if a.spacing > prev[root].spacing + 0.000001 ||
      a.worst > prev[root].worst + 0.000001 {
      return false
    }
    let m = n_measure(t.traces, root)
    guard m
      is {
        "paired_mm": Number(mm, ..),
        "longest_mm": Number(l, ..),
        "foreign_mm": Number(z, ..),
        "error_ohm": Number(e, ..),
        ..
      } &&
      old[root]
      is {
        "paired_mm": Number(paired, ..),
        "longest_mm": Number(run, ..),
        "foreign_mm": Number(near, ..),
        "error_ohm": Number(peak, ..),
        ..
      } else {
      return false
    }
    mm + 0.000001 >= paired &&
    l + 0.000001 >= run &&
    z <= near + 0.000001 &&
    e <= peak + 0.000001
  }
  let key = host + " + " + rx
  let limit = e_pair(i_baseline("public/t2-m/T2."), key, Set([]))
  let mut best = 1.0e9
  let mut found = None
  let mut head = None
  let names = [p, n, host + "_N", host + "_P"]
  o_windows(
    view,
    host + "_N",
    6,
    70000,
    (ts, d) => {
      if d >= 0 || head is Some(_) {
        return
      }
      let u = o_set(view, host + "_N", ts)
      if pass(u, host) {
        head = Some(u)
      }
    },
    flat=true,
    split=true,
  )
  guard head is Some(u) else { fail("negative") }
  let before = e_pair(u, key, Set([]))
  println("adjust " + @json.to_json(before).stringify())
  let need = ((before.legs[1].mm - before.legs[0].mm) * 1.0e6).round().to_int()
  let shifts = o_residuals(need, (limit.skew() * 1.0e6).round().to_int())
  let opts : Map[String, Map[Int32, Array[@t1.Track]]] = Map([])
  for a in [host + "_P", p] {
    let seen = Map([])
    opts[a] = seen
    o_windows(
      u,
      a,
      10,
      3800000,
      (lines, cut) => {
        if cut >= 0 || seen.contains(cut) {
          return
        }
        let next = o_set(u, a, lines)
        if !pass(next, if a == p { rx } else { host }) {
          return
        }
        seen[cut] = lines
      },
      flat=true,
    )
    println(a + " options " + @json.to_json(seen.keys().collect()).stringify())
  }
  for da, la in opts[host + "_P"] {
    for db, lb in opts[p] {
      if la.any(t => lb.any(q => foreign_touch(t, q, clearance=100))) {
        continue
      }
      let next = o_set(o_set(u, p, lb), host + "_P", la)
      for b in [p, host + "_P"] {
        for shift in shifts {
          let delta = need - da - db + shift
          o_trim(next, b, delta, ts => {
            let candidate = o_set(next, b, ts)
            if !pass(candidate, rx) || !pass(candidate, host) {
              return
            }
            let pair = e_pair(candidate, key, Set([])) catch { _ => return }
            if pair.skew() > limit.skew() + 0.0000001 ||
              pair.delay() > limit.delay() + 0.000001 ||
              pair.legs[0].mm > limit.legs[0].mm ||
              pair.legs[1].mm > limit.legs[1].mm {
              return
            }
            let cost = pair.skew() * 1000 +
              candidate.traces.length().to_double() * 0.05 +
              o_screen(candidate, rx).spacing +
              o_screen(candidate, host).spacing
            if cost < best {
              best = cost
              found = Some(candidate)
              println(
                "winner " +
                b +
                " cut=\{da} \{db} \{delta} " +
                @json.to_json(pair).stringify(),
              )
            }
          })
        }
      }
    }
  }
  guard found is Some(win) else { fail("no matched solution") }
  let out = {
    ..trial,
    traces: trial.traces.filter(t => !names.contains(t.net)) +
    win.traces.filter(t => names.contains(t.net)),
  }
  out
}
