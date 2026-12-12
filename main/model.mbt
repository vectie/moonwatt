///|
#derive(Eq, ToJson, FromJson)
struct Model {
  workspace : String
  page : String
  board : String
  robot : String
  mission : Int32
  nodes : Array[@lab.Node]
  wires : Array[@lab.Wire]
  undo : Array[Array[@lab.Wire]]
  selected_pin : String
  notice : String
  running : Bool
  panel : String
  search : String
  camera : String
  labels : Bool
  rotate : Bool
  explode : Bool
  part : Int32
  assembly : Int32
  quiz : Int32
  score : Int32
  hint : Bool
  answered : Bool
  answer : String
  completed : Array[Int32]
  value : Int32
  drive : String
  motion : @lab.DrivePose
  sort : String
  hardware_id : String
  hardware_query : String
  hardware_pin_query : String
  hardware_draft : String
  hardware_net : String
  hardware_pad : String
  hardware_jumpers : Array[@lab.Wire]
  hardware_edits : Array[@lab.HardwareEdit]
  core_visible : Bool
  hardware_supply_net : String
  hardware_supply : String
  hardware_running : Bool
  hardware_interval : String
  hardware_time : Double
  hardware_report : @lab.ElectricalResult
  hardware_samples : Array[Double]
  hardware_dirty : Bool
  kit_links : Array[String]
  elf_boundary_query : String
  elf_hypothesis : Bool
  robot_board_target : String
  device_board : String
  device_mode : String
  device_value : Int32
  device_ticks : Int32
  device_running : Bool
}

///|
fn initial() -> Model {
  {
    workspace: "circuits",
    page: "workbench",
    board: "elf",
    robot: "g1",
    mission: 0,
    nodes: @lab.mission(0).nodes,
    wires: [],
    undo: [],
    selected_pin: "",
    notice: "Choose two pins to connect them, or follow the wiring steps.",
    running: false,
    panel: "steps",
    search: "",
    camera: "iso",
    labels: true,
    rotate: false,
    explode: false,
    part: -1,
    assembly: 0,
    quiz: -1,
    score: 0,
    hint: false,
    answered: false,
    answer: "",
    completed: [],
    value: 50,
    drive: "idle",
    motion: @lab.drive_origin(),
    sort: "name",
    hardware_id: "P26",
    hardware_query: "",
    hardware_pin_query: "",
    hardware_draft: "",
    hardware_net: "",
    hardware_pad: "",
    hardware_jumpers: [],
    hardware_edits: [],
    core_visible: true,
    hardware_supply_net: "VCC_3V3",
    hardware_supply: "3.3",
    hardware_running: false,
    hardware_interval: "1 ms",
    hardware_time: 0,
    hardware_report: { nets: [], branches: [], issues: [], },
    hardware_samples: [],
    hardware_dirty: false,
    kit_links: [],
    elf_boundary_query: "",
    elf_hypothesis: false,
    robot_board_target: "e1",
    device_board: "prx100",
    device_mode: "switches",
    device_value: 0,
    device_ticks: 0,
    device_running: false,
  }
}

///|
enum Msg {
  Workspace(String)
  Page(String)
  Board(String)
  Robot(String)
  Mission(Int32)
  Panel(String)
  Search(String)
  Pin(String)
  WireAll
  RemoveWire(Int32)
  Undo
  Clear
  Add(String)
  RemoveNode(String)
  Run
  Camera(String)
  Labels
  Rotate
  Explode
  Part(Int32)
  Build
  Place(Int32)
  AutoBuild
  Quiz
  Answer(Int32)
  Hint
  Next
  Value(String)
  Drive(String)
  Tick(String)
  Sort(String)
  Hardware(String, String)
}

///|
fn history(model : Model) -> Array[Array[@lab.Wire]] {
  let result = model.undo.copy()
  if result.length() >= 30 {
    ignore(result.remove(0))
  }
  result.push(model.wires.copy())
  result
}

///|
fn reset_activity(model : Model) -> Model {
  {
    ..model,
    hardware_pin_query: "",
    part: -1,
    assembly: 0,
    quiz: -1,
    score: 0,
    hint: false,
    answered: false,
    answer: "",
    drive: "idle",
    motion: @lab.drive_origin(),
    explode: false,
    hardware_running: false,
    hardware_time: 0,
    hardware_samples: [],
    hardware_report: { nets: [], branches: [], issues: [], },
    hardware_dirty: false,
    device_running: false,
  }
}

///|
fn quiz_target(model : Model) -> Int32 {
  if model.workspace == "robots" {
    model.quiz % @lab.robot_parts(model.robot).length()
  } else {
    model.quiz % @lab.board_parts_for(model.board).length()
  }
}

///|
fn update_message(msg : Msg, model : Model) -> Model {
  match msg {
    Workspace(workspace) =>
      reset_activity({
        ..model,
        workspace,
        page: if workspace == "circuits" {
          "workbench"
        } else {
          "explore"
        },
        running: false,
        search: "",
        notice: "",
      })
    Page(page) => {
      let next = reset_activity({ ..model, page, running: false, notice: "", })
      if page == "devices" {
        select_device(next, next.device_board)
      } else if page == "kit" {
        {
          ..next,
          hardware_id: "ECB.core.U8",
          hardware_query: "",
          hardware_net: "",
          hardware_pad: "",
          hardware_supply_net: "ECB.base.VCC4V0_SYS",
          hardware_supply: "4.0",
          camera: "iso",
        }
      } else if model.page == "kit" || model.page == "devices" {
        {
          ..next,
          hardware_id: "P26",
          hardware_query: "",
          hardware_net: "",
          hardware_pad: "",
          hardware_supply_net: "VCC_3V3",
          hardware_supply: "3.3",
        }
      } else {
        next
      }
    }
    Board(board) =>
      reset_activity({ ..model, board, page: "explore", notice: "", })
    Robot(robot) =>
      reset_activity({ ..model, robot, page: "explore", notice: "", })
    Mission(index) => {
      let lesson = @lab.mission(index)
      {
        ..reset_activity(model),
        mission: index,
        board: lesson.nodes[0].kind,
        nodes: lesson.nodes,
        wires: [],
        undo: [],
        selected_pin: "",
        workspace: "circuits",
        page: "workbench",
        panel: "steps",
        running: false,
        notice: "Connect a source pin, then its destination.",
        search: "",
      }
    }
    Panel(panel) => { ..model, panel, }
    Search(search) => { ..model, search, }
    Camera(camera) => { ..model, camera, }
    Labels => { ..model, labels: !model.labels, }
    Rotate => { ..model, rotate: !model.rotate, }
    Explode => { ..model, explode: !model.explode, }
    Pin(pin) =>
      if model.selected_pin == "" {
        {
          ..model,
          selected_pin: pin,
          running: false,
          notice: "\{pin} selected. Choose the other pin.",
        }
      } else if model.selected_pin == pin {
        { ..model, selected_pin: "", notice: "Connection cancelled.", }
      } else if @lab.connected(model.wires, model.selected_pin, pin) {
        {
          ..model,
          selected_pin: "",
          notice: "These pins already share a connection.",
        }
      } else {
        let wires = model.wires.copy()
        wires.push({ a: model.selected_pin, b: pin, })
        let issues = @lab.validate(model.nodes, wires)
        {
          ..model,
          wires,
          undo: history(model),
          selected_pin: "",
          running: false,
          notice: if issues.is_empty() {
            "Connected \{model.selected_pin} to \{pin}."
          } else {
            issues.join(" ")
          },
        }
      }
    WireAll =>
      {
        ..model,
        wires: @lab.mission(model.mission).wires.copy(),
        undo: history(model),
        selected_pin: "",
        running: false,
        notice: "Reference wiring added. Inspect each connection before running.",
      }
    RemoveWire(index) => {
      let wires = model.wires.copy()
      if index >= 0 && index < wires.length() {
        ignore(wires.remove(index))
      }
      {
        ..model,
        wires,
        undo: history(model),
        running: false,
        notice: "Wire removed.",
      }
    }
    Undo => {
      let undo = model.undo.copy()
      match undo.pop() {
        Some(wires) =>
          {
            ..model,
            wires,
            undo,
            running: false,
            selected_pin: "",
            notice: "Previous wiring restored.",
          }
        None => { ..model, notice: "Nothing to undo.", }
      }
    }
    Clear =>
      {
        ..model,
        wires: [],
        undo: history(model),
        selected_pin: "",
        running: false,
        notice: "Wires cleared.",
      }
    Add(kind) => {
      let nodes = model.nodes.copy()
      let mut i = 1
      while nodes.any(n => n.id == "part\{i}") {
        i += 1
      }
      nodes.push({ id: "part\{i}", kind, })
      {
        ..model,
        nodes,
        running: false,
        notice: "Added \{@lab.component_name(kind)}.",
      }
    }
    RemoveNode(id) =>
      {
        ..model,
        nodes: model.nodes.filter(n => n.id != id),
        wires: model.wires.filter(w => {
          !w.a.has_prefix("\{id}.") && !w.b.has_prefix("\{id}.")
        }),
        undo: [],
        selected_pin: "",
        running: false,
        notice: "Component and its wires removed.",
      }
    Run =>
      if model.running {
        { ..model, running: false, notice: "Simulation stopped.", }
      } else if model.nodes.any(n => n.kind == "elf") &&
        !@lab.elf_essential_components_present(model.hardware_edits) {
        {
          ..model,
          notice: "Restore the core processor, memory, power controller and P26 connector before running this lesson.",
          running: false,
        }
      } else {
        let issues = @lab.validate(model.nodes, model.wires)
        if !issues.is_empty() {
          { ..model, running: false, notice: issues.join(" "), panel: "steps", }
        } else if !@lab.ready(
            @lab.mission(model.mission),
            model.nodes,
            model.wires,
          ) {
          {
            ..model,
            notice: "Complete the highlighted wiring steps before running.",
            panel: "steps",
          }
        } else {
          let completed = model.completed.copy()
          if model.mission != 12 && !completed.contains(model.mission) {
            completed.push(model.mission)
          }
          {
            ..model,
            completed,
            running: true,
            panel: "serial",
            notice: if model.mission >= 13 {
              "Static wiring check passed."
            } else {
              "Behavioral simulation running in your browser."
            },
          }
        }
      }
    Part(part) => { ..model, part, }
    Build =>
      {
        ..model,
        page: "assemble",
        assembly: 0,
        explode: true,
        quiz: -1,
        notice: "Select the next part to place it on its footprint.",
        core_visible: true,
      }
    Place(index) =>
      if index == model.assembly {
        {
          ..model,
          assembly: model.assembly + 1,
          notice: "Part placed and secured.",
        }
      } else {
        {
          ..model,
          notice: "Start with the highlighted part. Use a hint to locate its footprint.",
        }
      }
    AutoBuild =>
      {
        ..model,
        assembly: 8,
        notice: "Assembly complete. Explore the finished model.",
        explode: false,
      }
    Quiz =>
      {
        ..model,
        quiz: 0,
        score: 0,
        hint: false,
        answered: false,
        answer: "",
        page: "quiz",
        notice: "",
      }
    Answer(index) =>
      if model.answered {
        model
      } else if index == quiz_target(model) {
        {
          ..model,
          answered: true,
          part: index,
          score: model.score + (if model.hint { 0 } else { 1 }),
          answer: "Correct. You found the part.",
        }
      } else {
        {
          ..model,
          hint: true,
          answer: "Try again. You can rotate the model or reveal a hint.",
        }
      }
    Hint =>
      {
        ..model,
        hint: true,
        part: quiz_target(model),
        answer: "The highlighted part is the one you are looking for.",
      }
    Next =>
      {
        ..model,
        quiz: model.quiz + 1,
        hint: false,
        answered: false,
        answer: "",
        part: -1,
      }
    Value(raw) => {
      let value : Int32 = @json.from_json(@json.parse(raw)) catch { _ => 50 }
      { ..model, value: value.clamp(min=0, max=100), }
    }
    Drive(drive) =>
      {
        ..model,
        drive,
        page: "drive",
        motion: if drive == "idle" {
          @lab.drive_origin()
        } else if drive == "jump" {
          { ..model.motion, jump_time: 0, }
        } else {
          model.motion
        },
      }
    Tick(raw) => {
      let dt : Double = @json.from_json(@json.parse(raw)) catch { _ => 0.1 }
      let model = if model.page == "devices" &&
        model.device_running &&
        device_ready(model) {
        { ..model, device_ticks: (model.device_ticks + 1) % 256, }
      } else {
        model
      }
      if model.hardware_running && model.workspace == "circuits" {
        hardware_step(model)
      } else if model.page == "drive" && model.workspace == "robots" {
        { ..model, motion: @lab.drive_tick(model.motion, model.drive, dt), }
      } else {
        model
      }
    }
    Sort(sort) => { ..model, sort, }
    Hardware(action, raw) => update_hardware(action, raw, model)
  }
}

///|
fn update(msg : Msg, model : Model) -> Model {
  let next = update_message(msg, model)
  match msg {
    Pin(_) | WireAll | RemoveWire(_) | Undo | Clear | Add(_) | RemoveNode(_) =>
      if next.wires != model.wires || next.nodes != model.nodes {
        invalidate_hardware(next)
      } else {
        next
      }
    _ => next
  }
}
