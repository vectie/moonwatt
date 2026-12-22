///|
/// The review drawing includes panel tooling outside the rounded outline.
fn elf_cell(k : Int32) -> Bool {
  let (x, y) = r_xy(k)
  let a = (3000 - x.min(120000 - x)).max(0)
  let b = (3000 - y.min(75000 - y)).max(0)
  k < 3 * RC && a <= 2360 && b <= 2360 && a * a + b * b <= 2360 * 2360
}

///|
fn elf_parts() -> Array[@t1.Part] raise {
  let lib : Array[RSource] = @json.from_json(
    @json.parse(
      @fs.read_file_to_string("web/elf-placements.json").replace_all(
        old="\"ref\":",
        new="\"source_id\":",
      ),
    ),
  )
  let parts = lib.map(s => {
    let ox = r_um(s.at[1]) - 88501
    let oy = r_um(s.at[2]) - 67504
    let mut left = 200000
    let mut top = 200000
    let mut right = -200000
    let mut bottom = -200000
    let pads = s.pads.mapi((j, a) => {
      let (dx, dy) = r_rotate(r_um(a.at[1]), r_um(a.at[2]), r_angle(s.at))
      let (u, v) = r_rotate(r_um(a.size[1]), r_um(a.size[2]), r_angle(a.at))
      let (x, y, w, h) = (dx + ox, dy + oy, u.abs(), v.abs())
      left = left.min(x - w / 2)
      top = top.min(y - h / 2)
      right = right.max(x + w / 2)
      bottom = bottom.max(y + h / 2)
      let drill = match a.drill {
        [_, "oval", m, n, ..] => r_um(m).min(r_um(n))
        [_, m, ..] => r_um(m)
        _ => 0
      }
      @t1.Pad::{ id: "\{j}", name: a.number, net: a.net, x, y, w, h, drill, }
    })
    if pads.is_empty() {
      left = ox
      right = ox
      top = oy
      bottom = oy
    }
    @t1.Part::{
      id: s.source_id,
      value: s.value,
      mpn: "",
      footprint: s.footprint,
      group: if s.layer == "B.Cu" {
        "Rear ELF"
      } else {
        "ELF"
      },
      fit: "HOLD",
      x: (left + right) / 2,
      y: (top + bottom) / 2,
      w: right - left,
      h: bottom - top,
      height: 0,
      pads,
    }
  })
  parts.sort_by((a, b) => a.id.compare(b.id))
  parts
}

///|
fn elf_terminals(parts : Array[@t1.Part]) -> Array[(String, String, String)] {
  let pins = []
  for p in parts {
    for a in p.pads {
      pins.push((p.id, a.name, a.net))
    }
  }
  pins.sort()
  pins
}

///|
struct ElfResult {
  parts : Array[@t1.Part]
  lines : Array[(String, Double)]
  vias : Int32
  attempted : Int32
  opens : Array[String]
}

///|
/// All named pins participate. Ground holes already reach In1, SMD
/// grounds get individual escapes. No plane is used as a signal layer.
fn elf_route(
  parts : Array[@t1.Part],
  dir : String,
  passes~ : Int32 = 0,
) -> ElfResult raise {
  let r = {
    ..k_router({ parts, traces: [], planes: [], }),
    width: 120000,
    height: 75000,
  }
  let grid = RGrid::new(r)
  let s = SRoute::new(grid, carrier=true)
  s.fee = -1
  let names = grid.owners.keys().filter(n => n != "GND").collect()
  names.sort()
  let jobs = t2_jobs(grid, names, carrier=true)
  jobs.sort_by((a, b) => a.tree.length().compare(b.tree.length()))
  let grounds = []
  for p in parts {
    for a in p.pads {
      if a.net == "" {
        continue
      }
      let cell = r_cell(a.x, a.y, if @opt.rear(p) { 1 } else { 0 })
      guard elf_cell(cell) else {
        fail("Outside outline " + p.id + " " + a.net + " \{a.x},\{a.y}")
      }
      if a.net == "GND" && a.drill == 0 {
        let pin = RPin::{ address: p.id + ":" + a.id, cell, hole: false, }
        grounds.push(SBranch::{ pin, to: None, path: [], dirty: true, })
      }
    }
  }
  jobs.push({ name: "GND", id: grid.owners["GND"], tree: grounds, })
  let opens = []
  let gaps : Array[Json] = []
  let mut attempted = 0
  s.negotiate(jobs, passes)
  for n in jobs {
    for b in s.legalize(n, passes > 0) {
      attempted += 1
      if b.path.is_empty() {
        opens.push(n.name)
        gaps.push({
          "net": n.name,
          "from": b.pin.address,
          "to": b.to.map(t => t.address).unwrap_or("In1.Cu"),
        })
      }
    }
  }
  let packet : Json = { "parts": parts, "traces": r.traces, "gaps": gaps }
  @fs.write_string_to_file(dir + ".json", packet.stringify())
  let lines = r.traces
    .filter(t => t.layer != "via")
    .map(t => (t.net, @opt.length(t)))
  println(
    "\{dir} \{opens.length()}/\{attempted} open · \{lines.length()} segments",
  )
  { parts, lines, vias: r.traces.length() - lines.length(), attempted, opens, }
}

///|
fn ElfResult::metrics(self : ElfResult, common : Array[String]) -> Json {
  let spans = @compiler.spans(self.parts)
  let failed : Map[String, Int32] = Map([])
  for n in self.opens {
    failed[n] = failed.get(n).unwrap_or(0) + 1
  }
  {
    "hpwl": spans.values().fold(init=0.0, fn(a, b) { a + b }),
    "segments": self.lines.length(),
    "length": self.lines.fold(init=0.0, fn(a, b) { a + b.1 }),
    "common_mm": self.lines.fold(init=0.0, fn(a, b) {
      if common.contains(b.0) {
        a + b.1
      } else {
        a
      }
    }),
    "vias": self.vias,
    "attempted": self.attempted,
    "open": self.opens.length(),
    "failed_nets": failed.length(),
    "gnd_open": failed.get("GND").unwrap_or(0),
  }
}

///|
fn elf_reference(
  board : @pcb.Board,
  parts : Array[@t1.Part],
) -> ElfResult raise {
  let (pins, lines, vias) = board.benchmark()
  pins.sort()
  let input = []
  for p in parts {
    for a in p.pads {
      input.push((p.id, a.name, a.net, a.x + 88501, a.y + 67504))
    }
  }
  input.sort()
  guard input.length() == pins.length() &&
    parts.length() == 468 &&
    net_ids(parts).length() == 412 else {
    fail("ELF board mismatch")
  }
  for i, (id, pin, net, x, y) in pins {
    let (b, n, t, u, v) = input[i]
    guard (id, pin, net) == (b, n, t) &&
      (x - u).abs() <= 2 &&
      (y - v).abs() <= 2 else {
      fail(
        "ELF terminal mismatch \{id}.\{pin} at \{x},\{y} vs \{b}.\{n} at \{u},\{v}",
      )
    }
  }
  guard @pcb.Copper::new(board).audit()
    is {
      "result": {
        "counts": { "connected": 412, .. },
        "geometry_issues": [],
        ..
      },
      ..
    } else {
    fail("ELF reference copper incomplete")
  }
  { parts, lines, vias, attempted: 0, opens: [], }
}

///|
fn elf_trial(source : String, dir : String) -> Unit raise {
  let board = @pcb.Board::parse(@fs.read_file_to_string(source), path=source)
  let parts = elf_parts()
  let refboard = elf_reference(board, parts)
  let pins = elf_terminals(parts)
  let fixed = parts
    .filter(p => {
      p.id.has_prefix("M") || p.id.has_prefix("P") || p.id.has_prefix("K")
    })
    .map(p => p.id)
  let input = @compiler.blind(parts, fixed)
  @fs.write_string_to_file(
    dir + "/input.json",
    @json.to_json(input).stringify(),
  )
  let control = elf_route(parts, dir + "/control")
  let initial = elf_route(
    @compiler.netplace(input, fixed, 120000, 75000),
    dir + "/initial",
  )
  let refined = elf_route(
    @compiler.netplace(input, fixed, 120000, 75000, passes=4),
    dir + "/refined",
  )
  let negotiated = elf_route(refined.parts, dir + "/negotiated", passes=8)
  let optimized = elf_route(
    @compiler.netplace(input, fixed, 120000, 75000, passes=4, space=1000),
    dir + "/optimized",
    passes=8,
  )
  let reroute = elf_route(parts, dir + "/reroute", passes=8)
  let trials = [control, initial, refined, negotiated, optimized, reroute]
  let common = net_ids(parts)
    .keys()
    .filter(n => n != "GND" && trials.all(t => !t.opens.contains(n)))
    .collect()
  for t in trials {
    guard pins == elf_terminals(t.parts) else { fail("Changed carrier pin") }
  }
  guard board.summary() is { "source": { "sha256": hash, .. }, .. } else {
    fail("Missing source")
  }
  let report : Json = {
    "source_sha256": hash,
    "refined": refined.metrics(common),
    "reroute": reroute.metrics(common),
    "negotiated": negotiated.metrics(common),
    "parts": parts.length(),
    "fixed": fixed.length(),
    "pads": pins.length(),
    "nets": net_ids(parts).length(),
    "common": common.length(),
    "reference": refboard.metrics(common),
    "control": control.metrics(common),
    "initial": initial.metrics(common),
    "optimized": optimized.metrics(common),
  }
  @fs.write_string_to_file(
    dir + "/ELF.experiment.json",
    report.stringify(indent=2),
  )
}
