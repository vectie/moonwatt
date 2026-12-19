///|
test "stack estimate at manufactured width endpoints and launch" {
  let z = @t1.usb_ohms(160, 240, 99.4, 4.2).unwrap()
  assert_true(z > 90 && z < 91)
  assert_true(@t1.usb_ohms(160, 240, 88.9, 4.2).unwrap() < z)
  assert_true(@t1.usb_ohms(160, 1840, 99.4, 4.2).unwrap() > z)
  assert_true(@t1.usb_ohms(200, 240, 99.4, 4.2).unwrap() < z)
  assert_true(@t1.usb_ohms(0, 0, 99.4, 4.2) is None)
  assert_true(@t1.usb_ohms(160, 240, 0, 4.2) is None)
}

///|
test "three serial transfers must overlap the previous slot bank" {
  let p = @t1.timing(3000, 200, "none").unwrap()
  assert_eq(p.host_us, 800)
  assert_eq(p.hop_us, 427)
  assert_eq(p.pipeline_us, 2000)
  assert_eq(p.serial_us, 3654)
  assert_eq(p.decision, 1)
  assert_eq(@t1.timing(3000, 700, "none").unwrap().decision, -6)
  assert_eq(@t1.timing(1500, 0, "none").unwrap().decision, -6)
  for
    (f, code) in [
      ("reset", -2),
      ("duplicate", -3),
      ("lost", -5),
      ("crc", -4),
      ("skew", -6),
    ] {
    assert_eq(@t1.timing(3000, 0, f).unwrap().decision, code)
  }
  assert_true(@t1.timing(0, 0, "none") is None)
  assert_true(@t1.timing(3000, 0, "bad") is None)
}

///|
test "capture validation records first fault and distinguishes jitter, drift and lost feedback" {
  let header = "session,tick,start_us,finish_us,skew_us,a_mask,b_mask,flags\r\n"
  let start = header + "5,0,10000,2092,0,16383,16383,0\r\n"
  let ok = start + "5,1,12530,2234,-3,16383,16383,0\n"
  let result = @t1.capture(ok)
  assert_eq(result.first_bad_line, 0)
  assert_eq(result.max_jitter_us, 30L)
  assert_eq(result.span_us, 2530L)
  assert_eq(result.max_finish_us, 2234)
  assert_eq(@t1.capture(ok + "5,2,15060,2000,0,16383,16383,0").fault, "Drift")
  for
    (row, reason) in [
      ("5,1,12551,2100,0,16383,16383,0", "Period"),
      ("5,2,12500,2100,0,16383,16383,0", "Sequence"),
      ("5,1,12500,2100,51,16383,16383,0", "Sync"),
      ("5,1,12500,2100,0,16383,16382,0", "Feedback"),
      ("5,1,12500,2100,0,16383,16383,1", "Transport"),
      ("5,1,12500,2500,0,16383,16383,0", "Deadline"),
      ("6,1,12500,1000,0,16383,16383,0", "Session"),
      ("5,1,9999,2000,0,16383,16383,0", "Timestamp"),
      ("5,1,12500", "Fields"),
    ] {
    let r = @t1.capture(start + row)
    assert_eq(r.first_bad_line, 3)
    assert_eq(r.fault, reason)
  }
  assert_eq(@t1.capture(start).fault, "Need two cycles")
  assert_eq(@t1.capture("wrong").fault, "Header")
}

///|
test "mounted SOM clearance and mechanical datum exclude neighbouring component bodies" {
  let ps = @t1.carrier()
  let holes = ps.filter(p => p.footprint == "NPTH" && p.value == "M2")
  assert_eq(holes.map(p => (p.x, p.y)), [
    (13500, 31000),
    (59500, 31000),
    (13500, 95000),
    (59500, 95000),
  ])
  for p in ps {
    if p.footprint == "ELF_100" {
      assert_eq(p.height, 1500)
      continue
    }
    if p.height == 0 {
      continue
    }
    assert_true(
      p.x + p.w / 2 <= 11500 ||
      p.x - p.w / 2 >= 61500 ||
      p.y + p.h / 2 <= 29000 ||
      p.y - p.h / 2 >= 97000,
    )
  }
}

///|
test "firmware slots follow electrical trunk routing without a transposed limb" {
  for bus, segment in @t1.trunks() {
    let ids = segment.first + segment.other
    for slot, id in ids {
      assert_eq(@kernel.joint(bus, slot), id)
    }
    assert_eq(@kernel.joint(bus, ids.length()), -1)
  }
}
