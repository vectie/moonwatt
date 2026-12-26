///|
/// Controlled sensitivity, using the same copper reduction, tolerance masks,
/// feedback extremes and PWM phases as the board acceptance calculation.
/// Report out-of-window results instead of aborting on the first such result.
fn power_corner(model : @power.Pdn, retain : Double) -> Json raise {
  let mut low = 2.0
  let mut high = 0.0
  let mut pm = 180.0
  let mut bad_voltage = 0
  let mut bad_loop = 0
  for mask in 0..<16 {
    let drive = { ..q_mixed(mask), retain, }
    let band = model.band(drive, cff_pf=680, regulator=Some(q_limit(0)))
    if band.crossings != 1 || band.margin_deg < 45 {
      bad_loop += 1
    }
    pm = pm.min(band.margin_deg)
    let a = o_envelope(model, drive, 680, Some(q_limit(-1)), 4)
    let b = o_envelope(model, drive, 680, Some(q_limit(1)), 4)
    low = low.min(a.minimum_v).min(b.minimum_v)
    high = high.max(a.maximum_v).max(b.maximum_v)
    if p_margin(a, b) < 0 {
      bad_voltage += 1
    }
  }
  {
    "retain": retain,
    "min_v": low,
    "max_v": high,
    "margin_mv": (low - 0.98).min(1.05 - high) * 1000,
    "phase_deg": pm,
    "voltage_masks_outside": bad_voltage,
    "loop_masks_outside": bad_loop,
  }
}

///|
fn review_hash(file : String) -> String raise {
  @crypto.bytes_to_hex_string(@crypto.sha256(@fs.read_file(file)))
}

///|
fn power_trace(g : Geometry, net : String) -> Json {
  let mut mm = 0.0
  let mut narrow = 0.0
  let mut vias = 0
  let mut resistance = 0.0
  let mut width = 0
  for t in g.traces {
    if t.net != net {
      continue
    }
    if t.layer == "via" {
      vias += 1
      continue
    }
    let length = @opt.length(t)
    mm += length
    if t.width < 200 {
      narrow += length
    }
    if width == 0 || t.width < width {
      width = t.width
    }
    let thickness = if t.layer.has_prefix("In") { 15.2 } else { 35.0 }
    resistance += 17240.0 * length / thickness / t.width.to_double()
  }
  let refs = g.parts.filter(p => p.pads.any(a => a.net == net)).map(p => p.id)
  {
    "net": net,
    "refs": refs,
    "track_mm": mm,
    "below_200um_mm": narrow,
    "min_um": width,
    "vias": vias,
    "has_plane": g.planes.any(z => z.net == net),
    "track_sum_mohm": resistance,
  }
}

///|
/// Keep repeated pads. ELF uses the same logical number for several lands.
fn power_placement(
  pins : Array[(String, String, String, Int32, Int32)],
  ic : String,
  inductor : String,
  sw : String,
  vin : String,
  pgnd : String,
  cap : String,
) -> Json raise {
  let nearest = (refdes, net, other, pin) => {
    let mut best = 1000000.0
    for (r, n, s, x, y) in pins {
      if r != refdes ||
        s != net ||
        (pin != "" && n != pin && !n.has_prefix(pin + "_")) {
        continue
      }
      for (rr, _, ss, u, v) in pins {
        if rr == other && ss == net {
          best = best.min(@opt.distance(x, y, u, v))
        }
      }
    }
    best
  }
  let span = nearest(ic, sw, inductor, "")
  // Match the original decoupler by designator. A closer bulk capacitor
  // on the opposite side is not a substitute for the same comparison.
  let pair = nearest(ic, vin, cap, "") + nearest(ic, "GND", cap, pgnd)
  guard span < 1000000.0 && pair < 1000000.0 else {
    fail("Missing switch or bypass pads for " + ic)
  }
  {
    "driver": ic,
    "sw": sw,
    "inductor": inductor,
    "sw_pad_mm": span,
    "vin": vin,
    "matched_input_cap": cap,
    "vin_plus_pgnd_pad_mm": pair,
  }
}

///|
fn power_sequence(g : Geometry) -> Json {
  let checks : Array[Json] = []
  for
    (refdes, expected) in [
      ("U30", [("2", "AUX5"), ("6", "PG0")]),
      ("RP02", [("1", "AUX5"), ("2", "PG0")]),
      ("U31", [("1", "PG0"), ("5", "PG1")]),
      ("RP12", [("1", "AUX5"), ("2", "PG1")]),
      ("U32", [("1", "PG1")]),
      ("U6", [("3", "CARRIER_EN"), ("4", "SLEW"), ("5", "")]),
      ("C22", [("1", "SLEW"), ("2", "GND")]),
    ] {
    if g.parts.iter().find_first(p => p.id == refdes) is Some(p) {
      let ok = expected.all(e => p.pads.any(a => a.id == e.0 && a.net == e.1))
      checks.push({
        "ref": refdes,
        "pad_match": ok,
        "fit": p.fit,
        "mpn": p.mpn,
        "value": p.value,
      })
    } else {
      checks.push({ "ref": refdes, "pad_match": false })
    }
  }
  {
    "pads_match": checks.all(c => c is { "pad_match": true, .. }),
    "parts": checks,
  }
}

///|
fn power_carrier(name : String, prefix : String) -> Json raise {
  let g = i_baseline(prefix)
  let report = @json.parse(@fs.read_file_to_string(prefix + "compare.json"))
  guard report
    is {
      "connected": Number(n, ..),
      "attempted": Number(total, ..),
      "rows": Array(rows),
      "faults": 0,
      "unwired": 0,
      "violations": 0,
      "parity": 0,
      ..
    } &&
    n == total &&
    @json.parse(@fs.read_file_to_string(prefix + "copper.json"))
    is {
      "connections": Number(proved, ..),
      "attempted": Number(wanted, ..),
      "partial_nets": 0,
      "refilled_sha256": String(sha),
      ..
    } &&
    n == proved &&
    n == wanted else {
    fail("Check copper evidence for " + name)
  }
  let mut loss : Array[Json] = []
  if name != "T1-U" {
    guard report
      is {
        "refilled_sha256": String(id),
        "build": { "board": String(revision), .. },
        ..
      } &&
      sha == id &&
      name == revision else {
      fail("Wrong review revision")
    }
    guard @json.parse(@fs.read_file_to_string(prefix + "compile.json"))
      is { "rails": Array(rails), .. } else {
      fail("Missing loss model")
    }
    loss = rails.filter(row => {
      row is { "driver": "U203", .. } || row is { "driver": "U2", .. }
    })
  }
  let r = RAudit::new(g.parts, Set([]))
  r.rails(g)
  let checked = rows.filter(row => row is { "section": "Rails", .. })
  guard checked == r.rows else { fail("Stale rail audit in " + name) }
  let flagged = checked.filter(row => row is { "state": "Risk", .. })
  let tracked = [
    "SW0", "SW1", "SW2", "SW3", "NetC8_1", "NetL2_1", "IO18", "VBUS_A2", "VCC1V2_CAM",
    "NetFB4_2", "VCC_1V8_CODEC", "VCC_3V3_CODEC",
  ]
  let extra = tracked.filter(net => {
    !checked.any(row => row is { "net": String(label), .. } && label == net)
  })
  let more = extra.filter(net => {
    power_trace(g, net)
    is { "has_plane": false, "below_200um_mm": Number(mm, ..), .. } &&
    mm > 0
  })
  let pins = []
  for p in g.parts {
    for a in p.pads {
      pins.push((p.id, a.id, a.net, a.x, a.y))
    }
  }
  let placement = [
    power_placement(pins, "U203", "L201", "NetC8_1", "SOM12", "2", "C211"),
    power_placement(pins, "U204", "L202", "NetL2_1", "IO5", "10", "C222"),
  ]
  let router = k_router(g)
  let model = q_model(
    router,
    l_sheet(router, prefix, 100),
    dense_bank=name == "T2-D" ||
      name == "T2-E" ||
      name == "T2-F" ||
      name == "T2-G" ||
      name == "T2-H" ||
      name == "T2-I" ||
      name == "T2-J" ||
      name == "T2-K" ||
      name == "T2-L" ||
      name == "T2-M" ||
      name == "T2-N" ||
      name == "T2-O" ||
      name == "T2-P" ||
      name == "T2-Q" ||
      name == "T2-R" ||
      name == "T2-S" ||
      name == "T2-T",
  )
  let reference = t_reference(g, prefix + "copper.json")
  let (count, remote, worst) = s_transfers(g)
  let cases = [0.5, 0.4, 0.35].map(f => power_corner(model, f))
  {
    "board": name,
    "refilled_sha256": sha,
    "board_sha256": review_hash(prefix + "json"),
    "paths": Json(n),
    "rail_flags": flagged,
    "supplemental_nets": extra,
    "geometry": tracked.map(net => power_trace(g, net)),
    "return_projection_mm": reference.uncovered_mm,
    "monitored_vias": count,
    "over_1p5mm": remote,
    "worst_return_mm": worst,
    "fp10": cases,
    "placement": placement,
    "sequence": power_sequence(g),
    "loss_model": loss,
    "supplemental_flags": more,
  }
}

///|
fn power_review(library : String, elf : String) -> Json raise {
  let links = review_lessons(library)
  let carrier = review_elf(elf)
  let boards : Array[Json] = []
  for
    (name, prefix) in [
      ("T1-U", "public/t1-u/T1-U."),
      ("T2", "public/t2/T2."),
      ("T2-B", "public/t2-b/T2."),
      ("T2-C", "public/t2-c/T2."),
    ] {
    boards.push(power_carrier(name, prefix))
  }
  {
    "contract": "moonwatt.power-review.v1",
    "boards": boards,
    "links": links,
    "elf": carrier,
    "measured": false,
    "fp10_limits": {
      "low_v": 0.98,
      "high_v": 1.05,
      "min_phase_deg": 45,
      "masks": 16,
      "phases": 4,
      "cff_pf": 680,
    },
  }
}

///|
fn review_elf(file : String) -> Json raise {
  let sha = review_hash(file)
  guard sha ==
    "88d1d355e00f98e0229e377a48d6b95bfea8fbecf3a297ea4e008cce1b5ca65d" else {
    fail("ELF carrier review digest mismatch")
  }
  let board = @pcb.Board::parse(
    @fs.read_file_to_string(file),
    path="elf-carrier-review.kicad_pcb",
  )
  let (pins, segments, _) = board.benchmark()
  let nets : Array[Json] = []
  for net in ["NetC8_1", "NetL2_1", "USB30"] {
    let refs = Set::from_iter(pins.iter().filter(p => p.2 == net).map(p => p.0))
      .iter()
      .to_array()
    refs.sort()
    let mm = segments.filter(s => s.0 == net).fold(init=0.0, (n, s) => n + s.1)
    nets.push({ "net": net, "refs": refs, "track_mm": mm })
  }
  guard @json.parse(@fs.read_file_to_string("public/elf-power.json"))
    is {
      "rails": Array(rails),
      "copper": {
        "reports": Object(reports),
        "reference": { "tracks": Object(tracks), .. },
        ..
      },
      ..
    } &&
    rails.length() == 33 &&
    reports.length() == 34 &&
    tracks.length() > 0 &&
    reports
    .values()
    .all(v => v is { "status": "connected", "shorts": 0, "unsupported": 0, .. }) else {
    fail("Incomplete ELF evidence")
  }
  let mut projected = 0.0
  let mut mm = 0.0
  let mut gaps = 0
  for _, track in tracks {
    guard track
      is { "missing": Number(missing, ..), "length": Number(length, ..), .. } else {
      fail("Bad segment")
    }
    if missing > 0.000001 {
      gaps += 1
    }
    projected += missing
    mm += length
  }
  let placement = [
    power_placement(pins, "U3", "L1", "NetC8_1", "VCC12V_DCIN", "2", "C11"),
    power_placement(pins, "U4", "L2", "NetL2_1", "VCC_5V", "10", "C22"),
  ]
  {
    "source_sha256": sha,
    "nets": nets,
    "placement": placement,
    "rails": rails.length(),
    "segments": tracks.length(),
    "segments_with_gap": gaps,
    "projection_gap_mm": projected,
    "scanned_mm": mm,
  }
}

///|
fn review_lessons(root : String) -> Json raise {
  let file = root + "/combined.srt"
  guard @json.parse(@fs.read_file_to_string(root + "/index.json"))
    is {
      "contract": "mooncast.mooncatch-library.v1",
      "captions_sha256": String(hash),
      "chapters": Array(chapters),
      ..
    } &&
    review_hash(file) == hash else {
    fail("MoonCast transcript identity mismatch")
  }
  let links = review_cues(@utf8.decode(@fs.read_file(file)), chapters)
  { "sha256": hash, "lessons": links }
}

///|
fn review_cues(srt : String, chapters : Array[Json]) -> Array[Json] raise {
  let blocks = srt
    .replace_all(old="\r\n", new="\n")
    .trim()
    .split("\n\n")
    .to_array()
  let links : Array[Json] = []
  for
    (key, term, fields) in [
      ("fp10", "0.9V电源的输出电容", ["boards.fp10"]),
      ("loop", "换个电容或者换个电感", ["boards.fp10"]),
      ("sequence", "上电时序都会", ["boards.sequence"]),
      ("loss", "热设计", ["boards.loss_model"]),
      ("soa", "再讲第二个,SOA安全工作区", []),
      ("return", "电机一停", ["elf.projection_gap_mm"]),
      (
        "reference",
        "电源分割出了问题",
        ["boards.return_projection_mm", "boards.over_1p5mm"],
      ),
      (
        "switch",
        "快速开关电流",
        ["boards.placement", "elf.placement", "boards.geometry"],
      ),
    ] {
    guard blocks.search_by(b => b.contains(term)) is Some(i) &&
      !blocks[i + 1:].any(b => b.contains(term)) &&
      blocks[i].split("\n").to_array() is [number, time, ..] &&
      number.to_owned() == (i + 1).to_string() else {
      fail("Missing lesson for " + key)
    }
    let index = (i + 1).to_double()
    guard chapters.filter(c => {
        c is { "first_cue": Number(a, ..), "last_cue": Number(b, ..), .. } &&
        a <= index &&
        index <= b
      })
      is [
        {
          "source_id": String(id),
          "moonfind": Array(find),
          "transcript": String(path),
          ..
        },
      ] else {
      fail("Cue has no unique source")
    }
    links.push({
      "check": key,
      "source_id": id,
      "cue": i + 1,
      "timing": time.to_owned(),
      "source": path,
      "moonfind": find,
      "moonbook": "MoonBook/wiki/sources/transcript-" + id + ".md",
      "evidence": fields,
    })
  }
  links
}
