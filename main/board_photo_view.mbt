///|
fn photo_controls(emit : @rabbita.Emit[PcbMsg], s : SheetScope) -> Html {
  let family = s.data.family
  let prx = family == "prx100"
  let registered = face_marks(family).any(m => m.id == s.part.id)
  let count = face_fragments(family).length()
  div(class="mw-photo-tools", [
    strong("Original front photo"),
    p(
      if prx {
        "PRX100-DDR V1.2 · rotated 90° left"
      } else {
        "S3-N16R8 · portrait"
      },
    ),
    if !registered {
      p(
        "No registered position for this part. Switch off Photo traces to see its catalog entry.",
      )
    } else if prx && s.part.id is ("PRX100.U7" | "PRX100.U3") {
      p("The package is visible. Balls underneath are hidden.")
    } else {
      span("")
    },
    p(
      if s.state.options.isolate && s.net != "" {
        "Unassigned fragments are hidden while a net is isolated."
      } else {
        "\{count} dashed fragments follow visible markings. Open circles mark unresolved ends or possible vias. No net is assigned to a fragment."
      },
    ),
    if !prx && s.state.inferred {
      p(
        "Amber squares follow WROOM-1 numbering as a hypothesis. Select a square to compare its header.",
      )
    } else {
      span("")
    },
    if s.state.photograph == "" {
      p(
        "Overlay the original 1279 × 1706 JPEG to check alignment. It stays in this tab.",
      )
    } else {
      p("Original JPEG matched · image excluded from SVG")
    },
    input(
      id="sheet-photo-file",
      input_type=@html.File,
      accept="image/jpeg",
      attrs=attrs([("aria-label", "Original front JPEG")]),
    ),
    desk_btn(emit, Action("sheet-photo"), "Match original JPEG", "photo"),
    div(
      class="mw-sheet-ends",
      [
        ..(if prx {
          ["U7:Y25", "U3:E3", "U8:6", "J7:1", "U2:26"]
        } else {
          ["J1:21", "J3:14", "J3:15", "J3:19", "J3:20"]
        })
        .filter(name => {
          !(prx &&
          prx_review.get(s.net) is Some(row) &&
          row.pins.contains("PRX100." + name))
        })
        .map(name => {
          let id = (if prx { "PRX100." } else { "S3." }) + name
          button(on_click=emit(Field("desk-part", id)), name)
        }),
      ],
    ),
  ])
}

///|
fn face_via_candidates(family : String) -> Array[(Int32, Int32)] {
  match family {
    "s3" =>
      [
        (408, 890),
        (446, 885),
        (461, 885),
        (478, 885),
        (493, 885),
        (510, 885),
        (526, 884),
        (539, 894),
        (484, 939),
        (516, 939),
        (412, 1204),
      ]
    "prx100" =>
      [
        (1054, 505),
        (1099, 512),
        (1155, 491),
        (1176, 490),
        (1079, 582),
        (1087, 574),
        (1097, 564),
        (1110, 553),
        (673, 811),
        (685, 811),
      ]
    _ => []
  }
}

///|
fn SheetScope::photo_drawing(s : SheetScope) -> Html {
  let family = s.data.family
  let small = family == "s3"
  let (x, y, w, h) = if small {
    (245, 536, 520, 823)
  } else {
    (0, 54, 1706, 1200)
  }
  let size = if small { 12 } else { 21 }
  let linked = s.state.photograph != ""
  let light = s.map && !linked
  let bg = if light { "#f8fafc" } else { "#0d1724" }
  let ink = if light { "#11314e" } else { "#edf6ff" }
  let accent = if light { "#007968" } else { "#61f6df" }
  let guess = if light { "#bd5606" } else { "#ffcb63" }
  let missing = if light { "#627289" } else { "#d6daec" }
  let nodes = [
    @svg.rect(x~, y=y - size * 5, width=w, height=h + size * 5, fill=bg),
  ]
  if linked {
    nodes.push(
      @svg.image(
        id="sheet-local-photo",
        href=s.state.photograph,
        x=0,
        y=0,
        width=1279,
        height=1706,
        opacity="0.64",
        transform=if small { "" } else { "translate(0 1279) rotate(-90)" },
      ),
    )
  }
  let outline = if small {
    "M338 644L394 643L394 567L604 562L605 635L666 633L685 1321L342 1333Z"
  } else {
    "M50 217Q50 170 96 166L1601 119Q1658 117 1661 176L1669 1162Q1669 1223 1611 1220L99 1183Q50 1182 50 1128Z"
  }
  if s.state.inferred {
    nodes.push(
      @svg.path(
        d=outline,
        stroke=missing,
        stroke_width=2,
        fill="none",
        attrs=@svg.Attrs::build().stroke_dasharray("9 6"),
      ),
    )
  }
  let marks = face_marks(family)
  let mut focus = (x + w / 2, y + h / 2, w, h)
  let peers = s.peers()
  let isolate = s.state.options.isolate && s.net != ""
  for m in marks {
    let chosen = m.id == s.part.id
    let related = peers.any(a => a.owner == m.id)
    let pick = if s.terminal is Some(t) && chosen {
      t.key()
    } else if related &&
      peers.iter().find_first(p => p.owner == m.id) is Some(t) {
      t.key()
    } else if m.id.has_prefix("PRX100.SW") ||
      (m.id.has_prefix("PRX100.PB") && m.id != "PRX100.PB8") {
      m.id + ":3"
    } else if m.id.has_prefix("PRX100.LED") {
      m.id + ":2"
    } else {
      m.id
    }
    if chosen {
      focus = (m.x, m.y, m.w, m.h)
    }
    if isolate && !chosen && !related {
      continue
    }
    let color = if chosen || related { accent } else { ink }
    let label = match m.id {
      "S3.USB_NATIVE" => "USB-C R"
      "S3.USB_UART" => "USB-C L"
      "S3.UART_BRIDGE" => "IC?"
      "S3.REGULATOR" => "LDO?"
      "S3.PWR_LED" => "PWR"
      _ => power_short(m.id)
    }
    // A visible package is an anchor. Its catalog role and hidden contacts
    // remain hypotheses. Don't project a logical BGA grid onto the photograph.
    let uncertain = m.id is ("S3.UART_BRIDGE" | "S3.REGULATOR")
    if (if uncertain { s.state.inferred } else { s.state.verified }) {
      nodes.push(
        @svg.rect(
          x=m.x - m.w / 2,
          y=m.y - m.h / 2,
          width=m.w,
          height=m.h,
          rx=3,
          fill=if chosen { accent } else { bg },
          style=[if linked { "fill-opacity:0.08" } else { "fill-opacity:0.18" }],
          stroke=if uncertain { guess } else { color },
          stroke_width=if chosen { 3 } else { 1 },
          attrs=@svg.Attrs::build()
            .data_set("t1-pad", pick)
            .data_set(
              "t1-info",
              "\{label} · photo (\{m.x}, \{m.y}) px · body only",
            ),
        ),
      )
      let header = m.id is ("S3.J1" | "S3.J3" | "PRX100.J7" | "PRX100.U8")
      let sy = if header || m.h < size * 2 {
        m.y - m.h / 2 - size * 2 / 3
      } else {
        m.y
      }
      nodes.push(
        t1_plot_label(
          m.x,
          sy,
          label,
          if header {
            size
          } else {
            size.min(m.w * 14 / (10 * label.length())).max(size * 2 / 3)
          },
          color,
        ),
      )
    }
  }
  if small && s.state.inferred {
    for n in 1..<=40 {
      guard s3_castellation(n) is Some((px, py)) else { continue }
      let name = s3_reference_pads[n]
      let key = "S3.MODULE:" + name
      let active = s.net == "S3." + name
      if isolate && !active {
        continue
      }
      if s.part.id == "S3.MODULE" && active && name != "GND" {
        focus = (px, py, 55, 55)
      }
      let r = if active { 5 } else { 3 }
      nodes.push(
        @svg.rect(
          x=px - r,
          y=py - r,
          width=2 * r,
          height=2 * r,
          stroke=guess,
          stroke_width=1,
          fill=if active { guess } else { bg },
          attrs=@svg.Attrs::build()
            .data_set("t1-pad", key)
            .data_set(
              "t1-info",
              "WROOM-1 candidate \{n} · \{name} · ≈ (\{px}, \{py}) px · inferred",
            ),
        ),
      )
    }
  }
  for part in s.data.parts {
    if !(part.id is ("S3.J1" | "S3.J3" | "PRX100.U8" | "PRX100.J7")) {
      continue
    }
    for a in part.pins {
      guard photo_contact(a.owner, a.pin) is Some((px, py)) else { continue }
      let active = a.net == s.net && s.net != ""
      if isolate && !active {
        continue
      }
      if s.terminal is Some(t) && t.key() == a.key() {
        focus = (px, py, 48, 48)
      }
      if !(if a.known { s.state.verified } else { s.state.inferred }) {
        continue
      }
      let color = if !a.known {
        guess
      } else if active {
        accent
      } else if s.map {
        s.color(a.net, a.side)
      } else {
        ink
      }
      let note = if !a.known {
        "inferred"
      } else if small {
        "visible label"
      } else {
        "schematic"
      }
      let caption = "\{a.key()} · \{power_short(a.net)} · \{note} · ≈ (\{px}, \{py}) px"
      nodes.push(
        @svg.circle(
          cx=px,
          cy=py,
          r=if active { 7 } else { 5 },
          stroke=color,
          fill=if active { color } else { bg },
          stroke_width=2,
          attrs=@svg.Attrs::build()
            .data_set("t1-pad", a.key())
            .data_set("t1-info", caption),
        ),
      )
      if small {
        let left = part.id == "S3.J1"
        nodes.push(
          t1_plot_label(
            if left {
              325
            } else {
              700
            },
            py,
            power_short(a.net),
            size,
            color,
            anchor=if left { "end" } else { "start" },
          ),
        )
      }
    }
  }
  if !isolate {
    for f in face_fragments(family) {
      let first = f.points[0]
      let last = f.points[f.points.length() - 1]
      if s.state.inferred {
        let d = "M" + f.points.map(p => "\{p.0} \{p.1}").join("L")
        nodes.push(
          @svg.path(
            class="mw-photo-fragment",
            d~,
            fill="none",
            stroke=guess,
            stroke_width=if small { 1 } else { 3 },
            attrs=@svg.Attrs::build()
              .stroke_dasharray(if small { "4 2" } else { "9 4" })
              .data_set(
                "t1-info",
                "\{f.region} · ≈ (\{first.0}, \{first.1}) → (\{last.0}, \{last.1}) px · net unknown",
              ),
          ),
        )
      }
      if s.state.unknown {
        for (px, py) in [first, last] {
          nodes.push(
            @svg.circle(
              cx=px,
              cy=py,
              r=if small { 2 } else { 4 },
              stroke=missing,
              fill="none",
              attrs=@svg.Attrs::build().pointer_events("none"),
            ),
          )
        }
      }
    }
    if s.state.unknown {
      for (px, py) in face_via_candidates(family) {
        nodes.push(
          @svg.circle(
            cx=px,
            cy=py,
            r=if small { 3 } else { 5 },
            stroke=missing,
            stroke_width=2,
            fill=bg,
            attrs=@svg.Attrs::build().data_set(
              "t1-info",
              "Possible via · (\{px}, \{py}) px · drill and net unknown",
            ),
          ),
        )
      }
    }
  }
  let (fx, fy, fw, fh) = focus
  nodes.push(
    @svg.rect(
      id="t1-focus",
      x=fx - fw / 2 - 4,
      y=fy - fh / 2 - 4,
      width=fw + 8,
      height=fh + 8,
      stroke=accent,
      fill="none",
      stroke_width=2,
      opacity=if fw == w ||
        !(s.state.verified || s.state.inferred || s.state.unknown) {
        "0"
      } else {
        "1"
      },
      attrs=@svg.Attrs::build().stroke_dasharray("6 4").pointer_events("none"),
    ),
  )
  let metadata : Json = {
    "board": family,
    "source_sha256": board_photo_hash(family),
    "frame": if small {
      "portrait"
    } else {
      "90 CCW"
    },
    "units": "px",
    "selection": s.net,
    "verified": s.state.verified,
    "inferred": s.state.inferred,
    "unknown": s.state.unknown,
    "scope": "Front markings only. No recovered copper, layer or continuity.",
  }
  nodes.push(
    @svg.node("metadata", @svg.Attrs::build().id("photo-evidence"), [
      @svg.text(metadata.stringify()),
    ]),
  )
  nodes.push(
    @svg.g(id="t1-print-key", style=["display:none"], [
      t1_plot_label(
        x + size,
        y - size * 3,
        s.caption(),
        size,
        ink,
        anchor="start",
      ),
      t1_plot_label(
        x + size,
        y - size,
        "Photo · px · dashed estimates · copper unknown",
        size,
        ink,
        anchor="start",
      ),
    ]),
  )
  @svg.svg(
    id="t1-plot-svg",
    xmlns="http://www.w3.org/2000/svg",
    view_box="\{x} \{y} \{w} \{h}",
    attrs=@svg.Attrs::build()
      .font_family("ui-monospace, monospace")
      .data_set(
        "t1-file",
        family + "-photo-" + (if s.map { "nets" } else { "layout" }),
      )
      .data_set("t1-print", "\{x} \{y-size*5} \{w} \{h+size*5}"),
    nodes,
  )
}
