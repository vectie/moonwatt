///|
/// All changes are population-only. U30 DDC pin order must stay EN, GND,
/// SW, VIN, PG, FB. The SOT-563 variant of this part has different pins.
fn o_selected(n : Geometry) -> Router {
  let r = k_router(n)
  let ps = n.parts.map(p => {
    let (value, mpn) = match p.id {
      "U30" => ("FP10", "TPS62A02APDDCR")
      "RP00" => ("3600R", "RG1005P-362-W-T5")
      "RP01" => ("4990R", "RG1005P-4991-W-T5")
      "CFF0" => ("330p", "GRM1555C1H331FA01D")
      "RDM0" => ("0.015R", "WFCP0402R0150FE66")
      "CP01" => ("4.7u", "CL21A475KPFNNNE")
      "CFB0" => ("22u", "GRM21BR60J226ME39L")
      "CF03" | "CF04" => ("2.2u", "CL05A225KP5NSNC")
      "CF05" => ("1u", "CL05A105KA5NNNC")
      "CF06" => ("470n", "CL05A474KA5NNNC")
      _ => return p
    }
    { ..p, value, mpn, fit: "HOLD", }
  })
  { ..r, parts: ps, }
}

///|
/// Same estimated copper, MLCC ESL and resistor package L as N. The
/// mounting inductance is independent of the DC resistance of RDM0.
fn o_bank(p : @power.Pdn, scheme : Int32) -> @power.Pdn {
  if scheme == 0 {
    return p
  }
  {
    ..p,
    branches: p.branches.map(b => {
      match b.id {
        "CP01" if scheme == 2 => { ..b, uf: 4, esr: 6, esl: 0.7, }
        "CFB0" => { ..b, uf: 16, esr: 4, }
        "CF06" if scheme == 2 => { ..b, uf: 0.42, esr: 23, }
        "CF05" if scheme == 2 => { ..b, uf: 0.8, esr: 20, }
        "CF03" | "CF04" => { ..b, uf: 1.7, esr: 14, }
        "CF00" | "CF01" | "CF02" if scheme == 1 => { ..b, uf: 1.7, esr: 14, }
        _ => b
      }
    }),
  }
}

///|
fn o_model(r : Router, sheet : @opt.Sheet) -> @power.Pdn raise {
  guard l_cap(r, "U30").mpn == "TPS62A02APDDCR" &&
    l_cap(r, "U30").pads.map(a => a.net) ==
    ["AUX5", "GND", "SW0", "AUX5", "PG0", "FB0"] &&
    l_cap(r, "RP00").value == "3600R" &&
    l_cap(r, "RP01").value == "4990R" &&
    l_cap(r, "RDM0").value == "0.015R" &&
    l_cap(r, "CFF0").value == "330p" &&
    ["CP01", "CFB0", "CF00", "CF01", "CF02", "CF03", "CF04", "CF05", "CF06"].map(id => {
        l_cap(r, id).value
      },
    ) ==
    ["4.7u", "22u", "4.7u", "4.7u", "4.7u", "2.2u", "2.2u", "1u", "470n"] else {
    fail("O regulator or capacitor bank mismatch")
  }
  o_bank(n_model(r, sheet, damper=15), 2)
}

///|
fn o_regulator() -> @power.PdnRegulator {
  { upper_ohm: 3600, lower_ohm: 4990, ref_v: 0.6, leak_na: 0, pwm_mhz: 2.4, }
}

///|
/// Opposed resistor errors. Include initial 0.05% and 25 ppm/K drift.
fn o_limit(
  sign : Double,
  cold~ : Bool = false,
  paired~ : Bool = false,
) -> @power.PdnRegulator {
  let r = o_regulator()
  let spread = sign * (0.0005 + 0.000025 * (if cold { 65 } else { 100 }))
  {
    ..r,
    upper_ohm: r.upper_ohm * (1 + spread),
    lower_ohm: r.lower_ohm *
    (if paired { (1 + spread) / (1 + sign * 0.0005) } else { 1 - spread }),
    ref_v: r.ref_v + sign * (if cold { 0.009 } else { 0.006 }),
    leak_na: 100 * sign,
  }
}

///|
fn o_stress() -> @power.PdnDrive {
  {
    ..@power.pdn_default(),
    high: 1.4,
    rise_ns: 20,
    phase: 0.5,
    response_ns: 1600,
    retain: 0.75,
    esr: 0.5,
    esl: 1.5,
    via: 1.5,
    plane: 1.5,
  }
}
