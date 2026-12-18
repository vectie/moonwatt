///|
/// Pixel coordinates refer to the original 1080 × 2400 screenshots, including
/// their black borders. The front is the FPGA face. Heights are illustrative.
#derive(Eq, ToJson, Debug)
pub(all) struct Part {
  id : String
  back : Bool
  kind : String
  label : String
  name : String
  note : String
  x : Int32
  y : Int32
  w : Int32
  h : Int32
  rise : Int32
}

///|
pub fn photo_hash(back : Bool) -> String {
  if back {
    "a4d912aae448cc968dc61e554eb9d92180440234c40df44e31e78425ebaa1553"
  } else {
    "934f8767b7100a0972e12ab7dfa6ecaf5c557767898c63b000cfe65536f2de1d"
  }
}

///|
/// Each pair is the same mounting hole. The two images see opposite faces.
pub let mounts : Array[((Int32, Int32), (Int32, Int32))] = [
  ((192, 887), (876, 778)),
  ((1004, 875), (49, 792)),
  ((991, 1771), (70, 1695)),
  ((81, 1760), (1006, 1699)),
]

///|
/// Project the unit square onto the four photographed screw centres.
priv struct Quad {
  a : Double
  b : Double
  c : Double
  d : Double
  e : Double
  f : Double
  g : Double
  h : Double
}

///|
fn quad(back : Bool) -> Quad {
  let q = mounts.map(pair => {
    let (x, y) = if back { pair.1 } else { pair.0 }
    (x.to_double(), y.to_double())
  })
  let (x, y) = q[0]
  let (r, s) = q[1]
  let (u, v) = q[2]
  let (l, t) = q[3]
  let det = (r - u) * (t - v) - (l - u) * (s - v)
  let dx = x - r + u - l
  let dy = y - s + v - t
  let g = (dx * (t - v) - dy * (l - u)) / det
  let h = ((r - u) * dy - (s - v) * dx) / det
  {
    a: r * (g + 1) - x,
    b: l * (h + 1) - x,
    c: x,
    d: s * (g + 1) - y,
    e: t * (h + 1) - y,
    f: y,
    g,
    h,
  }
}

///|
let front_quad : Quad = quad(false)

///|
let back_quad : Quad = quad(true)

///|
/// Express a photo point in one common, approximately rectified board frame.
/// Units are drawing units, with the two mounting rows about 880 units apart.
/// The front left holes are staggered by about 110 units. Neither a physical
/// drill template nor an estimate of the internal layer arrangement.
pub fn board_point(back : Bool, x : Int32, y : Int32) -> (Double, Double) {
  let m = if back { back_quad } else { front_quad }
  let px = x.to_double()
  let py = y.to_double()
  let a = m.a - px * m.g
  let b = m.b - px * m.h
  let d = m.d - py * m.g
  let e = m.e - py * m.h
  let det = a * e - b * d
  let u = ((px - m.c) * e - (py - m.f) * b) / det
  let v = (a * (py - m.f) - d * (px - m.c)) / det
  let width = 815.0 / (1.0 - v * 110.0 / 925.0)
  (462.5 - (1 - u) * width, (v * width / 925 - 0.5) * 880)
}

///|
/// Map an observed point to the opposite screenshot. The transform describes
/// position only. Coincidence across the faces does not imply a via or a net.
pub fn opposite(back : Bool, x : Int32, y : Int32) -> (Int32, Int32) {
  let (a, b) = board_point(back, x, y)
  let row = b / 880.0 + 0.5
  let width = 815.0 + 110.0 * row
  let u = 1.0 + (a - 462.5) / width
  let v = row * 925.0 / width
  let q = if back { front_quad } else { back_quad }
  let w = q.g * u + q.h * v + 1.0
  (
    ((q.a * u + q.b * v + q.c) / w + 0.5).to_int(),
    ((q.d * u + q.e * v + q.f) / w + 0.5).to_int(),
  )
}

///|
/// The smaller round opening below the staggered mounting hole was held
/// out of registration. Its observed centres can check the mapping.
pub fn opening(back : Bool) -> (Int32, Int32) {
  if back {
    (876, 821)
  } else {
    (192, 928)
  }
}

///|
pub fn outline(back : Bool) -> Array[(Int32, Int32)] {
  if back {
    [
      (26, 795),
      (32, 776),
      (45, 768),
      (883, 754),
      (901, 760),
      (906, 778),
      (907, 865),
      (916, 896),
      (937, 916),
      (965, 925),
      (1011, 925),
      (1033, 937),
      (1042, 957),
      (1031, 1692),
      (1020, 1711),
      (1002, 1721),
      (69, 1729),
      (49, 1718),
      (43, 1698),
      (26, 813),
    ]
  } else {
    [
      (166, 889),
      (171, 873),
      (185, 865),
      (1006, 851),
      (1024, 858),
      (1030, 876),
      (1014, 1771),
      (1007, 1787),
      (991, 1797),
      (79, 1790),
      (62, 1782),
      (56, 1758),
      (42, 1072),
      (47, 1051),
      (60, 1036),
      (82, 1030),
      (117, 1028),
      (141, 1018),
      (157, 997),
      (166, 972),
    ]
  }
}

///|
pub fn shield(back : Bool) -> Array[(Int32, Int32)] {
  if back {
    [
      (44, 955),
      (51, 940),
      (68, 931),
      (508, 925),
      (526, 920),
      (565, 884),
      (579, 880),
      (872, 877),
      (920, 921),
      (923, 1048),
      (934, 1071),
      (957, 1086),
      (1008, 1086),
      (1027, 1108),
      (1019, 1587),
      (1009, 1608),
      (583, 1620),
      (565, 1638),
      (557, 1714),
      (151, 1717),
      (57, 1626),
      (44, 955),
    ]
  } else {
    [
      (53, 1142),
      (185, 1005),
      (202, 995),
      (995, 983),
      (1021, 993),
      (1006, 1687),
      (920, 1786),
      (147, 1784),
      (69, 1708),
      (53, 1142),
    ]
  }
}

///|
/// Local contact IDs go left-to-right *in the relevant photo*. A/B mean
/// upper/lower row. No connector datasheet pin numbers are implied.
#derive(Eq, ToJson, Debug)
pub(all) struct Pad {
  id : String
  x : Int32
  y : Int32
  w : Int32
  h : Int32
}

///|
pub fn pads(p : Part) -> Array[Pad] {
  let result = []
  fn row(
    prefix : String,
    n : Int32,
    x : Int32,
    end : Int32,
    y : Int32,
    w : Int32,
    h : Int32,
  ) {
    for i in 0..<n {
      result.push(Pad::{
        id: prefix + (i + 1).to_string(),
        x: x + ((end - x) * i + (n - 1) / 2) / (n - 1),
        y,
        w,
        h,
      })
    }
  }
  match p.id {
    // Local sample sites along visible combs. Reflections can duplicate a
    // tooth. No hidden second row, mate numbering or polarity is assumed.
    "J1" => row("C", 30, 705, 901, 916, 4, 11)
    "J3" => row("C", 25, 758, 919, 1662, 4, 9)
    "J4" =>
      for i in 0..<8 {
        result.push({
          id: "C" + (i + 1).to_string(),
          x: 975,
          y: 965 + (60 * i + 3) / 7,
          w: 17,
          h: 5,
        })
      }
    "J2" =>
      for (name, y) in [("A", 789), ("B", 835)] {
        row(name, 15, 109, 357, y, 6, 23)
      }
    "F1" => {
      row("P", 18, 466, 607, 943, 4, 19)
      result.push({ id: "left", x: 439, y: 880, w: 29, h: 27, })
      result.push({ id: "right", x: 637, y: 877, w: 29, h: 27, })
    }
    "F2" =>
      for (name, y) in [("A", 774), ("B", 820)] {
        row(name, 30, 596, 796, y, 3, 19)
      }
    "F3" => {
      result.push({ id: "centre", x: 182, y: 1062, w: 70, h: 70, })
      // Individual peak locations from the original rear image.
      for
        (side, y, xs) in [
          (
            "N",
            1013,
            [144, 150, 157, 164, 171, 177, 184, 191, 197, 204, 210, 217],
          ),
          (
            "S",
            1111,
            [146, 152, 159, 165, 172, 179, 186, 192, 199, 206, 212, 219],
          ),
        ] {
        for i, x in xs {
          result.push({ id: side + (i + 1).to_string(), x, y, w: 4, h: 11, })
        }
      }
      for
        (name, x, ys) in [
          (
            "W",
            135,
            [
              1025, 1032, 1038, 1045, 1052, 1058, 1065, 1072, 1078, 1085, 1092, 1098,
            ],
          ),
          (
            "E",
            231,
            [
              1024, 1031, 1037, 1044, 1050, 1058, 1064, 1071, 1078, 1084, 1091, 1098,
            ],
          ),
        ] {
        for i, y in ys {
          result.push(Pad::{
            id: name + (i + 1).to_string(),
            x,
            y,
            w: 11,
            h: 4,
          })
        }
      }
    }
    "F4" =>
      for i in 0..<6 {
        row((i + 1).to_string() + "-", 5, 457, 482, 1306 + i * 7, 4, 4)
      }
    "F5" => row("S", 4, 931, 994, 1220, 12, 23)
    "F6" => {
      row("N", 6, 594, 689, 1647, 10, 18)
      result.push({ id: "left", x: 595, y: 1707, w: 19, h: 24, })
      result.push({ id: "right", x: 687, y: 1707, w: 19, h: 24, })
    }
    _ => ()
  }
  result
}
