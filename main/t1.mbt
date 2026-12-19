///|
#derive(Eq, FromJson)
struct T1Layout {
  parts : Array[@t1.Part]
  traces : Array[@t1.Track]
  planes : Array[@t1.Zone]
}

///|
#derive(Eq, FromJson)
struct T1Fill {
  layer : String
  net : String
  d : String
}

///|
#derive(Eq, FromJson)
struct BenchReport {
  ticks : Int32
  deadline_misses : Int32
  protocol_errors : Int32
  max_release_delay_us : Double
}

///|
#derive(Eq)
struct T1Desk {
  design : T1Layout?
  fills : Array[T1Fill]?
  pending : Bool
  view : String
  selection : String
  net : String
  layer : String
  zoomed : Bool
  lifted : Bool
  error : Bool
  loads : Array[String]
  scenario : Array[String]
  report : BenchReport?
  log : String
}

///|
fn t1_requested() -> Bool {
  route_param("source") == "t1" &&
  !pcb_inspector_requested() &&
  !lab_requested() &&
  !console_r2_requested()
}

///|
fn t1_initial(view : String) -> T1Desk {
  {
    design: None,
    fills: None,
    pending: false,
    view: if ["copper", "circuit", "power", "bom", "pilot"].contains(view) {
      view
    } else {
      "board"
    },
    selection: "P3",
    net: "SOM12",
    layer: "All",
    zoomed: false,
    lifted: false,
    error: false,
    loads: ["3000", "350", "100", "100", "500", "550", "500", "88"],
    scenario: [
      "3000", "200", "none", "40", "10", "3", "160", "240", "99.4", "4.2",
    ],
    report: None,
    log: "",
  }
}

///|
async fn t1_fetch(suffix : String) -> Json {
  let response = wait_for(
    checked(@js.globalThis, "fetch", [v("/t1/T1-B." + suffix)]),
  )
  guard yes(response, "ok") else { fail("Missing carrier") }
  let text = wait_for(checked(response, "text", [])).to_string()
  @json.parse(text)
}

///|
enum T1Msg {
  OpenT1(T1Layout?)
  T1Fills(Array[T1Fill]?)
  PickT1(String)
  SetT1(String, String)
  LoadT1(Int32, String)
  Scenario(Int32, String)
  HostRun(BenchReport?)
}

///|
fn T1Desk::change(m : T1Desk, msg : T1Msg) -> T1Desk {
  match msg {
    OpenT1(design) => { ..m, design, error: design is None, }
    HostRun(report) => { ..m, report, }
    Scenario(i, v) => {
      let scenario = m.scenario.copy()
      scenario[i] = v
      { ..m, scenario, }
    }
    SetT1("log", log) => { ..m, log, }
    SetT1("pilot", "reset") => { ..m, scenario: t1_initial("pilot").scenario, }
    T1Fills(fills) => { ..m, fills, pending: false, }
    LoadT1(i, value) => {
      let loads = m.loads.copy()
      loads[i] = value
      { ..m, loads, }
    }
    SetT1("view", view) => { ..m, view, }
    SetT1("layer", layer) => { ..m, layer, }
    SetT1("mode", "zoom") => { ..m, zoomed: !m.zoomed, }
    SetT1("mode", "lift") => { ..m, lifted: !m.lifted, }
    SetT1("mode", "reset") => { ..m, loads: t1_initial("power").loads, }
    SetT1("net", net) => {
      guard m.design is Some(d) &&
        d.parts.iter().find_first(p => p.pads.any(a => a.net == net))
        is Some(first) &&
        net != "" else {
        return m
      }
      let keep = d.parts.any(p => {
        p.id == m.selection && p.pads.any(a => a.net == net)
      })
      {
        ..m,
        net,
        selection: if keep {
          m.selection
        } else {
          first.id
        },
        layer: "All",
      }
    }
    SetT1(_, _) => m
    PickT1(id) => {
      guard m.design is Some(d) &&
        d.parts.iter().find_first(p => p.id == id) is Some(p) else {
        return m
      }
      let net = if p.pads.any(a => a.net == m.net) {
        m.net
      } else {
        match p.pads.iter().find_first(a => a.net != "" && a.net != "GND") {
          Some(a) => a.net
          None => p.pads[0].net
        }
      }
      {
        ..m,
        selection: id,
        net,
        layer: "All",
        view: if m.view == "bom" || m.view == "power" || m.view == "pilot" {
          "board"
        } else {
          m.view
        },
      }
    }
  }
}

///|
fn mount_t1() -> Unit {
  @rabbita.new(() => {
    let (model, emit) = @rabbita.create_state_with_init(
      init=fn(emit) {
        (
          t1_initial(desk_route()),
          @commands.batch([
            @commands.perform(emit.0, async fn() noraise {
              HostRun(Some(@json.from_json(t1_fetch("host.json")))) catch {
                _ => HostRun(None)
              }
            }),
            @commands.perform(emit.0, async fn() noraise {
              OpenT1(Some(@json.from_json(t1_fetch("json")))) catch {
                _ => OpenT1(None)
              }
            }),
          ]),
        )
      },
      update=fn(m, msg, emit) {
        let next = m.change(msg)
        if msg is SetT1("layer", layer) &&
          layer.has_prefix("In") &&
          !m.pending &&
          m.fills is None {
          return (
            { ..next, pending: true, },
            @commands.perform(emit.0, async fn() noraise {
              T1Fills(
                Some(@json.from_json(pg(t1_fetch("copper.json"), "contours"))),
              ) catch {
                _ => T1Fills(None)
              }
            }),
          )
        }
        let cmd = if m.view != next.view || m.design is None {
          @commands.custom_cmd(
            _ => {
              put(
                g("document"),
                "title",
                "T1 Compute · " + next.view + " · MoonWatt",
              )
              run(g("history"), "replaceState", [
                g("undefined"),
                v(""),
                v("/?source=t1&view=" + next.view),
              ])
              let panel = query(g("document"), ".t1-scroll")
              if present(panel) {
                put(panel, "scrollTop", 0)
              }
            },
            kind=@commands.after_render,
          )
        } else {
          @rabbita.none
        }
        (next, cmd)
      },
    )
    model.map(m => t1_workspace(emit, m))
  }).mount("app")
}
