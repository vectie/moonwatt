///|
fn passive_symbol(p : @t1.Part) -> Bool {
  p.pads.length() == 2 && !p.id.has_prefix("J")
}

///|
fn pinloc(p : @t1.Part, j : Int32) -> (Int32, Int32, Int32) {
  let dx = if passive_symbol(p) { 7620 } else { 22860 }
  (
    if j % 2 == 0 {
      -dx
    } else {
      dx
    },
    j / 2 * 2540,
    if j % 2 == 0 {
      0
    } else {
      180
    },
  )
}

///|
fn properties(p : @t1.Part, x : Int32, y : Int32) -> String {
  let out = StringBuilder()
  for
    i, (key, value) in [
      ("Reference", p.id),
      ("Value", p.value),
      ("Footprint", land(p)),
      ("MPN", p.mpn),
      ("Fit", p.fit),
    ] {
    let hidden = if i >= 2 { "(hide yes)" } else { "" }
    out.write_string(
      "(property \"\{key}\" \"\{value}\" (at \{pos(x,y-7620+i*2540)} 0)(effects(font(size 1.27 1.27))\{hidden}))\n",
    )
  }
  out.to_string()
}

///|
fn symbol(p : @t1.Part, lib : Bool) -> String {
  let out = StringBuilder()
  let label = "T1_" + p.id
  let name = if lib { label } else { "T1:" + label }
  let rows = (p.pads.length() + 1) / 2
  out.write_string(
    "(symbol \"\{name}\"(pin_names(offset 0.762))(exclude_from_sim no)(in_bom yes)(on_board yes)\n",
  )
  out.write_string(properties(p, 0, 0))
  fn line(xy : String) -> Unit {
    out.write_string(
      "(polyline(pts \{xy})(stroke(width 0.254)(type default))(fill(type none)))\n",
    )
  }
  out.write_string("(symbol \"\{label}_0_1\"\n")
  if passive_symbol(p) && p.id.has_prefix("C") {
    line("(xy -2.54 0)(xy -0.635 0)")
    line("(xy 2.54 0)(xy 0.635 0)")
    for dx in ["-0.635", "0.635"] {
      line("(xy \{dx} -1.9)(xy \{dx} 1.9)")
    }
    if p.id == "C21" {
      line("(xy -2.2 1.2)(xy -1.2 1.2)")
      line("(xy -1.7 0.7)(xy -1.7 1.7)")
    }
  } else if p.footprint == "SMA" {
    line("(xy -2.54 0)(xy -1.27 0)(xy 1.27 1.8)(xy 1.27 -1.8)(xy -1.27 0)")
    line("(xy -1.27 -1.8)(xy -1.27 1.8)")
    line("(xy 1.27 0)(xy 2.54 0)")
  } else {
    let shape = if passive_symbol(p) {
      "(start -2.54 1.016)(end 2.54 -1.016)"
    } else {
      "(start -17.78 2.54)(end 17.78 -\{mm(rows*2540)})"
    }
    out.write_string(
      "(rectangle\{shape}(stroke(width 0.254)(type default))(fill(type background)))\n",
    )
  }
  out.write_string(")\n")
  out.write_string("(symbol \"\{label}_1_1\"\n")
  for j, a in p.pads {
    if p.footprint == "NPTH" || a.id.has_prefix("NP") {
      continue
    }
    let (dx, dy, angle) = pinloc(p, j)
    let text = if passive_symbol(p) { "~" } else { pin_name(a) }
    out.write_string(
      "(pin passive line(at \{pos(dx,-dy)} \{angle})(length 5.08)(name \"\{text}\"(effects(font(size 0.8 0.8))))(number \"\{a.id}\"(effects(font(size 1 1)))))\n",
    )
  }
  out.write_string("))\n")
  out.to_string()
}

///|
/// Flat sheet with exact pin labels and explicit intentional no-connects.
/// Passive module pins allow checking net equivalence without claiming ERC
/// can establish direction or voltage compatibility inside closed modules.
fn schematic(parts : Array[@t1.Part], rev~ : String = "B") -> String {
  let out = StringBuilder()
  fn push(s : String) -> Unit {
    out.write_string(s + "\n")
  }
  let dense = onboard(rev)
  let paper = if rev == "R" || rev == "S" || rev == "T" {
    "\"User\" 2600 1290"
  } else if dense {
    "\"A0\""
  } else {
    "\"A1\""
  }
  push(
    "(kicad_sch (version 20231120) (generator \"moonwatt\")(uuid \"\{uid(0)}\")(paper \{paper})(title_block(title \"T1 Compute / pilot\")(rev \"\{rev}\"))",
  )
  push("(lib_symbols")
  for p in parts {
    push(symbol(p, false))
  }
  push(")")
  let headings = if dense {
    [
      "HOST / VISION",
      "SOM / BOOT",
      "INPUTS / 5 V",
      "DUAL RT / IMU",
      "UART / CLOCK",
      "CAN 0 / 1 / 2",
      "CAN 3 / 4 / 5",
      "ARTIX / JTAG",
      "BYPASS / RF",
      "BUCK / PG",
      "TEST PADS",
      ..if rev == "R" || rev == "S" || rev == "T" {
        r_groups
      } else {
        []
      },
    ]
  } else {
    [
      "HOST / VISION", "SOM / BOOT", "12 V / 5 V", "REAL TIME / SPI", "UART / TIMING",
      "CAN 0 + 1", "CAN 2 + 3", "CAN 4 + 5",
    ]
  }
  let positions = Array::make(headings.length(), 49530)
  for i, heading in headings {
    push(
      "(text \"0\{i+1}   \{heading}\"(exclude_from_sim no)(at \{pos(63500+i*101600,25400)} 0)(effects(font(size 3 3)(thickness 0.45)))(uuid \"\{uid(800+i)}\"))",
    )
  }
  for
    i, note in [
      if rev == "R" || rev == "S" || rev == "T" {
        if rev == "T" {
          "T1 COMPUTE   /   REV T     +     DESIGN REVIEW   DO NOT FABRICATE"
        } else if rev == "S" {
          "T1 COMPUTE   /   REV S     +     DESIGN REVIEW   DO NOT FABRICATE"
        } else {
          "T1 COMPUTE   /   REV R     +     OPEN CIRCUITS   DO NOT FABRICATE"
        }
      } else {
        "T1 COMPUTE   /   REV \{rev}     +     PILOT"
      },
      "J1 and J2 require external protection at 12 V. Never connect the traction pack.",
      "P3.87 enables U6 and U5. R4 links gated 3.3 V to UART9. R32 and R35 are DNP.",
      "CAN port pin order 1 L, 2 H, 3 reference. J4 is raw debug. No motion or stop authority.",
    ] {
    push(
      "(text \"\{note}\"(exclude_from_sim no)(at \{pos(26000,(if (rev=="R" || rev=="S"||rev=="T") {1220000} else if dense {767000} else {539000})+8000*i)} 0)(effects(font(size 2 2))(justify left))(uuid \"\{uid((if (rev=="R" || rev=="S"||rev=="T") {900}else{820})+i)}\"))",
    )
  }
  for i, p in parts {
    let height = ((p.pads.length() + 1) / 2 + 6) * 2540
    let col = if dense {
      match p.group.replace_all(old="Rear ", new="") {
        "Vision" => 0
        "Compute" => if ["P1", "P2", "J4"].contains(p.id) { 0 } else { 1 }
        "Input" | "RT5" | "AUX5" | "Mount" => 2
        "Control" | "Realtime" | "MCU bypass" | "VDDA" | "Reset" => 3
        "Link" | "Timing" | "Clock" | "Boot" | "Telemetry" => 4
        "CAN0" | "CAN1" | "CAN2" => 5
        "CAN3" | "CAN4" | "CAN5" => 6
        "Fabric" | "Config" | "Radio" | "Crystal" | "Match" => 7
        "FPGA bulk" | "FPGA bypass" | "RF bypass" | "RF feed" => 8
        "Buck" | "Sequence" | "Sense" => 9
        group =>
          if rev == "R" || rev == "S" || rev == "T" {
            r_column(group)
          } else {
            10
          }
      }
    } else {
      match p.group {
        "Vision" => 0
        "Compute" => if ["P1", "P2", "J4"].contains(p.id) { 0 } else { 1 }
        "Input" | "RT5" | "AUX5" | "Mount" => 2
        "Control" | "Telemetry" => 3
        "Link" | "Timing" => 4
        "CAN0" | "CAN1" => 5
        "CAN2" | "CAN3" => 6
        _ => 7
      }
    }
    let x = 63500 + 101600 * col
    let y = positions[col]
    let dnp = if p.fit == "DNP" { "yes" } else { "no" }
    let fit = if p.fit == "BARE" { "no" } else { "yes" }
    let id = uid(i + 1)
    push(
      "(symbol(lib_id \"T1:T1_\{p.id}\")(at \{pos(x,y)} 0)(unit 1)(exclude_from_sim no)(in_bom \{fit})(on_board yes)(dnp \{dnp})(uuid \"\{id}\")",
    )
    push(properties(p, x, y))
    for j, a in p.pads {
      if p.footprint == "NPTH" || a.id.has_prefix("NP") {
        continue
      }
      push(
        "(pin \"\{a.id}\" (uuid \"\{uid(1000+i*(if dense {300} else {200})+j)}\"))",
      )
    }
    push(
      "(instances (project \"T1-\{rev}\" (path \"/\{uid(0)}\"(reference \"\{p.id}\")(unit 1)))))",
    )
    for j, a in p.pads {
      if p.footprint == "NPTH" || a.id.has_prefix("NP") {
        continue
      }
      let (dx, dy, _) = pinloc(p, j)
      let here = pos(x + dx, y + dy)
      let pt = (if rev == "R" || rev == "S" || rev == "T" {
          300000
        } else {
          100000
        }) +
        i * (if dense { 600 } else { 500 }) +
        j * 2
      if a.net == "" {
        push("(no_connect(at \{here})(uuid \"\{uid(pt)}\"))")
      } else {
        let there = pos(x + dx + (if dx < 0 { -2540 } else { 2540 }), y + dy)
        let (angle, justify) = if dx < 0 { (180, "right") } else { (0, "left") }
        push(
          "(wire(pts(xy \{here})(xy \{there}))(stroke(width 0)(type default))(uuid \"\{uid(pt)}\"))",
        )
        push(
          "(global_label \"\{a.net}\"(shape bidirectional)(at \{there} \{angle})(effects(font(size 0.8 0.8))(justify \{justify}))(uuid \"\{uid(pt+1)}\"))",
        )
      }
    }
    positions[col] += height
  }
  push("(sheet_instances(path \"/\"(page \"1\"))))")
  out.to_string()
}

///|
fn libraries(
  dir : String,
  parts : Array[@t1.Part],
  rev~ : String = "B",
) -> Unit raise {
  let folder = dir + "/T1.pretty"
  if !@fs.path_exists(folder) {
    @fs.create_dir(folder)
  }
  let names : Set[String] = Set([])
  let symbols = StringBuilder()
  symbols.write_string(
    "(kicad_symbol_lib(version 20231120)(generator \"moonwatt\")\n",
  )
  for i, p in parts {
    if !names.contains(land_name(p)) {
      names.insert(land_name(p))
      @fs.write_string_to_file(
        folder + "/" + land_name(p) + ".kicad_mod",
        footprint(p, i, Map([]), true, rev~),
      )
    }
    symbols.write_string(symbol(p, true))
  }
  @fs.write_string_to_file(dir + "/T1.kicad_sym", symbols.to_string() + ")\n")
  for (kind, suffix) in [("fp", "pretty"), ("sym", "kicad_sym")] {
    @fs.write_string_to_file(
      dir + "/" + kind + "-lib-table",
      "(\{kind}_lib_table (version 7)(lib (name \"T1\")(type \"KiCad\")(uri \"${KIPRJMOD}/T1.\{suffix}\")(options \"\")(descr \"T1 Rev \{rev} review\")))\n",
    )
  }
}
