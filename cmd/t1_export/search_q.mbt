///|
/// Removing the two via antipads changes the refilled section even
/// though the zone boundary and the FPGA fanout stay in place.
fn search_q(dir : String) -> Unit raise {
  let prefix = dir + "/T1-Q."
  let r = k_router(i_baseline(prefix))
  let q = q_model(r, l_sheet(r, prefix, 100))
  let rows : Array[Json] = []
  let mut selected = -1
  let mut best = -1000.0
  for pf in [0.0, 10, 68, 150, 330, 470, 680, 820, 990] {
    let mut pm = 180.0
    let mut margin = 1000.0
    let mut single = true
    for mask in 0..<16 {
      let d = q_mixed(mask)
      let b = q.band(d, cff_pf=pf, regulator=Some(q_limit(0)))
      pm = pm.min(b.margin_deg)
      single = single && b.crossings == 1
      if mask == 6 || mask == 11 || mask == 14 || mask == 15 {
        let lo = o_envelope(q, d, pf, Some(q_limit(-1)), 4)
        let hi = o_envelope(q, d, pf, Some(q_limit(1)), 4)
        margin = margin.min(p_margin(lo, hi))
      }
    }
    let eligible = margin > 0 && single && pm >= 45
    if eligible && margin > best {
      selected = rows.length()
      best = margin
    }
    rows.push({
      "pf": pf,
      "min_pm": (pm * 1000).round() / 1000,
      "margin_mv": (margin * 1000).round() / 1000,
      "single": single,
      "eligible": eligible,
    })
  }
  guard selected >= 0 && rows[selected] is { "pf": 680, .. } else {
    fail("Review Q compensation choice")
  }
  let result : Json = {
    "baseline": "P",
    "selected": selected,
    "runs": rows,
    "masks": [6, 11, 14, 15],
    "phases": 4,
    "source": q_limit(0),
  }
  @fs.write_string_to_file(
    dir + "/T1-Q.search.json",
    result.stringify(indent=2) + "\n",
  )
}

///|
fn q_review(base : String, prefix : String) -> Json raise {
  let old = k_router(i_baseline(base))
  let fresh = k_router(i_baseline(prefix))
  let sheet = l_sheet(fresh, prefix, 100)
  let p = p_model(old, l_sheet(old, base, 100))
  let q = q_model(fresh, sheet)
  guard @json.parse(@fs.read_file_to_string(base + "compare.json"))
    is { "pdn": { "p": data, .. }, .. } &&
    p == @json.from_json(data) &&
    q.branches.filter(b => {
      b.id.has_prefix("C") || b.id.has_prefix("U22.") || b.id == "LP0"
    }) ==
    q_source(p).branches.filter(b => {
      b.id.has_prefix("C") || b.id.has_prefix("U22.") || b.id == "LP0"
    }) else {
    fail("Check Q extracted mounted branches")
  }
  let d = p_drive()
  let stress = p_stress()
  let reg = Some(q_limit(0))
  let prev = Some(o_regulator())
  let (_, before) = p.simulate(d, cff_pf=820, regulator=prev)
  let (_, after) = q.simulate(d, cff_pf=680, regulator=reg)
  let rows : Array[Json] = []
  fn row(
    id : String,
    model : @power.Pdn,
    drive : @power.PdnDrive,
    pf : Double,
    regulator : @power.PdnRegulator?,
  ) -> Unit raise {
    let e = o_envelope(model, drive, pf, regulator, 32)
    let (low, z) = model.low_sweep(drive, 20, cff_pf=pf, regulator~)
    rows.push({
      "id": id,
      "stats": e,
      "drive": drive,
      "regulator": regulator.unwrap(),
      "cff_pf": pf,
      "low": low,
      "band": model.band(drive, cff_pf=pf, regulator~),
      "interior_peaks": z.peaks.length(),
      "at_282": z.milliohms[182],
      "ripple20_mv": model.pwm_ripple_mv(drive, regulator.unwrap(), pf),
      "in_window": e.minimum_v >= 0.98 && e.maximum_v <= 1.05,
    })
  }
  for
    (label, drive, sign) in [
      ("", d, 0.0),
      ("-half", { ..d, retain: 0.5, }, 0),
      ("-cold−", stress, -1),
      ("-cold+", stress, 1),
      ("-mixed+", q_mixed(6), 1),
    ] {
    row("P" + label, p, drive, 820, Some(o_limit(sign, cold=true)))
    row("Q" + label, q, drive, 680, Some(q_limit(sign)))
  }
  let mut margin = 1000.0
  let mut pm = 180.0
  let mixed : Array[Json] = []
  for mask in 0..<16 {
    let drive = q_mixed(mask)
    for clock in [2.025, 2.25, 2.475] {
      let lo = o_envelope(q, drive, 680, Some(q_limit(-1, clock~)), 32)
      let hi = o_envelope(q, drive, 680, Some(q_limit(1, clock~)), 32)
      let m = p_margin(lo, hi)
      let band = q.band(drive, cff_pf=680, regulator=reg)
      margin = margin.min(m)
      pm = pm.min(band.margin_deg)
      mixed.push({
        "mask": mask,
        "clock": clock,
        "drive": drive,
        "low": lo,
        "high": hi,
        "band": band,
        "margin_mv": m,
      })
    }
  }
  let checks : Array[Json] = []
  for
    (id, net, drive) in [
      ("recovery-2us", { ..q, restoration_us: Some(2), }, stress),
      ("recovery-8us", { ..q, restoration_us: Some(8), }, stress),
      ("slope-2m", { ..q, load_mohm: Some(2), }, stress),
      ("slope-4m", { ..q, load_mohm: Some(4), }, stress),
      ("legacy-12m", { ..q, load_mohm: None, restoration_us: None, }, stress),
      ("L-min", { ..q, lp_uh: 0.8, }, stress),
      ("L-max", { ..q, lp_uh: 1.2, }, stress),
      ("delay-2000", q, { ..stress, response_ns: 2000, }),
      ("35%", q, { ..stress, retain: 0.35, }),
      ("75%", q, { ..stress, retain: 0.75, }),
      ("100%", q, { ..stress, retain: 1, }),
    ] {
    let lo = o_envelope(net, drive, 680, Some(q_limit(-1)), 32)
    let hi = o_envelope(net, drive, 680, Some(q_limit(1)), 32)
    checks.push({
      "id": id,
      "drive": drive,
      "low": lo,
      "high": hi,
      "margin_mv": p_margin(lo, hi),
      "band": net.band(drive, cff_pf=680, regulator=reg),
    })
  }
  let corners : Array[Json] = []
  for mask in [6, 11, 14, 15] {
    for factor in [0.99, 1.01] {
      for r in [32.67, 33.33] {
        let net = q.bulk_resistor(33, r)
        let drive = q_mixed(mask)
        let pf = 680.0 * factor
        let lo = o_envelope(net, drive, pf, Some(q_limit(-1)), 8)
        let hi = o_envelope(net, drive, pf, Some(q_limit(1)), 8)
        corners.push({
          "mask": mask,
          "rdm_mohm": r,
          "cff_pf": pf,
          "margin_mv": p_margin(lo, hi),
          "low": lo,
          "high": hi,
          "band": net.band(drive, cff_pf=pf, regulator=reg),
        })
      }
    }
  }
  let starts : Array[@power.BuckStart] = []
  for
    (total, near) in [
      (37.9, 16.0),
      (75.8, 32.0),
      (113.9, 47.0),
      (114.0, 47.0),
      (136.8, 56.4),
    ] {
    for
      (delay, ramp, pg) in [
        (135.0, 800.0, 0.92),
        (200.0, 1300.0, 0.95),
        (520.0, 1800.0, 0.98),
      ] {
      for sign in [-1.0, 1] {
        starts.push(
          @power.buck_start(
            total,
            near,
            1.4,
            0.8,
            q_limit(sign, clock=2.025),
            delay_us=delay,
            ramp_us=ramp,
            pg~,
            vin=5.25,
          ),
        )
      }
    }
  }
  let convergence : Array[Json] = []
  for (mask, sign) in [(11, -1.0), (6, 1.0)] {
    for rate in [600, 1200, 2400] {
      let (_, stats) = q.simulate(
        q_mixed(mask),
        regulator=Some(q_limit(sign)),
        cff_pf=680,
        rate~,
      )
      convergence.push({
        "mask": mask,
        "sign": sign,
        "rate": rate,
        "stats": stats,
      })
    }
  }
  let (low_p, zp) = p.low_sweep(d, 20, cff_pf=820, regulator=prev)
  let (low_q, zq) = q.low_sweep(d, 20, cff_pf=680, regulator=reg)
  {
    "p": p,
    "q": q,
    "before": before,
    "after": after,
    "mesh": sheet,
    "drive": d,
    "reference_drive": d,
    "regulator": reg.unwrap(),
    "prior_regulator": prev.unwrap(),
    "reference_pf": 820,
    "cff_pf": 680,
    "rdm_mohm": 33,
    "measured": false,
    "low_p": low_p,
    "low_q": low_q,
    "band_p": p.band(d, cff_pf=820, regulator=prev),
    "band_q": q.band(d, cff_pf=680, regulator=reg),
    "at_282_p": zp.milliohms[182],
    "at_282_q": zq.milliohms[182],
    "interior_peaks": zq.peaks.length(),
    "envelopes": rows,
    "cold": mixed,
    "margin_mv": margin,
    "phase_min": pm,
    "checks": checks,
    "corners": corners,
    "convergence": convergence,
    "startup": starts,
    "nominal_uf": 113.9,
    "vendor_max_uf": 200,
    "release": "HOLD",
  }
}
