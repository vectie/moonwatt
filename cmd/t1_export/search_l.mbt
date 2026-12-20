///|
fn search_l(dir : String) -> Unit raise {
  let base = "public/t1-k/T1-K."
  let k = i_baseline(base)
  let mesh = l_sheet(k_router(k), base, 150)
  let drive = @power.pdn_default()
  let rows : Array[Json] = []
  let (_, ref_stats) = l_model(k_router(k), mesh).simulate(drive)
  let mut best = 100.0
  let mut selected = -1
  for wide in [false, true] {
    for bulk in [false, true] {
      for
        bank in [
          "", "470n", "1u", "CF00", "CF01", "CF02", "CF03", "CF04", "CF05", "CF06",
        ] {
        for lp in [false, true] {
          let r = l_trial(k, wide, bulk, bank, lp)
          let model = l_model(r, mesh)
          let (_, stats) = model.simulate(drive)
          let nominal = (if bulk { 44.0 } else { 32.0 }) +
            (match bank {
              "" => 1.81
              "470n" => 3.29
              "1u" => 7.0
              _ => 2.92
            })
          let eligible = lp && bulk && nominal <= 47
          let score = stats.dip_mv / ref_stats.dip_mv * 0.5 +
            stats.overshoot_mv / ref_stats.overshoot_mv * 0.25 +
            stats.ripple_mv / ref_stats.ripple_mv * 0.25
          if eligible && score < best {
            best = score
            selected = rows.length()
          }
          rows.push({
            "wide": wide,
            "bulk": bulk,
            "bank": bank,
            "lp": lp,
            "stats": stats,
            "nominal_uf": nominal,
            "eligible": eligible,
            "score": score,
          })
        }
      }
    }
  }
  guard rows[selected]
    is { "wide": true, "bulk": true, "bank": "CF04", "lp": true, .. } else {
    fail("Re-evaluate FP10 candidate")
  }
  let result : Json = {
    "baseline": "K",
    "mesh": mesh,
    "drive": drive,
    "runs": rows,
    "selected": selected,
  }
  @fs.write_string_to_file(
    dir + "/T1-L.search.json",
    result.stringify(indent=2) + "\n",
  )
}

///|
fn l_review(base : String, prefix : String) -> Json raise {
  let k = k_router(i_baseline(base))
  let l = k_router(i_baseline(prefix))
  let mesh = l_sheet(l, prefix, 150)
  let k_mesh = l_sheet(k, base, 150)
  let k_fine = l_sheet(k, base, 100)
  let fine = l_sheet(l, prefix, 100)
  let before = l_model(k, k_fine)
  let after = l_model(l, fine)
  let drive = @power.pdn_default()
  let (_, a) = before.simulate(drive)
  let (_, b) = after.simulate(drive)
  let trials : Array[Json] = []
  fn add(
    name : String,
    d : @power.PdnDrive,
    old : @power.Pdn,
    next : @power.Pdn,
    rate : Int32,
  ) -> Unit raise {
    let (_, x) = old.simulate(d, rate~)
    let (_, y) = next.simulate(d, rate~)
    trials.push({
      "id": name,
      "drive": d,
      "rate": rate,
      "before": x,
      "after": y,
    })
  }
  add("150um", drive, l_model(k, k_mesh), l_model(l, mesh), 600)
  add("half-step", drive, before, after, 1200)
  add("quarter-step", drive, before, after, 2400)
  add("no-pwm", { ..drive, ripple: false, }, before, after, 600)
  add("no-step", { ..drive, idle: drive.high, }, before, after, 600)
  for n in 1..<8 {
    add(
      "phase-\{n}",
      { ..drive, phase: n.to_double() / 8, },
      before,
      after,
      600,
    )
  }
  add("fast", { ..drive, rise_ns: 20, }, before, after, 1200)
  add("slow", { ..drive, rise_ns: 500, }, before, after, 600)
  add("deep", { ..drive, high: 1.4, }, before, after, 600)
  add("low-c", { ..drive, retain: 0.75, }, before, after, 600)
  add(
    "lossy",
    { ..drive, esr: 2.0, esl: 1.5, via: 1.5, plane: 1.5, },
    before,
    after,
    600,
  )
  add(
    "low-loss",
    { ..drive, esr: 0.5, esl: 0.75, via: 0.75, plane: 0.75, },
    before,
    after,
    600,
  )
  add("slow-loop", { ..drive, response_ns: 1600, }, before, after, 600)
  add("fast-loop", { ..drive, response_ns: 400, }, before, after, 600)
  guard a.dip_mv > b.dip_mv && a.ripple_mv > b.ripple_mv else {
    fail("Review power regression")
  }
  {
    "mesh": fine,
    "mesh_k": k_fine,
    "drive": drive,
    "k": before,
    "l": after,
    "before": a,
    "after": b,
    "measured": false,
    "sensitivity": trials,
    "z_k": before.sweep(drive, 20),
    "z_l": after.sweep(drive, 20),
  }
}
