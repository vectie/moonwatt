///|
fn rr_width(
  g : Geometry,
  ts : Array[@t1.Track],
  rail : String,
) -> (@t1.Track, Int32) -> @t1.Track {
  // Keep the projected outer 3W exposure inside the Q envelope.
  let signals = g.traces.filter(t => {
    (t.layer == "B.Cu" || t.layer == "F.Cu") &&
    (t.net.has_suffix("_P") || t.net.has_suffix("_N"))
  })
  fn exposed(s : @t1.Track, q : @t1.Track) {
    s.layer == q.layer &&
    q.net != "GND" &&
    (q.u - q.x).to_int64() * (s.v - s.y).to_int64() ==
    (q.v - q.y).to_int64() * (s.u - s.x).to_int64() &&
    to_segment(q, (s.x + s.u) / 2, (s.y + s.v) / 2) <
    (7 * s.width + q.width).to_double() / 2
  }
  let reserve = signals.filter(s => !ts.any(t => exposed(s, t)))
  let holes = g.parts
    .map(p => p.pads.filter(a => a.drill > 0 && a.net == ""))
    .flatten()
  fn wide(t : @t1.Track, maxw : Int32) {
    let mut lo = 11
    let clearance = holes.fold(init=maxw, (w, p) => {
      w.min((2.0 * to_segment(t, p.x, p.y)).to_int() - p.drill - 406)
    })
    let mut hi = clearance / 10 + 1
    while hi - lo > 1 {
      let m = (hi + lo) / 2
      if e_clear(g, { ..t, width: m * 10, }) &&
        (
          t.net != rail ||
          !reserve.any(s => exposed(s, { ..t, width: m * 10, }))
        ) {
        lo = m
      } else {
        hi = m
      }
    }
    { ..t, width: lo * 10, }
  }
  wide
}

///|
/// Rebuild both pairs of J33 supply contacts and the output switch escape.
/// Keep all signal/via centres fixed. Maximise usable width on each leg
/// after checking copper on both faces and the neighbouring pad fields.
fn rr_route(base : Geometry) -> Geometry raise {
  let rail = "VBUS_TYPEC0"
  let ts = base.traces.filter(t => t.net == rail)
  let g = e_box(base, 8050, 71000, 7000, 8000)
  let a = p_branch(ts, "F.Cu", (6800, 67840), (5520, 67600))
  let b = p_branch(ts, "F.Cu", (4240, 69440), (6800, 70400))
  let c = p_branch(ts, "B.Cu", (10000, 70480), (10000, 73920))
  let spine = p_branch(ts, "In3.Cu", (10000, 70480), (4320, 69920))
  guard a.length() == 3 &&
    b.length() == 4 &&
    c.length() == 6 &&
    spine.length() == 3 else {
    fail("J33 source topology")
  }
  let fit = rr_width(g, ts, rail)
  fn wide(t : @t1.Track, maxw : Int32) {
    fit(t, maxw)
  }
  fn cost(t : Array[@t1.Track]) {
    t.fold(init=0.0, (z, t) => z + @opt.length(t) / t.width.to_double())
  }
  fn select(old : Array[@t1.Track], paths : Array[Array[XY]], w : Int32) {
    let mut best = old
    let mut price = cost(old)
    for ps in paths {
      let t = o_chain(rail, old[0].layer, ps, 120).map(s => wide(s, w))
      if (old.length() == 6 && t.length() > 5) ||
        t.length() > old.length() + (if old.length() == 4 { 1 } else { 0 }) ||
        t.any(z => z.width < 180) ||
        k_sum(t) > k_sum(old) + 0.000001 {
        continue
      }
      let score = cost(t)
      if score < price {
        price = score
        best = t
      }
    }
    best
  }
  let top = []
  let bottom = []
  for i in 0..<=16 {
    let x = 5980 + i * 20
    top.push([(6800, 67840), (x + 240, 67840), (x, 67600), (5520, 67600)])
    for j in 0..<=7 {
      let y = 70100 + j * 20
      let d = 70360 - y
      for last in [70360, 70400, 70440, 70480] {
        if x + last - y >= 6420 {
          bottom.push([
            (4240, 69440),
            (4240, y - 400),
            (4640, y),
            (x, y),
            (x + last - y, last),
          ])
        }
      }
      bottom.push([
        (4240, 69440),
        (4240, y - 400),
        (4640, y),
        (x, y),
        (x + d, 70360),
        (6800, 70360),
      ])
    }
  }
  let source = []
  for
    x in [
      8400, 8440, 8480, 8520, 8560, 8600, 8640, 8680, 8700, 8720, 8740, 8760, 8780,
      8800, 8820,
    ] {
    for i in 0..<=2 {
      let y = 70480 + i * 40
      for j in 0..<=12 {
        let d = 200 + j * 40
        for end in [9620, 9900] {
          source.push([
            (10000, 70480),
            (10000, y),
            (x, y + 10000 - x),
            (x, 73920 - d),
            (x + d, 73920),
            (end, 73920),
          ])
        }
        source.push([
          (10000, 70480),
          (10000, y),
          (x, y + 10000 - x),
          (x, 73520 - d),
          (x + d, 73520),
          (9600, 73520),
          (10000, 73920),
        ])
      }
    }
  }
  let inner = []
  for i in 0..<=20 {
    let y = 70080 + i * 20
    inner.push([
      (10000, 70480),
      (10000 - 70480 + y, y),
      (4320 + y - 69920, y),
      (4320, 69920),
    ])
  }
  let omit = a + b + c + spine
  let add = select(a, top, 420) +
    select(b, bottom, 420) +
    select(c, source, 800) +
    select(spine, inner, 800)
  let tracks = base.traces
    .filter(t => !omit.contains(t))
    .map(t => {
      if t.layer == "via" {
        return t
      }
      if t.net == rail && t.layer == "F.Cu" && (t.x == 4880 || t.x == 5520) {
        return { ..t, width: 280, }
      }
      if (
          t.net == "GND" &&
          t.layer == "F.Cu" &&
          [5520, 5600, 7360].contains(t.x) &&
          t.y >= 65520 &&
          t.y <= 72400
        ) ||
        (t.net == "IO5" && t.layer == "B.Cu" && t.x == 12480 && t.y == 73920) ||
        (
          t.net == rail &&
          t.layer == "B.Cu" &&
          t.x <= 4720 &&
          t.y >= 67040 &&
          t.y <= 69280
        ) {
        let next = wide(t, 700)
        if next.width > t.width {
          return next
        }
      }
      t
    })
  { ..base, traces: tracks + add, }
}
