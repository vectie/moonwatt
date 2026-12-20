///|
#derive(Eq, FromJson)
struct T1Measured {
  metrics : @opt.Metrics
  coverage : @opt.Coverage
}

///|
#derive(Eq, FromJson)
struct T1Pair {
  b : T1Measured
  c : T1Measured
}

///|
#derive(Eq, FromJson)
struct T1Run {
  metrics : @opt.Metrics
  trial : @opt.Trial
  mode : Int32
}

///|
#derive(Eq, FromJson)
struct T1Change {
  before : @opt.EAudit
  after : @opt.EAudit
}

///|
#derive(Eq)
struct T1Compare {
  other : T1Layout
  earlier : Array[T1Layout]
  reports : Array[T1Measured]
  delta : T1Change?
  fabrication : T1Fab?
  standard : T1Standard?
  returns : T1Returns?
  data : T1Pair
  runs : Array[T1Run]
  tried : Int32
  legal : Int32
}

///|
fn t1_comparison(
  other : T1Layout,
  report : Json,
  search : Json,
) -> T1Compare raise {
  let data : T1Pair = @json.from_json(report)
  guard search
    is {
      "runs": Array(results),
      "tried": Number(total, ..),
      "legal": Number(legal, ..),
      ..
    } else {
    fail("Missing search")
  }
  let runs = []
  for run in results {
    if run is { "metrics": _, .. } {
      runs.push(@json.from_json(run))
    }
  }
  guard !runs.is_empty() else { fail("No routed candidates") }
  {
    other,
    earlier: [],
    reports: [],
    delta: None,
    fabrication: None,
    standard: None,
    returns: None,
    data,
    runs,
    tried: total.to_int(),
    legal: legal.to_int(),
  }
}

///|
async fn t1_compare_load(rev : String) -> T1Compare {
  let other : T1Layout = @json.from_json(
    t1_fetch("json", rev=if rev == "C" { "B" } else { "C" }),
  )
  let pair = t1_comparison(
    other,
    t1_fetch("compare.json", rev="C"),
    t1_fetch("search.json", rev="C"),
  )
  if !t1_onboard(rev) {
    return pair
  }
  let earlier : Array[T1Layout] = [
    @json.from_json(t1_fetch("json", rev="B")),
    other,
  ]
  let reports = [pair.data.b, pair.data.c]
  for
    tag in [
      "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q",
    ] {
    let report = t1_fetch("compare.json", rev=tag)
    reports.push(@json.from_json(report))
    if tag == rev {
      return {
        ..pair,
        earlier,
        reports,
        standard: if ["I", "J", "K", "L", "M", "N", "O", "P", "Q"].contains(rev) {
          Some(t1_standard(report, rev~))
        } else {
          None
        },
        fabrication: if rev == "H" {
          Some(t1_fabrication(report))
        } else {
          None
        },
        returns: if rev == "G" {
          Some(t1_return_report(report))
        } else {
          None
        },
        delta: if rev == "D" {
          None
        } else {
          Some(@json.from_json(report))
        },
      }
    }
    earlier.push(@json.from_json(t1_fetch("json", rev=tag)))
  }
  fail("No comparison for " + rev)
}

///|
fn comparison_number(n : Double) -> String {
  ((n * 100).round() / 100).to_string()
}

///|
fn t1_minimap(
  d : T1Layout,
  rev : String,
  net : String,
  coverage : @opt.Coverage,
) -> Html {
  let nodes : Array[@svg.Svg] = [
    @svg.rect(
      x=0,
      y=0,
      width=d.width(),
      height=d.height(),
      fill="#123838",
      stroke="#76ab9f",
      stroke_width=520,
    ),
    @svg.rect(
      x=11500,
      y=29000,
      width=50000,
      height=68000,
      fill="#214a4b",
      stroke="#61807f",
      stroke_width=320,
    ),
    t1_plot_label(36500, 63000, "FET3588-C", 4200, "#b6d4d3"),
  ]
  let mut l = 0.0
  let mut vias = 0
  let mut worst = 0.0
  let inactive = StringBuilder()
  let active = StringBuilder()
  let points : Array[@svg.Svg] = []
  for t in d.traces {
    if t.layer == "via" {
      if t.net == net {
        vias += 1
        if @opt.is_signal(net) &&
          @opt.nearest_ground(t, d.parts, d.traces) is Some((x, y, gap)) {
          worst = worst.max(gap)
          points.push(
            @svg.path(
              d="M\{t.x} \{t.y}L\{x} \{y}",
              stroke="#6dffcf",
              stroke_width=440,
              attrs=@svg.Attrs::build().stroke_dasharray("800 700"),
            ),
          )
          points.push(
            @svg.circle(
              cx=x,
              cy=y,
              r=1250,
              fill="none",
              stroke="#6dffcf",
              stroke_width=540,
            ),
          )
        }
        points.push(
          @svg.circle(
            cx=t.x,
            cy=t.y,
            r=1030,
            fill="#ffcf67",
            stroke="#052225",
            stroke_width=360,
          ),
        )
      }
      continue
    }
    if t.net == net {
      l += @opt.length(t)
    }
    let path = if t.net == net { active } else { inactive }
    path.write_string("M\{t.x} \{t.y}L\{t.u} \{t.v}")
  }
  nodes.push(
    @svg.path(
      d=inactive.to_string(),
      stroke="#477471",
      stroke_width=320,
      fill="none",
    ),
  )
  for p in d.parts {
    let on = net != "" && p.pads.any(a => a.net == net)
    if p.footprint == "NPTH" {
      nodes.push(
        @svg.circle(cx=p.x, cy=p.y, r=p.pads[0].drill / 2, fill="#071b21"),
      )
      continue
    }
    nodes.push(
      @svg.rect(
        x=p.x - p.w / 2,
        y=p.y - p.h / 2,
        width=p.w,
        height=p.h,
        fill=if on {
          "#ce8142"
        } else if p.id.has_prefix("M") {
          "#27566b"
        } else {
          "#69928b"
        },
        stroke=if on { "#ffcd79" } else { "#93b8ad" },
        stroke_width=270,
      ),
    )
    if ["U20", "U21", "U22", "U23"].contains(p.id) ||
      p.id.has_prefix("M") ||
      p.footprint == "SOIC8" ||
      (on && p.w > 8000) {
      nodes.push(
        t1_plot_label(
          p.x,
          p.y,
          p.id,
          if p.footprint == "SOIC8" {
            2600
          } else {
            3600
          },
          "#f1faf8",
        ),
      )
    }
  }
  nodes.push(
    @svg.path(
      d=active.to_string(),
      fill="none",
      stroke="#ffdd74",
      stroke_width=870,
    ),
  )
  nodes.append(points)
  div(class="t1-mini", [
    div([strong("Rev " + rev), code(d.size())]),
    @svg.svg(view_box="-2000 -2000 176000 130000", nodes),
    div([
      strong(
        if net == "" {
          "No net"
        } else if !d.parts.any(p => p.pads.any(a => a.net == net)) {
          "Not present"
        } else {
          net
        },
      ),
      code(
        "\{comparison_number(l)} mm · \{vias} " +
        (if vias == 1 { "via" } else { "vias" }),
      ),
    ]),
    if worst > 0 {
      span(
        style=["color:#6dffcf"],
        "Nearest GND · max \{comparison_number(worst)} mm",
      )
    } else {
      span("")
    },
    if coverage.by_net.get(net) is Some(gap) {
      span("\{comparison_number(gap)} mm without adjacent GND")
    } else {
      span(class="t1-segment-note", "Track segments only · planes excluded")
    },
  ])
}

///|
fn t1_best(runs : Array[T1Run], criterion : String) -> T1Run {
  let mut best = runs[0]
  for run in runs {
    if @opt.rank(run.metrics, criterion) < @opt.rank(best.metrics, criterion) {
      best = run
    }
  }
  best
}

///|
fn t1_longer(b : T1Layout, c : T1Layout) -> Array[(String, Double)] {
  let change : Map[String, Double] = Map([])
  for (d, sign) in [(b, -1.0), (c, 1.0)] {
    for t in d.traces {
      if t.layer != "via" {
        change[t.net] = change.get(t.net).unwrap_or(0.0) + sign * @opt.length(t)
      }
    }
  }
  let rows = change.iter().filter(p => p.1 >= 0.01).to_array()
  rows.sort_by((a, b) => b.1.compare(a.1))
  rows
}

///|
fn t1_compare_view(
  emit : @rabbita.Emit[T1Msg],
  m : T1Desk,
  d : T1Layout,
) -> Html {
  guard m.comparison is Some(pair) else {
    if m.compare_failed {
      return section(class="t1-scroll", [
        p("Comparison unavailable."),
        button(on_click=emit(SetT1("retry", "")), "Retry"),
      ])
    }
    return section(class="t1-scroll", [p("Loading revisions…")])
  }
  if !pair.earlier.is_empty() {
    return t1_compare_d(
      emit,
      m,
      [..pair.earlier, d],
      pair.reports,
      changes=pair.delta,
      returns=pair.returns,
      fabrication=pair.fabrication,
      standard=pair.standard,
    )
  }
  let (b, c) = if m.rev == "C" { (pair.other, d) } else { (d, pair.other) }
  let old = pair.data.b.metrics
  let now = pair.data.c.metrics
  let x = pair.data.b.coverage
  let y = pair.data.c.coverage
  fn metric(label : String, left : Double, right : Double) -> Html {
    let delta = if label.has_suffix("· %") {
      comparison_number(right - left) + " pp"
    } else if left == 0.0 {
      "—"
    } else {
      comparison_number((right - left) / left * 100) + "%"
    }
    tr([
      td(label),
      td(comparison_number(left)),
      td(comparison_number(right)),
      td(delta),
    ])
  }
  let best = t1_best(pair.runs, m.criterion)
  section(class="t1-scroll t1-compare", [
    div(class="t1-compare-title", [
      h2("Routing comparison"),
      code("Same scale · 81 nets"),
    ]),
    div(class="t1-pair", [
      t1_minimap(b, "B", m.net, x),
      t1_minimap(c, "C", m.net, y),
    ]),
    div(
      class="t1-quick",
      [
        ..["RX0", "TX0", "SLEW", "A33", "IMU_CS", "TICK"].map(n => {
          t1_switch(emit, "net", n, n, m.net == n)
        }),
        button(
          on_click=emit(SetT1("view", "layout")),
          "Inspect " + m.rev + " →",
        ),
      ],
    ),
    table([
      thead([tr([th("Geometry"), th("Rev B"), th("Rev C"), th("Change")])]),
      tbody([
        metric("Board area · mm²", old.area.to_double(), now.area.to_double()),
        metric("Tracks · mm", old.total, now.total),
        metric("CAN logic · mm", old.can_io, now.can_io),
        metric("Vias incl. GND", old.vias.to_double(), now.vias.to_double()),
        metric("Supply tracks · mm", old.power, now.power),
        metric("12 bypass spans · mm", old.decoupling, now.decoupling),
        metric(
          "Signal vias",
          old.transitions.to_double(),
          now.transitions.to_double(),
        ),
        metric("Worst GND distance · mm", old.largest_gap, now.largest_gap),
        metric("Beyond 2.5 mm", old.remote.to_double(), now.remote.to_double()),
        metric("Missing GND · mm", x.uncovered_mm, y.uncovered_mm),
        metric(
          "Missing GND · %",
          100 * x.uncovered_mm / x.signal_mm,
          100 * y.uncovered_mm / y.signal_mm,
        ),
      ]),
    ]),
    p(
      "Both boards use the same load budget. Supply length excludes pours. Bypass spans join PHY supply and capacitor pad centres. Ground gaps include pad and via clearances, sampled every 0.2 mm or less over refilled planes. Shorter tracks increase the gap fraction here. These are geometry checks only.",
    ),
    details([
      summary("Longer routes in Rev C"),
      p(
        "Select a network to inspect its extra track length on both boards. GND and RT5 include local bypass connections, excluding plane area.",
      ),
      div(
        class="t1-quick",
        t1_longer(b, c).map(entry => {
          t1_switch(
            emit,
            "net",
            entry.0,
            "\{entry.0} +\{comparison_number(entry.1)} mm",
            entry.0 == m.net,
          )
        }),
      ),
    ]),
    h3("Optimizer"),
    p(
      "\{pair.tried} placements · \{pair.legal} fit · \{pair.runs.length()} routes. Re-rank the routed candidates without changing the reviewed design.",
    ),
    div(
      class="t1-quick",
      [
        ..[
          ("balanced", "Balanced"),
          ("can", "CAN logic"),
          ("supply", "Supply"),
          ("length", "Total length"),
        ].map(k => t1_switch(emit, "rank", k.0, k.1, m.criterion == k.0)),
      ],
    ),
    div(class="t1-stat", [
      strong(
        "\{best.trial.width/1000} × \{best.trial.height/1000} mm · " +
        (if best.mode == 1 { "Standard order" } else { "IMU & standby first" }),
      ),
      span(
        "\{comparison_number(best.metrics.total)} mm total · \{comparison_number(best.metrics.can_io)} mm CAN logic · \{comparison_number(best.metrics.power)} mm supply · \{best.metrics.vias} vias",
      ),
    ]),
    div(class="t1-files", [
      t1_download("search.json", "Search results", rev="C"),
      t1_download("compare.json", "Plane and routing audit", rev="C"),
    ]),
  ])
}
