///|
fn search_m(dir : String) -> Unit raise {
  let base = "public/t1-l/T1-L."
  let l = i_baseline(base)
  guard @json.parse(@fs.read_file_to_string(base + "compare.json"))
    is { "pdn": { "mesh": raw, .. }, .. } else {
    fail("Missing L mesh")
  }
  let mesh : @opt.Sheet = @json.from_json(raw)
  let drive = { ..@power.pdn_default(), high: 1.4, }
  let runs : Array[Json] = []
  let mut selected = -1
  let mut best = 100.0
  for bank in 0..<=6 {
    for small in [false, true] {
      let r = m_option(l, bank, small)
      let model = l_model(r, mesh)
      let caps = r.parts.filter(p => {
        p.id == "CP01" || p.id == "CFB0" || p.id.has_prefix("CF0")
      })
      let nominal = caps.fold(init=0.0, fn(s, p) {
        s +
        (match p.value {
          "22u" => 22.0
          "10u" => 10.0
          "4.7u" => 4.7
          "2.2u" => 2.2
          "1u" => 1.0
          "470n" => 0.47
          "100n" => 0.1
          _ => abort("Unknown bypass")
        })
      })
      for cff_pf in [0.0, 22.0, 33.0, 47.0, 68.0] {
        let band = model.band(drive, cff_pf~)
        let (_, stats) = model.simulate(drive, cff_pf~)
        let eligible = nominal <= 47 &&
          band.crossings == 1 &&
          band.margin_deg >= 60 &&
          band.peak_mohm <= 20 &&
          stats.overshoot_mv <= 10 &&
          stats.ripple_mv <= 2.38
        let score = 0.30 * band.peak_mohm / 20 +
          0.15 * band.worst_10m / 20 +
          0.25 * stats.overshoot_mv / 10 +
          0.20 * stats.dip_mv / 20 +
          0.10 * stats.ripple_mv / 2.38
        if eligible && score < best {
          best = score
          selected = runs.length()
        }
        runs.push({
          "bank": bank,
          "caps": caps.map(p => p.id + "=" + p.value),
          "lp_uh": model.lp_uh,
          "cff_pf": cff_pf,
          "nominal_uf": nominal,
          "stats": stats,
          "band": band,
          "score": score,
          "eligible": eligible,
        })
      }
    }
  }
  let result : Json = {
    "baseline": "L",
    "drive": drive,
    "runs": runs,
    "selected": selected,
  }
  @fs.write_string_to_file(
    dir + "/T1-M.search.json",
    result.stringify(indent=2) + "\n",
  )
  guard selected >= 0 &&
    runs[selected] is { "bank": 3, "lp_uh": 1, "cff_pf": 47, .. } else {
    fail("Re-evaluate M population")
  }
}

///|
fn m_review(base : String, prefix : String) -> Json raise {
  let l = k_router(i_baseline(base))
  let m = k_router(i_baseline(prefix))
  let fine = l_sheet(m, prefix, 100)
  let prior = l_sheet(l, base, 100)
  let before = l_model(l, prior)
  let after = l_model(m, fine)
  let drive = { ..@power.pdn_default(), high: 1.4, }
  guard l_cap(m, "CFF0").value == "47p" &&
    l_cap(m, "RP00").value == "20000R" &&
    l_cap(m, "RP01").value == "30000R" else {
    fail("Review divider")
  }
  let cff_pf = 47.0
  let (_, a) = before.simulate(drive)
  let (_, b) = after.simulate(drive, cff_pf~)
  let band_l = before.band(drive)
  let band_m = after.band(drive, cff_pf~)
  let trials : Array[Json] = []
  fn add(
    id : String,
    d : @power.PdnDrive,
    rate : Int32,
    pf : Double,
    model : @power.Pdn,
  ) -> Unit raise {
    let (_, x) = before.simulate(d, rate~)
    let (_, y) = model.simulate(d, rate~, cff_pf=pf)
    trials.push({
      "id": id,
      "drive": d,
      "rate": rate,
      "cff_pf": pf,
      "lp_uh": model.lp_uh,
      "before": x,
      "after": y,
      "band_l": before.band(d),
      "band_m": model.band(d, cff_pf=pf),
    })
  }
  add("nominal", @power.pdn_default(), 600, cff_pf, after)
  add("half-step", drive, 1200, cff_pf, after)
  add("quarter-step", drive, 2400, cff_pf, after)
  add("no-pwm", { ..drive, ripple: false, }, 600, cff_pf, after)
  add("no-step", { ..drive, idle: drive.high, }, 600, cff_pf, after)
  add("no-cff", drive, 600, 0, after)
  add("old-lp", drive, 600, cff_pf, { ..after, lp_uh: 2.2, })
  add("old-bank", drive, 600, cff_pf, { ..before, lp_uh: 1, })
  add("cff-minus-5", drive, 600, cff_pf * 0.95, after)
  add("cff-plus-5", drive, 600, cff_pf * 1.05, after)
  for i in 1..<8 {
    add(
      "phase-\{i}",
      { ..drive, phase: i.to_double() / 8, },
      600,
      cff_pf,
      after,
    )
  }
  add("fast", { ..drive, rise_ns: 20, }, 1200, cff_pf, after)
  add("slow", { ..drive, rise_ns: 500, }, 600, cff_pf, after)
  add("low-c", { ..drive, retain: 0.75, }, 600, cff_pf, after)
  add("high-c", { ..drive, retain: 1.2, }, 600, cff_pf, after)
  add(
    "lossy",
    { ..drive, esr: 2, esl: 1.5, via: 1.5, plane: 1.5, },
    600,
    cff_pf,
    after,
  )
  add(
    "low-loss",
    { ..drive, esr: 0.5, esl: 0.75, via: 0.75, plane: 0.75, },
    600,
    cff_pf,
    after,
  )
  add("slow-loop", { ..drive, response_ns: 1600, }, 600, cff_pf, after)
  add("fast-loop", { ..drive, response_ns: 400, }, 600, cff_pf, after)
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
    cff_pf,
    after,
  )
  guard band_m.peak_mohm < 20 &&
    band_m.at_237_mohm < band_l.at_237_mohm / 10 &&
    a.dip_mv > b.dip_mv &&
    b.overshoot_mv < 10 &&
    b.ripple_mv < a.ripple_mv else {
    fail("Review M impedance and heavy load")
  }
  {
    "mesh": fine,
    "mesh_l": prior,
    "drive": drive,
    "l": before,
    "m": after,
    "before": a,
    "after": b,
    "measured": false,
    "cff_pf": cff_pf,
    "band_l": band_l,
    "band_m": band_m,
    "sensitivity": trials,
    "z_l": before.sweep(drive, 20),
    "z_m": after.sweep(drive, 20, cff_pf~),
  }
}
