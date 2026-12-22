///|
/// TI DRL0008A land centres in top view. The two inner right pads
/// escape separately, with PG between the input capacitor lands.
fn q_selected(p : Geometry) -> Router {
  let parts = p.parts.map(part => {
    let (value, mpn) = match part.id {
      "U30" => {
        let pins = [
          ("VIN", "AUX5"),
          ("EN", "AUX5"),
          ("MODE/SYNC", "AUX5"),
          ("COMP/FSET", "GND"),
          ("FB", "FB0"),
          ("PG", "PG0"),
          ("SW", "SW0"),
          ("GND", "GND"),
        ]
        let pads : Array[@t1.Pad] = []
        for i, (name, net) in pins {
          pads.push({
            id: (i + 1).to_string(),
            name,
            net,
            x: if i < 4 {
              65160
            } else {
              66640
            },
            y: 34350 + 500 * (if i < 4 { i } else { 7 - i }),
            w: 670,
            h: 300,
            drill: 0,
          })
        }
        return {
          ..part,
          mpn: "TPS628503DRLR",
          footprint: "DRL8",
          fit: "HOLD",
          x: 65900,
          y: 35100,
          w: 2300,
          h: 2100,
          height: 600,
          pads,
        }
      }
      "CP00" =>
        return {
          ..part,
          value: "22u",
          mpn: "GRM21BR61A226ME44L",
          x: 65900,
          y: 33100,
          fit: "HOLD",
          pads: part.pads.map(a => { ..a, x: a.x - 1200, y: a.y + 1100, }),
        }
      "CP01" => ("47u", "GRM21BR60J476ME15L")
      "CFB0" => ("10u", "CL21A106KAYNNNE")
      "CF05" => ("4.7u", "CL05A475KP5NRNC")
      "CF06" => ("2.2u", "CL05A225KP5NSNC")
      "RP02" => ("10k", "RC0402FR-0710KL")
      "RP00" => ("3300R", "RG1005N-332-W-T10")
      "RP01" => ("4700R", "RG1005N-472-W-T10")
      "CFF0" => ("680p", "GRM1555C1H681FA01D")
      _ => return part
    }
    { ..part, value, mpn, fit: "HOLD", }
  })
  let traces = p.traces.filter(t => {
    if t.layer == "via" {
      ![
        (67175, 32000),
        (64350, 36200),
        (66000, 35450),
        (67450, 33800),
        (67000, 31450),
      ].contains((t.x, t.y))
    } else {
      !(t.layer == "F.Cu" &&
      (
        t.net == "SW0" ||
        (
          t.net == "PG0" &&
          t.x >= 65400 &&
          t.x <= 66400 &&
          t.y >= 32400 &&
          t.y <= 33800
        ) ||
        [
          (67635, 32000),
          (64780, 36200),
          (66000, 35880),
          (67020, 33800),
          (66570, 31455),
          (64780, 33750),
        ].contains((t.x, t.y))
      ))
    }
  })
  let r = { ..k_router(p), parts, traces, }
  for
    (net, x, y) in [
      ("GND", 67700, 33100),
      ("AUX5", 64100, 33100),
      ("GND", 64300, 35850),
    ] {
    r.line(net, "via", (x, y), (x, y), 450)
  }
  r.path(
    "AUX5",
    "F.Cu",
    [(64100, 33100), (65000, 33100), (65000, 34350)],
    w=500,
  )
  r.path("AUX5", "F.Cu", [(65000, 34350), (65000, 35350)], w=320)
  r.path("GND", "F.Cu", [(67700, 33100), (66800, 33100), (66800, 34350)], w=400)
  r.path("GND", "F.Cu", [(65160, 35850), (64300, 35850)], w=260)
  r.path("PG0", "F.Cu", [(66640, 35350), (65900, 35350), (65900, 31900)], w=120)
  r.path("PG0", "F.Cu", [(64900, 31900), (68700, 31900), (69800, 33000)], w=120)
  r.path("SW0", "F.Cu", [(66640, 34850), (67400, 34850)], w=300)
  r.path("SW0", "F.Cu", [(67400, 34850), (68200, 35650), (68600, 35650)], w=500)
  r.path(
    "FB0",
    "F.Cu",
    [
      (66640, 35850),
      (66640, 36100),
      (66240, 36500),
      (64100, 36500),
      (63400, 35800),
      (63400, 34600),
    ],
    w=120,
  )
  r
}

///|
fn q_bank(p : @power.Pdn) -> @power.Pdn {
  {
    ..p,
    branches: p.branches.map(b => {
      match b.id {
        "CP01" => { ..b, uf: 32, esr: 4, esl: 0.7, }
        "CFB0" => { ..b, uf: 8.5, esr: 4, esl: 0.7, }
        "CF05" => { ..b, uf: 3.6, esr: 7, esl: 0.4, }
        "CF06" => { ..b, uf: 1.7, esr: 14, esl: 0.4, }
        _ => b
      }
    }),
  }
}

///|
fn q_limit(
  sign : Double,
  clock~ : Double = 2.25,
  top~ : Double = 3300,
) -> @power.PdnRegulator {
  let e = sign * 0.00115
  {
    upper_ohm: top * (1 + e),
    lower_ohm: 4700 * (1 - e),
    ref_v: 0.6 + sign * 0.006,
    leak_na: sign * 70,
    pwm_mhz: clock,
  }
}

///|
fn q_source(p : @power.Pdn) -> @power.Pdn {
  { ..q_bank(p), load_mohm: Some(0.51), restoration_us: Some(4), }
}

///|
fn q_model(
  r : Router,
  sheet : @opt.Sheet,
  dense_bank~ : Bool = false,
) -> @power.Pdn raise {
  let u = l_cap(r, "U30")
  if dense_bank {
    for id in ["CFB0", "CF05", "CF06"] {
      let part = l_cap(r, id)
      guard part.fit == "HOLD" &&
        part.mpn ==
        (if id == "CFB0" { "GRM21BR60J476ME15L" } else { "CL05A106MP5NUNC" }) else {
        fail("D bank identity")
      }
    }
  }
  guard u.mpn == "TPS628503DRLR" &&
    u.footprint == "DRL8" &&
    u.pads.map(a => a.net) ==
    ["AUX5", "AUX5", "AUX5", "GND", "FB0", "PG0", "SW0", "GND"] &&
    ["CP00", "CP01", "CFB0", "RP00", "RP01", "CFF0", "RDM0", "LP0"].map(id => {
      l_cap(r, id).value
    }) ==
    [
      "22u",
      "47u",
      if dense_bank {
        "47u"
      } else {
        "10u"
      },
      "3300R",
      "4700R",
      "680p",
      "0.033R",
      "1uH",
    ] &&
    ["CF00", "CF01", "CF02", "CF03", "CF04", "CF05", "CF06"].map(id => {
      l_cap(r, id).value
    }) ==
    [
      "10u",
      "10u",
      "10u",
      "10u",
      "10u",
      if dense_bank {
        "10u"
      } else {
        "4.7u"
      },
      if dense_bank {
        "10u"
      } else {
        "2.2u"
      },
    ] else {
    fail("Check Q source and bank")
  }
  let model = q_source(p_bank(n_model(r, sheet), 4))
  if dense_bank {
    bank_option(model, 47, true)
  } else {
    model
  }
}

///|
fn q_mixed(mask : Int32) -> @power.PdnDrive {
  {
    ..p_stress(),
    plane: if (mask & 1) == 0 {
      1
    } else {
      1.5
    },
    via: if (mask & 2) == 0 {
      1
    } else {
      1.5
    },
    esl: if (mask & 4) == 0 {
      1
    } else {
      1.5
    },
    esr: if mask < 8 {
      1
    } else {
      0.5
    },
  }
}
