///|
/// Check the socket landing pattern independently from the KiCad writer.
/// This is the ELF pattern, not evidence that another supplier mates.
fn k_contacts(parts : Array[@t1.Part], usb_x~ : Int32 = 35000) -> String raise {
  let out = StringBuilder()
  out.write_string(
    row([
      "Ref", "Pin", "Net", "Top X mm", "Top Y mm", "Land W", "Land H", "Finished hole min",
      "Nominal", "Max", "Acceptance",
    ]),
  )
  fn add(p : @t1.Part, a : @t1.Pad, tolerance : Int32) -> Unit {
    let hole = a.drill
    out.write_string(
      row([
        p.id,
        a.id,
        a.net,
        mm(a.x),
        mm(a.y),
        mm(a.w),
        mm(a.h),
        if hole == 0 {
          ""
        } else {
          mm(hole - tolerance)
        },
        if hole == 0 {
          ""
        } else {
          mm(hole)
        },
        if hole == 0 {
          ""
        } else {
          mm(hole + tolerance)
        },
        if hole == 0 {
          "OEM female mate only / vendor drawing + first article"
        } else {
          "GSB311131HR / request finished PTH gauge report"
        },
      ]),
    )
  }
  for
    k, (x, y) in [
      (15000, 46000),
      (58000, 46000),
      (14500, 80000),
      (58500, 80000),
    ] {
    guard parts.iter().find_first(p => p.id == "P" + (k + 1).to_string())
      is Some(p) &&
      p.pads.length() == 104 &&
      p.height == 1500 &&
      (p.x, p.y) == (x, y) else {
      fail("Socket height or placement")
    }
    for i, a in p.pads {
      let anchor = i >= 100
      let dx = if anchor { 1500 } else { 1550 }
      let dy = if anchor {
        if i < 102 {
          -10750
        } else {
          10750
        }
      } else {
        i / 2 * 400 - 9800
      }
      guard (a.id, a.x, a.y) ==
        ((i + 1).to_string(), x + (if i % 2 == 0 { -dx } else { dx }), y + dy) &&
        (a.w, a.h, a.drill) ==
        (if anchor { (500, 1000, 0) } else { (700, 200, 0) }) else {
        fail("Socket pattern " + p.id + "." + a.id)
      }
      add(p, a, 0)
    }
  }
  guard parts.iter().find_first(p => p.id == "J3") is Some(p) &&
    p.mpn == "GSB311131HR" &&
    p.pads.length() == 11 else {
    fail("Wrong Type A receptacle")
  }
  for
    (id, net, dx, y) in [
      ("1", "VBUS", 3500, 13780),
      ("2", "D_N", 1000, 13780),
      ("3", "D_P", -1000, 13780),
      ("4", "GND", -3500, 13780),
      ("5", "SSRX_N", -4000, 15280),
      ("6", "SSRX_P", -2000, 15280),
      ("7", "GND", 0, 15280),
      ("8", "SSTX_N", 2000, 15280),
      ("9", "SSTX_P", 4000, 15280),
      ("S1", "GND", -6570, 11780),
      ("S2", "GND", 6570, 11780),
    ] {
    let shield = id.has_prefix("S")
    guard p.pads.iter().find_first(a => a.id == id) is Some(a) &&
      (a.x, a.y, a.net, a.drill) ==
      (usb_x + dx, y, net, if shield { 2300 } else { 700 }) else {
      fail("J3 pin or board edge mismatch " + id)
    }
    add(p, a, if shield { 100 } else { 50 })
  }
  out.to_string()
}
