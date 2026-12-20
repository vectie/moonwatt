///|
/// Population changes only. The large distributed bank needs U30 stability
/// qualification before use. Keep all affected items on engineering hold.
fn p_selected(o : Geometry) -> Router {
  let r = k_router(o)
  let parts = o.parts.map(p => {
    let (value, mpn) = match p.id {
      "U22" => (p.value, "XC7A35T-1FTG256I")
      "CP01" => ("22u", "GRM21BR60J226ME39L")
      "CF00" | "CF01" | "CF02" | "CF03" | "CF04" | "CF05" | "CF06" =>
        ("10u", "CL05A106MP5NUNC")
      "CFF0" => ("820p", "GRM1555C1H821FA01D")
      "RDM0" => ("0.033R", "WFCP0402R0330FE66")
      _ => return p
    }
    { ..p, value, mpn, fit: "HOLD", }
  })
  { ..r, parts, }
}

///|
/// Local 0402 and remote 0805 capacitance and parasitics are independent.
/// Keep the original mounting branches, including the DAMP0 package L.
fn p_bank(p : @power.Pdn, bank : Int32) -> @power.Pdn {
  if bank == 0 {
    return p
  }
  {
    ..p,
    branches: p.branches.map(b => {
      if b.id == "CP01" || b.id == "CFB0" {
        if bank == 1 && b.id == "CP01" {
          b
        } else if bank == 1 || (bank == 3 && b.id == "CP01") {
          { ..b, uf: 8.5, esr: 4, esl: 0.7, }
        } else {
          { ..b, uf: 16, esr: 4, esl: 0.7, }
        }
      } else if b.id.has_prefix("CF0") {
        if bank == 1 && b.id == "CF06" {
          { ..b, uf: 1.7, esr: 14, esl: 0.4, }
        } else if bank <= 2 {
          { ..b, uf: 3.6, esr: 7, esl: 0.4, }
        } else {
          { ..b, uf: 6, esr: 6, esl: 0.4, }
        }
      } else {
        b
      }
    }),
  }
}

///|
fn p_drive() -> @power.PdnDrive {
  { ..@power.pdn_default(), high: 1.4, }
}

///|
fn p_stress() -> @power.PdnDrive {
  { ..o_stress(), retain: 0.5, }
}

///|
fn p_model(r : Router, sheet : @opt.Sheet) -> @power.Pdn raise {
  guard l_cap(r, "U22").mpn == "XC7A35T-1FTG256I" &&
    l_cap(r, "U30").mpn == "TPS62A02APDDCR" &&
    l_cap(r, "RP00").value == "3600R" &&
    l_cap(r, "RP01").value == "4990R" &&
    l_cap(r, "CFF0").value == "820p" &&
    ["CP01", "CFB0"].all(id => l_cap(r, id).value == "22u") &&
    k_caps(r).all(c => c.value == "10u" && c.footprint == "0402") else {
    fail("FP10 P BOM mismatch")
  }
  p_bank(n_model(r, sheet), 4)
}
