///|
fn dense_parts(rev : String) -> Array[@t1.Part] {
  match rev {
    "J" => j_parts()
    "G" | "H" | "I" => @opt.rev_g()
    "F" => @opt.rev_f()
    "E" => @opt.rev_e()
    _ => @opt.rev_d()
  }
}

///|
/// Parse a separately refilled board and find a copper witness from the
/// first pad of each active net to each other pad, across every layer.
fn readback(
  file : String,
  output : String,
  rev : String,
  allow_partial~ : Bool = false,
) -> Unit raise {
  let d = onboard(rev)
  let b = @pcb.Board::parse(@fs.read_file_to_string(file), path=file)
  let copper = @pcb.Copper::new(b)
  let groups : Map[String, Array[String]] = Map([])
  for
    p in (if rev == "R" || rev == "S" || rev == "T" {
      let stem = file.strip_suffix("kicad_pcb").unwrap().to_owned()
      i_baseline(stem).parts
    } else if rev == "Q" {
      q_selected(i_baseline("public/t1-p/T1-P.")).parts
    } else if rev == "P" {
      p_selected(i_baseline("public/t1-o/T1-O.")).parts
    } else if rev == "O" {
      o_selected(i_baseline("public/t1-n/T1-N.")).parts
    } else if rev == "N" {
      n_selected(i_baseline("public/t1-m/T1-M.")).parts
    } else if rev == "M" {
      m_selected(i_baseline("public/t1-l/T1-L.")).parts
    } else if rev == "L" {
      l_selected(i_baseline("public/t1-k/T1-K.")).parts
    } else if rev == "K" {
      k_selected(i_baseline("public/t1-j/T1-J.")).parts
    } else if d {
      dense_parts(rev)
    } else {
      @t1.carrier()
    }) {
    for a in p.pads {
      if a.net != "" {
        groups.get_or_init(a.net, () => []).push(p.id + ":" + a.id)
      }
    }
  }
  let plan = []
  for net, pads in groups {
    guard pads.length() > 1 else { fail("Dangling " + net) }
    for i in 1..<pads.length() {
      plan.push((net, pads[0], pads[i]))
    }
  }
  guard copper.path_bundle(plan)
    is {
      "paths": Object(paths),
      "reports": Object(reports),
      "sha256": String(sha),
      ..
    } else {
    fail("Copper audit missing")
  }
  guard paths.length() == plan.length() && reports.length() == groups.length() else {
    fail("Incomplete board check")
  }
  let mut partial = 0
  for net, r in reports {
    guard r
      is {
        "status": "connected",
        "shorts": 0,
        "unsupported": 0,
        "islands": 1,
        ..
      } else {
      if !allow_partial {
        fail(net + " " + r.stringify())
      }
      partial += 1
    }
  }
  for pair, path in paths {
    guard path is [_, ..] else { if !allow_partial { fail("Open " + pair) } }
  }
  let contours : Array[Json] = []
  for z in (if d { dense_planes(rev) } else { @t1.planes() }) {
    guard copper.path_bundle([], reference=Some((z.net, z.layer)))
      is {
        "reference": { "fills": Array(ids), .. },
        "geometry": Object(geometry),
        ..
      } else {
      fail(z.layer)
    }
    for id in ids {
      guard id is Number(key, ..) &&
        geometry[key.to_int().to_string()]
        is { "layer": String(layer), "d": String(d), .. } &&
        layer == z.layer else {
        fail("Missing fill on " + z.layer)
      }
      contours.push({ "layer": z.layer, "net": z.net, "d": d })
    }
  }
  let packet : Json = {
    "refilled_sha256": sha,
    "nets": reports,
    "connections": paths.values().filter(x => x is [_, ..]).count(),
    "contours": contours,
  }
  if (allow_partial || rev == "S" || rev == "T") && packet is Object(fields) {
    fields["partial_nets"] = @json.to_json(partial)
    fields["attempted"] = @json.to_json(plan.length())
  }
  @fs.write_string_to_file(output, packet.stringify() + "\n")
  println(
    "\{reports.length()} nets, \{paths.values().filter(x=>x is [_,..]).count()} paths, \{contours.length()} fills",
  )
}
