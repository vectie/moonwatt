///|
fn l_trial(
  k : Geometry,
  wide : Bool,
  bulk : Bool,
  bank : String,
  lp : Bool,
) -> Router {
  let r = k_router(k)
  let widths : Map[Int32, Int32] = Map([])
  let ps = k.parts.map(p => {
    if p.id == "LP0" {
      for t in l_feeds(r) {
        widths[k.traces.search(t).unwrap()] = 500
      }
      if lp {
        return { ..p, value: "2.2uH", mpn: "DFE322512F2R2M", fit: "HOLD", }
      }
    }
    if p.id == "CP01" || p.id == "CFB0" || p.id.has_prefix("CF0") {
      for a in p.pads {
        let t = l_leg(r, p, a)
        widths[k.traces.search(t).unwrap()] = if p.footprint == "0805" {
          480
        } else {
          300
        }
      }
      if p.footprint == "0805" && (bulk || p.id == "CP01") {
        return { ..p, value: "22u", mpn: "GRM21BR60J226ME39L", fit: "HOLD", }
      }
      if p.footprint == "0402" && bank != "" {
        let value = if bank.has_prefix("CF0") {
          if p.id == bank {
            "100n"
          } else {
            "470n"
          }
        } else {
          bank
        }
        let mpn = match value {
          "100n" => "GRM155R71C104KA88D"
          "470n" => "GRM155R60J474KE19D"
          _ => "GRM155R60J105KE19D"
        }
        return { ..p, value, mpn, fit: "HOLD", }
      }
    }
    p
  })
  let ts = if wide {
    k.traces.mapi((i, t) => { ..t, width: widths.get(i).unwrap_or(t.width), })
  } else {
    k.traces
  }
  { ..r, parts: ps, traces: ts, }
}

///|
fn l_selected(k : Geometry) -> Router {
  l_trial(k, true, true, "CF04", true)
}

///|
/// CP01.1's stored trace points *into* the pad. Normalize both ends
/// so a TP_OUT0 stub cannot be mistaken for the capacitor connection.
fn l_leg(r : Router, p : @t1.Part, pad : @t1.Pad) -> @t1.Track {
  for t in r.traces {
    if t.net != pad.net || t.layer != j_layer(p) {
      continue
    }
    if i_land_gap(p, pad, t.x, t.y) <= 0 {
      return t
    }
    if i_land_gap(p, pad, t.u, t.v) <= 0 {
      return t
    }
  }
  abort("missing FP10 lead " + p.id)
}

///|
fn l_out(r : Router, p : @t1.Part, a : @t1.Pad) -> @t1.Track {
  let t = l_leg(r, p, a)
  if i_land_gap(p, a, t.x, t.y) <= 0 {
    t
  } else {
    { ..t, x: t.u, y: t.v, u: t.x, v: t.y, }
  }
}

///|
fn l_cap(r : Router, id : String) -> @t1.Part {
  r.parts.iter().find_first(p => p.id == id).unwrap()
}

///|
fn l_feeds(r : Router) -> Array[@t1.Track] {
  let p = l_cap(r, "LP0")
  let pad = p.pads[1]
  r.traces.filter(t => {
    t.layer == j_layer(p) &&
    t.net == pad.net &&
    i_land_gap(p, pad, t.x, t.y) <= 0 &&
    r.traces.any(v => {
      v.layer == "via" && v.net == pad.net && v.x == t.u && v.y == t.v
    })
  })
}

///|
fn l_sheet(r : Router, prefix : String, step : Int32) -> @opt.Sheet raise {
  guard @json.parse(@fs.read_file_to_string(prefix + "copper.json"))
    is { "contours": Array(fills), .. } else {
    fail("Missing pours")
  }
  let contacts = l_feeds(r)
  let ports = [contacts.map(t => (t.u, t.v))]
  for id in ["CP01", "CFB0"] {
    let p = l_cap(r, id)
    let t = l_out(r, p, p.pads[0])
    ports.push([(t.u, t.v)])
  }
  ports.push(k_rails(r).map(t => (t.u, t.v)))
  guard ports.map(v => v.length()) == [3, 1, 1, 9] else {
    fail("Unexpected FP10 contacts")
  }
  for f in fills {
    if f is { "net": "FP10", "layer": "In3.Cu", "d": String(path), .. } {
      return @opt.reduce_sheet(
        path,
        (55000, 500, 90500, 40500),
        ports,
        225,
        step,
      )
    }
  }
  fail("Missing filled FP10")
}

///|
/// Supply and return partial loop. Front copper to In3 and rear copper
/// to In3 have different active heights. Approximate two round barrels
/// as parallel cylinders. 20 µm assumed plating on 0.20 mm bores.
fn l_branch(
  id : String,
  src : Int32,
  dst : Int32,
  legs : Array[@t1.Track],
  pitch : Double,
  front : Bool,
) -> @power.PdnBranch {
  let h = if front { 0.8137 } else { 0.6897 }
  let q = pitch / 0.24
  let via_nh = 0.4 * h * @math.ln(q + (q * q - 1).sqrt())
  let mut mohm = 2.0 * 0.01724 * h / (3.14159265 * 0.22 * 0.02)
  let mut nh = 0.0
  for t in legs {
    let length = @opt.length(t)
    let width = t.width.to_double() / 1000
    mohm += 0.01724 * length / (0.035 * width)
    nh += 1.25663706 * 0.0994 * length / (width + 0.0994)
  }
  { id, src, dst, mohm, nh, via_nh, esr: 0, esl: 0, uf: 0, }
}

///|
fn l_model(r : Router, sheet : @opt.Sheet) -> @power.Pdn raise {
  let branches : Array[@power.PdnBranch] = []
  for link in sheet.links {
    let (src, dst, g) = link
    branches.push({
      id: "In3-\{src}-\{dst}",
      src,
      dst,
      mohm: 2.0 * 0.01724 / 0.0152 / g,
      nh: 1.25663706 * 0.55 / g,
      via_nh: 0,
      esr: 0,
      esl: 0,
      uf: 0,
    })
  }
  for src in 0..<4 {
    branches.push({
      id: "Plate\{src}",
      src,
      dst: -1,
      mohm: 0,
      nh: 0,
      via_nh: 0,
      esr: 0,
      esl: 0,
      uf: 8.8541878e-6 * 4.6 * sheet.area_mm2 / 0.55 / 4000,
    })
  }
  let feed = l_feeds(r)
  let cp = l_cap(r, "CP01")
  let ground = l_out(r, cp, cp.pads[1])
  // Fold the three parallel via launches into the source branch.
  let source = feed.map(t => {
    l_branch("LP0", 0, -1, [t], k_pitch(t, ground), true)
  })
  let src = source[0]
  branches.push({
    ..src,
    mohm: src.mohm / 3,
    nh: src.nh / 3,
    via_nh: 1.0 / source.fold(init=0.0, fn(s, v) { s + 1 / v.via_nh }),
  })
  for p in [cp, l_cap(r, "CFB0")] + k_caps(r) {
    let a = l_out(r, p, p.pads[0])
    let return_leg = l_out(r, p, p.pads[1])
    let damped = p.id == "CFB0" && return_leg.net == "DAMP0"
    let b = if damped {
      let resistor = l_cap(r, "RDM0")
      l_out(r, resistor, resistor.pads[0])
    } else {
      return_leg
    }
    guard a.net == "FP10" &&
      b.net == "GND" &&
      [a, b].all(leg => {
        r.traces.any(t => {
          t.layer == "via" && t.net == leg.net && t.x == leg.u && t.y == leg.v
        })
      }) else {
      fail("Unverified via pair for " + p.id)
    }
    let port = match p.id {
      "CP01" => 1
      "CFB0" => 2
      _ => 3
    }
    let legs = if damped { [a, return_leg, b] } else { [a, b] }
    let branch = l_branch(p.id, port, -1, legs, k_pitch(a, b), port == 1)
    let (uf, esr, esl) : (Double, Double, Double) = match p.value {
      "47u" => (32.0, 4.0, 0.7)
      "22u" => (22.0 * 0.70, 4.0, 0.7)
      "10u" => (10.0 * 0.80, 5.0, 0.7)
      "4.7u" => (2.6, 6.0, 0.4)
      "2.2u" => (1.45, 8.0, 0.4)
      "100n" => (0.1 * 0.95, 20.0, 0.4)
      "470n" => (0.47 * 0.90, 12.0, 0.4)
      "1u" => (0.8, 10.0, 0.4)
      _ => fail("No FP10 capacitor model")
    }
    branches.push({ ..branch, uf, esr, esl, })
  }
  let rails = k_rails(r)
  for pair in @opt.core_returns(r.parts, r.traces) {
    let leg = rails
      .iter()
      .find_first(t => t.u == pair.supply.x && t.v == pair.supply.y)
      .unwrap()
    branches.push(
      l_branch("U22." + pair.ball, 4, 3, [leg], pair.ground.mm, true),
    )
  }
  let lp_uh = match l_cap(r, "LP0").value {
    "1uH" => 1.0
    "2.2uH" => 2.2
    _ => fail("Unexpected LP0")
  }
  { lp_uh, branches, load_mohm: None, restoration_us: None, }
}
