///|
/// RDM0 sits between CFB0.2 and its old GND via. Retain every other
/// M segment, including the feed into the opposite end of CFB0.
fn n_selected(m : Geometry) -> Router {
  let r = k_router(m)
  let ps = m.parts.map(p => {
    match p.id {
      "CFF0" => { ..p, value: "100p", mpn: "GRM1555C1H101JA01D", fit: "HOLD", }
      "CP01" | "CFB0" => {
        let cap = { ..p, mpn: "CL21A106KAYNNNE", fit: "HOLD", }
        if p.id == "CP01" {
          cap
        } else {
          let pads = [p.pads[0], { ..p.pads[1], net: "DAMP0", }]
          @opt.place({ ..cap, pads, }, 75700, 26450)
        }
      }
      "CF04" => { ..p, value: "4.7u", mpn: "CL05A475KP5NRNC", fit: "HOLD", }
      "CF06" => { ..p, value: "1u", mpn: "CL05A105KA5NNNC", fit: "HOLD", }
      _ if p.id.has_prefix("CF0") => {
        let mpn = if p.value == "4.7u" {
          "CL05A475KP5NRNC"
        } else {
          "CL05A225KP5NSNC"
        }
        { ..p, mpn, fit: "HOLD", }
      }
      _ => p
    }
  })
  let chip = l_cap(r, "CF03")
  let pads = [
    { ..chip.pads[0], net: "GND", },
    { ..chip.pads[1], net: "DAMP0", },
  ]
  ps.push(
    @opt.place(
      {
        ..chip,
        id: "RDM0",
        group: "Rear FPGA damping",
        value: "0.033R",
        mpn: "WFCP0402R0330FE66",
        pads,
        fit: "HOLD",
      },
      75300,
      27600,
    ),
  )
  let ts = r.traces.map(t => {
    if t.net == "GND" && t.layer == "B.Cu" && (t.u, t.v) == (75600, 27000) {
      { ..t, x: 75600, y: 27350, width: 300, }
    } else {
      t
    }
  })
  ts.push({
    net: "DAMP0",
    layer: "B.Cu",
    x: 74800,
    y: 27050,
    u: 74800,
    v: 27350,
    width: 300,
  })
  { ..r, parts: ps, traces: ts, }
}

///|
/// Effective values bracket the 1 V bias and small-amplitude curves.
/// Use the same ESR/ESL across bias scenarios to isolate lost storage.
fn n_characterize(p : @power.Pdn, corner : String) -> @power.Pdn {
  let (four, two, one, ten) = match corner {
    "bias" => (4.0, 1.9, 0.9, 9.5)
    "small-ac" => (3.2, 1.5, 0.65, 7.5)
    "central" => (3.6, 1.7, 0.8, 8.5)
    _ => abort("Unknown N bias condition")
  }
  {
    ..p,
    branches: p.branches.map(b => {
      if b.id == "CP01" || b.id == "CFB0" {
        { ..b, uf: ten, esr: 4, }
      } else if b.id.has_prefix("CF0") {
        if b.id < "CF05" {
          { ..b, uf: four, esr: 7, }
        } else if b.id == "CF06" {
          { ..b, uf: one, esr: 20, }
        } else {
          { ..b, uf: two, esr: 14, }
        }
      } else {
        b
      }
    }),
  }
}

///|
/// Fixed R and estimated package inductance stay separate from MLCC
/// loss scaling. The AC and BDF2 solvers share this series branch.
fn n_model(
  r : Router,
  sheet : @opt.Sheet,
  damper~ : Double = 33,
) -> @power.Pdn raise {
  let cap = l_cap(r, "CFB0")
  let res = l_cap(r, "RDM0")
  let tap = l_out(r, cap, cap.pads[1])
  guard tap.net == "DAMP0" &&
    res.pads[1].net == tap.net &&
    i_land_gap(res, res.pads[1], tap.u, tap.v) <= 0 &&
    (
      (damper == 33 && res.value == "0.033R") ||
      (damper == 15 && res.value == "0.015R")
    ) else {
    fail("Broken damping branch")
  }
  let network = l_model(r, sheet)
  n_characterize(
    {
      ..network,
      branches: network.branches.map(b => {
        if b.id == "CFB0" {
          { ..b, mohm: b.mohm + damper, nh: b.nh + 0.35, }
        } else {
          b
        }
      }),
    },
    "central",
  )
}
