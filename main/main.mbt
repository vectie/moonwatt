///|
extern "js" fn read_storage() -> String =
  #| () => { try { return localStorage.getItem('moonwatt.v1') || ''; } catch { return ''; } }

///|
extern "js" fn write_storage(value : String) -> Unit =
  #| value => { try { localStorage.setItem('moonwatt.v1', value); } catch {} }

///|
extern "js" fn route_value(key : String) -> String =
  #| key => new URLSearchParams(location.hash.slice(1)).get(key) || ''

///|
extern "js" fn write_route(
  workspace : String,
  page : String,
  board : String,
  robot : String,
  mission : Int32,
  device : String,
) -> Unit =
  #| (workspace, page, board, robot, mission, device) => { const route = new URLSearchParams({workspace, page, board, robot, mission: String(mission), device}); history.replaceState(null, '', '#' + route); }

///|
fn restore() -> Model {
  let saved = restore_saved_model(read_storage())
  let last_mission = @lab.missions().length() - 1
  // Restoring a lesson never resumes a simulation or an unfinished connection.
  let mut restored = {
    ..saved,
    mission: saved.mission.clamp(min=0, max=last_mission),
    assembly: saved.assembly.clamp(min=0, max=8),
    quiz: saved.quiz.clamp(min=-1, max=8),
    running: false,
    drive: "idle",
    motion: @lab.drive_origin(),
    selected_pin: "",
    notice: "Workspace saved on this device.",
    hardware_running: false,
    device_running: false,
  }
  if route_value("workspace") != "" {
    let workspace = if route_value("workspace") == "robots" {
      "robots"
    } else {
      "circuits"
    }
    let page = route_value("page")
    restored = {
      ..restored,
      workspace,
      page: if [
          "workbench", "explore", "missions", "compare", "drive", "assemble", "quiz",
          "kit", "devices",
        ].contains(page) {
        page
      } else {
        "explore"
      },
      board: if route_value("board") == "elf" {
        "elf"
      } else if route_value("board") == "t1-feather" && page == "workbench" {
        "t1-feather"
      } else {
        @lab.board(route_value("board")).id
      },
      robot: @lab.robot(route_value("robot")).id,
    }
    if restored.workspace == "circuits" && restored.page == "workbench" {
      let index : Int32 = @json.from_json(@json.parse(route_value("mission"))) catch {
        _ => restored.mission
      }
      let safe = index.clamp(min=0, max=last_mission)
      if safe != restored.mission {
        restored = update(Mission(safe), restored)
      }
    }
    if restored.page == "quiz" && restored.quiz < 0 {
      restored = update(Quiz, restored)
    }
    if restored.page == "kit" && !restored.hardware_id.has_prefix("ECB.") {
      restored = update(Page("kit"), restored)
    }
    if restored.page == "devices" &&
      @lab.hardware_family(restored.hardware_id) != restored.device_board {
      restored = select_device(restored, restored.device_board)
    }
    if restored.page == "devices" &&
      ["s3", "prx100"].contains(route_value("device")) {
      restored = select_device(restored, route_value("device"))
    }
  }
  if restored.board == "elf" &&
    restored.page == "explore" &&
    route_value("land") != "" {
    let target = pcb_lab_entry(route_value("land"), route_value("pin"))
    if target.lab_pin != "" {
      return {
        ..restored,
        hardware_id: target.reference,
        hardware_net: if target.lab_pin == "*" {
          ""
        } else {
          target.net
        },
        notice: "ELF lab catalog. Source evidence stays in the inspector.",
      }
    }
  }
  restored
}

///|
extern "js" fn console_r2_requested() -> Bool =
  #| () => new URLSearchParams(location.search).get('console') === 'r2'

///|
fn main {
  if pcb_inspector_requested() {
    mount_pcb_inspector()
    return
  }
  if console_r2_requested() {
    mount_r2_console()
    return
  }
  if route_value("workspace") == "" && !lab_requested() {
    mount_pcb_inspector(page=desk_route())
    return
  }
  @rabbita.new(() => {
    let (model, emit) = @rabbita.create_pure_state(restore(), update=(
      model,
      msg,
    ) => {
      let next = update(msg, model)
      match msg {
        Tick(_) => ()
        _ => {
          write_storage(@json.to_json(next).stringify())
          write_route(
            next.workspace,
            next.page,
            next.board,
            next.robot,
            next.mission,
            next.device_board,
          )
        }
      }
      next
    })
    model.map(model => render(emit, model))
  }).mount("app")
}
