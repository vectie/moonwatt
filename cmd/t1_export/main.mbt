///|
/// Revisions sharing S's placement, reference planes and via rules.
fn s_layout(rev : String) -> Bool {
  ["S", "T", "U"].contains(rev)
}

///|
fn r_interfaces(rev : String) -> Bool {
  rev == "R" || s_layout(rev)
}

///|
fn uses_k_stack(rev : String) -> Bool {
  ["K", "L", "M", "N", "O", "P", "Q"].contains(rev) || r_interfaces(rev)
}

///|
fn onboard(rev : String) -> Bool {
  [
    "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S",
    "T", "U",
  ].contains(rev)
}

///|
fn main {
  let args = @env.args()
  if args
    is [
      _,
      "--co-place"
      | "--respace"
      | "--resynth"
      | "--usb"
      | "--corridor"
      | "--optimize"
      | "--j33"
      | "--vbus"
      | "--j33-loop"
      | "--j33-switch"
      | "--j33-dual",
      design,
      dir,
    ] {
    j_compile(
      design,
      dir,
      respace=args[1] != "--co-place",
      islands=[
        "--resynth", "--usb", "--corridor", "--optimize", "--j33", "--vbus", "--j33-loop",
        "--j33-switch", "--j33-dual",
      ].contains(args[1]),
      dual=args[1] == "--j33-dual",
      switching=args[1] == "--j33-switch",
      balance=args[1] == "--j33-loop",
      share=args[1] == "--vbus",
      socket=args[1] == "--j33",
      auto=args[1] == "--optimize",
      corridor=args[1] == "--corridor",
      usb=args[1] == "--usb",
    ) catch {
      e => abort(e.to_string())
    }
    return
  }
  if args is [_, "--fanout", design, dir] {
    fanout(design, dir)
    return
  }
  if args is [_, "--ordered", design, dir] {
    h_ordered(design, dir)
    return
  }
  if args is [_, "--regions", design, dir] {
    g_export(design, dir)
    return
  }
  if args is [_, "--replan", config, out] {
    g_trial(config, out)
    return
  }
  if args is [_, "--bundle", profile, dir] {
    compile_bundle(profile, dir)
    return
  }
  if args is [_, "--joint", profile, dir] {
    compile_joint(profile, dir)
    return
  }
  if args is [_, "--wolong", root, out] {
    @fs.write_string_to_file(out, wl_catalog(root).stringify(indent=2))
    return
  }
  if args is [_, "--robust", profile, dir] {
    compile_robust(profile, dir)
    return
  }
  if args is [_, "--sourcing", source, dir] {
    write_sourcing(source, dir)
    return
  }
  if args is [_, "--assess", library, elf, drc, out, .. rest] {
    guard rest.length() <= 1 else {
      fail("Only one optional D source directory")
    }
    assessment(library, elf, drc, out, rest.get(0))
    return
  }
  if args is [_, "--bank-search", prefix, out] {
    @fs.write_string_to_file(out, bank_search(prefix).stringify(indent=2))
    return
  }
  if args is [_, "--power-review", library, elf] {
    println(power_review(library, elf).stringify(indent=2))
    return
  }
  if args is [_, "--tree", design, dir] {
    compile_tree(design, dir)
    return
  }
  if args is [_, "--elf-trial", source, dir] {
    elf_trial(source, dir)
    return
  }
  if args is [_, "--global", design, dir] {
    compile_global(design, dir)
    return
  }
  if args is [_, "--vbus-dc", before, after] {
    println(q_report(i_baseline(before), i_baseline(after)).stringify())
    return
  }
  if args is [_, "--check-t2", review, dir] {
    t2_review(review, dir) catch {
      e => abort(e.to_string())
    }
    return
  }
  if args is [_, "--compile", design, dir] {
    compile_t2(design, dir)
    return
  }
  let revisions = args.filter(s => {
    [
      "--rev-c", "--rev-d", "--rev-e", "--rev-f", "--rev-g", "--rev-h", "--rev-i",
      "--rev-j", "--rev-k", "--rev-l", "--rev-m", "--rev-n", "--rev-o", "--rev-p",
      "--rev-q", "--rev-r", "--rev-s", "--rev-t", "--rev-u",
    ].contains(s)
  })
  let rev = match revisions {
    [] => "B"
    ["--rev-c"] => "C"
    ["--rev-d"] => "D"
    ["--rev-e"] => "E"
    ["--rev-f"] => "F"
    ["--rev-g"] => "G"
    ["--rev-h"] => "H"
    ["--rev-i"] => "I"
    ["--rev-j"] => "J"
    ["--rev-k"] => "K"
    ["--rev-l"] => "L"
    ["--rev-m"] => "M"
    ["--rev-n"] => "N"
    ["--rev-o"] => "O"
    ["--rev-p"] => "P"
    ["--rev-q"] => "Q"
    ["--rev-r"] => "R"
    ["--rev-s"] => "S"
    ["--rev-t"] => "T"
    ["--rev-u"] => "U"
    _ => fail("Choose one revision")
  }
  let c = rev == "C"
  let d = onboard(rev)
  let name = "T1-" + rev + "."
  let options = args.filter(s => !revisions.contains(s))
  if options is [_, "--audit-u", dir, review] {
    r_audit(dir, review, tag="U")
    return
  }
  if options is [_, "--audit-t", dir, review] {
    r_audit(dir, review, tag="T")
    return
  }
  if options is [_, "--audit-s", dir, review] {
    r_audit(dir, review, tag="S")
    return
  }
  if options is [_, "--audit-r", dir, review] {
    r_audit(dir, review)
    return
  }
  if options is [_, "--partial-r", file, output] {
    readback(file, output, "R", allow_partial=true)
    return
  }
  if options is [_, "--search-q", dir] {
    search_q(dir)
    return
  }
  if options is [_, "--search-p", dir] {
    search_p(dir)
    return
  }
  if options is [_, "--search-o", dir] {
    search_o(dir)
    return
  }
  if options is [_, "--search-n", dir] {
    search_n(dir)
    return
  }
  if options is [_, "--search-m", dir] {
    search_m(dir)
    return
  }
  if options is [_, "--check-windows", dir] &&
    ["J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U"].contains(rev) {
    for ext in ["F_Mask.gts", "F_Paste.gtp"] {
      check_j_windows(
        @fs.read_file_to_string(dir + "/T1-" + rev + "-" + ext),
        ext == "F_Paste.gtp",
      )
    }
    println("U23: matched 16 mask and 16 stencil regions in KiCad plots")
    return
  }
  if options is [_, "--search-l", dir] {
    search_l(dir)
    return
  }
  if options is [_, "--search-k", dir] {
    search_k(dir)
    return
  }
  if options is [_, "--search-j", dir] {
    search_j(dir)
    return
  }
  if options is [_, "--search-i", dir] {
    search_i(dir)
    return
  }
  if options is [_, "--search-h", dir] {
    search_h(dir)
    return
  }
  if options is [_, "--search-g", dir] {
    search_g(dir)
    return
  }
  if options is [_, "--search-f", dir] {
    search_f(dir)
    return
  }
  if options is [_, "--search-e", dir] {
    search_e(dir)
    return
  }
  if options is [_, "--search-d", dir] {
    search_d(dir)
    return
  }
  if options is [_, "--compare", dir] {
    compare_files(dir, rev)
    return
  }
  if options is [_, "--check-cam", dir] {
    guard !d else { fail("Six-layer CAM checks do not apply to " + rev) }
    let pcb = dir + "/" + name + "kicad_pcb"
    let board = @pcb.Board::parse(
      @fs.read_file_to_string(pcb),
      path=name + "kicad_pcb",
    )
    let files = []
    for f in @fs.read_dir(dir + "/cam") {
      if f.has_suffix(".gbr") || f.has_suffix(".drl") {
        files.push((f, @fs.read_file_to_string(dir + "/cam/" + f)))
      }
    }
    let audit = board.check_cam(files, six_layer_top=true)
    @fs.write_string_to_file(
      dir + "/cam.json",
      audit.stringify(indent=2) + "\n",
    )
    guard audit
      is {
        "result": {
          "structural_check_passed": true,
          "unexpected_drills": 0,
          ..
        },
        ..
      } &&
      files.length() == 13 else {
      fail("CAM mismatch")
    }
    return
  }
  if options is [_, "--check-copper", file, output] {
    readback(file, output, rev)
    return
  }
  guard options is [_, dir] else { fail("Supply an existing output directory") }
  fn write(ext : String, data : String) -> Unit raise {
    @fs.write_string_to_file(dir + "/" + name + ext, data)
  }
  let (ps, traces, width, height) = if s_layout(rev) {
    let r = if rev == "U" {
      u_design(dir)
    } else if rev == "T" {
      t_design(dir)
    } else {
      s_design(dir)
    }
    (r.parts, r.traces, r.width, r.height)
  } else if rev == "R" {
    let r = r_design(dir)
    (r.parts, r.traces, r.width, r.height)
  } else if rev == "Q" {
    let r = q_selected(i_baseline("public/t1-p/T1-P."))
    (r.parts, r.traces, r.width, r.height)
  } else if rev == "P" {
    let r = p_selected(i_baseline("public/t1-o/T1-O."))
    (r.parts, r.traces, r.width, r.height)
  } else if rev == "O" {
    let r = o_selected(i_baseline("public/t1-n/T1-N."))
    (r.parts, r.traces, r.width, r.height)
  } else if rev == "N" {
    let r = n_selected(i_baseline("public/t1-m/T1-M."))
    (r.parts, r.traces, r.width, r.height)
  } else if rev == "M" {
    let r = m_selected(i_baseline("public/t1-l/T1-L."))
    (r.parts, r.traces, r.width, r.height)
  } else if rev == "L" {
    let r = l_selected(i_baseline("public/t1-k/T1-K."))
    (r.parts, r.traces, r.width, r.height)
  } else if rev == "K" {
    let r = k_selected(i_baseline("public/t1-j/T1-J."))
    (r.parts, r.traces, r.width, r.height)
  } else if d {
    let ps = dense_parts(rev)
    (
      ps,
      route(
        ps,
        width=@opt.D_WIDTH,
        height=@opt.D_HEIGHT,
        mode=match rev {
          "J" => 9
          "I" => 8
          "H" => 7
          "G" => 6
          "F" => 5
          "E" => 4
          _ => 3
        },
      ),
      @opt.D_WIDTH,
      @opt.D_HEIGHT,
    )
  } else if c {
    let (w, report) = optimized()
    println("Winner: " + @json.to_json(w.metrics).stringify())
    write("search.json", report.stringify(indent=2) + "\n")
    (w.ps, w.traces, w.t.width, w.t.height)
  } else {
    let ps = @t1.carrier()
    (ps, route(ps), @t1.WIDTH, @t1.HEIGHT)
  }
  write(
    "kicad_pro",
    if d {
      dense_rules(rev)
    } else {
      rules.replace_all(old="T1-B.", new=name)
    },
  )
  write("bom.csv", bom(ps, rev~, width~, height~))
  if !d {
    let (parts, place) = assembly(ps)
    write("JLC-BOM.csv", parts)
    write("JLC-CPL.csv", place)
  }
  if uses_k_stack(rev) {
    write(
      "contacts.csv",
      k_contacts(ps, usb_x=if s_layout(rev) { 37000 } else { 35000 }),
    )
  }
  write("pins.csv", pinmap(ps))
  write("placement.csv", positions(ps))
  if !d {
    write("fit.svg", template(ps, rev~, width~, height~))
  }
  write("kicad_sch", schematic(ps, rev~))
  libraries(dir, ps, rev~)
  write("kicad_pcb", board(ps, traces, rev~, width~, height~))
  let packet : Json = {
    "parts": ps,
    "traces": traces,
    "planes": if d {
      dense_planes(rev)
    } else {
      @opt.zones(width, height)
    },
    "buses": @t1.trunks(),
  }
  write("json", packet.stringify())
  println(
    "\{ps.length()} footprints, \{net_ids(ps).length()} nets, \{traces.length()} track/via records",
  )
}
