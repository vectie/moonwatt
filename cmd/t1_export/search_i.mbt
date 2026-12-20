///|
fn i_baseline(prefix : String) -> Geometry raise {
  @json.from_json(@json.parse(@fs.read_file_to_string(prefix + "json")))
}

///|
fn i_valid(h : Geometry, ts : Array[@t1.Track]) -> Bool raise {
  let a = @opt.measure(h.parts, h.traces, @opt.D_WIDTH, @opt.D_HEIGHT)
  let b = @opt.measure(h.parts, ts, @opt.D_WIDTH, @opt.D_HEIGHT)
  let old = @opt.link_lengths(h.traces)
  for i, d in @opt.link_lengths(ts) {
    if d > old[i] + 0.00001 {
      return false
    }
  }
  for net in @opt.local_returns() {
    let transfers = @opt.transfers(h.parts, ts, net)
    if transfers.length() != @opt.transfers(h.parts, h.traces, net).length() ||
      transfers.any(t => {
        t.mm > (if net.has_prefix("IMU") { 0.641 } else { 0.8 })
      }) {
      return false
    }
  }
  fn locked(t : @t1.Track) -> Bool {
    ![
      "A_EVENT", "A_RST", "BA", "B_EVENT", "B_RST", "DONE", "ESP_BOOT", "ESP_EN",
      "ESP_RX", "ESP_TX", "FP10", "FP18", "FP33", "GND", "IMU_MISO", "IMU_SCK", "LOGIC33",
      "RADIO_RX", "RF33", "STB2", "STB5", "STRAP45", "TDI",
    ].contains(t.net)
  }
  let baseline = h.traces
    .filter(locked)
    .map(t => if t.layer == "via" { { ..t, width: 450, } } else { t })
  b.total <= a.total &&
  b.power <= a.power &&
  b.can_io <= a.can_io &&
  b.largest_gap <= a.largest_gap &&
  b.transitions <= a.transitions &&
  b.vias <= a.vias &&
  ts.filter(locked) == baseline &&
  ts.all(t => t.layer != "via" || t.width == 450) &&
  i_conflicts(h.parts, ts).is_empty() &&
  @opt.drill_stats(h.parts, ts).through_smd <
  @opt.drill_stats(h.parts, h.traces).through_smd &&
  @opt.core_max(@opt.core_returns(h.parts, ts)) <
  @opt.core_max(@opt.core_returns(h.parts, h.traces))
}

///|
fn search_i(dir : String) -> Unit raise {
  let h = i_baseline("public/t1-h/T1-H.")
  guard h.parts == dense_parts("H") &&
    h.planes == @opt.h_planes() &&
    h.traces == route(h.parts, width=@opt.D_WIDTH, height=@opt.D_HEIGHT, mode=7) else {
    fail("Rev H drift")
  }
  let runs : Array[Json] = []
  let mut best = (1000, 1.0e9, 1.0e9)
  let mut winner = -1
  for step in [25, 50, 100, 125] {
    for reverse in [false, true] {
      let ts = i_trial(h.parts, h.traces, step, reverse)
      let m = @opt.measure(h.parts, ts, @opt.D_WIDTH, @opt.D_HEIGHT)
      let drills = @opt.drill_stats(h.parts, ts)
      let core = @opt.core_max(@opt.core_returns(h.parts, ts))
      let score = (drills.through_smd, core, m.total)
      let eligible = i_valid(h, ts)
      if eligible && score < best {
        winner = runs.length()
        best = score
      }
      runs.push({
        "step_um": step,
        "reverse": reverse,
        "eligible": eligible,
        "metrics": m,
        "drills": drills,
        "fp10_max_mm": core,
      })
    }
  }
  let report : Json = {
    "selected": winner,
    "runs": runs,
    "baseline": "H",
    "layers": 6,
    "review": "KiCad review applies to the selected geometry only",
  }
  @fs.write_string_to_file(
    dir + "/T1-I.search.json",
    report.stringify(indent=2) + "\n",
  )
  guard winner == 3 else { fail("Review I candidate \{winner}") }
}

///|
fn i_review(
  base : String,
  path : String,
  j~ : Bool = false,
  k~ : Bool = false,
  l~ : Bool = false,
  m~ : Bool = false,
  n~ : Bool = false,
  o~ : Bool = false,
  p~ : Bool = false,
  q~ : Bool = false,
) -> Json raise {
  let h = i_baseline(base)
  let model = i_baseline(path)
  if j {
    if q {
      let winner = q_selected(h)
      // The DRL8 escape uses up to 12 mm more track, including 7 mm
      // on PG0 and FB0. Keep the allowance inside the converter area.
      fn outside(t : @t1.Track) -> Bool {
        !["AUX5", "GND", "PG0", "SW0", "FB0"].contains(t.net) ||
        !["F.Cu", "via"].contains(t.layer) ||
        [t.x, t.u].any(x => x < 63000 || x > 70000) ||
        [t.y, t.v].any(y => y < 31000 || y > 37000)
      }
      guard model.parts == winner.parts &&
        model.traces == winner.traces &&
        model.traces.filter(outside) == h.traces.filter(outside) &&
        model.planes == h.planes else {
        fail("Unexpected Q layout")
      }
    } else if p {
      guard model.parts == p_selected(h).parts &&
        model.traces == h.traces &&
        model.planes == h.planes else {
        fail("Unexpected Rev P board edit")
      }
    } else if o {
      guard model.parts == o_selected(h).parts &&
        model.traces == h.traces &&
        model.planes == h.planes else {
        fail("Unexpected O population or copper edit")
      }
    } else if n {
      let winner = n_selected(h)
      guard model.parts == winner.parts && model.traces == winner.traces else {
        fail("Rev N candidate changed")
      }
    } else if m {
      let winner = m_selected(h)
      guard model.parts == winner.parts && model.traces == winner.traces else {
        fail("Rev M candidate changed")
      }
    } else if l {
      let winner = l_selected(h)
      guard model.parts == winner.parts && model.traces == winner.traces else {
        fail("Rev L candidate changed")
      }
    } else if k {
      let winner = k_selected(h)
      guard model.parts == winner.parts && model.traces == winner.traces else {
        fail("Rev K candidate changed")
      }
    } else if model.parts != j_parts() {
      fail("Rev J placement changed")
    }
    let new_branch_mm = if q {
      12.0
    } else if n {
      guard model.traces.filter(t => t.net == "DAMP0") is [tap] &&
        @opt.length(tap) <= 0.30 &&
        h.traces.all(t => {
          model.traces.contains(t) ||
          (t.net == "GND" && t.layer == "B.Cu" && (t.u, t.v) == (75600, 27000))
        }) else {
        fail("Unexpected edit outside the CFB0 return")
      }
      @opt.length(tap)
    } else {
      0.0
    }
    guard model.planes == dense_planes("J") &&
      j_valid(h, model.parts, model.traces, new_branch_mm~) else {
      fail("Route, opening or supply regression")
    }
  } else {
    guard h.parts == model.parts &&
      model.planes == @opt.i_planes() &&
      i_valid(h, model.traces) else {
      fail("I changed the board contract")
    }
  }
  fn inspect(g : Geometry, prefix : String) -> Json raise {
    guard @json.parse(@fs.read_file_to_string(prefix + "copper.json"))
      is { "contours": Array(fills), .. } else {
      fail("Missing pours")
    }
    let mut fp10 = 0
    let planes : Map[String, String] = Map([])
    let mut fp18 = 0
    for f in fills {
      if f is { "net": String(n), "layer": String(layer), "d": String(d), .. } {
        planes[n + layer] = d
      }
      if f is { "net": "FP10", "layer": "In3.Cu", "d": String(d), .. } {
        fp10 = @opt.fp10_feed(d)
      }
      if f is { "net": "FP18", "layer": "In3.Cu", "d": String(d), .. } {
        fp18 = @opt.fp18_sections(d, top=14300, bottom=15550)
      }
    }
    let chip = g.parts.iter().find_first(p => p.id == "U22").unwrap()
    let core = @opt.core_returns(g.parts, g.traces)
    let contacts = core.copy()
    if k {
      let r = k_router(g)
      for cap in k_caps(r) {
        let feed = k_leg(r, cap, cap.pads[0])
        let gnd = k_leg(r, cap, cap.pads[1])
        guard core
          .iter()
          .find_first(t => (t.supply.x, t.supply.y) == (feed.u, feed.v))
          is Some(pair) else {
          fail("Missing FP10 drop")
        }
        contacts.push({
          ..pair,
          ball: pair.ball + " / " + cap.id,
          ground: {
            x: feed.u,
            y: feed.v,
            gx: gnd.u,
            gy: gnd.v,
            mm: k_pitch(feed, gnd),
          },
        })
      }
    }
    @opt.check_core_pours(
      contacts,
      planes["FP10In3.Cu"],
      planes["GNDIn1.Cu"],
      planes["GNDIn4.Cu"],
    )
    guard fp10 > 0 && fp18 > 0 else { fail("Missing In3 feed") }
    let holes = @opt.ball_holes(chip, g.traces)
    let unique : Array[@t1.Track] = []
    for t in g.traces {
      if @opt.is_signal(t.net) && t.layer != "via" && !unique.contains(t) {
        unique.push(t)
      }
    }
    let unique_mm = unique.fold(init=0.0, fn(n, t) { n + @opt.length(t) })
    println(
      "FP10 \{fp10}, FP18 \{fp18}, U22 \{holes.length()}, unique \{unique_mm}",
    )
    let report : Json = {
      "conflicts": i_conflicts(g.parts, g.traces),
      "core": core,
      "bga": holes.length(),
      "fp10_um": fp10,
      "fp18_um": fp18,
      "distinct_mm": unique_mm,
    }
    if j && report is Object(data) {
      data["openings"] = j_openings(g.parts, g.traces, k || prefix == path)
    }
    report
  }
  let before = inspect(h, base)
  let after = inspect(model, path)
  if j {
    guard before
      is {
        "fp10_um": Number(feed, ..),
        "fp18_um": Number(branch, ..),
        "distinct_mm": Number(signals, ..),
        ..
      } &&
      after
      is {
        "fp10_um": Number(launch, ..),
        "fp18_um": Number(neck, ..),
        "distinct_mm": Number(current, ..),
        ..
      } &&
      launch >= feed &&
      neck >= branch &&
      current <= signals + (if q { 7.0 } else { 0.0 }) else {
      fail("Check the refilled FPGA feed, G8 branch and signal lengths")
    }
  }
  { "before": before, "after": after }
}
