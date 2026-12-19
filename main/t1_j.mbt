///|
#derive(Eq, FromJson)
struct T1ViaSite {
  pins : Array[String]
  net : String
  x : Int32
  y : Int32
  mask_um : Int32
  paste_um : Int32
}

///|
#derive(Eq, FromJson)
struct T1Openings {
  hits : Array[T1ViaSite]
  exposed : Int32
  land_touches : Int32
  mask_um : Int32
  paste_um : Int32
  land_um : Int32
}

///|
fn t1_j_heading(s : T1Standard, delta : T1Change) -> Html {
  let a = delta.before.drills
  let b = delta.after.drills
  div(class="t1-compare-title", [
    h2("Rev J · Thermal vias and solder openings"),
    code(
      "I → J  /  Drills in SMD copper · \{a.through_smd} → \{b.through_smd}  /  FPGA · \{s.before.bga} → \{s.after.bga}",
    ),
  ])
}

///|
fn t1_j_window_paths(x : Int32, y : Int32, paste : Bool) -> Array[@svg.Svg] {
  @opt.ep_windows(paste).map(points => {
    let d = "M" + points.map(pt => "\{x+pt.0} \{y+pt.1}").join("L") + "Z"
    @svg.path(
      d~,
      fill=if paste { "#a3dcd6" } else { "#e3c477" },
      attrs=@svg.Attrs::build().pointer_events("none"),
    )
  })
}

///|
fn t1_j_grid(d : T1Layout, paste : Bool) -> Html {
  let p = d.parts.iter().find_first(p => p.id == "U23").unwrap()
  let nodes = t1_j_window_paths(0, 0, paste)
  for v in d.traces {
    if @opt.crosses_land(v, p) {
      nodes.push(
        @svg.circle(cx=v.x - p.x, cy=v.y - p.y, r=v.width / 2, fill="#506e78"),
      )
      nodes.push(
        @svg.circle(
          cx=v.x - p.x,
          cy=v.y - p.y,
          r=@opt.via_drill(v.width) / 2,
          fill="#101f27",
        ),
      )
    }
  }
  div(class="t1-fanout", [
    div([strong(if paste { "F.Paste" } else { "F.Mask" }), code("U23.57")]),
    @svg.svg(view_box="-2650 -2650 5300 5300", nodes),
  ])
}

///|
fn t1_j_openings(
  emit : @rabbita.Emit[T1Msg],
  s : T1Standard,
  d : T1Layout,
) -> Html {
  guard s.before.openings is Some(before) && s.after.openings is Some(b) else {
    return p("Missing solder opening audit")
  }
  div([
    div(class="t1-h-split t1-j-grid", [
      div(class="t1-h-pair", [t1_j_grid(d, false), t1_j_grid(d, true)]),
      div([
        h3("U23 · ESP32-S3 exposed ground pad"),
        p(
          "Drills in solder openings · \{before.exposed} → \{b.exposed}. All nine thermal vias remain in continuous ground copper, between the sixteen windows.",
        ),
        p(
          "Minimum drill clearance across both faces · \{b.mask_um} µm to mask openings, \{b.paste_um} µm to paste. Outside the thermal pad the nearest via ring clears SMD copper by \{b.land_um} µm.",
        ),
        p([
          strong("Fabrication hold. "),
          span(
            "Confirm tenting, mask registration and solder voiding with the factory. Keep filled and capped vias as the fallback.",
          ),
        ]),
        div(class="t1-quick", [
          button(
            on_click=emit(SetT1("inspect", "U23:57")),
            "Inspect U23.57 →",
          ),
          button(on_click=emit(SetT1("inspect", "TP_TDO:1")), "Rear TDO →"),
          button(on_click=emit(SetT1("inspect", "TP_PG2:1")), "Rear PG2 →"),
        ]),
      ]),
    ]),
    details([
      summary(
        "All \{before.hits.length()} original drill sites · inspect the matching pad on J",
      ),
      p(
        "Coordinates in mm from the upper left on I. Open a pad to see its new position and connected copper. The nine thermal vias share U23.57.",
      ),
      table([
        thead([
          tr([
            th("Pad"),
            th("Net"),
            th("I · X"),
            th("I · Y"),
            th("J · drill"),
          ]),
        ]),
        tbody(
          before.hits.map(site => {
            let pin = site.pins[0]
            let kept = b.hits.any(v => {
              v.pins.contains(pin) && v.x == site.x && v.y == site.y
            })
            tr([
              td([button(on_click=emit(SetT1("inspect", pin)), pin + " →")]),
              td(site.net),
              td(pi_round3(site.x.to_double() / 1000)),
              td(pi_round3(site.y.to_double() / 1000)),
              td(if kept { "Thermal" } else { "Off pad" }),
            ])
          }),
        ),
      ]),
    ]),
    details([
      summary("Six-layer process · 0.20 mm drill / 0.45 mm land"),
      p(
        "JLCPCB lists epoxy fill and capping as the free six-layer default. Some vias are closer than the 0.35 mm required for ink plugging. Review tenting separately with the factory. No assembly results or confirmed savings yet.",
      ),
      div(class="t1-quick", [
        a(
          escape=true,
          href="https://www.jlc.com/portal/q6i38451.html",
          "JLC process notes ↗",
        ),
        a(
          escape=true,
          href="https://jlcpcb.com/blog/five-via-finishes",
          "Via finishes ↗",
        ),
        a(
          escape=true,
          href="https://docs.espressif.com/projects/esp-hardware-design-guidelines/en/latest/esp32s3/pcb-layout-design.html",
          "Espressif layout guide ↗",
        ),
      ]),
    ]),
  ])
}
