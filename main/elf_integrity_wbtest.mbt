///|
test "ELF reference and route geometry preserves every requested local path and marking" {
  let study = pcb_initial().receive_power(power_file()).desk.power
  let plane = study.plane()
  assert_eq(ps(plane, "layer"), "In1.Cu")
  assert_eq(pn(plane, "barrels"), 1025.0)
  assert_eq(study.plane_regions().length(), 1)
  assert_eq(ps(study.plane_regions()[0], "line"), "228192")
  assert_eq(pi_round3(pn(pa(pg(plane, "layers"))[1], "area")), "8094.895")
  let mut tracks = 0
  let mut total = 0.0
  let mut missing = 0.0
  let mut combos = 0
  let mut shared = 0
  for r in study.rails {
    let s = study.choose(ps(r, "net"))
    for t in s.rail_tracks() {
      tracks += 1
      total += pn(t, "length")
      missing += pn(t, "missing")
      assert_true(
        pn(t, "width") > 0 && pn(t, "missing") <= pn(t, "length") + 1.0e-8,
      )
      let mut sum = 0.0
      for gap in pa(pg(t, "gaps")) {
        let dx = pn(gap, "x") - pn(gap, "u")
        let dy = pn(gap, "y") - pn(gap, "v")
        sum += (dx * dx + dy * dy).sqrt()
      }
      assert_true((sum - pn(t, "missing")).abs() < 1.0e-9)
    }
    for site in s.sites() {
      let selected = s.select(r, site)
      let mut prior = 0.0
      for cap in selected.near_caps() {
        assert_true(!power_excluded(cap) && selected.pad_span(cap) >= prior)
        prior = selected.pad_span(cap)
        let test_loop = selected.choose("loop/" + ps(cap, "cap"))
        assert_eq(test_loop.site, site)
        assert_eq(test_loop.loop_source(false), ps(cap, "a"))
        assert_eq(test_loop.loop_source(true), ps(cap, "b"))
        for back in [true, false] {
          let (a, b) = test_loop.ends(back)
          if a == b {
            shared += 1
            continue
          }
          let route = test_loop.regions(back)
          assert_true(!route.is_empty(), msg=a + ">" + b)
          assert_eq(ps(route[0], "line"), ps(s.pad(a), "line"))
          assert_eq(ps(route[route.length() - 1], "line"), ps(s.pad(b), "line"))
          assert_true(route.all(t => ps(t, "net") == ps(s.pad(a), "net")))
        }
        combos += 1
      }
    }
  }
  assert_eq(tracks, 730)
  assert_eq(pi_round3(total), "1043.635")
  assert_eq(pi_round3(missing), "116.638")
  assert_eq(combos, 805)
  assert_true(shared > 0)
}

///|
test "P26 projection distinguishes path and rail scope, pins remain shared across views" {
  let study = elf_bench().desk.power
  assert_eq(
    study.projection_note(),
    "0.953 of 5.569 mm outside In1.Cu GND fill",
  )
  assert_eq(
    study.projection_note(all=true),
    "26.647 of 115.029 mm outside In1.Cu GND fill",
  )
  assert_eq(study.gaps().length(), 1)
  assert_eq(pi_round3(pn(study.gaps()[0], "u")), "96.871")
  assert_eq(study.choose("F.Cu").gaps().length(), 0)
  assert_eq(study.choose("In1.Cu").gaps().length(), 1)
  assert_eq(study.barrels().length(), 2)
  let scan = study.choose("rail-scan")
  assert_eq(scan.gaps().length(), 56)
  assert_eq(pa(pg(scan.overlay(), "gaps")).length(), 1)
  assert_eq(pa(pg(scan.overlay(), "barrels")).length(), 2)
  assert_true(pa(pg(study.overlay(), "gaps")).is_empty())
  let c = scan.choose("loop/C74")
  assert_eq(ps(c.near_caps()[0], "cap"), "C74")
  assert_eq(c.ends(false), ("C74:2", "P26:2"))
  assert_eq(c.ends(true), ("P26:6", "C74:1"))
  assert_eq(pg(c.overlay(), "local"), @json.to_json(["C74:2", "C74:1"]))
  assert_eq(c.choose("P26:2").bypass, "C74")
  assert_eq(c.choose("VCC_3V3").choose("loop/C142").bypass, "")
  assert_true(!c.choose("C75:2").scan)
}

///|
test "impedance follows the chosen load and capacitance edits across scope modes" {
  let model = elf_bench()
  let pickup = send_desk(
    send_desk(model, Field("scope-close", "")),
    Field("power", "loop/C74"),
  )
  let pi = send_desk(pickup, Field("scope-integrity", ""))
  let s = pi.desk.power
  let lab = s.scope.unwrap()
  assert_true(lab.integrity && lab.elf_rail)
  assert_eq(lab.part, "C74")
  assert_eq(pi_round3(lab.spans["C74"]), "23.924")
  let (z, _) = lab.sweeps(lab.trace.unwrap())
  assert_eq(scope_round(z.effective_uf), 167.4)
  assert_true((z.target.unwrap() - 454.54545).abs() < 0.001)
  let offset = send_desk(pi, Field("scope-frequency", "48"))
  let edit = send_desk(
    send_desk(offset, Field("scope-edit-retain", "60")),
    Field("scope-edit-spread", "0.2"),
  )
  assert_true(edit.desk.power.scope.unwrap().integrity_report(s) is None)
  let pending = send_desk(edit, Field("scope-run", ""))
  let p = pending.desk.power.scope.unwrap().values()
  let run = @power.simulate("rail", p)
  let solved = desk_reply(pending, {
    "command": "power-scope",
    "capture": @json.to_json(run),
  })
  let changed = solved.desk.power.scope.unwrap()
  let (trial, nominal) = changed.sweeps(run)
  assert_eq(changed.frequency, 48)
  assert_eq(scope_round(trial.effective_uf), 100.44)
  assert_eq(nominal.milliohms, z.milliohms)
  assert_true(trial.resonances["C74"] < z.resonances["C74"])
  assert_true(
    peak_to_peak(run, "Rail") != peak_to_peak(lab.trace.unwrap(), "Rail"),
  )
  let report = changed.integrity_report(s).unwrap()
  assert_eq(pg(report, "csv"), @json.null)
  assert_eq(ps(pg(report, "design"), "reference"), "In1.Cu")
  assert_true(pn(pg(pg(report, "simulation"), "sweep"), "target") > 450)
  let time = send_desk(solved, Field("scope-pi", "")).desk.power.scope.unwrap()
  assert_true(!time.integrity && time.trace == changed.trace)
  let invalid = send_desk(
    send_desk(solved, Field("scope-edit-retain", "101")),
    Field("scope-run", ""),
  )
  assert_true(
    !invalid.busy &&
    invalid.desk.power.scope.unwrap().error.contains("Retained"),
  )
}

///|
test "synthetic capture survives an aligned chain to rail transition without becoming bench evidence" {
  let chain = bench_fixture(mode="elf")
  let closed = send_desk(chain, Field("scope-close", ""))
  let pending = send_desk(closed, Field("scope-integrity", ""))
  let rail = pending.desk.power.scope.unwrap()
  let run = @power.simulate("rail", rail.values())
  let pi = desk_reply(pending, {
    "command": "power-scope",
    "capture": @json.to_json(run),
  })
  let s = pi.desk.power
  let lab = s.scope.unwrap()
  let report = lab.integrity_report(s).unwrap()
  assert_eq(ps(pg(report, "csv"), "declaration"), "synthetic")
  assert_true(s.scope_evidence().contains("Synthetic"))
  assert_true(
    (pn(pg(pg(report, "csv"), "transient"), "dip_mv") - 9.6).abs() < 1.0e-6,
  )
  assert_true(lab.integrity_report(s.choose("P26:4")) is None)
  assert_true(s.choose("P26:4").scope_evidence().contains("no CSV"))
  let unloaded = send_desk(pi, Field("scope-bench-toggle", "")).desk.power.scope.unwrap()
  assert_true(!unloaded.integrity && unloaded.bench.open)
}

///|
test "all 33 rail models exclude DNP, do not assume unknown voltages and distinguish zero bypass" {
  let study = pcb_initial().receive_power(power_file()).desk.power
  let mut assumed = 0
  let mut empty = 0
  for row in study.rails {
    let s = study.choose(ps(row, "net"))
    let lab = ScopeDesk::new("rail", s)
    assert_true(
      lab.elf_rail && !lab.spans.contains("C142") && !lab.spans.contains("C143"),
    )
    if lab.parts[0].value == 0 {
      assert_true(
        (Ok(lab.values()) catch { e => Err(e) }) is Err(@power.Invalid(_)),
      )
      assumed += 1
    } else {
      let p = lab.values()
      let z = @power.rail_impedance(p, p["budget"], p["pulse"] - p["base"])
      assert_eq(z.resonances.length(), lab.spans.length())
      if z.effective_uf == 0 {
        empty += 1
      }
    }
  }
  assert_true(assumed > 0 && empty > 0)
}

///|
test "tolerance and lowest rated parts follow all 96 included markings, with no DC-bias estimate" {
  let study = pcb_initial().receive_power(power_file()).desk.power
  let mut count = 0
  for row in study.rails {
    let s = study.choose(ps(row, "net"))
    let parts = s.sites().filter(c => ps(c, "cap") != "" && !power_excluded(c))
    if parts.is_empty() {
      assert_true(s.bank() is None)
      continue
    }
    let bank = s.bank().unwrap()
    assert_eq(bank.markings.length(), parts.length())
    count += bank.markings.length()
    let nominal = @string.parse_double(power_cap_total(parts))
    assert_true(bank.low_uf < nominal && nominal < bank.high_uf)
  }
  assert_eq(count, 96)
  let primary = study.choose("VCC12V_DCIN").bank().unwrap()
  assert_eq(primary.limiting_parts, ["C9"])
  assert_eq(primary.lowest_rating_v, 16.0)
  assert_eq(pi_round3(primary.low_uf), "36.59")
  assert_eq(pi_round3(primary.high_uf), "49.61")
  let bridge = study.choose("DEBUG_5V").bank().unwrap()
  assert_eq(bridge.lowest_rating_v, 6.3)
  assert_eq(bridge.limiting_parts, ["C27", "C26"])
}

///|
test "declaration, alignment and capture hash remain distinct from a simulated impedance on report export" {
  let ready = elf_bench()
  let raw = desk_reply(ready, {
    "command": "wave-open",
    "name": "unverified.csv",
    "generated": false,
    "columns": ["Time(us)", "CH1(V)"],
    "count": 10801,
    "sha256": "fake-hash",
  })
  let w = bench_fixture().desk.power.scope.unwrap().bench.window.unwrap()
  let aligned = desk_reply(raw, {
    "command": "wave-align",
    "window": @json.to_json(w),
    "sha256": "fake-hash",
  })
  assert_eq(aligned.desk.power.scope_evidence(), "Unverified CSV")
  let declared = send_desk(aligned, Field("scope-bench-origin", "bench")).desk.power
  assert_eq(declared.scope_evidence(), "Bench CSV · user supplied")
  let lab = declared.scope.unwrap()
  let report = lab.integrity_report(declared).unwrap()
  assert_eq(ps(pg(pg(report, "csv"), "file"), "sha256"), "fake-hash")
  assert_eq(ps(pg(report, "csv"), "declaration"), "bench")
  assert_eq(ps(pg(report, "simulation"), "stimulus"), "model")
  assert_eq(pg(pg(report, "csv"), "sweep"), @json.null)
  let partial = {
    ..lab,
    bench: { ..lab.bench, window: Some({ ..w, largest_gap_us: 2, }), },
  }
  assert_eq(
    pg(pg(partial.integrity_report(declared).unwrap(), "csv"), "transient"),
    @json.null,
  )
}
