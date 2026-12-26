///|
fn h_order(ts : Array[@t1.Track]) -> String {
  let mut s = ""
  for t in ts {
    if t.layer != "via" {
      let z = t_layer(t.layer).to_string()
      if !s.has_suffix(z) {
        s += z
      }
    }
  }
  s
}

///|
fn h_inventory(g : Geometry) -> Unit {
  for name in t_pairs(g.parts) {
    for suffix in ["_P", "_N"] {
      let n = name + suffix
      let paths = g_runs(g, n)
      let rows = []
      for i, ts in paths {
        let a = ts[0]
        let z = ts.last().unwrap()
        rows.push(
          i.to_string() +
          ":" +
          h_order(ts) +
          "/" +
          r_fmt(k_sum(ts)) +
          " " +
          pos(a.x, a.y) +
          "-" +
          pos(z.u, z.v),
        )
      }
      println(n + " " + rows.join(" | "))
    }
  }
}

///|
fn h_ordered(design : String, dir : String) -> Unit raise {
  if ["info", "scan", "sites"].contains(design) {
    let g = i_baseline("public/t2-g/T2.")
    if design == "info" {
      h_inventory(g)
    } else if design == "scan" {
      h_matrix(g)
    } else {
      h_positions(g, "C287")
      h_positions(g, "C286")
    }
    return
  }
  let (board, build, bores) = h_compile(
    @json.parse(@fs.read_file_to_string(design)),
  )
  @fs.write_string_to_file(dir + "/T2.compile.json", build.stringify(indent=2))
  t2_export(
    dir,
    board,
    global=true,
    robust=true,
    joint=true,
    bundle=true,
    bores~,
    ordered=true,
  )
  g_drill_check(board, bores, dir + "/T2.kicad_pcb")
}

///|
/// Only free independent stitching holes in the search corridor.
/// A ground pad escape or trace termination must never move here.
fn h_unstitch(g : Geometry, route : Array[@t1.Track]) -> Geometry {
  {
    ..g,
    traces: g.traces.filter(t => {
      t.net != "GND" ||
      t.layer != "via" ||
      t.width != 400 ||
      !route.any(q => to_segment(q, t.x, t.y) < 5000) ||
      g.traces.any(q => {
        q.net == "GND" &&
        q.layer != "via" &&
        to_segment(q, t.x, t.y) < (q.width / 2 + 240).to_double()
      }) ||
      g.parts.any(p => {
        p.pads.any(a => a.net == "GND" && i_land_gap(p, a, t.x, t.y) < 240)
      })
    }),
  }
}

///|
fn h_seq(g : Geometry, nets : Array[String], side : String) -> String raise {
  let mut s = ""
  for n in nets {
    let (a, b) = t_terminals(g, n, side)
    let path = []
    ignore(t_measure(g.traces, n, a, b, witness=path))
    for j in 1..<path.length() {
      if path[j] / RC != path[j - 1] / RC {
        continue
      }
      let z = (path[j] / RC).to_string()
      if !s.has_suffix(z) {
        s += z
      }
    }
  }
  s
}

///|
fn h_show(g : Geometry, b : FGroup, direct : Set[String]) -> String raise {
  let ts = g.traces.filter(t => b.nets.contains(t.net))
  let mut msg = r_fmt(k_sum(ts)) + "mm " + ts.length().to_string() + "s "
  for key in b.keys {
    let pair = e_pair(g, key, direct)
    let (p, n, side) = e_nets(key, direct)
    msg += h_seq(g, p, side) +
      "/" +
      h_seq(g, n, side) +
      " " +
      r_fmt(pair.legs[0].mm - pair.legs[1].mm) +
      "mm " +
      r_fmt(pair.delay()) +
      "ps "
  }
  let audit = RAudit::new(g.parts, Set([]))
  audit.pairs(g, sections=b.roots)
  for n in b.roots {
    let k = audit.screens[n]
    msg += (if k.outside() { "!" } else if k.coupled == 0 { "?" } else { "" }) +
      r_fmt(k.worst) +
      "/" +
      r_fmt(k.coupled) +
      "/" +
      r_fmt(k.spacing) +
      " "
  }
  let lost = ts.filter(t => {
    t.layer == "via" &&
    @opt.reference_gap(t, g.parts, g.traces).unwrap_or(999.0) > 1.5
  })
  msg + "g" + lost.length().to_string()
}

///|
fn h_change(
  g : Geometry,
  step : Json,
  b : FGroup,
  direct : Set[String],
) -> Geometry raise {
  let mut h = g
  if step is { "escape": true, .. } {
    h = h_escape(h, b, direct)
  }
  if step is { "together": Array(batch), .. } {
    h = h_group(h, b, batch, step)
  }
  if step is { "cuts": Array(cuts), .. } {
    for cut in cuts {
      guard cut
        is [String(n), Number(index, ..), String(layers), Number(seed, ..), ..] &&
        b.nets.contains(n) else {
        fail("Invalid cut " + cut.stringify())
      }
      let clear = cut is [_, _, _, _, true, ..]
      let (open, run, grid) = h_board(h, n, index.to_int(), clear~)
      let old = h_order(run)
      guard old != "" &&
        h_legal(layers) &&
        layers.has_prefix(old[:1]) &&
        layers.has_suffix(old[old.length() - 1:]) else {
        fail(n + " endpoints " + old)
      }
      let first = run[0]
      let last = run.last().unwrap()
      let mask = if cut is [_, _, _, _, _, true, ..] {
        FixedArray::make(0, false)
      } else {
        h_mask(h)
      }
      let q = h_walk(
        grid,
        n,
        (first.x, first.y),
        (last.u, last.v),
        layers,
        seed.to_int(),
        mask,
      )
      guard !q.is_empty() else { fail("No path " + n + " " + layers) }
      let restore = if clear {
        h.traces.filter(t => {
          t.net == "GND" &&
          t.layer == "via" &&
          !open.traces.contains(t) &&
          !q.any(s => foreign_touch(t, s, clearance=105))
        })
      } else {
        []
      }
      h = { ..open, traces: open.traces + restore + q, }
    }
  }
  if step is { "grade": true, .. } {
    let ts = h.traces.filter(t => b.nets.contains(t.net))
    let other = h.traces.filter(t => !b.nets.contains(t.net))
    let s = SRoute::new(
      RGrid::new(
        { ..k_router(h), width: 122000, traces: other, },
        split=true,
        bores=g_bores(h),
      ),
    )
    let (board, _, _) = g_grade(
      s,
      { ..h, traces: other + ts, },
      [b],
      direct,
      ts,
    )
    h = board
  }
  let surf = step is { "surface": true, .. }
  if step is { "window": true, .. } {
    h = g_window(h, b, direct, surface=surf)
  }
  if step is { "phase": true, .. } {
    h = g_window(
      h,
      b,
      direct,
      phase=true,
      surface=surf,
      fine=step is { "fine": true, .. },
    )
  }
  h = e_impedance(h, sections=b.roots, strict=true)
  if step is { "match": Array(roots), .. } {
    for root in roots {
      guard root is String(n) && b.roots.contains(n) else {
        fail("Invalid match")
      }
      h = g_match(h, n, b, direct, fine=step is { "micron": true, .. })
    }
  }
  h
}
