///|
/// Replace the old P8 placement datum with the Amphenol drawing.
/// Use the shell centre as the footprint origin in X, body centre in Y.
/// The 16.5 mm body starts at the nominal board edge.
fn k_part(p : @t1.Part) -> @t1.Part {
  if p.footprint == "ELF_100" {
    return {
      ..p,
      mpn: "Forlinx FET3588-C OEM carrier socket / SOCKET_100PIN_0.4MM_F / 1.5 mm / no substitution",
    }
  }
  if p.id == "J3" {
    return {
      ..p,
      y: 8250,
      w: 14800,
      h: 16900,
      fit: "HOLD",
      footprint: "GSB311131HR",
      pads: p.pads.map(a => {
        ..a,
        y: a.y + 4140,
        drill: if a.id.has_prefix("S") {
          2300
        } else {
          700
        },
      }),
    }
  }
  if p.id == "TP_OUT0" {
    return @opt.place(p, 72900, 33700)
  }
  p
}

///|
fn k_trial(j : Geometry, step : Int32, weight : Double) -> Router {
  let r : Router = {
    width: @opt.D_WIDTH,
    height: @opt.D_HEIGHT,
    mode: 10,
    parts: j.parts.map(k_part),
    traces: [],
    pads: Map([]),
  }
  for t in j.traces {
    if t.net == "VBUS" && t.x < 40000 {
      continue
    }
    fn relocate(x : Int32, y : Int32) -> XY {
      match (t.net, y) {
        ("D_P" | "D_N", 9640) => (x, 13780)
        ("D_P" | "D_N", 15000) => (x, 16800)
        ("D_P" | "D_N", 15800) => (x, 17600)
        ("SSRX_N" | "SSRX_P" | "SSTX_N" | "SSTX_P", 11140) => (x, 15280)
        ("FP10", 33390) if x == 73000 => (x, 34090)
        _ => (x, y)
      }
    }
    let (x, y) = relocate(t.x, t.y)
    let (u, v) = relocate(t.u, t.v)
    // Keep the coupled trunk narrow. The straight portions at the two
    // J3 rows, tuning jogs and USB2 transfer have greater pair spacing.
    let wide = t.layer != "via" &&
      (match t.net {
        "SSRX_N" | "SSRX_P" | "SSTX_N" | "SSTX_P" => true
        "RX_P" | "RX_N" => t.x == t.u && (t.y == 22200 || t.v == 33000)
        "TX_P" | "TX_N" => t.x == t.u && (t.y == 22200 || t.v == 38000)
        "D_P" | "D_N" =>
          t.y == 15000 ||
          (t.x == t.u && t.v == 30000) ||
          (t.y == t.v && (t.y == 54000 || t.y == 54800))
        _ => false
      })
    r.traces.push({ ..t, x, y, u, v, width: if wide { 190 } else { t.width }, })
  }
  r.path(
    "VBUS",
    "F.Cu",
    [(38500, 13780), (43100, 13780), (43480, 13400), (44600, 13400)],
    w=450,
  )
  k_tune(r, step, weight)
  r
}

///|
fn k_selected(j : Geometry) -> Router {
  k_trial(j, 10, 4.0)
}

///|
/// Nominal fabricator buildup, outside to outside. Copper and dielectrics
/// total 1.5384 mm, plus two 30.48 µm mask layers over bare laminate.
/// Do not round each dielectric to force the order thickness.
fn k_stack() -> String {
  let rows = ["(stackup"]
  fn layer(
    name : String,
    kind : String,
    thickness : String,
    material : String,
    er : String,
  ) -> Unit {
    let mat = if material == "" {
      ""
    } else {
      "(material \"" + material + "\")(epsilon_r " + er + ")"
    }
    rows.push(
      "(layer \"" +
      name +
      "\" (type \"" +
      kind +
      "\")(thickness " +
      thickness +
      ")" +
      mat +
      ")",
    )
  }
  layer("F.Mask", "Top Solder Mask", "0.03048", "Solder mask", "3.8")
  for i, name in ["F.Cu", "In1.Cu", "In2.Cu", "In3.Cu", "In4.Cu", "B.Cu"] {
    layer(
      name,
      "copper",
      if i == 0 || i == 5 {
        "0.035"
      } else {
        "0.0152"
      },
      "",
      "",
    )
    let d = "dielectric " + (i + 1).to_string()
    match i {
      0 | 4 => layer(d, "prepreg", "0.0994", "3313", "4.1")
      1 | 3 => layer(d, "core", "0.55", "FR4", "4.6")
      2 => layer(d, "prepreg", "0.1088", "2116", "4.16")
      _ => ()
    }
  }
  layer("B.Mask", "Bottom Solder Mask", "0.03048", "Solder mask", "3.8")
  rows.push("(copper_finish \"ENIG\")(dielectric_constraints yes))")
  rows.join("\n")
}
