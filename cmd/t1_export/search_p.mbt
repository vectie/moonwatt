///|
/// Minimum headroom at both extremes in mV, before rounding.
fn p_margin(lo : OEnvelope, hi : OEnvelope) -> Double {
  (lo.minimum_v.min(hi.minimum_v) - 0.98).min(
    1.05 - lo.maximum_v.max(hi.maximum_v),
  ) *
  1000
}

///|
fn search_p(dir : String) -> Unit raise {
  guard @json.parse(@fs.read_file_to_string("public/t1-o/T1-O.compare.json"))
    is { "pdn": { "o": data, .. }, .. } else {
    fail("Missing O study")
  }
  let p : @power.Pdn = @json.from_json(data)
  let d = p_drive()
  let stress = p_stress()
  let reg = Some(o_regulator())
  let mut best = -1000.0
  let mut selected = -1
  let runs : Array[Json] = []
  for bank, nominal in [46.67, 45.1, 76.9, 102.0, 114.0] {
    for r in [10.0, 15, 33] {
      let q = p_bank(p, bank).bulk_resistor(15, r)
      for pf in [330.0, 470, 680, 820, 990] {
        let band = q.band(d, cff_pf=pf, regulator=reg)
        let adverse = q.band(stress, cff_pf=pf, regulator=reg)
        let ordinary = o_envelope(q, d, pf, reg, 4)
        let lo = o_envelope(q, stress, pf, Some(o_limit(-1, cold=true)), 4)
        let hi = o_envelope(q, stress, pf, Some(o_limit(1, cold=true)), 4)
        let margin = p_margin(lo, hi)
        let eligible = margin > 0 &&
          band.crossings == 1 &&
          adverse.crossings == 1 &&
          adverse.margin_deg >= 52 &&
          band.margin_deg >= 60 &&
          band.peak_mohm < 8.449 &&
          band.at_237_mohm < 3.241 &&
          ordinary.overshoot_mv < 0.747 &&
          ordinary.ripple_mv < 0.790
        if eligible && margin > best {
          best = margin
          selected = runs.length()
        }
        runs.push({
          "bank": bank,
          "nominal_uf": nominal,
          "over_47uf": nominal > 47,
          "rdm_mohm": r,
          "cff_pf": pf,
          "band": band,
          "stress_band": adverse,
          "nominal": ordinary,
          "low": lo,
          "high": hi,
          "margin_mv": margin,
          "eligible": eligible,
        })
      }
    }
  }
  let result : Json = {
    "baseline": "O",
    "drive": d,
    "stress": stress,
    "selected": selected,
    "runs": runs,
  }
  @fs.write_string_to_file(
    dir + "/T1-P.search.json",
    result.stringify(indent=2) + "\n",
  )
  guard selected >= 0 &&
    runs[selected] is { "bank": 4, "rdm_mohm": 33, "cff_pf": 820, .. } else {
    fail("Review P selection")
  }
}

///|
/// Evaluate both revisions on a common excitation. Worst-case voltage
/// extrema are independent, a phase need not maximise both edges.
fn p_review(base : String, prefix : String) -> Json raise {
  let old = k_router(i_baseline(base))
  let fresh = k_router(i_baseline(prefix))
  let sheet = l_sheet(fresh, prefix, 100)
  let o = o_model(old, l_sheet(old, base, 100))
  let p = p_model(fresh, sheet)
  guard @json.parse(@fs.read_file_to_string(base + "compare.json"))
    is { "pdn": { "o": archived, .. }, .. } &&
    o == @json.from_json(archived) &&
    p == p_bank(o, 4).bulk_resistor(15, 33) else {
    fail("Check P FP10 mesh, fanout and branch parameters")
  }
  let d = p_drive()
  let stress = p_stress()
  let reg = Some(o_regulator())
  let (_, a) = o.simulate(d, cff_pf=330, regulator=reg)
  let (_, b) = p.simulate(d, cff_pf=820, regulator=reg)
  let rows : Array[Json] = []
  fn row(
    id : String,
    q : @power.Pdn,
    drive : @power.PdnDrive,
    pf : Double,
    source : @power.PdnRegulator,
  ) -> OEnvelope raise {
    let regulator = Some(source)
    let e = o_envelope(q, drive, pf, regulator, 32)
    let (low, z) = q.low_sweep(drive, 20, cff_pf=pf, regulator~)
    let band = q.band(drive, cff_pf=pf, regulator~)
    rows.push({
      "id": id,
      "stats": e,
      "drive": drive,
      "regulator": source,
      "cff_pf": pf,
      "band": band,
      "low": low,
      "interior_peaks": z.peaks.length(),
      "at_282": z.milliohms[182],
      "in_window": e.minimum_v >= 0.98 && e.maximum_v <= 1.05,
    })
    e
  }
  let prior = row("O", o, d, 330, o_regulator())
  let current = row("P", p, d, 820, o_regulator())
  for
    (label, drive) in [
      ("500ns", o_drive()),
      ("50%", { ..d, retain: 0.5, }),
      ("stress", stress),
    ] {
    let _ = row("O-" + label, o, drive, 330, o_regulator())
    let _ = row("P-" + label, p, drive, 820, o_regulator())
  }
  let mut margin = 1000.0
  for
    (label, cold, paired) in [
      ("warm", false, false),
      ("cold", true, false),
      ("paired", true, true),
    ] {
    let lo = o_limit(-1, cold~, paired~)
    let hi = o_limit(1, cold~, paired~)
    if cold {
      let _ = row("O-" + label + "−", o, stress, 330, lo)
      let _ = row("O-" + label + "+", o, stress, 330, hi)
    }
    let lower = row("P-" + label + "−", p, stress, 820, lo)
    let upper = row("P-" + label + "+", p, stress, 820, hi)
    margin = margin.min(p_margin(lower, upper))
  }
  let corners : Array[Json] = []
  for mult in [0.99, 1.01] {
    let q = p.bulk_resistor(33, 33.0 * mult)
    for factor in [0.99, 1.01] {
      for clock in [2.0, 2.4, 2.8] {
        let pf = 820.0 * factor
        let lo = o_envelope(
          q,
          stress,
          pf,
          Some({ ..o_limit(-1, cold=true), pwm_mhz: clock, }),
          32,
        )
        let hi = o_envelope(
          q,
          stress,
          pf,
          Some({ ..o_limit(1, cold=true), pwm_mhz: clock, }),
          32,
        )
        corners.push({
          "rdm_mohm": 33.0 * mult,
          "cff_pf": pf,
          "pwm_mhz": clock,
          "low": lo,
          "high": hi,
          "margin_mv": p_margin(lo, hi),
        })
      }
    }
  }
  let scan : Array[Json] = []
  for ns in [500, 800, 1000, 1200, 1400, 1600, 2000] {
    for c in [50, 75, 100] {
      let drive = {
        ..stress,
        response_ns: ns.to_double(),
        retain: c.to_double() / 100,
      }
      let lo = o_envelope(p, drive, 820, Some(o_limit(-1, cold=true)), 32)
      let hi = o_envelope(p, drive, 820, Some(o_limit(1, cold=true)), 32)
      let band = p.band(drive, cff_pf=820, regulator=reg)
      let (low, _) = p.low_sweep(drive, 20, cff_pf=820, regulator=reg)
      let mv = p_margin(lo, hi)
      scan.push({
        "ns": ns,
        "percent": c,
        "low": lo,
        "high": hi,
        "margin_mv": mv,
        "band": band,
        "low_band": low,
      })
      if ns <= 1600 {
        margin = margin.min(mv)
      }
    }
  }
  let checks : Array[Json] = []
  for
    (id, q, drive) in [
      ("fast-step", p, d),
      ("cold-step", p, stress),
      ("slow-slew", p, { ..stress, rise_ns: 50, }),
      ("local-half", p_partial(p, true), { ..stress, retain: 1, }),
      ("bulk-half", p_partial(p, false), { ..stress, retain: 1, }),
      ("below-floor", p, { ..stress, retain: 0.35, }),
      ("excess-delay", p, { ..stress, response_ns: 2400, }),
      ("nominal-parasitics", p, { ..d, retain: 0.5, response_ns: 1600, }),
    ] {
    let lo = o_envelope(q, drive, 820, Some(o_limit(-1, cold=true)), 32)
    let hi = o_envelope(q, drive, 820, Some(o_limit(1, cold=true)), 32)
    checks.push({
      "id": id,
      "drive": drive,
      "low": lo,
      "high": hi,
      "margin_mv": p_margin(lo, hi),
    })
  }
  // Inductance, copper and ESR do not necessarily hit their limits
  // together. A nominal path can also worsen the unloading excursion.
  let mixed : Array[Json] = []
  for mask in 0..<16 {
    let drive = {
      ..stress,
      plane: if (mask & 1) == 0 {
        1
      } else {
        1.5
      },
      via: if (mask & 2) == 0 {
        1
      } else {
        1.5
      },
      esl: if (mask & 4) == 0 {
        1
      } else {
        1.5
      },
      esr: if (mask & 8) == 0 {
        1
      } else {
        0.5
      },
    }
    for paired in [false, true] {
      let lo = o_envelope(
        p,
        drive,
        820,
        Some(o_limit(-1, cold=true, paired~)),
        32,
      )
      let hi = o_envelope(
        p,
        drive,
        820,
        Some(o_limit(1, cold=true, paired~)),
        32,
      )
      mixed.push({
        "mask": mask,
        "paired": paired,
        "drive": drive,
        "low": lo,
        "high": hi,
        "margin_mv": p_margin(lo, hi),
      })
    }
  }
  let fine : Array[Json] = []
  for bias in [-1.0, 1] {
    for rate in [600, 1200, 2400] {
      let (_, f) = p.simulate(
        stress,
        cff_pf=820,
        rate~,
        regulator=Some(o_limit(bias, cold=true)),
      )
      fine.push({ "bias": bias, "rate": rate, "stats": f })
    }
  }
  let (low_o, zo) = o.low_sweep(d, 20, cff_pf=330, regulator=reg)
  let (low_p, zp) = p.low_sweep(d, 20, cff_pf=820, regulator=reg)
  let band_o = o.band(d, cff_pf=330, regulator=reg)
  let band_p = p.band(d, cff_pf=820, regulator=reg)
  guard current.overshoot_mv < prior.overshoot_mv &&
    current.ripple_mv < prior.ripple_mv &&
    band_p.peak_mohm < band_o.peak_mohm &&
    band_p.at_237_mohm < band_o.at_237_mohm else {
    fail("Unexpected P tradeoffs")
  }
  {
    "o": o,
    "p": p,
    "mesh": sheet,
    "before": a,
    "after": b,
    "drive": d,
    "reference_drive": d,
    "regulator": o_regulator(),
    "reference_pf": 330,
    "cff_pf": 820,
    "rdm_mohm": 33,
    "measured": false,
    "low_o": low_o,
    "low_p": low_p,
    "band_o": band_o,
    "band_p": band_p,
    "at_282_o": zo.milliohms[182],
    "at_282_p": zp.milliohms[182],
    "interior_peaks": zp.peaks.length(),
    "envelopes": rows,
    "delay_scan": scan,
    "corners": corners,
    "margin_mv": margin,
    "checks": checks,
    "mixed": mixed,
    "convergence": fine,
    "nominal_uf": 114,
    "vendor_max_uf": 47,
    "release": "HOLD",
    "z_o": o.sweep(d, 20, cff_pf=330, regulator=reg),
    "z_p": p.sweep(d, 20, cff_pf=820, regulator=reg),
  }
}

///|
fn p_partial(p : @power.Pdn, near_load : Bool) -> @power.Pdn {
  {
    ..p,
    branches: p.branches.map(b => {
      if b.id.has_prefix("C") && b.id.has_prefix("CF0") == near_load {
        { ..b, uf: b.uf * 0.5, }
      } else {
        b
      }
    }),
  }
}
