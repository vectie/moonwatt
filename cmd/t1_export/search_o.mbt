///|
#derive(ToJson)
priv struct OEnvelope {
  samples : Int32
  minimum_v : Double
  maximum_v : Double
  phase_deg : Double
  dip_mv : Double
  overshoot_mv : Double
  ripple_mv : Double
  peak_a : Double
}

///|
fn o_envelope(
  p : @power.Pdn,
  d : @power.PdnDrive,
  pf : Double,
  r : @power.PdnRegulator?,
  samples : Int32,
) -> OEnvelope raise {
  let mut result : OEnvelope = {
    samples,
    minimum_v: 2,
    maximum_v: 0,
    phase_deg: 0,
    dip_mv: 0,
    overshoot_mv: 0,
    ripple_mv: 0,
    peak_a: 0,
  }
  for i in 0..<samples {
    let phase = i.to_double() / samples.to_double()
    let (_, s) = p.simulate(
      { ..d, phase, },
      rate=if d.rise_ns < 30 { 1200 } else { 600 },
      cff_pf=pf,
      regulator=r,
    )
    result = {
      samples,
      minimum_v: result.minimum_v.min(s.minimum_v),
      maximum_v: result.maximum_v.max(s.maximum_v),
      phase_deg: if s.minimum_v < result.minimum_v {
        phase * 360
      } else {
        result.phase_deg
      },
      dip_mv: result.dip_mv.max(s.dip_mv),
      overshoot_mv: result.overshoot_mv.max(s.overshoot_mv),
      ripple_mv: result.ripple_mv.max(s.ripple_mv),
      peak_a: result.peak_a.max(s.peak_a),
    }
  }
  result
}

///|
fn o_drive() -> @power.PdnDrive {
  // Keep the 1.2-cycle response hypothesis visible and run fixed-delay controls.
  { ..@power.pdn_default(), high: 1.4, response_ns: 500, }
}

///|
fn search_o(dir : String) -> Unit raise {
  let path = "public/t1-n/T1-N."
  guard @json.parse(@fs.read_file_to_string(path + "compare.json"))
    is { "pdn": { "n": data, .. }, .. } else {
    fail("Missing N")
  }
  let p : @power.Pdn = @json.from_json(data)
  let d = o_drive()
  let reg = Some(o_regulator())
  let runs : Array[Json] = []
  let mut best = 1.0e6
  let mut selected = -1
  for bank in [0, 1, 2] {
    for r in [10.0, 15.0, 22.0, 33.0] {
      let q = o_bank(p, bank).bulk_resistor(33, r)
      for pf in [180.0, 220.0, 270.0, 300.0, 330.0, 360.0, 390.0] {
        let (low, z) = q.low_sweep(d, 20, cff_pf=pf, regulator=reg)
        let (reduced, _) = q.low_sweep(
          { ..d, retain: 0.75, },
          20,
          cff_pf=pf,
          regulator=reg,
        )
        let b = q.band(d, cff_pf=pf, regulator=reg)
        let nominal = o_envelope(q, d, pf, reg, 4)
        let lower = o_envelope(q, o_stress(), pf, Some(o_limit(-1)), 4)
        let upper = o_envelope(q, o_stress(), pf, Some(o_limit(1)), 4)
        let eligible = z.peaks.is_empty() &&
          low.peak_mohm <= 20 &&
          reduced.peak_mohm <= 20 &&
          b.worst_10m <= 20 &&
          b.crossings == 1 &&
          b.margin_deg >= 60 &&
          nominal.ripple_mv <= 1.078 &&
          nominal.overshoot_mv <= 2.267 &&
          lower.minimum_v >= 0.98 &&
          upper.maximum_v <= 1.05 &&
          lower.overshoot_mv <= 9.353 &&
          upper.ripple_mv <= 1.247
        let score = lower.overshoot_mv.max(upper.overshoot_mv)
        if eligible && score < best {
          best = score
          selected = runs.length()
        }
        runs.push({
          "bank": bank,
          "rdm_mohm": r,
          "cff_pf": pf,
          "eligible": eligible,
          "score_mv": score,
          "low": low,
          "at_282": z.milliohms[182],
          "interior_peaks": z.peaks.length(),
          "reduced": reduced,
          "band": b,
          "nominal": nominal,
          "lower": lower,
          "upper": upper,
        })
      }
    }
  }
  let result : Json = {
    "baseline": "N",
    "drive": d,
    "regulator": o_regulator(),
    "stress": o_stress(),
    "low_limit": o_limit(-1),
    "high_limit": o_limit(1),
    "runs": runs,
    "selected": selected,
  }
  @fs.write_string_to_file(
    dir + "/T1-O.search.json",
    result.stringify(indent=2) + "\n",
  )
  guard selected >= 0 &&
    runs[selected] is { "bank": 2, "rdm_mohm": 15, "cff_pf": 330, .. } else {
    fail("Review selected O population")
  }
}

///|
fn o_review(base : String, prefix : String) -> Json raise {
  let n = k_router(i_baseline(base))
  let o = k_router(i_baseline(prefix))
  let mesh_n = l_sheet(n, base, 100)
  let mesh = l_sheet(o, prefix, 100)
  let before = n_model(n, mesh_n)
  let after = o_model(o, mesh)
  // KiCad refill tessellation can move boundary samples. Retain both
  // solves and check every transfer coefficient, in addition to i_review's
  // exact input plane/trace comparison.
  guard (mesh.area_mm2 - mesh_n.area_mm2).abs() <= 0.011 &&
    mesh.links.length() == mesh_n.links.length() else {
    fail("Review O plane area")
  }
  for i, (x, y, g) in mesh.links {
    let (u, v, k) = mesh_n.links[i]
    guard x == u && y == v && (g - k).abs() < 1.0e-7 else {
      fail("Review O plane response")
    }
  }
  let baseline = { ..@power.pdn_default(), high: 1.4, }
  let d = o_drive()
  let r = o_regulator()
  let reg = Some(r)
  let pf = 330.0
  let (_, a) = before.simulate(baseline, cff_pf=100)
  let (_, b) = after.simulate(d, cff_pf=pf, regulator=reg)
  let (low_n, zn) = before.low_sweep(baseline, 20, cff_pf=100)
  let (low_o, zo) = after.low_sweep(d, 20, cff_pf=pf, regulator=reg)
  let band_n = before.band(baseline, cff_pf=100)
  let band_o = after.band(d, cff_pf=pf, regulator=reg)
  let stress = o_stress()
  let limits : Array[Json] = []
  fn envelope(
    id : String,
    p : @power.Pdn,
    drive : @power.PdnDrive,
    ff : Double,
    source : @power.PdnRegulator?,
  ) -> OEnvelope raise {
    let env = o_envelope(p, drive, ff, source, 32)
    let (low, z) = p.low_sweep(drive, 20, cff_pf=ff, regulator=source)
    limits.push({
      "id": id,
      "drive": drive,
      "regulator": source,
      "cff_pf": ff,
      "stats": env,
      "low": low,
      "at_282": z.milliohms[182],
      "interior_peaks": z.peaks.length(),
      "in_window": env.minimum_v >= 0.98 && env.maximum_v <= 1.05,
    })
    env
  }
  let prior = envelope("N", before, baseline, 100, None)
  let standard = envelope("O", after, d, pf, reg)
  let reduced = envelope("reduced", after, { ..d, retain: 0.75, }, pf, reg)
  let _ = envelope("equal-delay", after, baseline, pf, reg)
  let _ = envelope("N-stress", before, stress, 100, None)
  let adverse = envelope("stress", after, stress, pf, reg)
  let low = envelope("lower", after, stress, pf, Some(o_limit(-1)))
  let high = envelope("upper", after, stress, pf, Some(o_limit(1)))
  let _ = envelope("cold-low", after, stress, pf, Some(o_limit(-1, cold=true)))
  let _ = envelope("cold-high", after, stress, pf, Some(o_limit(1, cold=true)))
  let paired_low = envelope(
    "paired-low",
    after,
    stress,
    pf,
    Some(o_limit(-1, cold=true, paired=true)),
  )
  let paired_high = envelope(
    "paired-high",
    after,
    stress,
    pf,
    Some(o_limit(1, cold=true, paired=true)),
  )
  let corners : Array[Json] = []
  for bias in [-1.0, 1.0] {
    let r = o_limit(bias, cold=true, paired=true)
    for scale in [0.99, 1.01] {
      for mult in [0.99, 1.01] {
        let q = after.bulk_resistor(15, 15.0 * mult)
        let stats = o_envelope(q, stress, pf * scale, Some(r), 32)
        corners.push({
          "regulator": r,
          "rdm_mohm": 15.0 * mult,
          "cff_pf": pf * scale,
          "stats": stats,
          "in_window": stats.minimum_v >= 0.98 && stats.maximum_v <= 1.05,
        })
      }
    }
  }
  // Keep the same parasitics, slew, and source pole while capacity changes.
  // A single reduced-capacitance run at nominal delay misses release failures.
  let retention : Array[Json] = []
  for percent in [50, 55, 60, 65, 70, 75, 80, 90, 100] {
    let drive = { ..stress, retain: percent.to_double() / 100, }
    fn limit(sign : Double, paired : Bool) -> OEnvelope raise {
      let source = o_limit(sign, cold=paired, paired~)
      o_envelope(after, drive, pf, Some(source), 32)
    }
    retention.push({
      "percent": percent,
      "effective_uf": b.effective_uf * drive.retain,
      "low": limit(-1, false),
      "high": limit(1, false),
      "cold_low": limit(-1, true),
      "cold_high": limit(1, true),
    })
  }
  let trials : Array[Json] = []
  fn add(
    id : String,
    q : @power.Pdn,
    drive : @power.PdnDrive,
    ff : Double,
    source : @power.PdnRegulator,
    rate : Int32,
  ) -> Unit raise {
    let regulator = Some(source)
    let (_, s) = q.simulate(drive, cff_pf=ff, regulator~, rate~)
    let (low, z) = q.low_sweep(drive, 20, cff_pf=ff, regulator~)
    trials.push({
      "id": id,
      "drive": drive,
      "regulator": source,
      "cff_pf": ff,
      "rate": rate,
      "after": s,
      "low": low,
      "at_282": z.milliohms[182],
      "interior_peaks": z.peaks.length(),
      "band": q.band(drive, cff_pf=ff, regulator~),
    })
  }
  add("nominal-1A", after, { ..d, high: 1, }, pf, r, 600)
  add("half", after, d, pf, r, 1200)
  add("quarter", after, d, pf, r, 2400)
  add("stress", after, stress, pf, r, 1200)
  add("stress-fine", after, stress, pf, r, 2400)
  add("low-limit", after, stress, pf, o_limit(-1), 1200)
  add("high-limit", after, stress, pf, o_limit(1), 1200)
  add("no-bias", after, d, pf, { ..r, lower_ohm: 5400, }, 600)
  add("old-bank", before, d, pf, r, 600)
  add("short", after.bulk_resistor(15, 0), d, pf, r, 600)
  add("old-clock", after, baseline, pf, { ..r, pwm_mhz: 1.5, }, 600)
  add("no-cff", after, d, 0, r, 600)
  add("upper-cff", after, d, pf * 1.01, r, 600)
  add("lower-cff", after, d, pf * 0.99, r, 600)
  for delay in [400, 450, 500, 550, 600, 700, 800, 1000, 1200, 1600] {
    add(
      "delay-\{delay}",
      after,
      { ..d, response_ns: delay.to_double(), },
      pf,
      r,
      600,
    )
  }
  for c in [50, 60, 75, 88, 100, 110] {
    add(
      "retained-\{c}",
      after,
      { ..d, retain: c.to_double() / 100, },
      pf,
      r,
      600,
    )
  }
  for sign in [-1.0, 1.0] {
    let q = after.bulk_resistor(15, 15 * (1 + sign * 0.01))
    add(
      if sign < 0 {
        "low-tolerance"
      } else {
        "high-tolerance"
      },
      q,
      stress,
      pf * (1 + sign * 0.01),
      o_limit(sign),
      1200,
    )
    add(
      if sign < 0 {
        "slow-pwm"
      } else {
        "fast-pwm"
      },
      after,
      d,
      pf,
      { ..r, pwm_mhz: 2.4 + sign * 0.4, },
      600,
    )
  }
  guard [standard, reduced, adverse, low, high, paired_low, paired_high].all(e => {
      e.minimum_v >= 0.98 && e.maximum_v <= 1.05
    }) &&
    standard.ripple_mv <= prior.ripple_mv &&
    standard.overshoot_mv <= prior.overshoot_mv &&
    zo.peaks.is_empty() &&
    low_o.peak_mohm <= 20 &&
    band_o.worst_10m < 20 else {
    fail("Review O FP10 voltage and impedance limits")
  }
  {
    "retention": retention,
    "paired_corners": corners,
    "mesh_n": mesh_n,
    "mesh": mesh,
    "drive": d,
    "reference_drive": baseline,
    "regulator": r,
    "lower": o_limit(-1),
    "upper": o_limit(1),
    "n": before,
    "o": after,
    "before": a,
    "after": b,
    "measured": false,
    "cff_pf": pf,
    "reference_pf": 100,
    "rdm_mohm": 15,
    "band_n": band_n,
    "band_o": band_o,
    "low_n": low_n,
    "low_o": low_o,
    "at_282_n": zn.milliohms[182],
    "at_282_o": zo.milliohms[182],
    "interior_peaks": zo.peaks.length(),
    "envelopes": limits,
    "sensitivity": trials,
    "z_n": before.sweep(baseline, 20, cff_pf=100),
    "z_o": after.sweep(d, 20, cff_pf=pf, regulator=reg),
  }
}
