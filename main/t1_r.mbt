///|
fn t1_io_rev(rev : String) -> Bool {
  rev == "R" || rev == "S" || rev == "T" || rev == "U"
}

///|
#derive(Eq, FromJson)
struct RRow {
  section : String
  name : String
  info : String
  state : String
  at : String
  net : String
}

///|
#derive(Eq, FromJson)
struct RPanel {
  build : T2Build?
  review : T2Review?
  channels : Map[String, Array[ULeg]]?
  rows : Array[RRow]
  gaps : Int32
  unwired : Int32
  violations : Int32
  parity : Int32
  faults : Int32
  nets : Int32
  isolated : Int32
  total : Int32
  connected : Int32
  attempted : Int32
}

///|
fn r_port_label(id : String) -> String {
  match id {
    "J30" => "LAN0"
    "J31" => "LAN1"
    "J32" => "A2"
    "J3" => "A3"
    "J33" => "C0"
    "J34" => "C1"
    "J35" => "HDMI"
    "J36" => "DSI"
    "J37" => "CSI"
    "J38" => "CSI1"
    "J39" => "M.2"
    "J40" => "HP"
    "J41" => "SPK"
    _ => id
  }
}

///|
fn r_net_state(m : T1Desk) -> String {
  if m.net == "" {
    return "No assigned signal"
  }
  guard m.io is Some(audit) else {
    return "Schematic only · copper status unavailable"
  }
  if !audit.rows.any(x => x.section == "Copper" && x.net == m.net) {
    return "No continuity record for this signal"
  }
  let gaps = audit.rows.filter(x => x.section == "Opens" && x.net == m.net)
  if gaps.length() == 0 {
    "One copper island in the reviewed geometry · no hardware measurement"
  } else {
    "Open branches · " + gaps.map(x => x.info).join(" · ")
  }
}

///|
fn RPanel::filtered(r : RPanel, tab : String, filter : String) -> Array[RRow] {
  let s = filter.trim().to_owned().to_lower()
  let rows = r.rows.filter(x => x.section == tab)
  // Preserve archived ELF-only evidence and resolve only blank, unused contacts.
  if tab == "Pins" {
    for i, x in rows {
      if x.state == "Unknown" &&
        x.info == "No ELF label" &&
        x.at == x.name &&
        @compiler.fet_idle(x.at, "", x.net) is Some(pin) {
        rows[i] = {
          ..x,
          state: "Documented",
          info: "FET V1.6 · " + pin.label() + " · No ELF label · Carrier NC",
        }
      }
    }
  }
  rows.filter(x => {
    s == "" ||
    (x.name + " " + x.at + " " + x.net + " " + x.info + " " + x.state)
    .to_lower()
    .contains(s)
  })
}

///|
/// The two faces share the PCB datum. Back connectors are not mirrored here.
fn r_floorplan(d : T1Layout, m : T1Desk, back : Bool) -> Html {
  let art : Array[@svg.Svg] = [
    @svg.rect(x=0, y=0, width=d.width(), height=d.height(), fill="#113936"),
  ]
  let ink = StringBuilder()
  for t in d.traces {
    if t.layer == (if back { "B.Cu" } else { "F.Cu" }) {
      ink.write_string("M\{t.x} \{t.y}L\{t.u} \{t.v}")
    }
  }
  art.push(
    @svg.path(
      d=ink.to_string(),
      fill="none",
      stroke="#32625b",
      stroke_width=205,
    ),
  )
  for c in d.parts {
    if @opt.rear(c) != back && c.footprint != "NPTH" {
      continue
    }
    let port = c.id.has_prefix("J")
    let active = c.id == m.selection ||
      (m.net != "" && c.pads.any(p => p.net == m.net))
    let mark = port ||
      ["U22", "U23", "U20", "U21", "U407", "U207", "U217", "U203"].contains(
        c.id,
      )
    let children = [
      @svg.rect(
        x=c.x - c.w / 2,
        y=c.y - c.h / 2,
        width=c.w,
        height=c.h,
        fill=if active {
          "#ffc56b"
        } else if port {
          "#88dcc8"
        } else if mark {
          "#417892"
        } else if c.footprint == "NPTH" {
          "#061d22"
        } else {
          "#638785"
        },
      ),
    ]
    if mark {
      children.push(
        t1_plot_label(
          c.x,
          c.y,
          r_port_label(c.id),
          if c.w < 7000 {
            1700
          } else {
            3400
          },
          if port || active {
            "#0e302c"
          } else {
            "#ffffff"
          },
        ),
      )
    }
    art.push(
      @svg.g(
        class="t1-device",
        attrs=@svg.Attrs::build().data_set("t1-part", c.id),
        children,
      ),
    )
  }
  let (x, y, w, h, id, label) = if back {
    let j = d.parts.iter().find_first(x => x.id == "J39").unwrap()
    (j.x - 30800, j.y - 11000, 26500, 22000, "J39", "2230")
  } else {
    (11500, 29000, 50000, 68000, "P1", "FET3588-C")
  }
  art.push(
    @svg.g(
      class="t1-device",
      attrs=@svg.Attrs::build().data_set("t1-part", id),
      [
        @svg.rect(
          x~,
          y~,
          width=w,
          height=h,
          fill="#214a59",
          stroke="#89b5b8",
          stroke_width=380,
        ),
        t1_plot_label(x + w / 2, y + h / 2, label, 4700, "#f0fffa"),
      ],
    ),
  )
  div(class="t1-mini", [
    div([strong(if back { "Back" } else { "Front" }), code("Top datum")]),
    @svg.svg(view_box="-1300 -1300 124600 115600", art),
  ])
}

///|
fn t1_r_view(emit : @rabbita.Emit[T1Msg], m : T1Desk, d : T1Layout) -> Html {
  guard m.io is Some(r) else {
    return section(class="t1-scroll", [
      if m.compare_failed {
        button(on_click=emit(SetT1("retry", "")), "Reload interface report")
      } else {
        p("Loading interface report…")
      },
    ])
  }
  let tab = m.io_tab
  let u = m.rev == "U"
  let t = m.rev == "T" || u
  let s = m.rev == "S" || t
  let shown = r.filtered(tab, m.io_filter)
  let help = match tab {
    "Interfaces" =>
      "Select a contact to inspect copper. Open includes shared supply nets. Review still requires physical verification."
    "Pins" =>
      "\{r.faults} assignment conflicts · Carrier contacts P1–P4. Idle uses an ELF label. Documented adds the module pinout for unconnected contacts. Check the actual module and boot configuration."
    "Pairs" =>
      "Routed segments per net, including branches. Outer-layer impedance and 3W spacing are estimates. Missing routes have no valid skew."
    "RGMII" =>
      "Each data or control line is compared with its own TX or RX clock across the series resistor. Copper length includes pull branches and excludes package delay. Verify PHY delays separately."
    "R → S" =>
      "Rev R open branches and connector risks checked again on the refilled S board. Follow the pin to inspect the revised copper."
    "Coupling" =>
      "T → U in mm for both legs. Each outer grid step needs parallel overlap with the mate within 0.40 mm to estimate impedance. 3W counts nearby parallel copper on other non-ground nets. Inner layers excluded."
    "Search" =>
      "Both legs are selected together. Signed P − N includes the used via depths. A and B share a single search with both orientations checked."
    "T → U" | "S → T" =>
      "Compare all 55 P/N groups. Δ is the absolute difference in routed length including branches. Risk marks Δ above 0.25 mm. See Pairs for coupling and impedance flags."
    "S risks" =>
      "Each row starts at a flagged S via and checks every new transfer on the same net. Open the pin to inspect the new route."
    "Channels" =>
      "Pin-to-pin centreline with nominal via depth, across series parts. Shared trunks count once. USB A/B contacts are separate. Package and component delays are unknown. Risk marks Δ above 0.25 mm."
    "Stubs" =>
      "Unused barrel lengths estimated from the outermost track endpoints on the nominal stack. Coordinates in mm. No backdrilling is applied."
    "Reference" =>
      "Tracks projected onto the nearest refilled GND plane at intervals up to 0.2 mm. Includes antipads. Risk marks increased uncovered length. Inner layers can also couple to neighboring power copper."
    "Returns" =>
      "Monitored signal vias and nearest GND barrels in mm. Above 1.5 mm is flagged. Open the pin and choose the matching Focus return number. Distance alone cannot establish a low-impedance return."
    "Rails" =>
      "ΣR sums individual track resistances using 35 µm outer and 15.2 µm inner copper. It excludes planes, barrels and current splitting. Check load, temperature and current sharing on hardware."
    "Layout" if t =>
      "Top-datum coordinates in mm. S placements are retained. Cable and enclosure fit still need physical checks."
    "Layout" if s =>
      "Top-datum coordinates in mm. Positions are compared with R on both faces. Cable and enclosure fit still need physical checks."
    "Layout" =>
      "Local search on both faces with frozen Rev Q copper, weighted data and supply distances, and thermal keepouts."
    "Fit" =>
      "Edge direction, cooler, SSD and cable space. Risk flags include 3 mm plug margins. Confirm openings against mechanical drawings."
    "Opens" =>
      "Unrouted branches and additional splits after refill. KiCad counts separate copper islands, so totals can differ."
    "Copper" =>
      "\{r.total-r.isolated} of \{r.total} single-island nets · \{r.connected} of \{r.attempted} pad paths found on the refilled board. Connectivity does not establish signal quality."
    _ =>
      "Centreline lengths exclude planes and barrel depth. R is partially routed. Open a revision to compare its original design."
  }
  section(
    class="t1-scroll t1-r",
    [
      div(class="t1-compare-title", [
        h2(
          "Rev " +
          m.rev +
          (if u {
            " · Differential channels"
          } else if t {
            " · Signal integrity"
          } else {
            " · Compute interfaces"
          }),
        ),
        code(d.size() + " · 6 layers"),
      ]),
      div(class="r-summary", [
        if s && r.nets == 0 {
          button(
            on_click=emit(SetT1("io-tab", "Copper")),
            "\{r.total} connected nets",
          )
        } else {
          button(
            on_click=emit(SetT1("io-tab", "Opens")),
            if s {
              "\{r.nets} open nets"
            } else {
              "\{r.gaps} unrouted branches"
            },
          )
        },
        span(
          "KiCad opens \{r.unwired} · Other findings \{r.violations} · Parity issues \{r.parity}",
        ),
        strong("Do not fabricate"),
      ]),
      div(
        class="r-tabs",
        [
          "Interfaces",
          ..if u {
            [
              "Channels", "T → U", "Coupling", "Search", "S risks", "Returns",
              "Stubs", "Reference", "Rails",
            ]
          } else if t {
            [
              "S → T", "Channels", "S risks", "Returns", "Stubs", "Reference",
              "Rails",
            ]
          } else if s {
            ["R → S", "Rails", "Returns"]
          } else {
            []
          },
          "Pins",
          "Layout",
          "Pairs",
          "RGMII",
          "Fit",
          "Copper",
          "Opens",
          "History",
        ].map(t => {
          t1_switch(
            emit,
            "io-tab",
            t,
            if t == "Copper" {
              "Continuity"
            } else {
              t
            },
            tab == t,
          )
        }),
      ),
      if ["Interfaces", "Layout", "Fit"].contains(tab) {
        div(class="r-planes", [
          r_floorplan(d, m, false),
          r_floorplan(d, m, true),
        ])
      } else {
        span("")
      },
      p(help),
      ..if u && tab == "Coupling" {
        r.rows
        .filter(x => x.section == "History" && x.name == "Outer grid samples")
        .map(x => div([strong("All 55 groups · "), span(x.info)]))
      } else if t && (tab == "S → T" || tab == "T → U" || tab == "Channels") {
        let summary = r.rows.filter(x => {
          x.section == "History" &&
          (if u && tab == "Channels" {
            [
              "Pin-to-pin channels", "Return path screening", "Impedance and clearance",
            ]
          } else if tab == "Channels" {
            ["Pin-to-pin channels", "GND projection", "Differential routing"]
          } else {
            [
              "Differential routing", "Return path screening", "Impedance and clearance",
            ]
          }).contains(x.name)
        })
        [
          div(
            class="r-metrics",
            summary.map(x => div([strong(x.name), span(x.info)])),
          ),
        ]
      } else {
        []
      },
      div(class="r-find", [
        input(
          value=m.io_filter,
          placeholder="Filter by port, signal or status",
          attrs=attrs([("aria-label", "Filter interface report")]),
          on_input=emit.map(value => SetT1("io-find", value)),
        ),
        code(
          (if shown.length() == 1 {
            "1 row · "
          } else {
            "\{shown.length()} rows · "
          }) +
          (if t {
            "\{shown.filter(x=>x.state=="Risk").length()} flagged · "
          } else {
            ""
          }) +
          "\{r.nets} open nets across " +
          m.rev,
        ),
      ]),
      if tab == "Opens" && r.nets == 0 {
        p(
          "No open connections in the refilled copper. Inspect Continuity for each net.",
        )
      } else if shown.is_empty() {
        p("No matches. Clear the filter to see all rows.")
      } else {
        div(
          class="r-rows",
          shown.map(x => {
            div(
              class="r-item",
              [
                div([
                  strong(x.name),
                  if x.net != "" && tab != "History" {
                    code(x.net)
                  } else {
                    span("")
                  },
                ]),
                span(x.info),
                span(attrs=attrs([("data-state", x.state)]), x.state),
                if u &&
                  tab == "Channels" &&
                  r.channels is Some(paths) &&
                  paths.contains(x.name) {
                  button(
                    on_click=emit(SetT1("channel", x.name)),
                    attrs=attrs([
                      ("aria-expanded", (m.channel == x.name).to_string()),
                      ("aria-label", "Trace " + x.name),
                    ]),
                    if m.channel == x.name {
                      "Close trace"
                    } else {
                      "Trace pair"
                    },
                  )
                } else if tab == "History" && x.net != "" {
                  a(
                    escape=true,
                    href="/?source=t1&view=compare&rev=" + x.net,
                    "Compare ↗",
                  )
                } else if x.at != "" {
                  button(on_click=emit(SetT1("inspect", x.at)), x.at + " →")
                } else {
                  span("")
                },
                ..if u &&
                  tab == "Channels" &&
                  x.name == m.channel &&
                  r.channels is Some(paths) &&
                  paths.get(x.name) is Some(legs) {
                  [u_channel_view(emit, legs)]
                } else {
                  []
                },
              ],
            )
          }),
        )
      },
    ],
  )
}

///|
fn r_pad(d : T1Layout, addr : String) -> @t1.Pad? {
  guard addr.split(":").collect() is [id, pin] else { return None }
  d.parts
  .iter()
  .find_first(c => c.id == id.to_owned())
  .bind(c => c.pads.iter().find_first(a => a.id == pin.to_owned()))
}
