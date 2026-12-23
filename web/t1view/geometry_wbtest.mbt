///|
#derive(FromJson)
priv struct Geometry {
  parts : Array[@t1.Part]
  traces : Array[@t1.Track]
}

///|
fn sample() -> Scene raise {
  let d : Geometry = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t1-u/T1-U.json")),
  )
  {
    legend: "T1 / U",
    board_h: 113000,
    parts: d.parts,
    tracks: d.traces,
    bores: Map([]),
    fills: [],
    face: 0,
    rear: false,
    assembly: true,
    spread: 0,
    mask: true,
    silk: true,
    paste: false,
    bodies: true,
    labels: false,
    som: false,
    selection: "U22",
    pin: "",
    net: "FP10",
    via: -1,
  }
}

///|
fn Scene::ref_part(self : Scene, id : String) -> @t1.Part {
  self.parts.iter().find_first(p => p.id == id).unwrap()
}

///|
test "U placement sides, bare sites, distinct connector bodies and BGA contacts" {
  let s = sample()
  let q = s.project(Camera::new(), 990, 700)
  let rear = Scene::{ ..s, rear: true, }
  let a = s.packages(q)
  let b = rear.packages(q)
  assert_eq(a.length() + b.length(), 558)
  assert_true(a.all(p => !@opt.rear(p)))
  assert_true(b.all(p => @opt.rear(p)))
  assert_eq(s.parts.length(), 609)
  assert_eq(s.parts.filter(p => p.fit == "DNP").length(), 5)
  for
    (id, kind) in [
      ("J30", "RJ45"),
      ("J31", "RJ45"),
      ("J35", "HDMI"),
      ("J33", "USB-C"),
      ("J3", "USB-A"),
      ("J36", "FPC"),
      ("J39", "M.2"),
      ("U22", "BGA"),
      ("J6", "Coax"),
      ("F1", "Fuse"),
      ("R32", "Unfitted"),
      ("H1", "Bare feature"),
    ] {
    assert_eq(family(s.ref_part(id)), kind)
  }
  assert_eq(s.ref_part("U22").pads.length(), 256)
}

///|
test "Every foil, film and silk text matches the released Rev U design source" {
  let s = sample()
  let src = @fs.read_file_to_string("public/t1-u/T1-U.kicad_pcb")
  let mut film_count = 0
  for row in src.split("\n") {
    if row.has_prefix("(layer ") && row.contains("(thickness ") {
      let size = row.split("(thickness ").to_array()[1].split(")").to_array()[0]
      assert_true(
        (@string.parse_double(size) * 1000 - thickness[film_count]).abs() <
        0.000001,
      )
      if film_count % 2 == 1 {
        assert_true(row.contains("\"" + foils[film_count / 2] + "\""))
      }
      film_count += 1
    }
  }
  assert_eq(film_count, 13)
  assert_true((depth(13) - 1599.36).abs() < 0.00001)
  assert_true(src.contains("(pad_to_mask_clearance 0.03)"))
  assert_eq(silks(s.parts).length(), 11)
  for (x, y, name) in silks(s.parts) {
    assert_true(
      src.contains(
        "(gr_text \"" +
        name +
        "\" (at " +
        (x.to_double() / 1000).to_string() +
        " " +
        (y.to_double() / 1000).to_string() +
        ") (layer \"F.SilkS\")",
      ),
    )
  }
  assert_false(src.contains("\"B.SilkS\""))
}

///|
test "Real thermal apertures, stencil omissions, mounting holes and HDMI slots" {
  let s = sample()
  let esp = s.ref_part("U23")
  let ep = esp.pads[56]
  assert_true(custom(esp, ep))
  assert_eq(@opt.ep_windows(false).length(), 16)
  assert_eq(@opt.ep_windows(true).length(), 16)
  assert_true(@opt.ep_windows(true) != @opt.ep_windows(false))
  for id in ["R32", "TP1", "J30", "H1"] {
    let p = s.ref_part(id)
    assert_true(film(p, p.pads[0], false))
    assert_false(film(p, p.pads[0], true))
  }
  let hdmi = s.ref_part("J35")
  let slots = hdmi.pads.filter(a => a.drill > 0)
  assert_eq(slots.length(), 4)
  for a in slots {
    assert_eq(drill(hdmi, a), (2500, 800))
  }
  let npth = s.ref_part("J30")
  assert_true(np(npth, npth.pads[0]))
  assert_eq(drill(npth, npth.pads[0]), (3250, 3250))
  let pick = s.ref_part("U21")
  assert_true(pin_side(pick, 5, pick.pads[0]))
  assert_false(pin_side(pick, 0, pick.pads[0]))
  for i in 0..<6 {
    assert_true(pin_side(hdmi, i, slots[0]))
  }
}

///|
test "3D orbit, projection and inverse use the same board datum on both sides and every peel" {
  let s = sample()
  let cam = Camera::new()
  cam.pan_x = 42
  cam.pan_y = -75
  cam.zoom = 2.39
  for rear in [false, true] {
    for face in 0..<6 {
      let sheet = Scene::{ ..s, face, rear, spread: 80, }
      let stack = sheet.planes()
      assert_eq(stack.last().unwrap(), face)
      assert_eq(stack.length(), if rear { face + 1 } else { 6 - face })
      for i in 1..<stack.length() {
        assert_true(sheet.surface(stack[i]) > sheet.surface(stack[i - 1]))
      }
      for (yaw, tilt) in [(0.0, 0.0), (0.59, 1.38), (-2.1, 0.74)] {
        cam.yaw = yaw
        cam.tilt = tilt
        let q = sheet.project(cam, 856, 540)
        for i in stack {
          let z = sheet.surface(i)
          for (x, y) in [(0.0, 0.0), (122000.0, 113000.0), (84500.0, 13200.0)] {
            let (u, v) = q.point(x, y, z)
            let (a, b) = q.unproject(u, v, z)
            assert_true((x - a).abs() + (y - b).abs() < 0.001)
          }
        }
      }
    }
  }
}

///|
test "Part lids, balls, bare vias and thermal vias remain pickable with real coordinates" {
  let s = sample()
  let c = Camera::new()
  c.yaw = 0.54
  c.tilt = 0.76
  for id in ["U22", "U21", "J39", "J30"] {
    let p = s.ref_part(id)
    let b = Scene::{ ..s, rear: @opt.rear(p), }
    let q = b.project(c, 912, 700)
    let (x, y) = q.point(p.x.to_double(), p.y.to_double(), p.height.to_double())
    assert_true(b.hit(q, x, y) is Part(key) && key == id)
  }
  c.zoom = 25
  for i in 0..<6 {
    let board = Scene::{ ..s, face: i, assembly: false, rear: true, }
    let q = board.project(c, 918, 554)
    for idx in [355, 383, 387, 391, 1095] {
      let t = s.tracks[idx]
      let (u, v) = q.point(t.x.to_double(), t.y.to_double(), 0)
      assert_true(board.hit(q, u, v) is Hole(j) && idx == j)
    }
    let (x, y) = q.point(84500, 13200, 0)
    if i == 0 {
      assert_true(board.hit(q, x, y) is Pin("U22:E10"))
    } else {
      assert_false(board.hit(q, x, y) is Pin("U22:E10"))
    }
  }
}

///|
test "Through thermal barrels touch the pad only on the component side" {
  let s = sample()
  for i in 383..<=391 {
    let hole = s.tracks[i]
    assert_eq(hole.net, "GND")
    assert_eq(hole.layer, "via")
    let ends = contacts(s.parts, s.tracks, hole, (l, _, _) => {
      l == "In1.Cu" || l == "In4.Cu"
    })
    assert_true(ends[0].contains("Pad"))
    assert_eq(ends[1], "Fill")
    assert_eq(ends[4], "Fill")
    assert_false(ends[5].contains("Pad"))
  }
}

///|
test "An oval slot end, circular BGA corner and square pad are not interchangeable" {
  let s = sample()
  let bga = s.ref_part("U22")
  let a = bga.pads[0]
  assert_true(
    land_distance(bga, a, a.x.to_double() + 200, a.y.to_double() + 200) > 0,
  )
  let p = s.ref_part("J35")
  let slot = p.pads.iter().find_first(p => p.drill > 0).unwrap()
  assert_true(
    land_distance(p, slot, slot.x.to_double() + 1650, slot.y.to_double() + 850) >
    0,
  )
  assert_true(
    land_distance(p, slot, slot.x.to_double() + 1650, slot.y.to_double()) < 0,
  )
  let smd = s.ref_part("U23")
  let pin = smd.pads[56]
  assert_false(rounded_land(smd, pin))
  assert_true(rounded_land(bga, a))
  assert_true(
    land_distance(smd, pin, pin.x.to_double() + 2399, pin.y.to_double() + 2399) <
    0,
  )
}

///|
test "A fitted SOM intercepts clicks and the far-side assembly sits outside the copper stack" {
  let s = Scene::{ ..sample(), som: true, spread: 80, }
  let cam = Camera::new()
  cam.tilt = 1.1
  let q = s.project(cam, 1024, 720)
  let (x, y) = q.point(36500, 63000, s.height() + 3100)
  assert_true(s.hit(q, x, y) is Module)
  assert_true(s.far_mount() < s.surface(5))
  let rear = Scene::{ ..s, rear: true, face: 5, }
  assert_true(rear.far_mount() < rear.surface(0))
  let peeled = Scene::{ ..s, face: 3, }
  assert_false(peeled.populated())
  assert_eq(peeled.planes(), [5, 4, 3])
}

///|
test "Hidden BGA pads and thermal holes can be picked through the focused housing" {
  let s = Scene::{ ..sample(), pin: "E10", }
  let q = s.project(Camera::new(), 1120, 810)
  let (u, v) = q.point(84500, 13200, 0)
  assert_true(s.hit(q, u, v) is Pin("U22:E10"))
  let via = Scene::{ ..s, via: 387, }
  let (x, y) = q.point(109000, 21600, 0)
  assert_true(via.hit(q, x, y) is Hole(387))
  assert_true(via.see_through(via.ref_part("U23")))
  assert_false(via.see_through(via.ref_part("U22")))
}

///|
test "blind vias render and pick only on foils belonging to their barrels" {
  let s = { ..sample(), bores: Map([(2, (0, 2)), (3, (3, 5))]), }
  for i in 0..<6 {
    assert_eq(s.drilled(2, i), i < 3)
    assert_eq(s.drilled(3, i), i >= 3)
    assert_true(s.drilled(4, i))
  }
}
