///|
/// Move a barrel and its attached endpoints as a unit. Never change
/// component coordinates or the side on which a pin is connected.
fn Router::shift_i(r : Router, old : XY, at : XY) -> Unit {
  let via = r.traces
    .iter()
    .find_first(t => t.layer == "via" && (t.x, t.y) == old)
    .unwrap()
  for i, t in r.traces {
    if t.net != via.net {
      continue
    }
    let (x, y) = if (t.x, t.y) == old { at } else { (t.x, t.y) }
    let (u, v) = if (t.u, t.v) == old { at } else { (t.u, t.v) }
    if (x, y) != (t.x, t.y) || (u, v) != (t.u, t.v) {
      r.traces[i] = { ..t, x, y, u, v, }
    }
  }
}

///|
/// QFN escape lanes, staggered GND transfers and narrow pitch land rows.
fn i_seed(ps : Array[@t1.Part], seed : Array[@t1.Track]) -> Router {
  let r : Router = {
    parts: ps,
    width: @opt.D_WIDTH,
    height: @opt.D_HEIGHT,
    mode: 8,
    pads: Map([]),
    traces: [],
  }
  for t in seed {
    if t.net == "ESP_BOOT" ||
      (
        t.net == "ESP_EN" &&
        (t.layer != "F.Cu" || (t.y >= 22600 && t.v >= 22600 && t.x >= 101600))
      ) {
      continue
    }
    if t.net == "LOGIC33" &&
      t.layer == "B.Cu" &&
      ((t.x, t.y) == (106800, 17800) || (t.x, t.y) == (106600, 17600)) {
      continue
    }
    if t.net == "ESP_TX" && t.layer == "B.Cu" && t.y == 31200 {
      continue
    }
    fn reshape(pt : XY) -> XY {
      match (t.net, pt) {
        ("ESP_TX", (105200, 31200)) => (105200, 29375)
        ("STRAP45", (108400, 17400)) => (108400, 17100)
        ("STRAP45", (109800, 16000)) => (109500, 16000)
        ("IMU_MISO", (51600, y)) => (51585, y)
        ("IMU_MISO", (52500, y)) => (52450, y)
        ("A_RST", (43200, y)) => (43150, y)
        ("RF33", (103200, y)) => (103150, y)
        _ => pt
      }
    }
    let (x, y) = reshape((t.x, t.y))
    let (u, v) = reshape((t.u, t.v))
    let t = { ..t, x, y, u, v, }
    if t.layer == "via" {
      r.traces.push({ ..t, width: 450, })
    } else if !r.traces.contains(t) {
      r.traces.push(t)
    }
  }
  for
    (a, b) in [
      ((83600, 14000), (83500, 14125)),
      ((82600, 14400), (82650, 14325)),
      ((43600, 67000), (43575, 67000)),
      ((50600, 67000), (50550, 67000)),
      ((44000, 78600), (44050, 78600)),
      ((80600, 71400), (80550, 71400)),
      ((47600, 78600), (47550, 78700)),
      ((77600, 83000), (77575, 83000)),
      ((47600, 67000), (47550, 67000)),
      ((77600, 71400), (77550, 71200)),
      ((80000, 68400), (80050, 68350)),
      ((76000, 83400), (76025, 83450)),
      ((76600, 70200), (76600, 70250)),
      ((45600, 79000), (45550, 79000)),
      ((42600, 75000), (42650, 75000)),
      ((80600, 5200), (80550, 5200)),
      ((110200, 31200), (109950, 30000)),
      ((106800, 32000), (109950, 33500)),
      ((50400, 69200), (50350, 69150)),
      ((52000, 70000), (51975, 70000)),
      ((52600, 70000), (52550, 69975)),
      ((76400, 84000), (76450, 84000)),
      ((103600, 20200), (103570, 20200)),
      ((103600, 21200), (103500, 21200)),
      ((110400, 18900), (110400, 18875)),
      ((106800, 18200), (106800, 17400)),
      ((109200, 18200), (109200, 18875)),
      ((108800, 17800), (108800, 17300)),
    ] {
    r.shift_i(a, b)
  }
  r.line("LOGIC33", "F.Cu", (106800, 18100), (106800, 17400), 180)
  r.line("LOGIC33", "B.Cu", (106600, 17600), (106800, 17400), 220)
  r.line("ESP_TX", "F.Cu", (109200, 18100), (109200, 18875), 120)
  for
    (x, y) in [(73000, 35400), (84600, 35400), (96400, 35400), (119000, 69800)] {
    r.shift_i((x, y), (x, y - 850))
    let v = r.traces
      .iter()
      .find_first(t => t.layer == "via" && (t.x, t.y) == (x, y - 850))
      .unwrap()
    r.line(v.net, "F.Cu", (x, y - 850), (x, y - 350), 440)
  }
  r
}

///|
fn refine_i(ps : Array[@t1.Part], seed : Array[@t1.Track]) -> Array[@t1.Track] {
  i_trial(ps, seed, 50, true)
}

///|
fn i_trial(
  ps : Array[@t1.Part],
  seed : Array[@t1.Track],
  step : Int32,
  reverse : Bool,
) -> Array[@t1.Track] {
  let r = i_seed(ps, seed)
  r.radio_i()
  r.legalize_bga()
  r.shift_i((112400, 32800), (86000, 13950))
  r.cap_returns_i()
  let count = r.traces.length()
  for k in 0..<count {
    let i = if reverse { count - 1 - k } else { k }
    let t = r.traces[i]
    if t.layer == "via" &&
      t.x > 75500 &&
      t.x < 91000 &&
      t.y > 8500 &&
      t.y < 24900 {
      ignore(r.dogbone(i, reverse, step, 1.0))
    }
  }
  r.traces.retain(t => t.layer != "retired")
  r.traces
}

///|
/// Draw input ground toward the input rail, and put the output return
/// in the channel between the two lands. Preserve all switch nodes.
fn Router::cap_returns_i(r : Router) -> Unit {
  for p in r.parts {
    if !p.id.has_prefix("CP") || p.group != "Buck" {
      continue
    }
    let pad = p.pads[1]
    guard r.traces
      .iter()
      .find_first(t => {
        t.layer == "via" && @opt.crosses_land(t, p) && t.net == "GND"
      })
      is Some(v) else {
      continue
    }
    let at = if p.id.has_suffix("0") {
      (pad.x - 825, pad.y)
    } else {
      (pad.x, pad.y - 900)
    }
    let start = if p.id.has_suffix("0") {
      (pad.x - 225, pad.y)
    } else {
      (pad.x, pad.y - 225)
    }
    if h_clear(r, "GND", "via", at.0, at.1, 225) &&
      h_lead_clear(r, "GND", "F.Cu", start, at, 440) {
      r.shift_i((v.x, v.y), at)
      r.line("GND", "F.Cu", start, at, 440)
    }
  }
}

///|
/// Keep EN and BOOT on top, out of the QFN and test lands. Route EN
/// to the left of RE1 so BOOT can reach it directly from U23.5.
fn Router::radio_i(r : Router) -> Unit {
  r.path(
    "ESP_EN",
    "F.Cu",
    [
      (101600, 22600),
      (100900, 23300),
      (100900, 25300),
      (101600, 26000),
      (104600, 29000),
      (104600, 32100),
      (105400, 32900),
      (108500, 32900),
    ],
    w=120,
  )
  r.path(
    "ESP_BOOT",
    "F.Cu",
    [
      (105500, 20600),
      (104800, 20600),
      (104800, 22000),
      (104800, 27000),
      (108600, 30800),
    ],
    w=120,
  )
  r.path(
    "ESP_BOOT",
    "F.Cu",
    [(104800, 22000), (103500, 23300), (102400, 23300), (101500, 24200)],
    w=120,
  )
  r.line("ESP_EN", "F.Cu", (108500, 32900), (109300, 32900), 120)
  r.line("ESP_EN", "F.Cu", (109300, 32900), (110200, 32000), 120)
  r.path(
    "ESP_BOOT",
    "F.Cu",
    [(108600, 30800), (111100, 30800), (112300, 32000)],
    w=120,
  )
  r.traces.retain(t => t.net != "RADIO_RX" || t.y != 38200)
  r.line("RADIO_RX", "F.Cu", (109200, 38200), (109200, 33500), 120)
  r.line("RADIO_RX", "B.Cu", (109200, 33500), (109200, 30000), 120)
  r.line("RADIO_RX", "F.Cu", (109200, 30000), (109200, 26200), 120)
  for pt in [(109200, 33500), (109200, 30000)] {
    r.line("RADIO_RX", "via", pt, pt, 450)
  }
  r.shift_i((106000, 32000), (105200, 29375))
  r.line("ESP_TX", "F.Cu", (105200, 29375), (106000, 30175), 120)
  r.line("ESP_TX", "F.Cu", (106000, 30175), (106000, 32000), 120)
}

///|
fn i_sites(step : Int32) -> Array[XY] {
  let offsets = []
  for i in 0..<=(500 / step) {
    for j in 0..<=(500 / step) {
      let x = 500 - i * step
      let y = 500 - j * step
      if x * x + y * y >= 535 * 535 {
        offsets.push((x, y))
      }
    }
  }
  offsets
}
