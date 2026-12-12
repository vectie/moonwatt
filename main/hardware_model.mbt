///|
fn selected_hardware(model : Model) -> @lab.HardwareComponent? {
  if !in_hardware_scope(model, model.hardware_id) {
    return None
  }
  for node in model.nodes {
    if model.hardware_id == "NODE.\{node.id}" {
      return Some(@lab.bench_hardware_component(node))
    }
  }
  if model.page == "workbench" && !model.nodes.any(n => n.kind == "elf") {
    return None
  }
  @lab.hardware_component(model.hardware_id)
}

///|
fn hardware_analysis(
  model : Model,
  previous : Array[@lab.NetReading],
  dt : Double,
) -> @lab.ElectricalResult {
  let voltage : Double? = Some(
    @json.from_json(@json.parse(model.hardware_supply)),
  ) catch {
    _ => None
  }
  match voltage {
    Some(v) if v >= 0 &&
      v <= 24 &&
      model.hardware_supply_net.trim().length() > 0 =>
      @lab.solve_electrical(
        electrical_parts(model),
        [
          { net: hardware_ground(model), volts: Some(0.0), },
          { net: model.hardware_supply_net, volts: Some(v), },
        ],
        previous,
        dt,
      )
    _ =>
      {
        nets: [],
        branches: [],
        issues: ["Enter a supply net and a voltage from 0 to 24 V."],
      }
  }
}

///|
fn pad_net(endpoint : String) -> String {
  @lab.hardware_pad_net(endpoint)
}

///|
fn in_hardware_scope(model : Model, id : String) -> Bool {
  @lab.hardware_family(id) ==
  (if model.page == "kit" {
    "ecb"
  } else if model.page == "devices" {
    model.device_board
  } else {
    "elf"
  })
}

///|
fn active_jumpers(model : Model) -> Array[(Int32, @lab.Wire)] {
  model.hardware_jumpers
  .mapi((i, w) => (i, w))
  .filter(pair => {
    let (_, w) = pair
    in_hardware_scope(model, w.a) && in_hardware_scope(model, w.b)
  })
}

///|
fn electrical_parts(model : Model) -> Array[@lab.ElectricalPart] {
  let parts = if model.page == "devices" {
    @lab.connected_electrical_parts(model.device_board, model.hardware_edits)
  } else if model.page == "kit" {
    @lab.ecb_electrical_parts(model.hardware_edits, model.kit_links)
  } else if model.page == "workbench" {
    @lab.bench_electrical_parts(model.nodes, model.wires, model.hardware_edits)
  } else {
    @lab.hardware_electrical_parts(model.hardware_edits)
  }
  for (i, wire) in active_jumpers(model) {
    let a = pad_net(wire.a)
    let b = pad_net(wire.b)
    if a != "" && b != "" {
      parts.push({ id: "JUMPER.\{i}", a, b, kind: "resistor", value: 0, })
    }
  }
  parts
}

///|
fn hardware_step(model : Model) -> Model {
  let dt = sample_interval(model.hardware_interval)
  let report = hardware_analysis(model, model.hardware_report.nets, dt)
  let samples = model.hardware_samples.copy()
  if @lab.net_voltage(report.nets, model.hardware_net) is Some(value) {
    if samples.length() >= 80 {
      ignore(samples.remove(0))
    }
    samples.push(value)
  }
  {
    ..model,
    hardware_report: report,
    hardware_time: if report.issues.is_empty() {
      model.hardware_time + dt
    } else {
      model.hardware_time
    },
    hardware_samples: samples,
    hardware_running: model.hardware_running && report.issues.is_empty(),
    hardware_dirty: false,
  }
}

///|
fn edit_hardware(model : Model, enabled : Bool, value : String) -> Model {
  let edits = model.hardware_edits.filter(e => e.id != model.hardware_id)
  edits.push({ id: model.hardware_id, value, enabled, })
  invalidate_hardware({
    ..model,
    hardware_edits: edits,
    running: false,
    device_running: false,
  })
}

///|
fn invalidate_hardware(model : Model) -> Model {
  {
    ..model,
    hardware_running: false,
    hardware_time: 0,
    hardware_samples: [],
    hardware_report: { nets: [], branches: [], issues: [], },
    hardware_dirty: false,
  }
}

///|
fn traced_nets(model : Model) -> Array[String] {
  if model.hardware_net == "" {
    return []
  }
  let seen : Map[String, Unit] = Map([(model.hardware_net, ())])
  let queue = [model.hardware_net]
  let pairs = active_jumpers(model).map(pair => {
    let (_, w) = pair
    (pad_net(w.a), pad_net(w.b))
  })
  if model.page == "kit" {
    for w in @lab.ecb_link_wires(model.kit_links, model.hardware_edits) {
      pairs.push((pad_net(w.a), pad_net(w.b)))
    }
  }
  if model.page == "workbench" {
    for w in model.wires {
      pairs.push(
        (
          @lab.hardware_endpoint(w.a, model.nodes),
          @lab.hardware_endpoint(w.b, model.nodes),
        ),
      )
    }
  }
  for i = 0; i < queue.length(); i = i + 1 {
    for (a, b) in pairs {
      let other = if a == queue[i] { b } else if b == queue[i] { a } else { "" }
      if other != "" && !seen.contains(other) {
        seen[other] = ()
        queue.push(other)
      }
    }
  }
  queue
}

///|
fn traced_components(model : Model) -> Array[String] {
  let nets = traced_nets(model)
  let result = (if model.page == "kit" {
      @lab.ecb_components()
    } else if model.page == "devices" {
      @lab.connected_components(model.device_board)
    } else {
      @lab.elf_components()
    })
    .filter(c => c.pins.any(p => nets.contains(p.net)))
    .map(c => c.id)
  for node in model.nodes {
    if ["resistor", "capacitor"].contains(node.kind) &&
      @lab.pins(node).any(p => nets.contains(p.id)) {
      result.push("NODE.\{node.id}")
    }
  }
  result
}

///|
fn update_hardware(action : String, raw : String, model : Model) -> Model {
  match action {
    "device_board" => select_device(model, raw)
    "device_mode" =>
      {
        ..model,
        device_mode: if raw == "counter" {
          "counter"
        } else {
          "switches"
        },
        device_running: false,
      }
    "device_switch" => {
      let bit : Int32 = @json.from_json(@json.parse(raw)) catch { _ => -1 }
      if bit >= 0 && bit < 8 {
        {
          ..model,
          device_value: model.device_value ^ (1 << bit),
          device_mode: "switches",
          device_running: false,
        }
      } else {
        model
      }
    }
    "device_run" =>
      if device_ready(model) {
        {
          ..model,
          device_running: !model.device_running,
          device_mode: "counter",
        }
      } else {
        model
      }
    "device_step" =>
      if device_ready(model) {
        {
          ..model,
          device_mode: "counter",
          device_ticks: (model.device_ticks + 1) % 256,
          device_running: false,
        }
      } else {
        model
      }
    "device_reset" =>
      { ..model, device_running: false, device_value: 0, device_ticks: 0, }
    "elf_boundary_query" => { ..model, elf_boundary_query: raw, }
    "elf_hypothesis" => { ..model, elf_hypothesis: !model.elf_hypothesis, }
    "robot_board_target" =>
      { ..model, robot_board_target: if raw == "t1" { "t1" } else { "e1" }, }
    "kit_all" =>
      invalidate_hardware({
        ..model,
        kit_links: @lab.ecb_links().map(l => l.id),
      })
    "kit_none" => invalidate_hardware({ ..model, kit_links: [], })
    "kit_link" =>
      invalidate_hardware({
        ..model,
        kit_links: if model.kit_links.contains(raw) {
          model.kit_links.filter(id => id != raw)
        } else {
          [..model.kit_links, raw]
        },
      })
    "select" => {
      let selected = {
        ..model,
        hardware_id: raw,
        hardware_pin_query: "",
        part: -1,
        core_visible: if raw.has_prefix("CORE.") {
          true
        } else {
          model.core_visible
        },
        panel: if model.page == "workbench" {
          "hardware"
        } else {
          model.panel
        },
      }
      let value = selected_hardware(selected)
        .map(c => @lab.hardware_value(c, model.hardware_edits))
        .unwrap_or("")
      { ..selected, hardware_draft: value, }
    }
    "query" => { ..model, hardware_query: raw, }
    "pin_query" => { ..model, hardware_pin_query: raw, }
    "draft" => { ..model, hardware_draft: raw, }
    "focus" => { ..model, camera: "component", }
    "core" =>
      {
        ..model,
        core_visible: !model.core_visible,
        hardware_id: if model.core_visible &&
          model.hardware_id.has_prefix("CORE.") {
          "PCB"
        } else {
          model.hardware_id
        },
      }
    "net" =>
      {
        ..model,
        hardware_net: if model.hardware_net == raw {
          ""
        } else {
          raw
        },
        hardware_samples: [],
      }
    "supply_net" =>
      {
        ..model,
        hardware_supply_net: raw,
        hardware_running: false,
        hardware_dirty: true,
      }
    "supply" =>
      {
        ..model,
        hardware_supply: raw,
        hardware_running: false,
        hardware_dirty: true,
      }
    "source_probe" =>
      if model.hardware_net != "" {
        invalidate_hardware({
          ..model,
          hardware_supply_net: model.hardware_net,
        })
      } else {
        model
      }
    "apply" =>
      if selected_hardware(model) is Some(c) &&
        @lab.electrical_value(model.hardware_draft, c.kind) is Some(_) {
        edit_hardware(
          model,
          @lab.hardware_enabled(c.id, model.hardware_edits),
          model.hardware_draft,
        )
      } else {
        {
          ..model,
          notice: "Enter a resistor or capacitor value such as 4K7 or 100nF.",
        }
      }
    "presence" =>
      if selected_hardware(model) is Some(c) {
        edit_hardware(
          model,
          !@lab.hardware_enabled(c.id, model.hardware_edits),
          @lab.hardware_value(c, model.hardware_edits),
        )
      } else {
        model
      }
    "reset" =>
      invalidate_hardware({
        ..model,
        hardware_edits: model.hardware_edits.filter(e => {
          !in_hardware_scope(model, e.id)
        }),
        hardware_jumpers: model.hardware_jumpers.filter(w => {
          !in_hardware_scope(model, w.a) || !in_hardware_scope(model, w.b)
        }),
        hardware_pad: "",
        running: false,
      })
    "pad" =>
      if model.hardware_pad == "" {
        { ..model, hardware_pad: raw, }
      } else if model.hardware_pad == raw {
        { ..model, hardware_pad: "", }
      } else if pad_net(model.hardware_pad) == pad_net(raw) {
        {
          ..model,
          hardware_pad: "",
          notice: "These pads already share a source net.",
        }
      } else {
        let jumpers = model.hardware_jumpers.copy()
        jumpers.push({ a: model.hardware_pad, b: raw, })
        invalidate_hardware({
          ..model,
          hardware_jumpers: jumpers,
          hardware_pad: "",
          running: false,
        })
      }
    "remove_jumper" => {
      let index : Int32 = @json.from_json(@json.parse(raw)) catch { _ => -1 }
      let jumpers = model.hardware_jumpers.copy()
      if index >= 0 && index < jumpers.length() {
        ignore(jumpers.remove(index))
      }
      invalidate_hardware({
        ..model,
        hardware_jumpers: jumpers,
        running: false,
      })
    }
    "interval" => invalidate_hardware({ ..model, hardware_interval: raw, })
    "dc" =>
      {
        ..model,
        hardware_report: hardware_analysis(model, [], 0.0),
        hardware_running: false,
        hardware_time: 0,
        hardware_samples: [],
        hardware_dirty: false,
      }
    "step" => hardware_step({ ..model, hardware_running: false, })
    "analysis_reset" => invalidate_hardware(model)
    "transient" =>
      if model.hardware_running {
        { ..model, hardware_running: false, }
      } else if model.hardware_time == 0 {
        hardware_step({
          ..model,
          hardware_running: true,
          hardware_samples: [],
          hardware_report: { nets: [], branches: [], issues: [], },
        })
      } else {
        { ..model, hardware_running: true, }
      }
    _ => model
  }
}

///|
/// Merge defaults so saved lessons survive additions to the model schema.
fn restore_saved_model(raw : String) -> Model {
  let defaults = @json.to_json(initial())
  match (defaults, @json.parse(raw) catch { _ => Json::null() }) {
    (Object(base), Object(saved)) => {
      for key, value in saved {
        if base.contains(key) {
          base[key] = value
        }
      }
      @json.from_json(Json::object(base)) catch {
        _ => initial()
      }
    }
    _ => initial()
  }
}
