///|
fn microseconds() -> @power.WaveMap {
  {
    time: 0,
    voltage: 1,
    current: -1,
    us_per_unit: 1,
    volts_per_unit: 1,
    amps_per_unit: 1,
    trigger_us: 0,
  }
}

///|
test "BOM, quoted fields, SI units, signed scientific samples and relative trigger" {
  let table = @power.read_wave(
    "\u{FEFF}\"Time\",\"CH1\",\"CH2\"\r\ns,mV,V\r\n-1.0E-6,+5E3,0.01\r\n0,4999,0.03\r\n1e-6,4998,0.05\r\n",
  )
  assert_eq(table.columns, ["Time (s)", "CH1 (mV)", "CH2 (V)"])
  let w = table.align(
    {
      ..microseconds(),
      current: 2,
      us_per_unit: 1000000,
      volts_per_unit: 0.001,
      amps_per_unit: 2,
    },
    40,
  )
  assert_eq(w.offset, 2340)
  assert_eq(w.voltage.length(), 121)
  assert_true((w.voltage[30] - 4.9995).abs() < 1.0e-9)
  assert_true((w.current[90] - 0.08).abs() < 1.0e-9)
  assert_true((w.mean_watts.unwrap() - 0.29992).abs() < 1.0e-9)
  assert_true((w.joules.unwrap() - 0.29992 * 2.0e-6).abs() < 1.0e-12)
}

///|
test "RIGOL sample-index layout honors negative start time and increment" {
  let t = @power.read_wave(
    "X,CH1,Start,Increment\nSecond,Volt,-0.000001,0.000001\n0,3.3,,\n1,3.25,,\n2,3.28,,",
  )
  assert_eq(t.columns, ["X (Second)", "CH1 (Volt)"])
  let w = t.align({ ..microseconds(), us_per_unit: 1.0e6, }, 40)
  assert_eq(w.offset, 2340)
  assert_eq(w.voltage[60], 3.25)
  assert_eq(w.mean_watts, None)
  assert_eq(w.current.length(), 0)
}

///|
test "nonuniform time bases, cropped ranges and changing the trigger never synthesize missing tails" {
  for sep in ["\t", ",", ";"] {
    let t = @power.read_wave(
      "Time(us),V\n5,3\n6,4\n8,5\n11,2".replace_all(old=",", new=sep),
    )
    let w = t.align({ ..microseconds(), trigger_us: 5, }, 40)
    assert_eq(w.offset, 2400)
    assert_eq(w.voltage[120], 4.5)
    assert_eq(w.voltage.length(), 361)
    assert_eq(w.largest_gap_us, 3.0)
    assert_eq(w.raw_min, 2.0)
    assert_eq(w.raw_max, 5.0)
    assert_eq(w.raw_mean, 3.5)
    assert_true(
      t.align({ ..microseconds(), trigger_us: 60, }, 40).voltage.is_empty(),
    )
    assert_eq(t.align({ ..microseconds(), trigger_us: 8, }, 1).offset, 0)
  }
}

///|
test "a slow startup is available as a whole-record overview without an invented transient" {
  let b = StringBuilder()
  b.write_string("Time(s),CH1(V)\n")
  for k in 0..<3000 {
    b.write_string("\{k.to_double()/1000},\{if k==1501 {9} else {5}}\n")
  }
  let t = @power.read_wave(b.to_string())
  let w = t.align({ ..microseconds(), us_per_unit: 1.0e6, }, 40)
  assert_true(w.voltage.is_empty())
  assert_true(w.overview.length() <= 1000 && w.overview.any(p => p.1 == 9))
  assert_eq(w.raw_max, 9.0)
}

///|
test "skip metadata and recognize synthetic simulations separately from imported numeric rows" {
  let generated = @power.read_wave(
    "# MoonWatt synthetic example\nTime(s),CH1(V)\n0,1\n1,2\n2,3",
  )
  assert_true(generated.generated)
  assert_true(
    @power.read_wave("simulation_us,Rail (V)\n0,1\n1,2\n2,3").generated,
  )
  assert_true(!@power.read_wave("0,5\n1,4\n2,3").generated)
}

///|
test "malformed CSVs and incoherent axis mappings fail visibly" {
  for
    input in [
      "", "A,B", "0,1", "t,y\n0,1\n1,2\n2,nan", "t,y\n0,1\n1,Inf\n2,3", "t,y\n0,1\n1,\n2,3",
      "time,v\n0,1\n1,2\n2,3,4", "X,CH1,Start,Increment\nSecond,Volt,0,0\n0,1\n1,2\n2,3",
    ] {
    assert_true(
      (Ok(@power.read_wave(input)) catch { e => Err(e) })
      is Err(@power.Invalid(_)),
      msg=input,
    )
  }
  let m = microseconds()
  for raw in ["0,1\n1,2\n1,3", "1,1\n0,2\n2,3"] {
    let t = @power.read_wave(raw)
    assert_true(
      (Ok(t.align(m, 40)) catch { e => Err(e) }) is Err(@power.Invalid(_)),
    )
  }
  let good = @power.read_wave("0,5\n1,4\n2,3")
  for
    mapping in [
      { ..m, time: 1, },
      { ..m, current: 1, },
      { ..m, current: 2, },
      { ..m, us_per_unit: 0, },
      { ..m, volts_per_unit: 0, },
      { ..m, amps_per_unit: -1, },
    ] {
    assert_true(
      (Ok(good.align(mapping, 40)) catch { e => Err(e) })
      is Err(@power.Invalid(_)),
    )
  }
}

///|
test "RMSE compares exactly the overlap" {
  assert_eq(@power.waveform_rmse([99, 0, 4, 99], [1, 3], 1), Some(1.0))
  assert_eq(@power.waveform_rmse([1, 3], [1, 3], 1), None)
  assert_eq(@power.waveform_rmse([1, 3], [], 0), None)
}

///|
fn calibrated_input() -> @power.WaveWindow raise {
  let p = example_rail()
  p["drive"] = 3.31
  p["rf"] = 72
  p["rr"] = 18
  p["shunt/C"] = 22
  let trace = @power.simulate("rail", p)
  {
    offset: 0,
    voltage: trace.signals["Rail"],
    current: trace.signals["Load"],
    first_us: -40,
    last_us: 140,
    largest_gap_us: 0.1,
    raw_min: 0,
    raw_max: 0,
    raw_mean: 0,
    mean_watts: None,
    joules: None,
    overview: [],
  }
}

///|
test "calibration recovers a known aggregate loop, preserves the assumed split and leaves the inputs intact" {
  let w = calibrated_input()
  let p = example_rail()
  p["shunt/C"] = 22
  let fit = @power.fit_rail(p, w)
  assert_true((fit.fit.drive - 3.31).abs() < 1.0e-6)
  assert_true(
    (fit.fit.rf - 60).abs() < 0.001 && (fit.fit.rr - 30).abs() < 0.001,
  )
  assert_eq(p["rf"], 40.0)
  assert_true(fit.fit.after < 1.0e-6 && fit.fit.check_after < 1.0e-6)
  assert_true(
    fit.fit.before > fit.fit.after && fit.fit.check_before > fit.fit.check_after,
  )
  assert_eq(fit.baseline.signals["Load"], w.current)
  assert_eq(fit.candidate.signals["Load"], w.current)
}

///|
test "unseen release behavior cannot improve the estimated parameters" {
  let w = calibrated_input()
  let p = example_rail()
  let a = @power.fit_rail(p, w).fit
  let perturbed = w.voltage.copy()
  for i in 7200..<10801 {
    perturbed[i] += 0.3
  }
  let b = @power.fit_rail(p, { ..w, voltage: perturbed, }).fit
  assert_eq(a.drive, b.drive)
  assert_eq(a.rf, b.rf)
  assert_eq(a.after, b.after)
  assert_true(b.check_after > 0.29)
}

///|
test "refuse non-identifiable fits and measurements of the wrong branch" {
  let w = calibrated_input()
  let p = example_rail()
  for
    data in [
      { ..w, current: [], },
      { ..w, offset: 20, },
      { ..w, largest_gap_us: 2, },
      { ..w, current: w.current.map(i => -i), },
      { ..w, current: w.current.map(_ => 0.1), },
      { ..w, voltage: w.voltage.map(_ => 3.3), },
      { ..w, voltage: w.voltage.map(v => v + 5), },
      { ..w, voltage: w.voltage.map(v => 6.6 - v), },
    ] {
    assert_true(
      (Ok(@power.fit_rail(p, data)) catch { e => Err(e) })
      is Err(@power.Invalid(_)),
    )
  }
  p["start"] = 5
  assert_true(
    (Ok(@power.fit_rail(p, w)) catch { e => Err(e) }) is Err(@power.Invalid(_)),
  )
}

///|
test "allow manufacturer metadata and arbitrary column order with a manual mapping" {
  let t = @power.read_wave(
    "Model,DHO804\nTimebase,0.00002\nFirmware,v1\nCH2(A),Time(s),CH1(V)\n0.02,-1e-6,5\n0.03,0,4.9\n0.1,1e-6,4.85",
  )
  let w = t.align(
    { ..microseconds(), time: 1, voltage: 2, current: 0, us_per_unit: 1.0e6, },
    40,
  )
  assert_eq(w.voltage[60], 4.9)
  assert_eq(w.current[60], 0.03)
  assert_eq(w.offset, 2340)
}

///|
test "unstable plateaus and a missing release do not produce a calibration" {
  let w = calibrated_input()
  let held = w.current.copy()
  for i in 7200..<10801 {
    held[i] = held[6000]
  }
  let cycling = w.current.copy()
  for i in 4800..<6300 {
    cycling[i] += if i % 2 == 0 { 0.2 } else { -0.2 }
  }
  for current in [held, cycling] {
    assert_true(
      (Ok(@power.fit_rail(example_rail(), { ..w, current, })) catch {
        e => Err(e)
      })
      is Err(@power.Invalid(_)),
    )
  }
}

///|
test "whole record energy uses time intervals, not sample density" {
  let data = @power.read_wave("Time(us),V,I\n0,5,0\n1,5,1\n10,5,1")
  let w = data.align({ ..microseconds(), current: 2, }, 40)
  assert_true((w.mean_watts.unwrap() - 4.75).abs() < 1.0e-9)
  assert_true((w.joules.unwrap() - 0.0000475).abs() < 1.0e-12)
}

///|
test "blind validation uses only current and cannot learn from the second voltage" {
  let w = calibrated_input()
  let p = example_rail()
  let blind = @power.replay_current(p, w)
  let other = @power.replay_current(p, {
    ..w,
    voltage: w.voltage.map(_ => 1.0),
  })
  assert_eq(other.signals["Load"], w.current)
  assert_eq(blind.signals["Rail"], other.signals["Rail"])
  assert_true(
    (Ok(@power.replay_current(p, { ..w, current: [], })) catch { e => Err(e) })
    is Err(@power.Invalid(_)),
  )
}
