///|
fn pp_pick(emit : @rabbita.Emit[PcbMsg]) -> Html {
  input(id="pp-pick", hidden=true, on_input=s => emit(Field("desk-part", s)))
}

///|
fn pp_line(points : Array[(Int32, Int32)]) -> String {
  "M" + points.map(pt => "\{pt.0} \{pt.1}").join("L")
}

///|
fn pp_text(x : Int32, y : Int32, text : String, cls : String) -> @svg.Svg {
  @svg.svg_text(
    x~,
    y~,
    text~,
    class=cls,
    attrs=@svg.Attrs::build().text_anchor("middle"),
  )
}

///|
fn pp_key(id : String) -> @svg.Attrs {
  @svg.Attrs::build().data_set("pp-select", id)
}

///|
fn pp_footprint(part : @pp.Part, m : PcbInspector, photo : Bool) -> @svg.Svg {
  let selected = part.id == m.reference
  let x = part.x
  let y = part.y
  let w = part.w
  let h = part.h
  let fill = if photo {
    "transparent"
  } else {
    match part.kind {
      "ceramic" | "can" | "block" => "#c3b89f"
      "header" => "#e8e2cf"
      "passive" => "#677482"
      "lands" | "empty" => "transparent"
      "coil" => "#566173"
      "dot" => "#e4b86c"
      _ => "#182332"
    }
  }
  let shapes : Array[@svg.Svg] = [
    @svg.node("title", @svg.Attrs::build(), [
      @svg.text(part.id + " · " + part.name),
    ]),
    @svg.rect(
      x=x - w / 2,
      y=y - h / 2,
      width=w,
      height=h,
      rx=if part.kind == "dot" { w / 2 } else { w.min(h).min(22) / 5 },
      fill~,
      stroke=if selected {
        "#ffbf45"
      } else if photo {
        "none"
      } else {
        "#8494a4"
      },
      stroke_width=if selected { 3 } else { 1 },
    ),
  ]
  if !photo {
    if w >= 48 && part.kind != "lands" && part.kind != "header" {
      let label = if w >= 200 && part.label != "" {
        part.id + " · " + part.label
      } else {
        part.id
      }
      shapes.push(pp_text(x, y + 6, label, "pp-id"))
    }
  }
  for pad in @pp.pads(part) {
    let key = part.id + ":" + pad.id
    shapes.push(
      @svg.rect(
        x=pad.x - pad.w / 2,
        y=pad.y - pad.h / 2,
        width=pad.w,
        height=pad.h,
        fill=if m.desk_title() == key {
          "#ffbf45"
        } else if photo {
          "transparent"
        } else {
          "#d2b277"
        },
        attrs=pp_key(key),
      ),
    )
  }
  @svg.g(attrs=pp_key(part.id), shapes)
}

///|
fn PcbInspector::pp_visible_estimate(m : PcbInspector) -> @pp.Estimate? {
  let s = m.desk.pp
  if s.mode is ("verified" | "readings") || s.comparing() {
    return None
  }
  @pp.estimate(m.reference, s.terminal, s.corner)
}

///|
fn pp_surface(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  part : @pp.Part,
) -> Html {
  let state = m.desk.pp
  let log = state.mode == "readings"
  let back = if log { state.book.back } else { part.back }
  let url = if back { state.back } else { state.front }
  let photo = url != "" && state.overlay
  let box = if state.detail && !log {
    let size = (part.w.max(part.h) + 105).max(225)
    "\{part.x-size/2} \{part.y-size/2} \{size} \{size}"
  } else if back {
    "0 716 1070 1048"
  } else {
    "8 813 1060 1020"
  }
  let objects : Array[@svg.Svg] = []
  if photo {
    objects.push(@svg.image(href=url, x=0, y=0, width=1080, height=2400))
  } else {
    objects.push(
      @svg.path(
        d=pp_line(@pp.outline(back)) + "Z",
        fill="#303d4c",
        stroke="#738090",
        stroke_width=3,
      ),
    )
    objects.push(
      @svg.path(
        d=pp_line(@pp.shield(back)),
        fill="none",
        stroke="#718292",
        stroke_width=11,
      ),
    )
    let (ox, oy) = @pp.opening(back)
    objects.push(@svg.circle(cx=ox, cy=oy, r=14, fill="var(--plane)"))
    for pair in @pp.mounts {
      let (x, y) = if back { pair.1 } else { pair.0 }
      objects.push(
        @svg.circle(
          cx=x,
          cy=y,
          r=17,
          fill="var(--plane)",
          stroke="#dfb96e",
          stroke_width=9,
        ),
      )
    }
  }
  for feature in @pp.parts {
    if feature.back == back {
      objects.push(pp_footprint(feature, m, photo))
    }
  }
  if state.opposite && !log {
    for other in @pp.parts {
      if other.back == back ||
        !(other.kind
        is ("memory"
        | "fpga"
        | "processor"
        | "qfn"
        | "socket"
        | "header"
        | "lands"
        | "edge")) {
        continue
      }
      let corners = [(-1, -1), (1, -1), (1, 1), (-1, 1)].map(sign => {
        @pp.opposite(
          other.back,
          other.x + sign.0 * other.w / 2,
          other.y + sign.1 * other.h / 2,
        )
      })
      let (x, y) = corners[1]
      objects.push(
        @svg.path(d=pp_line(corners) + "Z", class="pp-opposite", fill="none"),
      )
      objects.push(
        @svg.g(attrs=pp_key(other.id), [
          @svg.node("title", @svg.Attrs::build(), [
            @svg.text("Opposite face · " + other.name),
          ]),
          @svg.rect(x~, y~, width=43, height=28, rx=3, fill="#6945cc"),
          pp_text(x + 21, y + 20, other.id, "pp-remote"),
        ]),
      )
    }
  }
  for path in @pp.fragments {
    let owner = @pp.part(path.near).unwrap()
    if owner.back != back {
      continue
    }
    let key = if path.contact == "" {
      path.near
    } else {
      path.near + ":" + path.contact
    }
    let active = part.id == path.near &&
      (m.desk.pin == "" || m.desk.pin == path.contact)
    let colour = if active { "#ffbd3b" } else { "#36e0e6" }
    let end = path.points[path.points.length() - 1]
    let d = pp_line(path.points)
    objects.push(
      @svg.g(attrs=pp_key(key), [
        @svg.node("title", @svg.Attrs::build(), [
          @svg.text(key + " · " + path.stop),
        ]),
        @svg.path(d~, fill="none", stroke="transparent", stroke_width=6),
        @svg.path(
          d~,
          fill="none",
          stroke=colour,
          stroke_width=if state.detail { 2 } else { 3 },
        ),
        @svg.circle(
          cx=end.0,
          cy=end.1,
          r=if state.detail { 2 } else { 3 },
          fill="#172234",
          stroke=colour,
          stroke_width=1,
        ),
      ]),
    )
  }
  if log {
    pp_reading_marks(objects, state.book, back)
  } else if state.comparing() {
    pp_comparison_overlay(objects, m, part)
  } else if pp_case(m) is Some(net) {
    pp_airwires(objects, m, back, net)
  }
  let estimate = m.pp_visible_estimate()
  if estimate is Some(pt) {
    let radius = if state.detail { 9 } else { 17 }
    objects.push(
      @svg.g(class="pp-estimate", [
        @svg.circle(
          cx=pt.x,
          cy=pt.y,
          r=radius,
          stroke="#182332",
          stroke_width=4,
          fill="none",
        ),
        @svg.circle(
          cx=pt.x,
          cy=pt.y,
          r=radius,
          class="pp-assumed",
          stroke="#ffdf69",
          stroke_width=3,
          fill="none",
        ),
        @svg.circle(cx=pt.x, cy=pt.y, r=2, fill="#ffdf69"),
      ]),
    )
  }
  div(class="mw-diagram pp-map", [
    pp_pick(emit),
    div(class="pp-tools", [
      desk_btn(
        emit,
        if log {
          Field("pp-log-face", "front")
        } else {
          Field("desk-camera", "top")
        },
        "Front",
        "",
        active=!back,
      ),
      desk_btn(
        emit,
        if log {
          Field("pp-log-face", "back")
        } else {
          Field("desk-camera", "bottom")
        },
        "Back",
        "",
        active=back,
      ),
      if log {
        desk_btn(
          emit,
          Field("desk-page", "circuit"),
          "Inspect readings",
          "circuit",
        )
      } else {
        div(class="pp-lanes", [
          desk_btn(
            emit,
            Action("pp-detail"),
            if state.detail {
              "Whole board"
            } else {
              "Zoom to part"
            },
            "focus",
          ),
          desk_btn(
            emit,
            Action("pp-opposite"),
            "Opposite side",
            "layers",
            active=state.opposite,
          ),
        ])
      },
      if url != "" {
        desk_btn(
          emit,
          Action("pp-overlay"),
          if photo {
            "Drawing"
          } else {
            "Show photo"
          },
          "photo",
        )
      } else {
        span("")
      },
    ]),
    @svg.svg(class="pp-drawing", view_box=box, objects),
    div(class="pp-legend", [
      if log {
        strong("Measured sites · no routed copper")
      } else if estimate is Some(pt) {
        strong("Estimated · \{part.id}:\{pt.number} · pin 1 \{pt.pin_one}")
      } else {
        strong(m.desk_title())
      },
      span(
        if log {
          "Amber A · cyan B · white rings mark other measured sites"
        } else {
          pp_wire_label(m)
        },
      ),
    ]),
  ])
}

///|
/// Layout in diagram space only. The dashed edges come exclusively from the
/// hypothesis table and never from a simulated or connected graph.
fn pp_schematic(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let nodes : Map[String, (Int32, Int32)] = {
    "U1": (110, 197),
    "U2": (350, 197),
    "U5": (590, 197),
    "X2": (830, 197),
    "U4": (350, 59),
    "X1": (590, 59),
    "U3": (110, 339),
    "U6": (350, 339),
    "U7": (590, 339),
    "U8": (110, 491),
    "U9": (350, 491),
    "U15": (590, 491),
    "U16": (830, 491),
    "L3": (110, 625),
    "L4": (350, 625),
    "L1": (590, 625),
    "L2": (830, 625),
  }
  let graph : Array[@svg.Svg] = []
  for link in @pp.proposals {
    let (a, b) = nodes[link.a]
    let (x, y) = nodes[link.b]
    let focus = link.a == m.reference || link.b == m.reference
    let id = if link.a == m.reference { link.b } else { link.a }
    graph.push(
      @svg.g(attrs=pp_key(id), [
        @svg.path(
          d="M\{a} \{b}L\{x} \{y}",
          class=if focus { "pp-link focused" } else { "pp-link" },
        ),
        pp_text((x + a) / 2, (y + b) / 2 - 9, link.bus, "pp-bus"),
      ]),
    )
  }
  graph.push(pp_text(470, 438, "Possible power stages", "pp-bus"))
  for id, xy in nodes {
    let (x, y) = xy
    let part = @pp.part(id).unwrap()
    let label = match id {
      "U3" => "SK hynix"
      "U6" => "Samsung eMMC"
      "U7" => "Micron"
      "U8" | "U9" | "U15" | "U16" => "Power IC?"
      _ =>
        match part.kind {
          "coil" => "Inductor?"
          "can" => "Metal can"
          _ => part.label
        }
    }
    graph.push(
      @svg.g(
        attrs=pp_key(id),
        class=if id == m.reference { "pp-node selected" } else { "pp-node" },
        [
          @svg.rect(x=x - 85, y=y - 33, width=170, height=66, rx=7),
          pp_text(x, y - 4, id, "pp-ref"),
          pp_text(x, y + 18, label, "pp-name"),
        ],
      ),
    )
  }
  div(class="mw-diagram pp-map", [
    pp_pick(emit),
    div(class="pp-legend", [
      strong("Inferred circuit"),
      span("Dashed links are hypotheses · 0 verified nets"),
    ]),
    div(class="pp-graph", [
      @svg.svg(class="pp-drawing", view_box="0 0 940 684", graph),
    ]),
    if !nodes.contains(m.reference) {
      div(class="pp-legend", [
        strong(m.desk_title()),
        span("No proposed connection for this selection"),
      ])
    } else {
      span("")
    },
  ])
}
