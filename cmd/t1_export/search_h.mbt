///|
/// The same order is used by the exporter and the audited search.
/// The second dimension is the first diagonal tried, in µm per axis.
fn h_trials() -> Array[(Bool, Int32)] {
  let options = []
  for reverse in [false, true] {
    for offset in [375, 400, 425, 450] {
      options.push((reverse, offset))
    }
  }
  options
}

///|
const H_SELECTED : Int32 = 3

///|
fn h_valid(g : Geometry, ts : Array[@t1.Track]) -> Bool raise {
  let orig = @opt.measure(g.parts, g.traces, @opt.D_WIDTH, @opt.D_HEIGHT)
  let m = @opt.measure(g.parts, ts, @opt.D_WIDTH, @opt.D_HEIGHT)
  fn fixed(t : @t1.Track) -> Bool {
    @opt.is_signal(t.net) ||
    t.net.has_prefix("SW") ||
    (t.net == "SOM12" && t.y <= 90000) ||
    ["CTRL_IN", "HOST33", "RF33", "VDD_SPI", "VBUS"].contains(t.net)
  }
  if m.total > orig.total ||
    m.power > orig.power ||
    m.largest_gap > orig.largest_gap ||
    ts.filter(fixed) != g.traces.filter(fixed) ||
    ts.any(t => t.layer == "via" && t.width != 400) ||
    @opt.drill_stats(g.parts, ts).through_smd >=
    @opt.drill_stats(g.parts, g.traces).through_smd {
    return false
  }
  for net in @opt.local_returns() {
    if @opt.transfers(g.parts, ts, net) !=
      @opt.transfers(g.parts, g.traces, net) {
      return false
    }
  }
  true
}

///|
fn search_h(dir : String) -> Unit raise {
  let g : Geometry = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t1-g/T1-G.json")),
  )
  guard g.parts == @opt.rev_g() &&
    g.planes == @opt.d_planes() &&
    g.traces == route(g.parts, width=@opt.D_WIDTH, height=@opt.D_HEIGHT, mode=6) else {
    fail("Rev G drift")
  }
  let chip = g.parts.iter().find_first(p => p.id == "U22").unwrap()
  let runs : Array[Json] = []
  let mut winner = -1
  let mut best = (1000, 1000, 1.0e6)
  for i, (backward, first) in h_trials() {
    let ts = h_trial(g.parts, g.traces, backward, first)
    let m = @opt.measure(g.parts, ts, @opt.D_WIDTH, @opt.D_HEIGHT)
    let dr = @opt.drill_stats(g.parts, ts)
    let balls = @opt.ball_holes(chip, ts).length()
    let eligible = h_valid(g, ts)
    let score = (balls, dr.through_smd, m.total)
    if eligible && score < best {
      winner = i
      best = score
    }
    runs.push({
      "index": i,
      "reverse": backward,
      "first_um": first,
      "eligible": eligible,
      "bga": balls,
      "drills": dr,
      "metrics": m,
    })
  }
  guard winner == H_SELECTED else {
    fail("Recheck selected fan-out: \{winner}")
  }
  let packet : Json = {
    "selected": winner,
    "runs": runs,
    "baseline": "G",
    "layers": 6,
    "refill_only_selected": true,
  }
  @fs.write_string_to_file(
    dir + "/T1-H.search.json",
    packet.stringify(indent=2) + "\n",
  )
}

///|
fn h_fabrication(path : String, base : String) -> Json raise {
  let g : Geometry = @json.from_json(
    @json.parse(@fs.read_file_to_string(base + "json")),
  )
  let h : Geometry = @json.from_json(
    @json.parse(@fs.read_file_to_string(path + "json")),
  )
  let chip = h.parts.iter().find_first(p => p.id == "U22").unwrap()
  let before = @opt.ball_holes(chip, g.traces)
  let after = @opt.ball_holes(chip, h.traces)
  guard h.parts == g.parts &&
    h.planes == @opt.h_planes() &&
    h_valid(g, h.traces) &&
    after.keys().all(k => before.contains(k)) &&
    @opt.fixed_conflicts(h.parts, h.traces, 400).is_empty() else {
    fail("Changed signal or pad geometry")
  }
  let escapes : Array[Json] = []
  for a in chip.pads {
    if !before.contains(a.id) || after.contains(a.id) {
      continue
    }
    guard h.traces
      .iter()
      .find_first(t => {
        t.net == a.net &&
        t.layer == "F.Cu" &&
        t.x == a.x &&
        t.y == a.y &&
        h.traces.any(v => {
          v.net == t.net && v.layer == "via" && v.x == t.u && v.y == t.v
        })
      })
      is Some(link) else {
      fail("No escape at U22." + a.id)
    }
    escapes.push({
      "ball": a.id,
      "net": a.net,
      "old": before[a.id],
      "lead": link,
    })
  }
  guard @json.parse(@fs.read_file_to_string(path + "copper.json"))
    is { "contours": Array(c), .. } else {
    fail("H refill missing")
  }
  let mut span = 0
  for z in c {
    if z is { "layer": "In3.Cu", "net": "FP18", "d": String(d), .. } {
      span = @opt.fp18_sections(d)
    }
  }
  guard span > 0 else { fail("FP18 throat at G8 has closed") }
  {
    "before": before.length(),
    "after": after.length(),
    "escapes": escapes,
    "fixed_450": @opt.fixed_conflicts(h.parts, h.traces, 450),
    "fp18_section_um": span,
  }
}
