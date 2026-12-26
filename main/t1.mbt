///|
#derive(Eq, FromJson)
struct T1Layout {
  bores : Array[GBarrel]?
  parts : Array[@t1.Part]
  traces : Array[@t1.Track]
  planes : Array[@t1.Zone]
}

///|
fn T1Layout::width(d : T1Layout) -> Int32 {
  d.planes[0].polygon[2].0 + 500
}

///|
fn T1Layout::height(d : T1Layout) -> Int32 {
  d.planes[0].polygon[2].1 + 500
}

///|
fn T1Layout::size(d : T1Layout) -> String {
  "\{d.width().to_double()/1000} × \{d.height().to_double()/1000} mm"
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
  t2 : Bool
  synthesis : Bool
  tree : Bool
  co_place : Bool
  islands : Bool
  dual : Bool
  switching : Bool
  balance : Bool
  share : Bool
  socket : Bool
  auto : Bool
  corridor : Bool
  usb : Bool
  respace : Bool
  fanout : Bool
  ordered : Bool
  regional : Bool
  bundle : Bool
  joint : Bool
  robust : Bool
  ambient : Int32?
  studio : UStudio
  io : RPanel?
  io_tab : String
  io_filter : String
  bom_group : String
  port_contacts : Array[String]
  bom_filter : String
  channel : String
  instrument : T1Instrument?
  scope_pending : Bool
  scope_failed : Bool
  rev : String
  comparison : T1Compare?
  comparing : Bool
  compare_failed : Bool
  criterion : String
  design : T1Layout?
  fills : Array[T1Fill]?
  pending : Bool
  view : String
  selection : String
  net : String
  layer : String
  plot : T1Plot
  zoomed : Bool
  lifted : Bool
  rear : Bool
  error : Bool
  loads : Array[String]
  scenario : Array[String]
  report : BenchReport?
  log : String
}

///|
fn t1_requested() -> Bool {
  [
    "t1", "t2", "t2-b", "t2-c", "t2-d", "t2-e", "t2-f", "t2-g", "t2-h", "t2-i", "t2-j",
    "t2-t", "t2-s", "t2-r", "t2-q", "t2-p", "t2-o", "t2-n", "t2-m", "t2-l", "t2-k",
  ].contains(route_param("source")) &&
  !pcb_inspector_requested() &&
  !lab_requested() &&
  !console_r2_requested()
}

///|
let t1_copper_layers : Array[String] = [
  "F.Cu", "In1.Cu", "In2.Cu", "In3.Cu", "In4.Cu", "B.Cu",
]

///|
fn t1_onboard(rev : String) -> Bool {
  [
    "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S",
    "T", "U",
  ].contains(rev)
}

///|
fn t1_layers(rev : String) -> Array[String] {
  if t1_onboard(rev) &&
    !["H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U"].contains(
      rev,
    ) {
    ["F.Cu", "In1.Cu", "In2.Cu", "In3.Cu", "In4.Cu", "In5.Cu", "In6.Cu", "B.Cu"]
  } else {
    t1_copper_layers
  }
}

///|
fn t1_face(p : @t1.Part) -> String {
  if @opt.rear(p) {
    "B.Cu"
  } else {
    "F.Cu"
  }
}

///|
fn t1_initial(
  view : String,
  layer~ : String = "All",
  rev~ : String = "B",
  t2~ : Bool = false,
  synthesis~ : Bool = false,
  tree~ : Bool = false,
  co_place~ : Bool = false,
  islands~ : Bool = false,
  dual~ : Bool = false,
  switching~ : Bool = false,
  balance~ : Bool = false,
  share~ : Bool = false,
  socket~ : Bool = false,
  auto~ : Bool = false,
  corridor~ : Bool = false,
  usb~ : Bool = false,
  respace~ : Bool = false,
  fanout~ : Bool = false,
  ordered~ : Bool = false,
  regional~ : Bool = false,
  bundle~ : Bool = false,
  joint~ : Bool = false,
  robust~ : Bool = false,
) -> T1Desk {
  {
    t2,
    synthesis,
    tree,
    robust,
    co_place,
    islands,
    dual,
    switching,
    balance,
    share,
    socket,
    auto,
    corridor,
    usb,
    respace,
    fanout,
    ordered,
    regional,
    bundle,
    joint,
    ambient: None,
    studio: u_defaults(),
    instrument: None,
    io: None,
    io_tab: if rev == "U" {
      "Channels"
    } else if rev == "T" {
      "S → T"
    } else {
      "Interfaces"
    },
    io_filter: "",
    bom_group: "All",
    port_contacts: Array::make(8, "10"),
    bom_filter: "",
    channel: "",
    scope_pending: false,
    scope_failed: false,
    rev: if t1_onboard(rev) {
      rev
    } else if rev == "C" {
      "C"
    } else {
      "B"
    },
    comparison: None,
    comparing: false,
    compare_failed: false,
    criterion: "balanced",
    design: None,
    fills: None,
    pending: false,
    view: if view == "scope" {
      if rev == "L" ||
        rev == "M" ||
        rev == "N" ||
        rev == "O" ||
        rev == "P" ||
        rev == "Q" {
        "scope"
      } else {
        "compare"
      }
    } else if t1_onboard(rev) && view == "pilot" {
      "board"
    } else if [
        "copper", "nets", "layout", "circuit", "power", "bom", "pilot", "compare",
      ].contains(view) {
      view
    } else {
      "board"
    },
    selection: if rev == "U" &&
      ["board", "copper", "circuit", ""].contains(view) {
      "U22"
    } else if t1_io_rev(rev) {
      "J39"
    } else if ["H", "I", "J", "K", "L", "M", "N", "O", "P", "Q"].contains(rev) {
      "U22"
    } else if view == "compare" && rev == "G" {
      "U3"
    } else if view == "compare" && rev == "F" {
      "U20"
    } else if view == "compare" {
      "U10"
    } else {
      "P3"
    },
    net: if rev == "U" && ["board", "copper", "circuit", ""].contains(view) {
      "FP10"
    } else if t1_io_rev(rev) {
      "S_PCIE_TX_P"
    } else if ["I", "J", "K", "L", "M", "N", "O", "P", "Q"].contains(rev) {
      "FP10"
    } else if rev == "H" {
      "FP33"
    } else if view == "compare" && rev == "G" {
      "VIO"
    } else if view == "compare" && rev == "F" {
      "AB"
    } else if view == "compare" {
      "RX0"
    } else {
      "SOM12"
    },
    layer: if (view == "nets" || rev == "U") && t1_layers(rev).contains(layer) {
      layer
    } else {
      "All"
    },
    plot: {
      inner_2: false,
      inner_3: false,
      front: true,
      back: true,
      bodies: true,
      pins: false,
      isolate: false,
      pad: "",
      enhance: true,
    },
    zoomed: false,
    lifted: false,
    rear: false,
    error: false,
    loads: if t1_onboard(rev) {
      d_allocations()
    } else {
      ["3000", "350", "100", "100", "500", "550", "500", "88"]
    },
    scenario: [
      "3000", "200", "none", "40", "10", "3", "160", "240", "99.4", "4.2",
    ],
    report: None,
    log: "",
  }
}

///|
fn t1_path(rev : String) -> String {
  if rev == "T2-T" {
    "/t2-t/T2."
  } else if rev == "T2-S" {
    "/t2-s/T2."
  } else if rev == "T2-R" {
    "/t2-r/T2."
  } else if rev == "T2-Q" {
    "/t2-q/T2."
  } else if rev == "T2-P" {
    "/t2-p/T2."
  } else if rev == "T2-O" {
    "/t2-o/T2."
  } else if rev == "T2-N" {
    "/t2-n/T2."
  } else if rev == "T2-M" {
    "/t2-m/T2."
  } else if rev == "T2-L" {
    "/t2-l/T2."
  } else if rev == "T2-K" {
    "/t2-k/T2."
  } else if rev == "T2-J" {
    "/t2-j/T2."
  } else if rev == "T2-I" {
    "/t2-i/T2."
  } else if rev == "T2-H" {
    "/t2-h/T2."
  } else if rev == "T2-G" {
    "/t2-g/T2."
  } else if rev == "T2-F" {
    "/t2-f/T2."
  } else if rev == "T2-E" {
    "/t2-e/T2."
  } else if rev == "T2-D" {
    "/t2-d/T2."
  } else if rev == "T2-C" {
    "/t2-c/T2."
  } else if rev == "T2-B" {
    "/t2-b/T2."
  } else if rev == "T2" {
    "/t2/T2."
  } else if rev == "U" {
    "/t1-u/T1-U."
  } else if rev == "T" {
    "/t1-t/T1-T."
  } else if rev == "S" {
    "/t1-s/T1-S."
  } else if rev == "R" {
    "/t1-r/T1-R."
  } else if rev == "Q" {
    "/t1-q/T1-Q."
  } else if rev == "P" {
    "/t1-p/T1-P."
  } else if rev == "O" {
    "/t1-o/T1-O."
  } else if rev == "N" {
    "/t1-n/T1-N."
  } else if rev == "M" {
    "/t1-m/T1-M."
  } else if rev == "L" {
    "/t1-l/T1-L."
  } else if rev == "K" {
    "/t1-k/T1-K."
  } else if rev == "J" {
    "/t1-j/T1-J."
  } else if rev == "I" {
    "/t1-i/T1-I."
  } else if rev == "H" {
    "/t1-h/T1-H."
  } else if rev == "G" {
    "/t1-g/T1-G."
  } else if rev == "F" {
    "/t1-f/T1-F."
  } else if rev == "E" {
    "/t1-e/T1-E."
  } else if t1_onboard(rev) {
    "/t1-d/T1-D."
  } else if rev == "C" {
    "/t1-c/T1-C."
  } else {
    "/t1/T1-B."
  }
}

///|
async fn t1_fetch(suffix : String, rev~ : String = "B") -> Json {
  let response = wait_for(
    checked(@js.globalThis, "fetch", [v(t1_path(rev) + suffix)]),
  )
  guard yes(response, "ok") else { fail("Missing carrier") }
  let text = wait_for(checked(response, "text", [])).to_string()
  @json.parse(text)
}

///|
enum T1Msg {
  IOReport(RPanel?)
  Instrument(T1Instrument?)
  Probe(String, String)
  Compared(T1Compare?)
  OpenT1(T1Layout?)
  T1Fills(Array[T1Fill]?)
  PickT1(String)
  SetContact(Int32, String)
  SetT1(String, String)
  LoadT1(Int32, String)
  Scenario(Int32, String)
  HostRun(BenchReport?)
}

///|
fn T1Desk::change(m : T1Desk, msg : T1Msg) -> T1Desk {
  if m.rev == "U" {
    m.u_change(msg)
  } else {
    m.base_change(msg)
  }
}

///|
fn T1Desk::base_change(m : T1Desk, msg : T1Msg) -> T1Desk {
  match msg {
    IOReport(io) => { ..m, io, comparing: false, compare_failed: io is None, }
    SetContact(k, reading) => {
      guard k >= 0 && k < 8 else { return m }
      let port_contacts = m.port_contacts.copy()
      port_contacts[k] = reading
      { ..m, port_contacts, }
    }
    SetT1("j33-example", sample) => {
      let port_contacts = Array::make(8, "10")
      if sample == "B9" {
        port_contacts[3] = "20"
      }
      { ..m, port_contacts, }
    }
    SetT1("io-tab", io_tab) => { ..m, io_tab, io_filter: "", }
    SetT1("bom-find", bom_filter) => { ..m, bom_filter, }
    SetT1("bom-group", bom_group) => { ..m, bom_group, }
    SetT1("bom-clear", _) => { ..m, bom_filter: "", bom_group: "All", }
    SetT1("io-find", io_filter) => { ..m, io_filter, }
    SetT1("channel", key) => {
      if key == m.channel {
        return { ..m, channel: "", }
      }
      guard m.io is Some(report) &&
        report.channels is Some(paths) &&
        paths.get(key) is Some([p, n]) else {
        return m
      }
      let address = m.selection + ":" + m.plot.pad
      let focus = if [p.first, p.last, n.first, n.last].contains(address) {
        m
      } else {
        m.change(SetT1("pad", p.first))
      }
      { ..focus, channel: key, }
    }
    Instrument(instrument) =>
      {
        ..m,
        instrument,
        scope_pending: false,
        scope_failed: instrument is None,
      }
    Probe("retry", _) => { ..m, scope_failed: false, }
    Probe(k, v) => { ..m, instrument: m.instrument.map(t => t.update(k, v)), }
    Compared(comparison) =>
      { ..m, comparison, comparing: false, compare_failed: comparison is None, }
    SetT1("rank", criterion) => { ..m, criterion, }
    SetT1("retry", _) =>
      { ..m, compare_failed: false, io: if m.t2 { None } else { m.io }, }
    OpenT1(design) =>
      {
        ..m,
        design,
        rear: design is Some(d) &&
        d.parts.any(p => p.id == m.selection && @opt.rear(p)),
        error: design is None,
      }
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
    SetT1("view", "pilot") if t1_onboard(m.rev) => m
    SetT1("view", "scope") if m.rev != "L" &&
      m.rev != "M" &&
      m.rev != "N" &&
      m.rev != "O" &&
      m.rev != "P" &&
      m.rev != "Q" => m
    SetT1("view", view) => { ..m, view, }
    SetT1("plot", key) => { ..m, plot: m.plot.toggle(key, m.net), }
    SetT1("inspect", address) if [
        "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U",
      ].contains(m.rev) => {
      let picked = m.change(SetT1("pad", address))
      guard picked.selection + ":" + picked.plot.pad == address &&
        picked.plot.pad != "" else {
        return m
      }
      let mate = t1_mate(picked)
      fn uses(layer) {
        t1_io_rev(m.rev) &&
        m.design is Some(d) &&
        d.traces.any(t => {
          (t.net == picked.net || (mate != "" && t.net == mate)) &&
          t.layer == layer
        })
      }
      {
        ..picked,
        view: "layout",
        plot: {
          ..picked.plot,
          inner_2: uses("In2.Cu"),
          inner_3: uses("In3.Cu"),
          front: true,
          back: true,
          bodies: false,
          isolate: m.view == "layout" &&
          m.plot.isolate &&
          mate != "" &&
          m.net == mate,
        },
      }
    }
    SetT1("escape", ball) if [
        "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U",
      ].contains(m.rev) => {
      let picked = m.change(SetT1("pad", "U22:" + ball))
      guard picked.selection == "U22" && picked.plot.pad == ball && ball != "" else {
        return m
      }
      {
        ..picked,
        view: "layout",
        plot: {
          ..picked.plot,
          front: true,
          back: true,
          bodies: picked.plot.bodies && picked.net != "FP10",
          isolate: false,
        },
      }
    }
    SetT1("plane", layer) if [
        "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U",
      ].contains(m.rev) &&
      ["In2.Cu", "In3.Cu"].contains(layer) => {
      guard m.design is Some(d) else { return m }
      let current = if d.planes.any(z => z.layer == layer && z.net == m.net) {
        m.net
      } else if layer == "In3.Cu" {
        "FP18"
      } else {
        "FP33"
      }
      let picked = m.change(SetT1("net", current))
      {
        ..picked,
        view: "nets",
        layer,
        plot: { ..picked.plot, isolate: false, },
      }
    }
    SetT1("pad", address) => {
      guard address.split(":").to_array() is [id, pad] &&
        m.design is Some(d) &&
        d.parts.iter().find_first(c => c.id == id.to_owned()) is Some(c) &&
        c.pads.iter().find_first(a => a.id == pad.to_owned()) is Some(a) else {
        return m
      }
      {
        ..m,
        selection: c.id,
        rear: @opt.rear(c),
        net: a.net,
        plot: { ..m.plot, pad: a.id, isolate: m.plot.isolate && a.net != "", },
      }
    }
    SetT1("mode", "rear") => { ..m, rear: !m.rear, }
    SetT1("layer", layer) if layer == "All" || t1_layers(m.rev).contains(layer) =>
      { ..m, layer, }
    SetT1("mode", "zoom") => { ..m, zoomed: !m.zoomed, }
    SetT1("mode", "lift") => { ..m, lifted: !m.lifted, }
    SetT1("mode", "reset") =>
      { ..m, loads: t1_initial("power", rev=m.rev).loads, }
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
        rear: if keep {
          m.rear
        } else {
          @opt.rear(first)
        },
        selection: if keep {
          m.selection
        } else {
          first.id
        },
        plot: { ..m.plot, pad: "", },
        layer: if m.view == "copper" {
          "All"
        } else {
          m.layer
        },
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
        rear: @opt.rear(p),
        net,
        plot: { ..m.plot, pad: "", isolate: m.plot.isolate && net != "", },
        layer: if m.view == "copper" {
          "All"
        } else {
          m.layer
        },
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
fn t1_plot_url(m : T1Desk) -> String {
  let url = if m.dual {
    "/?source=t2-t&view=" + m.view
  } else if m.switching {
    "/?source=t2-s&view=" + m.view
  } else if m.balance {
    "/?source=t2-r&view=" + m.view
  } else if m.share {
    "/?source=t2-q&view=" + m.view
  } else if m.socket {
    "/?source=t2-p&view=" + m.view
  } else if m.auto {
    "/?source=t2-o&view=" + m.view
  } else if m.corridor {
    "/?source=t2-n&view=" + m.view
  } else if m.usb {
    "/?source=t2-m&view=" + m.view
  } else if m.islands {
    "/?source=t2-l&view=" + m.view
  } else if m.respace {
    "/?source=t2-k&view=" + m.view
  } else if m.co_place {
    "/?source=t2-j&view=" + m.view
  } else if m.fanout {
    "/?source=t2-i&view=" + m.view
  } else if m.ordered {
    "/?source=t2-h&view=" + m.view
  } else if m.regional {
    "/?source=t2-g&view=" + m.view
  } else if m.bundle {
    "/?source=t2-f&view=" + m.view
  } else if m.joint {
    "/?source=t2-e&view=" + m.view
  } else if m.robust {
    "/?source=t2-d&view=" + m.view
  } else if m.tree {
    "/?source=t2-c&view=" + m.view
  } else if m.synthesis {
    "/?source=t2-b&view=" + m.view
  } else if m.t2 {
    "/?source=t2&view=" + m.view
  } else {
    "/?source=t1&view=" +
    m.view +
    (if m.rev == "B" { "" } else { "&rev=" + m.rev })
  }
  if m.rev == "U" && m.view == "copper" {
    url + "&layer=" + @studio.foils[m.u_face()]
  } else if m.view == "nets" {
    url + "&layer=" + t1_plot_layers(m)[0]
  } else {
    url
  }
}

///|
fn mount_t1() -> Unit {
  let tree = route_param("source") == "t2-c"
  let dual = route_param("source") == "t2-t"
  let switching = dual || route_param("source") == "t2-s"
  let balance = switching || route_param("source") == "t2-r"
  let share = balance || route_param("source") == "t2-q"
  let socket = share || route_param("source") == "t2-p"
  let auto = socket || route_param("source") == "t2-o"
  let corridor = auto || route_param("source") == "t2-n"
  let usb = corridor || route_param("source") == "t2-m"
  let islands = usb || route_param("source") == "t2-l"
  let respace = islands || route_param("source") == "t2-k"
  let co_place = respace || route_param("source") == "t2-j"
  let fanout = co_place || route_param("source") == "t2-i"
  let ordered = fanout || route_param("source") == "t2-h"
  let regional = ordered || route_param("source") == "t2-g"
  let bundle = regional || route_param("source") == "t2-f"
  let joint = bundle || route_param("source") == "t2-e"
  let robust = joint || route_param("source") == "t2-d"
  let synthesis = robust || tree || route_param("source") == "t2-b"
  let t2 = synthesis || route_param("source") == "t2"
  let rev = if t2 {
    "U"
  } else {
    t1_initial("board", rev=route_param("rev")).rev
  }
  let asset = if dual {
    "T2-T"
  } else if switching {
    "T2-S"
  } else if balance {
    "T2-R"
  } else if share {
    "T2-Q"
  } else if socket {
    "T2-P"
  } else if auto {
    "T2-O"
  } else if corridor {
    "T2-N"
  } else if usb {
    "T2-M"
  } else if islands {
    "T2-L"
  } else if respace {
    "T2-K"
  } else if co_place {
    "T2-J"
  } else if fanout {
    "T2-I"
  } else if ordered {
    "T2-H"
  } else if regional {
    "T2-G"
  } else if bundle {
    "T2-F"
  } else if joint {
    "T2-E"
  } else if robust {
    "T2-D"
  } else if tree {
    "T2-C"
  } else if synthesis {
    "T2-B"
  } else if t2 {
    "T2"
  } else {
    rev
  }
  let entry_net = route_param("net")
  let entry_ref = route_param("ref")
  let entry_pad = route_param("pad")
  let entry_via = route_param("via")
  let side = route_param("side")
  let spread = route_param("spread")
  @rabbita.new(() => {
    let (model, emit) = @rabbita.create_state_with_init(
      init=fn(emit) {
        (
          t1_initial(
            desk_route(),
            layer=route_param("layer"),
            rev~,
            t2~,
            synthesis~,
            tree~,
            robust~,
            co_place~,
            islands~,
            dual~,
            switching~,
            balance~,
            share~,
            socket~,
            auto~,
            corridor~,
            usb~,
            respace~,
            fanout~,
            ordered~,
            regional~,
            bundle~,
            joint~,
          ),
          @commands.batch([
            @commands.perform(emit.0, async fn() noraise {
              if t1_onboard(rev) {
                return HostRun(None)
              }
              HostRun(Some(@json.from_json(t1_fetch("host.json")))) catch {
                _ => HostRun(None)
              }
            }),
            @commands.perform(emit.0, async fn() noraise {
              OpenT1(Some(@json.from_json(t1_fetch("json", rev=asset)))) catch {
                _ => OpenT1(None)
              }
            }),
          ]),
        )
      },
      update=fn(m, msg, emit) {
        let next = if msg is OpenT1(Some(_)) {
          let loaded = m.change(msg)
          let picked = loaded
            .change(PickT1(entry_ref))
            .change(SetT1("net", entry_net))
          if rev == "U" {
            let restored = picked
              .change(SetT1("pad", entry_ref + ":" + entry_pad))
              .change(SetT1("via", entry_via))
            let oriented = if m.view == "board" &&
              (side == "back" || side == "front") {
              restored.change(SetT1("side", side))
            } else {
              restored
            }
            let peeled = if m.view == "board" && spread != "" {
              oriented
              .change(SetT1("spread", spread))
              .change(SetT1("foil", m.layer))
            } else {
              oriented
            }
            {
              ..peeled,
              view: m.view,
              layer: if m.layer == "All" {
                peeled.layer
              } else {
                m.layer
              },
            }
          } else {
            { ..picked, view: m.view, }
          }
        } else {
          m.change(msg)
        }
        let focus_ball = (
            msg is SetT1("inspect", address) &&
            next.selection + ":" + next.plot.pad == address
          ) ||
          (
            msg is SetT1("escape", ball) &&
            next.view == "layout" &&
            next.plot.pad == ball &&
            ball != ""
          )
        let cmd = if next.rev == "U" ||
          focus_ball ||
          m.view != next.view ||
          m.layer != next.layer ||
          m.design is None {
          @commands.custom_cmd(
            _ => {
              put(
                g("document"),
                "title",
                (if dual {
                  "T2 Rev T"
                } else if switching {
                  "T2 Rev S"
                } else if balance {
                  "T2 Rev R"
                } else if share {
                  "T2 Rev Q"
                } else if socket {
                  "T2 Rev P"
                } else if auto {
                  "T2 Rev O"
                } else if corridor {
                  "T2 Rev N"
                } else if usb {
                  "T2 Rev M"
                } else if islands {
                  "T2 Rev L"
                } else if respace {
                  "T2 Rev K"
                } else if co_place {
                  "T2 Rev J"
                } else if fanout {
                  "T2 Rev I"
                } else if ordered {
                  "T2 Rev H"
                } else if regional {
                  "T2 Rev G"
                } else if bundle {
                  "T2 Rev F"
                } else if joint {
                  "T2 Rev E"
                } else if robust {
                  "T2 Rev D"
                } else if tree {
                  "T2 Rev C"
                } else if synthesis {
                  "T2 Rev B"
                } else if t2 {
                  "T2 Compute"
                } else {
                  "T1 Compute"
                }) +
                " · " +
                next.view +
                " · MoonWatt",
              )
              run(g("history"), "replaceState", [
                g("undefined"),
                v(""),
                v(u_share_url(next)),
              ])
              if next.rev == "U" {
                @studio.show(
                  next.u_scene(),
                  u_pick,
                  if msg is SetT1("camera", action) {
                    action
                  } else {
                    ""
                  },
                )
                if next.view == "circuit" &&
                  (next.net != m.net || next.selection != m.selection) {
                  let sheet = query(g("document"), ".u-schematic")
                  if present(sheet) {
                    put(sheet, "scrollTop", 0)
                  }
                }
              }
              if focus_ball &&
                next.view == "layout" &&
                present(by_id("t1-plot-svg")) {
                t1_escape_focus()
              }
              let panel = query(g("document"), ".t1-scroll")
              if present(panel) && m.view != next.view {
                put(panel, "scrollTop", 0)
              }
            },
            kind=@commands.after_render,
          )
        } else {
          @rabbita.none
        }
        if next.view == "scope" &&
          (
            next.rev == "L" ||
            next.rev == "M" ||
            next.rev == "N" ||
            next.rev == "O" ||
            next.rev == "P" ||
            next.rev == "Q"
          ) &&
          next.design is Some(_) &&
          next.instrument is None &&
          !next.scope_pending &&
          !next.scope_failed {
          let existing = next.comparison.bind(c => c.standard).bind(s => s.pdn)
          return (
            { ..next, scope_pending: true, },
            @commands.batch([
              cmd,
              @commands.perform(emit.0, async fn() noraise {
                let study = match existing {
                  Some(data) => data
                  None =>
                    t1_pdn(t1_fetch("compare.json", rev=next.rev), rev=next.rev) catch {
                      _ => return Instrument(None)
                    }
                }
                Instrument(Some(T1Instrument::new(study)))
              }),
            ]),
          )
        }
        if t1_io_rev(next.rev) &&
          next.design is Some(_) &&
          !next.comparing &&
          !next.compare_failed &&
          next.io is None {
          return (
            { ..next, comparing: true, },
            @commands.batch([
              cmd,
              @commands.perform(emit.0, async fn() noraise {
                IOReport(
                  Some(@json.from_json(t1_fetch("compare.json", rev=asset))),
                ) catch {
                  _ => IOReport(None)
                }
              }),
            ]),
          )
        }
        if !t1_io_rev(next.rev) &&
          next.view == "compare" &&
          next.design is Some(_) &&
          !next.comparing &&
          !next.compare_failed &&
          next.comparison is None {
          return (
            { ..next, comparing: true, },
            @commands.batch([
              cmd,
              @commands.perform(emit.0, async fn() noraise {
                Compared(Some(t1_compare_load(rev))) catch {
                  _ => Compared(None)
                }
              }),
            ]),
          )
        }
        if (
            (
              next.rev == "U" &&
              (msg is IOReport(_) || msg is SetT1("reload-fill", _))
            ) ||
            (
              (
                msg is SetT1("layer" | "plane", _) ||
                (
                  msg is IOReport(_) &&
                  (next.view == "nets" || next.view == "copper")
                ) ||
                msg is OpenT1(Some(_)) ||
                msg is SetT1("view", "nets" | "copper")
              ) &&
              next.layer.has_prefix("In")
            )
          ) &&
          !m.pending &&
          m.fills is None {
          return (
            { ..next, pending: true, },
            @commands.batch([
              cmd,
              @commands.perform(emit.0, async fn() noraise {
                T1Fills(
                  Some(
                    @json.from_json(
                      pg(t1_fetch("copper.json", rev=asset), "contours"),
                    ),
                  ),
                ) catch {
                  _ => T1Fills(None)
                }
              }),
            ]),
          )
        }
        (next, cmd)
      },
    )
    model.map(m => t1_workspace(emit, m))
  }).mount("app")
}
