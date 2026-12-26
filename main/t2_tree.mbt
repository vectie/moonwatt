///|
fn T1Desk::t2_letter(m : T1Desk) -> String {
  if m.dual {
    "T"
  } else if m.switching {
    "S"
  } else if m.balance {
    "R"
  } else if m.share {
    "Q"
  } else if m.socket {
    "P"
  } else if m.auto {
    "O"
  } else if m.corridor {
    "N"
  } else if m.usb {
    "M"
  } else if m.islands {
    "L"
  } else if m.respace {
    "K"
  } else if m.co_place {
    "J"
  } else if m.fanout {
    "I"
  } else if m.ordered {
    "H"
  } else if m.regional {
    "G"
  } else if m.bundle {
    "F"
  } else if m.joint {
    "E"
  } else if m.robust {
    "D"
  } else if m.tree {
    "C"
  } else {
    "B"
  }
}

///|
#derive(Eq, FromJson)
struct T2Tree {
  parent : @compiler.Metrics
  profile : Json
  accepted : Int32
  via_moves : Int32
  experiment : ElfExperiment
}

///|
#derive(Eq, FromJson)
struct ElfExperiment {
  parts : Int32
  fixed : Int32
  pads : Int32
  nets : Int32
  common : Int32
  reference : ElfRun
  control : ElfRun
  reroute : ElfRun
  initial : ElfRun
  refined : ElfRun
  negotiated : ElfRun
  optimized : ElfRun
}

///|
#derive(Eq, FromJson)
struct ElfRun {
  hpwl : Double
  segments : Int32
  vias : Int32
  common_mm : Double
  attempted : Int32
  open : Int32
  failed_nets : Int32
  gnd_open : Int32
}

///|
fn tree_comparison(
  emit : @rabbita.Emit[T1Msg],
  b : T2Build,
  f : T2Floor,
  t : T2Tree,
) -> Html {
  let results = [b.baseline, f.parent, t.parent, b.compiled]
  fn metric(name : String, get : (@compiler.Metrics) -> Double) {
    tr([td(name), ..results.map(m => td(comparison_number(get(m))))])
  }
  let area = comparison_number(
    f.width.to_double() * f.height.to_double() / 1.0e6,
  )
  let full = comparison_number(
    b.spec.width.to_double() * b.spec.height.to_double() / 1.0e6,
  )
  div([
    h3("Six-layer comparison"),
    table([
      thead([tr([th("Measure"), th("T1 U"), th("T2"), th("T2 B"), th("T2 C")])]),
      tbody([
        tr([td("Area · mm²"), td(full), td(full), td(area), td(area)]),
        metric("Tracks · mm", m => m.mm),
        metric("Vias", m => m.vias.to_double()),
        metric("Segments", m => m.segments.to_double()),
        metric("Rails · mm", m => m.supply_mm),
        metric("CAN · mm", m => m.can_mm),
        metric("Return gaps¹", m => m.return_risks.to_double()),
        metric("Fitted + hold", m => m.fitted.to_double()),
      ]),
    ]),
    p(
      "¹ Control vias over 1.5 mm from a ground via or plated ground pin. Rev C keeps Rev B placement, stack and matched channels.",
    ),
    p(
      "Rev C saves " +
      comparison_number(t.parent.mm - b.compiled.mm) +
      " mm, \{t.parent.vias-b.compiled.vias} vias and \{t.parent.segments-b.compiled.segments} segments. \{b.compiled.hold} holds · \{b.compiled.tbd} TBD parts.",
    ),
    div(class="t2-files", [
      a(escape=true, href="/?source=t1&rev=U&view=board", "T1 Rev U"),
      a(escape=true, href="/?source=t2&view=board", "T2"),
      a(escape=true, href="/?source=t2-b&view=compare", "Rev B"),
      button(on_click=emit(SetT1("view", "board")), "Inspect Rev C"),
    ]),
  ])
}

///|
fn tree_experiment(t : T2Tree) -> Html {
  let e = t.experiment
  let rows = [
    ("Original ELF", e.reference),
    ("Fixed · first pass", e.control),
    ("Fixed · negotiated", e.reroute),
    ("Blind · first pass", e.initial),
    ("Blind · weighted pins", e.refined),
    ("Blind · negotiated", e.negotiated),
    ("Blind · wider spacing", e.optimized),
  ]
  div([
    h3("ELF routing experiment"),
    p(
      "Four layers · 120 × 75 mm · \{e.parts} footprints · \{e.pads} pads · \{e.nets} nets. Blind runs retain \{e.fixed} mechanical and connector positions. The other \{e.parts-e.fixed} locations and all copper are withheld.",
    ),
    p(
      class="t2-error",
      "Incomplete routes. Compare length only on the \{e.common} non-ground nets routed in every run. Each trial attempts \{e.initial.attempted} branches. The original is a reference drawing.",
    ),
    table([
      thead([
        tr([
          th("Layout · routing"),
          th("Span mm"),
          th("Open"),
          th("GND open"),
          th("Nets affected"),
          th("Common mm"),
          th("Vias"),
          th("Segments"),
        ]),
      ]),
      tbody(
        rows.map(pair => {
          let (label, r) = pair
          fn count(n : Int32) {
            td(if r.attempted == 0 { "—" } else { n.to_string() })
          }
          tr([
            td(label),
            td(comparison_number(r.hpwl)),
            count(r.open),
            count(r.gnd_open),
            count(r.failed_nets),
            td(comparison_number(r.common_mm)),
            td(r.vias.to_string()),
            td(r.segments.to_string()),
          ])
        }),
      ),
    ]),
    p(
      "Span sums each net’s bounding box width and height. A low span can hide blocked escapes. Giving parts 1 mm of space instead of 0.3 mm cuts the number of open branches but leaves more ground pads stranded.",
    ),
    div(
      class="elf-density",
      [
        ..[
          ("control", "Fixed · first pass", e.control),
          ("reroute", "Fixed · negotiated", e.reroute),
          ("initial", "Blind · first pass", e.initial),
          ("optimized", "Blind · wider spacing", e.optimized),
        ].map(entry => {
          let (name, label, run) = entry
          let url = "/elf-trial/elf-" + name + ".svg"
          a(escape=true, href=url, [
            strong(label),
            @svg.svg(view_box="0 0 384 240", [
              @svg.image(href=url, x=0, y=0, width=384, height=240),
            ]),
            span("\{run.open} open · \{run.gnd_open} ground"),
          ])
        }),
      ],
    ),
    p(
      "Each 5 mm square combines both faces. Brighter teal marks more assigned pads. Orange dots mark the starting pads of 1, 2–3 or 4+ open branches. The blockage may be elsewhere along the path.",
    ),
    p(
      "The port breakdown counts distinct nets with at least one open branch anywhere on that net. GND, VCC_3V3, VCC_5V and VCC_1V8 are counted separately. A routed port still needs electrical checks.",
    ),
    div(class="t2-files", [
      a(
        escape=true,
        href="/t2-c/ELF.experiment.json",
        attrs=attrs([("download", "ELF.experiment.json")]),
        "ELF results · JSON",
      ),
      a(
        escape=true,
        href="/elf-trial/ports.csv",
        attrs=attrs([("download", "ports.csv")]),
        "25 connectors · CSV",
      ),
      a(
        escape=true,
        href="/elf-trial/open-branches.csv",
        attrs=attrs([("download", "open-branches.csv")]),
        "Open branches by rail · CSV",
      ),
    ]),
  ])
}
