///|
#derive(Eq, ToJson)
pub(all) struct Supply {
  rail : String
  input : String
  enable : String
  top : Int32
  bottom : Int32
  x : Int32
  y : Int32
}

///|
/// PG pull-ups use the input rail. A separate RT5 regulator keeps the
/// controller rail independent from the observer's configuration state.
pub fn supplies_d() -> Array[Supply] {
  [
    {
      rail: "FP10",
      input: "AUX5",
      enable: "AUX5",
      top: 20000,
      bottom: 30000,
      x: 65900,
      y: 35000,
    },
    {
      rail: "FP18",
      input: "AUX5",
      enable: "PG0",
      top: 60000,
      bottom: 30000,
      x: 77600,
      y: 35000,
    },
    {
      rail: "FP33",
      input: "AUX5",
      enable: "PG1",
      top: 135000,
      bottom: 30000,
      x: 89300,
      y: 35000,
    },
    {
      rail: "LOGIC33",
      input: "RT5",
      enable: "RT5",
      top: 135000,
      bottom: 30000,
      x: 112000,
      y: 69400,
    },
  ]
}

///|
fn supplies(ps : Array[@t1.Part]) -> Unit {
  for i, s in supplies_d() {
    let x = s.x
    let y = s.y
    let p = device(
      ps,
      "U\{30+i}",
      s.rail,
      "TLV62569PDDCR",
      "DDC6",
      "Buck",
      x,
      y,
      3200,
      3500,
      1200,
    )
    let fb = "FB\{i}"
    let pg = "PG\{i}"
    let sw = "SW\{i}"
    for
      j, (name, n) in [
        ("EN", s.enable),
        ("GND", "GND"),
        ("SW", sw),
        ("VIN", s.input),
        ("PG", pg),
        ("FB", fb),
      ] {
      pad(
        p,
        (j + 1).to_string(),
        name,
        n,
        (if j < 3 { j - 1 } else { 4 - j }) * 950,
        if j < 3 {
          1250
        } else {
          -1250
        },
        550,
        950,
      )
    }
    two(ps, "LP\{i}", "1uH", "Buck", x + 3900, y + 1300, sw, s.rail)
    two(ps, "CP\{i}0", "10u", "Buck", x + 1200, y - 3000, s.input, "GND")
    two(
      ps,
      "CP\{i}1",
      "22u",
      "Buck",
      x + 7000,
      y + 1300,
      s.rail,
      "GND",
      vertical=true,
    )
    two(
      ps,
      "RP\{i}0",
      s.top.to_string() + "R",
      "Sense",
      x - 3000,
      y - 2000,
      s.rail,
      fb,
    )
    two(
      ps,
      "RP\{i}1",
      s.bottom.to_string() + "R",
      "Sense",
      x - 3000,
      y - 700,
      "GND",
      fb,
    )
    two(ps, "RP\{i}2", "10k", "Sequence", x - 1500, y - 3100, s.input, pg)
    probe(ps, pg, x + 4200, y - 2500)
    probe(ps, "OUT" + i.to_string(), x + 7000, y - 2000)
    let k = ps.length() - 1
    let q = ps[k]
    ps[k] = { ..q, value: s.rail, pads: [{ ..q.pads[0], net: s.rail, }], }
  }
}
