///|
/// Joint order and termination follow MoonLink engineering/r03/HARNESS.md.
/// For a mid-trunk connector the two lists run away from this board.
#derive(Eq, ToJson)
pub(all) struct Bus {
  role : String
  first : Array[Int32]
  other : Array[Int32]
}

///|
pub fn trunks() -> Array[Bus] {
  [
    { role: "Left leg + roll", first: [13, 0, 1, 2, 3], other: [], },
    { role: "Right leg + yaw", first: [6, 7, 8, 9, 10], other: [], },
    { role: "Ankles", first: [4, 5], other: [11, 12], },
    { role: "Left arm", first: [14, 15, 16, 17, 18], other: [], },
    { role: "Right arm", first: [21, 22, 23, 24, 25], other: [], },
    { role: "Wrists", first: [19, 20], other: [26, 27], },
  ]
}

///|
fn buses(ps : Array[Part]) -> Unit {
  for i, bus in trunks() {
    let x = 45000 + i * 21500
    let hi = "CAN\{i}_H"
    let lo = "CAN\{i}_L"
    let vio = if i < 3 { "A33" } else { "B33" }
    let g = "CAN\{i}"
    let u = part(
      ps,
      "U\{10+i}",
      "CAN PHY",
      "TCAN1042HGVDR",
      "SOIC8",
      g,
      x,
      101000,
      5300,
      7200,
      1800,
    )
    for k, n in ["TX\{i}", "GND", "RT5", "RX\{i}", vio, lo, hi, "STB\{i}"] {
      u.pin(
        (k + 1).to_string(),
        ["TXD", "GND", "VCC", "RXD", "VIO", "CANL", "CANH", "STB"][k],
        n,
        1905 - (if k < 4 { k } else { 7 - k }) * 1270,
        if k < 4 {
          -2700
        } else {
          2700
        },
        620,
        1600,
      )
    }
    // The 1.5 mm mated SOM spans to Y=97 mm. Keep the first bypass
    // beside U10 instead of underneath the module's south edge.
    if i == 0 {
      passive(ps, "C30", "100n", g, 41400, 99100, "RT5", "GND", vertical=true)
    } else {
      passive(ps, "C\{30+2*i}", "100n", g, x - 1100, 96000, "RT5", "GND")
    }
    passive(
      ps,
      "C\{31+2*i}",
      "100n",
      g,
      x - 4900,
      103700,
      vio,
      "GND",
      vertical=true,
    )
    passive(
      ps,
      "R\{20+i}",
      "10k",
      g,
      x + 4700,
      103700,
      vio,
      "STB\{i}",
      vertical=true,
    )
    passive(
      ps,
      "R\{30+i}",
      "120R",
      g,
      x,
      107000,
      lo,
      hi,
      fit=if bus.other.is_empty() { "FIT" } else { "DNP" },
    )
    let d = part(
      ps,
      "D\{10+i}",
      "Bus ESD",
      "PESD2CAN,215",
      "SOT23",
      g,
      x,
      111700,
      3100,
      3900,
      1200,
    )
    d.pin("1", "L", lo, -950, 1200, 650, 1300)
    d.pin("2", "H", hi, 950, 1200, 650, 1300)
    d.pin("3", "GND", "GND", 0, -1200, 650, 1300)
    let split = !bus.other.is_empty()
    header(ps, "J\{10+i}", g, g, x - (if split { 5400 } else { 0 }), 120000, [
      lo, hi, "GND",
    ])
    if split {
      header(ps, "J\{20+i}", g + " branch B", g, x + 5400, 120000, [
        lo, hi, "GND",
      ])
    }
  }
}

///|
/// Engineering allocations at the module inputs, not measured power.
#derive(Eq, ToJson)
pub(all) struct Budget {
  aux_ma : Int32
  rt_ma : Int32
  som_ma : Int32
  watts : Double
  loss_w : Double
  switch_ma : Double
  switch_w : Double
  junction_c : Double
  margin_ma : Int32
  within : Bool
}

///|
pub fn budget(
  som_ma~ : Int32,
  controller_ma~ : Int32,
  phy_ma~ : Int32,
  imu_ma~ : Int32,
  radio_ma~ : Int32,
  fpga_ma~ : Int32,
  usb_ma~ : Int32,
  efficiency~ : Int32,
) -> Budget? {
  guard [som_ma, controller_ma, phy_ma, imu_ma, radio_ma, fpga_ma, usb_ma].all(i => {
      i >= 0 && i <= 10000
    }) &&
    efficiency > 0 &&
    efficiency <= 100 else {
    return None
  }
  let aux_ma = radio_ma + fpga_ma + usb_ma
  let rt_ma = 2 * controller_ma + 6 * phy_ma + imu_ma
  let out = (aux_ma + rt_ma).to_double() * 0.005
  let input = out * 100 / efficiency.to_double()
  // Constant power at the converters. Solve I(12 - I*R) = P on
  // the stable root. R includes the high-temperature 115 mΩ case.
  let root = 144.0 - 4.0 * 0.115 * input
  if root < 0 {
    return None
  }
  let amps = 2.0 * input / (12.0 + root.sqrt())
  let sw = amps * amps * 0.115
  let hot = 40.0 + 182.0 * sw
  let margin_ma = (2000 - aux_ma).min(2000 - rt_ma)
  Some({
    som_ma,
    aux_ma,
    rt_ma,
    watts: input + sw + som_ma.to_double() * 0.012,
    loss_w: input + sw - out,
    switch_ma: amps * 1000,
    switch_w: sw,
    junction_c: hot,
    margin_ma,
    within: margin_ma >= 0 &&
    som_ma <= 3000 &&
    usb_ma <= 500 &&
    imu_ma <= 200 &&
    amps <= 2.0 &&
    hot < 105.0,
  })
}
