///|
fn mm(n : Int32) -> String {
  (n.to_double() / 1000).to_string()
}

///|
fn pos(x : Int32, y : Int32) -> String {
  mm(x) + " " + mm(y)
}

///|
fn uid(i : Int32) -> String {
  "71000000-0000-4000-8000-\{100000000000L+i.to_int64()}"
}

///|
fn land_name(p : @t1.Part) -> String {
  if (p.id == "R7" || p.id == "R11") && p.pads[0].x > p.x {
    return p.footprint + "_R180"
  }
  if p.footprint == "XH" && p.pads[0].x > p.x {
    return "XH_R180"
  }
  if @opt.rear(p) {
    // D names rear passives with pin 1 on the right or above by axis.
    // Reversed passives and rotated controller ICs need distinct modules.
    let a = p.pads[0]
    if (p.pads.length() == 2 && (a.x < p.x || a.y > p.y)) ||
      ["LQFP64", "XO3225"].contains(p.footprint) {
      return "Rear_" +
        p.footprint +
        "_" +
        (a.x - p.x).to_string() +
        "_" +
        (a.y - p.y).to_string()
    }
    return "Rear_" +
      p.footprint +
      "_" +
      (if p.h > p.w { "V" } else { "H" }) +
      (if p.fit == "DNP" { "_DNP" } else { "" })
  }
  if p.footprint == "NPTH" {
    return "NPTH_" + p.value
  }
  if p.footprint == "0805" && p.w == 2900 {
    return "0805_Compact_H"
  }
  if p.fit == "DNP" && p.footprint == "0402" {
    return if p.w > p.h { "0402_DNP_H" } else { "0402_DNP_V" }
  }
  if p.fit == "DNP" {
    return p.footprint + "_DNP"
  }
  p.footprint +
  "_" +
  p.pads.length().to_string() +
  (if p.h > p.w { "V" } else { "H" })
}

///|
fn land(p : @t1.Part) -> String {
  "T1:" + land_name(p)
}

///|
fn pin_name(a : @t1.Pad) -> String {
  if a.name == "" {
    "NC"
  } else if a.name.length() > 21 {
    "ELF_" + a.id
  } else {
    a.name
  }
}

///|
fn pcb_net(p : @t1.Part, a : @t1.Pad) -> String {
  if a.net != "" || a.id.has_prefix("NP") || p.footprint == "NPTH" {
    a.net
  } else {
    "unconnected-(\{p.id}-\{pin_name(a)}-Pad\{a.id})"
  }
}

///|
fn net_ids(parts : Array[@t1.Part]) -> Map[String, Int32] {
  let nets : Map[String, Int32] = Map([])
  for p in parts {
    for a in p.pads {
      if a.net != "" && !nets.contains(a.net) {
        nets[a.net] = nets.length() + 1
      }
    }
  }
  nets
}

///|
fn board(
  parts : Array[@t1.Part],
  traces : Array[@t1.Track],
  planes? : Array[@t1.Zone],
  rev~ : String = "B",
  width~ : Int32 = @t1.WIDTH,
  height~ : Int32 = @t1.HEIGHT,
  ground_gap~ : Int32 = 0,
  drill_spans~ : Map[Int32, (String, String)] = Map([]),
) -> String {
  let d = onboard(rev)
  let layers = if ["D", "E", "F", "G"].contains(rev) {
    "(5 \"In5.Cu\" power)(6 \"In6.Cu\" power) "
  } else {
    ""
  }
  let back = if d {
    "(34 \"B.Paste\" user \"B.Paste\")(46 \"B.CrtYd\" user \"B.Courtyard\")(48 \"B.Fab\" user) "
  } else {
    ""
  }
  let nets = net_ids(parts)
  for p in parts {
    for a in p.pads {
      if a.net == "" && !a.id.has_prefix("NP") && p.footprint != "NPTH" {
        nets[pcb_net(p, a)] = nets.length() + 1
      }
    }
  }
  let out = StringBuilder()
  fn push(s : String) -> Unit {
    out.write_string(s + "\n")
  }
  push(
    (
      $|(kicad_pcb (version 20240108) (generator "moonwatt")
      $|(general (thickness 1.6)) (paper "A4")
      $|(title_block (title "T1 Compute | Pilot") (rev "\{rev}"))
      $|(layers (0 "F.Cu" signal) (1 "In1.Cu" power) (2 "In2.Cu" power)
      $| (3 "In3.Cu" power) (4 "In4.Cu" power) \{layers}(31 "B.Cu" signal)
      $| \{back}(35 "F.Paste" user "F.Paste") (37 "F.SilkS" user "F.Silkscreen")
      $| (38 "B.Mask" user "B.Mask") (39 "F.Mask" user "F.Mask") (44 "Edge.Cuts" user)
      $| (47 "F.CrtYd" user "F.Courtyard") (49 "F.Fab" user))
      $|(setup \{if uses_k_stack(rev) {k_stack()} else {""}}(pad_to_mask_clearance 0.03))
      $|(net 0 "")
    ),
  )
  for n, id in nets {
    push("(net \{id} \"\{n}\")")
  }
  for i, p in parts {
    push(footprint(p, i, nets, false, rev~))
  }
  for i, t in traces {
    if t.layer == "via" {
      let (start, end) = drill_spans.get(i).unwrap_or(("F.Cu", "B.Cu"))
      let kind = if drill_spans.contains(i) { " blind" } else { "" }
      push(
        "(via\{kind} (at \{pos(t.x,t.y)}) (size \{mm(t.width)}) (drill \{mm(@opt.via_drill(t.width))}) (layers \"\{start}\" \"\{end}\") (net \{nets[t.net]}))",
      )
    } else {
      push(
        "(segment (start \{pos(t.x,t.y)}) (end \{pos(t.u,t.v)}) (width \{mm(t.width)}) (layer \"\{t.layer}\")(net \{nets[t.net]}))",
      )
    }
  }
  finish_board(out, nets, parts, rev, width, height, planes, ground_gap)
}

///|
fn footprint(
  p : @t1.Part,
  i : Int32,
  nets : Map[String, Int32],
  lib : Bool,
  rev~ : String = "B",
) -> String {
  let out = StringBuilder()
  fn push(s : String) -> Unit {
    out.write_string(s + "\n")
  }
  let x = mm(p.w / 2)
  let y = mm(p.h / 2)
  if lib {
    push(
      "(footprint \"\{land_name(p)}\" (version 20240108)(generator \"moonwatt\")(layer \"F.Cu\")",
    )
  } else {
    push("(footprint \"\{land(p)}\" (layer \"F.Cu\") (at \{pos(p.x,p.y)})")
  }
  push(
    "(property \"Reference\" \"\{p.id}\" (at 0 0) (layer \"F.Fab\") (effects (font (size 0.8 0.8)(thickness 0.13))))",
  )
  push(
    "(property \"Value\" \"\{p.value}\" (at 0 \{y}) (layer \"F.Fab\") (hide yes) (effects (font (size 0.7 0.7))))",
  )
  if !lib {
    for (key, v) in [("MPN", p.mpn), ("Fit", p.fit)] {
      push(
        "(property \"\{key}\" \"\{v}\" (at 0 0) (layer \"F.Fab\")(hide yes)(effects(font(size 1 1))))",
      )
    }
    push("(path \"/\{uid(i+1)}\")")
  }
  if p.fit == "BARE" {
    push("(attr exclude_from_pos_files exclude_from_bom)")
  } else if p.pads[0].drill > 0 {
    push("(attr through_hole)")
  } else if !lib && p.fit == "DNP" {
    push("(attr smd dnp)")
  } else {
    push("(attr smd)")
  }
  for layer in ["F.Fab", "F.CrtYd"] {
    push(
      "(fp_rect (start -\{x} -\{y}) (end \{x} \{y}) (stroke (width 0.05)(type default)) (fill none) (layer \"\{layer}\"))",
    )
  }
  for k, a in p.pads {
    let typ = if a.drill == 0 {
      if p.footprint == "FTG256" {
        "smd circle"
      } else {
        "smd rect"
      }
    } else if p.footprint == "NPTH" || a.id.has_prefix("NP") {
      "np_thru_hole circle"
    } else if a.w != a.h && r_interfaces(rev) {
      "thru_hole oval"
    } else if k == 0 && p.id != "J3" {
      "thru_hole rect"
    } else {
      "thru_hole circle"
    }
    let pads = if (rev == "J" || uses_k_stack(rev)) &&
      p.id == "U23" &&
      a.id == "57" {
      for layer in ["F.Mask", "F.Paste"] {
        for window in @opt.ep_windows(layer == "F.Paste") {
          let pts = window.map(q => "(xy " + pos(q.0, q.1) + ")").join(" ")
          push(
            "(fp_poly (pts " +
            pts +
            ")(stroke (width 0)(type default))(fill solid)(layer \"" +
            layer +
            "\"))",
          )
        }
      }
      "(layers \"F.Cu\")"
    } else if a.drill == 0 {
      if p.fit == "BARE" || p.fit == "DNP" {
        "(layers \"F.Cu\" \"F.Mask\")"
      } else {
        "(layers \"F.Cu\" \"F.Paste\" \"F.Mask\")"
      }
    } else if r_interfaces(rev) && a.w != a.h {
      let len = if p.id == "J35" { 2500 } else { a.w.max(a.h) - 400 }
      "(drill oval \{pos(if a.w>a.h {len}else{a.drill},if a.w>a.h {a.drill}else{len})})(layers \"*.Cu\" \"*.Mask\")"
    } else {
      "(drill \{mm(a.drill)})(layers \"*.Cu\" \"*.Mask\")"
    }
    let n = pcb_net(p, a)
    let net = if lib || n == "" { "" } else { "(net \{nets[n]} \"\{n}\")" }
    push(
      "(pad \"\{if a.id.has_prefix("NP"){""}else{a.id}}\" \{typ} (at \{pos(a.x-p.x,if lib && @opt.rear(p) {p.y-a.y} else {a.y-p.y})})(size \{pos(a.w,a.h)}) \{pads} \{net})",
    )
  }
  push(")")
  if !lib && @opt.rear(p) {
    out
    .to_string()
    .replace_all(old="\"F.", new="\"B.")
    .replace_all(old="(effects ", new="(effects (justify mirror) ")
    .replace_all(old="(effects(", new="(effects (justify mirror)(")
  } else {
    out.to_string()
  }
}

///|
fn finish_board(
  out : StringBuilder,
  nets : Map[String, Int32],
  parts : Array[@t1.Part],
  rev : String,
  width : Int32,
  height : Int32,
  planes : Array[@t1.Zone]?,
  ground_gap : Int32,
) -> String {
  fn push(s : String) -> Unit {
    out.write_string(s + "\n")
  }
  for
    z in (if planes is Some(zones) {
      zones
    } else if onboard(rev) {
      dense_planes(rev)
    } else {
      @opt.zones(width, height)
    }) {
    let xy = z.polygon.map(p => "(xy \{pos(p.0,p.1)})").join(" ")
    push(
      "(zone (net \{nets[z.net]})(net_name \"\{z.net}\")(layer \"\{z.layer}\")(hatch edge 0.5)(connect_pads yes(clearance \{if ground_gap > 0 && z.net=="GND" {mm(ground_gap)}else if rev == "I" || rev == "J" || uses_k_stack(rev) { "0.135" } else { "0.16" }}))(min_thickness 0.15)(fill yes(thermal_gap 0.3)(thermal_bridge_width 0.3))(polygon (pts \{xy})))",
    )
  }
  fn silk(x : Int32, y : Int32, s : String) -> Unit {
    push(
      "(gr_text \"\{s}\" (at \{pos(x,y)}) (layer \"F.SilkS\")(effects(font(size 1 1)(thickness 0.15))))",
    )
  }
  silk(18600, 7800, "T1 / " + rev)
  if onboard(rev) {
    if planes is None {
      silk(16000, 103600, "+ SOM12 -")
    } else {
      for p in parts {
        if p.id == "J1" {
          silk(p.x + 1700, p.y - 4000, "+ SOM12 -")
        }
      }
    }
    silk(96500, 91600, "+ IN12 -")
    for p in parts {
      if p.id.has_prefix("J") && p.group.has_prefix("CAN") {
        silk(
          p.x,
          if planes is None {
            102900
          } else {
            p.y - 4700
          },
          p.group + (if p.pads[0].x > p.x { " G H L" } else { " L H G" }),
        )
      }
    }
  } else {
    silk(
      if rev == "B" {
        16000
      } else {
        28600
      },
      if rev == "B" {
        117800
      } else {
        107600
      },
      "+ SOM12 -",
    )
    silk(96500, 91600, "+ IN12 -")
    silk(49500, 29800, "TX RX - G")
    silk(
      if rev == "B" {
        125800
      } else {
        120900
      },
      if rev == "B" {
        67800
      } else {
        66400
      },
      "3V CLK MI MO CS G",
    )
    silk(36500, 93400, "FET3588-C / 1.5 mm")
    for
      (x, y, s) in [
        (15000, 33000, "P1"),
        (58000, 33000, "P2"),
        (14500, 67200, "P3"),
        (58500, 67200, "P4"),
      ] {
      silk(x, y, s)
    }
    for i in 0..<2 {
      silk(
        parts.iter().find_first(p => p.id == "M\{i+1}").unwrap().x,
        64400,
        if i == 0 {
          "A / USB UP"
        } else {
          "B / USB UP"
        },
      )
    }
    silk(27000, 103000, "LOGIC ONLY")
    for i in 0..<6 {
      let phy = parts.iter().find_first(p => p.id == "U\{i+10}").unwrap()
      silk(phy.x, phy.y + 14200, "CAN\{i}   L H G")
    }
  }
  push(
    "(gr_rect (start 0 0)(end \{pos(width,height)})(stroke (width 0.05)(type default))(fill none)(layer \"Edge.Cuts\"))",
  )
  push(")")
  out.to_string()
}

///|
fn dense_rules(rev : String) -> String {
  let (diameter, drill) = if s_layout(rev) {
    ("0.4", "0.2")
  } else if rev == "I" ||
    rev == "J" ||
    rev == "K" ||
    rev == "L" ||
    rev == "M" ||
    rev == "N" ||
    rev == "O" ||
    rev == "P" ||
    rev == "Q" ||
    rev == "R" {
    ("0.45", "0.2")
  } else if ["E", "F", "G", "H"].contains(rev) {
    ("0.4", "0.2")
  } else {
    ("0.35", "0.15")
  }
  let settings =
    $|{
    $| "board":{"design_settings":{"rules":{"min_hole_clearance":0.2,"min_clearance":0.1,"min_track_width":0.12,"min_via_diameter":\{diameter},"min_through_hole_diameter":\{drill},"min_via_annular_width":0.1,"min_hole_to_hole":0.2,"min_copper_edge_clearance":0.4}}},
    $| "net_settings":{"classes":[{"name":"Default","clearance":0.1,"track_width":0.12,"via_diameter":\{diameter},"via_drill":\{drill}}],"meta":{"version":3}},
    $| "meta":{"filename":"T1-\{rev}.kicad_pro","version":1}
    $|}
  if uses_k_stack(rev) {
    settings.replace_all(
      old="\"track_width\":0.12,",
      new="\"track_width\":0.12,\"diff_pair_width\":0.16,\"diff_pair_gap\":0.24,",
    )
  } else {
    settings
  }
}

///|
let rules : String =
  #|{
  #| "board":{"design_settings":{"rules":{"min_clearance":0.15,"min_track_width":0.15,"min_via_diameter":0.5,"min_through_hole_diameter":0.25,"min_via_annular_width":0.12,"min_hole_to_hole":0.25,"min_copper_edge_clearance":0.4,"min_silk_clearance":0.15,"min_silk_text_height":0.8,"min_silk_text_thickness":0.12}}},
  #| "net_settings":{"classes":[{"name":"Default","clearance":0.15,"track_width":0.16,"via_diameter":0.5,"via_drill":0.25,"diff_pair_width":0.16,"diff_pair_gap":0.24}],"meta":{"version":3}},
  #| "meta":{"filename":"T1-B.kicad_pro","version":1}
  #|}
