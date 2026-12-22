///|
test "carrier trial consumes the native pin multiset without robot overrides or leaked sites" {
  let parts = elf_parts()
  let terminals = elf_terminals(parts)
  assert_eq(parts.length(), 468)
  assert_eq(terminals.length(), 2121)
  assert_eq(terminals.filter(t => t.2 != "").length(), 1826)
  assert_eq(net_ids(parts).length(), 412)
  let fixed = parts
    .filter(p => {
      p.id.has_prefix("M") || p.id.has_prefix("P") || p.id.has_prefix("K")
    })
    .map(p => p.id)
  assert_eq(fixed.length(), 45)
  let hidden = @compiler.blind(parts, fixed)
  let altered = parts.map(p => {
    if fixed.contains(p.id) {
      p
    } else {
      @opt.place(p, 57000, 32500)
    }
  })
  altered.sort_by((a, b) => b.id.compare(a.id))
  assert_true(hidden == @compiler.blind(altered, fixed))
  assert_eq(elf_terminals(hidden), terminals)
  for i, p in hidden {
    if fixed.contains(p.id) {
      assert_true(p == parts[i])
    } else {
      assert_eq((p.x, p.y), (0, 0))
    }
  }
  assert_eq(@compiler.spans(parts).length(), 412)
  if @env.get_env_var("MOONWATT_ELF_REVIEW") is Some(path) {
    let source = @pcb.Board::parse(@fs.read_file_to_string(path), path~)
    let reference = elf_reference(source, parts)
    assert_eq(reference.lines.length(), 7028)
    assert_eq(reference.vias, 1491)
    let report = @json.parse(
      @fs.read_file_to_string("designs/elf-experiment.json"),
    )
    guard source.summary() is { "source": { "sha256": String(sha), .. }, .. } else {
      fail("Missing source digest")
    }
    assert_true(
      report is { "source_sha256": String(value), .. } && value == sha,
    )
  }
}

///|
test "ELF router limits include the rounded outline and both faces but exclude the fourth routing raster" {
  assert_false(elf_cell(r_cell(640, 640, 0)))
  assert_false(elf_cell(r_cell(68000, 74400, 0)))
  assert_false(elf_cell(r_cell(60100, 43000, 3)))
  for z in 0..<3 {
    assert_true(elf_cell(r_cell(60100, 43000, z)))
  }
}

///|
test "fixture with two sinks can terminate on a routed trunk instead of backtracking" {
  let r = k_router({ parts: [], traces: [], planes: [], })
  let grid = RGrid::new(r)
  let engine = SRoute::new(grid, carrier=true)
  engine.fee = -1
  fn pin(x : Int32, y : Int32) -> RPin {
    { cell: r_cell(x, y, 0), address: "test", hole: false, }
  }
  let a = pin(8000, 8000)
  let b = pin(24000, 8000)
  let c = pin(16000, 12000)
  let n = SNet::{
    name: "CONTROL",
    id: 1,
    tree: [
      { pin: b, to: Some(a), path: [], dirty: true, },
      { pin: c, to: Some(a), path: [], dirty: true, },
    ],
  }
  let tree = engine.legalize(n, true)
  assert_true(
    tree[1].to is Some(t) && tree[0].path.contains(t.cell) && t.cell != a.cell,
  )
  assert_eq(k_sum(r.traces), 20.0)
  assert_true(r.traces.all(t => t.layer == "F.Cu"))
}

///|
test "T2 C preserves the six-layer circuit and its independently reviewed nets" {
  let b = i_baseline("public/t2-b/T2.")
  let c = i_baseline("public/t2-c/T2.")
  assert_true(b.parts == c.parts && b.planes == c.planes)
  assert_true(
    c.traces.filter(t => s_monitored(t.net) || t.net == "GND") ==
    b.traces.filter(t => s_monitored(t.net) || t.net == "GND"),
  )
  let meta = @json.parse(@fs.read_file_to_string("public/t2-c/T2.compile.json"))
  guard meta
    is {
      "board": "T2-C",
      "compiled": raw,
      "spec": profile,
      "rerouted": routes,
      "tree": { "parent": prior, "experiment": study, .. },
      ..
    } else {
    fail("No T2 C comparison")
  }
  let spec : @compiler.Spec = @json.from_json(profile)
  let changed : Array[String] = @json.from_json(routes)
  let before = @compiler.measure(
    @compiler.index(b.parts, b.traces, b.planes),
    spec,
  )
  let model = @compiler.index(c.parts, c.traces, c.planes)
  let after = @compiler.measure(model, spec)
  assert_true(after == @json.from_json(raw) && before == @json.from_json(prior))
  assert_true(@compiler.improve(before, after, spec.weights))
  assert_true(after.segments < before.segments && after.vias < before.vias)
  assert_eq(after.nets, 422)
  assert_eq(after.pads, 2646)
  assert_eq(after.parts, 607)
  assert_eq(spec.layers, 6)
  for n, _ in model.nets {
    let first = b.traces.filter(t => t.net == n)
    let last = c.traces.filter(t => t.net == n)
    assert_eq(first != last, changed.contains(n))
    assert_true(k_sum(last) <= k_sum(first) + 0.00001)
    assert_true(
      last.filter(t => t.layer == "via").length() <=
      first.filter(t => t.layer == "via").length(),
    )
  }
  assert_true(
    study == @json.parse(@fs.read_file_to_string("designs/elf-experiment.json")),
  )
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t2-c/drc.json"))
    is { "violations": [], "unconnected_items": [], "schematic_parity": [], .. },
  )
  assert_true(
    @json.parse(@fs.read_file_to_string("public/t2-c/T2.copper.json"))
    is { "connections": 1678, "attempted": 1678, .. },
  )
}

///|
test "align a two-pin escape on the return boundary while keeping all nine thermal sites" {
  let b = i_baseline("public/t2-b/T2.")
  let cfg : TreeSpec = @json.from_json(
    @json.parse(@fs.read_file_to_string("designs/t2-c.json")),
  )
  let r = {
    ..k_router(b),
    traces: b.traces.copy(),
    width: 122000,
    height: 111500,
  }
  let old = b.traces.filter(t => t.net == "GND")
  assert_true(tree_vias(r, ["ESP_TX"], cfg) > 0)
  assert_true(r.traces.filter(t => t.net == "GND") == old)
  let hole = r.traces
    .iter()
    .find_first(t => t.net == "ESP_TX" && t.layer == "via" && t.y < 20000)
    .unwrap()
  assert_eq((hole.x, hole.y, hole.width), (110200, 19700, 400))
  assert_eq(@opt.via_drill(hole.width), 200)
  assert_eq(@opt.reference_gap(hole, r.parts, r.traces), Some(1.5))
  let chip = r.parts.iter().find_first(p => p.id == "U23").unwrap()
  assert_false(copper_on_body(chip, hole, clearance=100))
  assert_true(copper_on_body(chip, hole, clearance=101))
  assert_true(copper_on_body(chip, { ..hole, width: 450, }, clearance=100))
  assert_true(k_sum(r.traces) < k_sum(b.traces))
}

///|
test "an unconnected tree is never marked complete through a disconnected neighbour" {
  let r = k_router({ parts: [], traces: [], planes: [], })
  let grid = RGrid::new(r)
  let engine = SRoute::new(grid, carrier=true)
  engine.fee = -1
  fn pin(x : Int32, y : Int32) -> RPin {
    { cell: r_cell(x, y, 0), address: "test", hole: false, }
  }
  let root = pin(8000, 8000)
  grid.mask[root.cell] = -1
  let n = SNet::{
    name: "CONTROL",
    id: 1,
    tree: [
      { pin: pin(24000, 8000), to: Some(root), path: [], dirty: true, },
      { pin: pin(16000, 12000), to: Some(root), path: [], dirty: true, },
    ],
  }
  let tree = engine.legalize(n, true)
  assert_true(tree.all(b => b.path.is_empty()))
  assert_true(r.traces.is_empty())
}
