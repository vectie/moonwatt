///|
#derive(ToJson)
priv struct NEnvelope {
  dip_mv : Double
  overshoot_mv : Double
  ripple_mv : Double
  peak_a : Double
  phase_deg : Double
  samples : Int32
}

///|
fn n_envelope(
  p : @power.Pdn,
  d : @power.PdnDrive,
  pf : Double,
  samples : Int32,
) -> NEnvelope raise {
  let mut dip_mv = 0.0
  let mut overshoot_mv = 0.0
  let mut ripple_mv = 0.0
  let mut peak_a = 0.0
  let mut phase_deg = 0.0
  for i in 0..<samples {
    let phase = i.to_double() / samples.to_double()
    let (_, s) = p.simulate({ ..d, phase, }, cff_pf=pf)
    if s.dip_mv > dip_mv {
      dip_mv = s.dip_mv
      phase_deg = phase * 360
    }
    overshoot_mv = overshoot_mv.max(s.overshoot_mv)
    ripple_mv = ripple_mv.max(s.ripple_mv)
    peak_a = peak_a.max(s.peak_a)
  }
  { dip_mv, overshoot_mv, ripple_mv, peak_a, phase_deg, samples, }
}

///|
fn search_n(dir : String) -> Unit raise {
  let path = "public/t1-m/T1-M."
  let m = i_baseline(path)
  let r = n_selected(m)
  guard @json.parse(@fs.read_file_to_string(path + "compare.json"))
    is { "pdn": { "mesh": mesh, .. }, .. } else {
    fail("PDN")
  }
  let p = n_model(r, @json.from_json(mesh))
  let d = { ..@power.pdn_default(), high: 1.4, }
  let runs : Array[Json] = []
  let mut best = 1.0e6
  let mut selected = -1
  for ohm in [0.0, 10.0, 22.0, 33.0, 47.0, 68.0] {
    let q = p.bulk_resistor(33, ohm)
    let low = n_characterize(q, "small-ac")
    for pf in [47.0, 56.0, 68.0, 82.0, 100.0, 120.0, 150.0] {
      let band = q.band(d, cff_pf=pf)
      let reduced = low.band(d, cff_pf=pf)
      let center = n_envelope(q, d, pf, 8)
      let adverse = n_envelope(low, d, pf, 8)
      let eligible = band.worst_10m <= 20 &&
        [band, reduced].all(z => {
          z.crossings == 1 && z.margin_deg >= 60 && z.peak_mohm <= 8
        }) &&
        [center, adverse].all(v => {
          v.dip_mv < 20 && v.overshoot_mv <= 4.587 && v.ripple_mv <= 1.333
        })
      let score = reduced.worst_10m
      if eligible && score < best {
        best = score
        selected = runs.length()
      }
      runs.push({
        "rdm_mohm": ohm,
        "cff_pf": pf,
        "eligible": eligible,
        "score_mohm": score,
        "central": center,
        "small_ac": adverse,
        "band": band,
        "band_small_ac": reduced,
        "low_band": q.low_band(d, cff_pf=pf),
      })
    }
  }
  let result : Json = {
    "baseline": "M",
    "drive": d,
    "runs": runs,
    "selected": selected,
  }
  @fs.write_string_to_file(
    dir + "/T1-N.search.json",
    result.stringify(indent=2) + "\n",
  )
  guard selected >= 0 && runs[selected] is { "rdm_mohm": 33, "cff_pf": 100, .. } else {
    fail("Review RDM0 and CFF0 winner")
  }
}

///|
fn n_review(base : String, prefix : String) -> Json raise {
  let m = k_router(i_baseline(base))
  let n = k_router(i_baseline(prefix))
  guard l_cap(m, "CFF0").value == "47p" &&
    l_cap(n, "CFF0").value == "100p" &&
    l_cap(n, "RP00").value == "20000R" &&
    l_cap(n, "RP01").value == "30000R" else {
    fail("Review feedback")
  }
  let mesh_m = l_sheet(m, base, 100)
  let mesh = l_sheet(n, prefix, 100)
  let before = l_model(m, mesh_m)
  let after = n_model(n, mesh)
  let drive = { ..@power.pdn_default(), high: 1.4, }
  let pf = 100.0
  let (_, a) = before.simulate(drive, cff_pf=47)
  let (capture, b) = after.simulate(drive, cff_pf=pf, probe_bulk=true)
  let band_m = before.band(drive, cff_pf=47)
  let band_n = after.band(drive, cff_pf=pf)
  let low_m = before.low_band(drive, cff_pf=47)
  let low_n = after.low_band(drive, cff_pf=pf)
  let current = capture.signals["CFB0 current"]
  let peak = current.fold(init=0.0, fn(s, x) { s.max(x.abs()) })
  let rms = (current.fold(init=0.0, fn(s, x) { s + x * x }) /
  current.length().to_double()).sqrt()
  let trials : Array[Json] = []
  fn add(
    id : String,
    d : @power.PdnDrive,
    rate : Int32,
    ff : Double,
    model : @power.Pdn,
  ) -> Unit raise {
    let (_, x) = before.simulate(d, rate~, cff_pf=47)
    let (_, y) = model.simulate(d, rate~, cff_pf=ff)
    trials.push({
      "id": id,
      "drive": d,
      "rate": rate,
      "cff_pf": ff,
      "before": x,
      "after": y,
      "band_m": before.band(d, cff_pf=47),
      "band_n": model.band(d, cff_pf=ff),
      "low_m": before.low_band(d, cff_pf=47),
      "low_n": model.low_band(d, cff_pf=ff),
    })
  }
  let small = n_characterize(after, "small-ac")
  add("nominal", @power.pdn_default(), 600, pf, after)
  add("half-step", drive, 1200, pf, after)
  add("quarter-step", drive, 2400, pf, after)
  add("bias", drive, 600, pf, n_characterize(after, "bias"))
  add("small-ac", drive, 600, pf, small)
  add("bypass-r", drive, 600, pf, after.bulk_resistor(33, 0))
  add("r-minus", drive, 600, pf, after.bulk_resistor(33, 32.67))
  add("r-plus", drive, 600, pf, after.bulk_resistor(33, 33.33))
  add("cff-only", drive, 600, pf, before)
  add("old-cff", drive, 600, 47, after)
  // Keep N geometry and RDM0 but reuse the legacy capacitance and
  // ESR assumptions by nominal part value. Isolate the effect of the
  // new characterization from changes to the board.
  let legacy = l_model(n, mesh)
  let derated = {
    ..after,
    branches: after.branches.mapi((i, b) => {
      let old = legacy.branches[i]
      { ..b, uf: old.uf, esr: old.esr, }
    }),
  }
  add("legacy-caps", drive, 600, pf, derated)
  add("no-cff", drive, 600, 0, after)
  add("minus-5", drive, 600, 95, after)
  add("plus-5", drive, 600, 105, after)
  add("no-pwm", { ..drive, ripple: false, }, 600, pf, after)
  add("no-step", { ..drive, idle: drive.high, }, 600, pf, after)
  add("fast", { ..drive, rise_ns: 20, }, 1200, pf, after)
  add("slow", { ..drive, rise_ns: 500, }, 600, pf, after)
  add("low-c", { ..drive, retain: 0.75, }, 600, pf, after)
  add("high-c", { ..drive, retain: 1.2, }, 600, pf, after)
  add(
    "lossy",
    { ..drive, esr: 2, esl: 1.5, via: 1.5, plane: 1.5, },
    600,
    pf,
    after,
  )
  add(
    "low-loss",
    { ..drive, esr: 0.5, esl: 0.75, via: 0.75, plane: 0.75, },
    600,
    pf,
    after,
  )
  add("slow-loop", { ..drive, response_ns: 1600, }, 600, pf, after)
  add("fast-loop", { ..drive, response_ns: 400, }, 600, pf, after)
  add(
    "combined",
    {
      ..drive,
      response_ns: 1600,
      retain: 0.75,
      rise_ns: 20,
      phase: 0.5,
      esr: 0.5,
      via: 1.5,
      plane: 1.5,
      esl: 1.5,
    },
    1200,
    pf,
    after,
  )
  for i in 1..<8 {
    add("phase-\{i}", { ..drive, phase: i.to_double() / 8, }, 600, pf, after)
  }
  let central = n_envelope(after, drive, pf, 32)
  let adverse = n_envelope(small, drive, pf, 32)
  let baseline = n_envelope(before, drive, 47, 32)
  guard central.dip_mv < 20 &&
    central.overshoot_mv <= a.overshoot_mv &&
    central.ripple_mv <= a.ripple_mv &&
    band_n.worst_10m < 20 &&
    low_n.peak_mohm < 20 &&
    low_n.excess_mohm < low_m.excess_mohm else {
    fail("Review FP10 response")
  }
  {
    "mesh": mesh,
    "mesh_m": mesh_m,
    "drive": drive,
    "m": before,
    "n": after,
    "before": a,
    "after": b,
    "measured": false,
    "cff_pf": pf,
    "reference_pf": 47,
    "rdm_mohm": 33,
    "band_m": band_m,
    "band_n": band_n,
    "low_m": low_m,
    "low_n": low_n,
    "sensitivity": trials,
    "z_m": before.sweep(drive, 20, cff_pf=47),
    "z_n": after.sweep(drive, 20, cff_pf=pf),
    "phase_m": baseline,
    "phase_n": central,
    "phase_small_ac": adverse,
    "damper": {
      "peak_a": peak,
      "rms_a": rms,
      "mean_mw": rms * rms * 33,
      "peak_mw": peak * peak * 33,
    },
  }
}
