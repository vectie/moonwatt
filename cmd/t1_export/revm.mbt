///|
/// Compare population options on the same launch, returns and bypass pads.
/// Compare local and remote storage under one nominal capacitance limit.
fn m_option(l : Geometry, bank : Int32, small : Bool) -> Router {
  let r = k_router(l)
  let ps = l.parts.map(p => {
    if p.id == "LP0" && small {
      return { ..p, value: "1uH", mpn: "DFE322512F-1R0M=P2", fit: "HOLD", }
    }
    if (p.id == "CFB0" && bank >= 1 && bank <= 4) ||
      (p.id == "CP01" && bank >= 3) {
      return { ..p, value: "10u", mpn: "GRM21BR61C106KE15L", fit: "HOLD", }
    }
    if p.id.has_prefix("CF0") && bank != 0 {
      let value = match bank {
        1 | 5 => if p.id < "CF06" { "2.2u" } else { "1u" }
        2 | 6 => if p.id < "CF02" { "4.7u" } else { "1u" }
        3 => if p.id < "CF04" { "4.7u" } else { "2.2u" }
        _ => if p.id < "CF05" { "4.7u" } else { "1u" }
      }
      let mpn = match value {
        "4.7u" => "GRM155R60J475ME47D"
        "2.2u" => "GRM155R60J225ME95D"
        _ => "GRM155R60J105KE19D"
      }
      return { ..p, value, mpn, fit: "HOLD", }
    }
    p
  })
  { ..r, parts: ps, }
}

///|
fn m_selected(l : Geometry) -> Router {
  let r = m_option(l, 3, true)
  let ps = r.parts.map(p => {
    if p.id == "RP01" {
      @opt.place(p, p.x, 34800)
    } else {
      p
    }
  })
  let rp = l_cap(r, "RP00")
  ps.push(
    @opt.place(
      {
        ..rp,
        id: "CFF0",
        value: "47p",
        mpn: "GRM1555C1H470JA01D",
        fit: "HOLD",
      },
      62900,
      33900,
    ),
  )
  let ts = r.traces.filter(t => {
    t.net != "FB0" &&
    t.net != "SW0" &&
    !(t.net == "GND" && t.x == 62310 && t.y == 34490)
  })
  fn top(
    net : String,
    x : Int32,
    y : Int32,
    u : Int32,
    v : Int32,
    width : Int32,
  ) -> Unit {
    ts.push({ net, x, y, u, v, width, layer: "F.Cu", })
  }
  // Straighten SW0 and reuse the sense via and all three output launches.
  top("SW0", 67000, 36250, 68200, 36250, 500)
  top("FP10", 62400, 33200, 62400, 33700, 220)
  top("FB0", 64780, 33750, 63400, 33750, 120)
  top("FB0", 63400, 33200, 63400, 33750, 120)
  top("FB0", 63400, 33750, 63400, 34600, 120)
  top("GND", 62250, 34950, 61000, 36200, 220)
  top("GND", 61000, 36200, 60500, 36200, 220)
  { ..r, parts: ps, traces: ts, }
}
