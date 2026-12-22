///|
let t1_front_ink = "#ff3545"

///|
let t1_back_ink = "#3865ff"

///|
let t1_through_ink = "#bd79f5"

///|
let t1_inner_two = "#49ca92"

///|
let t1_inner_three = "#e6be4c"

///|
let t1_edge_ink = "#e344eb"

///|
let t1_fab_ink = "#ffd348"

///|
fn t1_plot_label(
  x : Int32,
  y : Int32,
  label : String,
  size : Int32,
  color : String,
  anchor~ : String = "middle",
) -> @svg.Svg {
  @svg.svg_text(
    x~,
    y=y + size / 3,
    text=label,
    fill=color,
    attrs=@svg.Attrs::build()
      .font_size(size.to_string())
      .text_anchor(anchor)
      .pointer_events("none"),
  )
}

///|
fn t1_pad_label(a : @t1.Pad) -> @svg.Svg {
  let length = a.w.max(a.h)
  let width = a.w.min(a.h)
  let size = (length * 14 / (a.id.length() * 10)).min(width * 3 / 4).min(710)
  if a.net == "" {
    return t1_plot_label(a.x, a.y, a.id, size, "#ffffff")
  }
  let height = (width * 2 / 5).min(size)
  let net_size = (length * 14 / (a.net.length() * 10)).min(height)
  let rotate = if a.h > a.w { "rotate(-90 \{a.x} \{a.y})" } else { "" }
  @svg.g(transform=rotate, [
    t1_plot_label(a.x, a.y - height / 2, a.id, height, "#ffffff"),
    t1_plot_label(a.x, a.y + height / 2, a.net, net_size, "#ffffff"),
  ])
}

///|
fn t1_rulers(nodes : Array[@svg.Svg], d : T1Layout) -> Unit {
  let ink = "#455267"
  for i in 0..<=(d.width() / 5000) {
    let x = i * 5000
    let tick = if i % 2 == 0 { 1100 } else { 550 }
    nodes.push(
      @svg.path(d="M\{x} \{d.height()}v\{tick}", stroke=ink, stroke_width=135),
    )
    if i % 2 == 0 {
      nodes.push(
        t1_plot_label(x, d.height() + 3000, (i * 5).to_string(), 2240, ink),
      )
    }
    if x <= d.height() {
      nodes.push(@svg.path(d="M0 \{x}h-\{tick}", stroke=ink, stroke_width=135))
      if i % 2 == 0 {
        nodes.push(
          t1_plot_label(-1850, x, (i * 5).to_string(), 2240, ink, anchor="end"),
        )
      }
    }
  }
  nodes.push(
    t1_plot_label(-1900, d.height() + 3000, "mm", 2140, ink, anchor="end"),
  )
}

///|
fn t1_plot_drawing(
  d : T1Layout,
  m : T1Desk,
  part : @t1.Part,
  layers : Array[String],
  visible : Array[T1NetInk],
  colors : Map[String, String],
) -> Html {
  let map = m.view == "nets"
  let paper = if map { "#ffffff" } else { "#080b11" }
  let focus = if map { "#242f46" } else { "#72fff2" }
  let isolate = m.plot.isolate && visible.any(r => r.name == m.net)
  let mate = if map { "" } else { t1_mate(m) }
  fn ink(net : String, layer : String) -> String {
    if isolate && net != "" && net == mate {
      "#ffd184"
    } else if isolate && net != m.net {
      if map {
        "#e0e4ea"
      } else {
        "#303848"
      }
    } else if map {
      colors.get(net).unwrap_or("#d4d9df")
    } else if isolate {
      focus
    } else {
      match layer {
        "B.Cu" => t1_back_ink
        "F.Cu" => t1_front_ink
        "In2.Cu" => t1_inner_two
        "In3.Cu" => t1_inner_three
        _ => t1_through_ink
      }
    }
  }
  let nodes : Array[@svg.Svg] = [
    @svg.rect(x=-12000, y=-10000, width=273000, height=150000, fill=paper),
  ]
  if map {
    t1_rulers(nodes, d)
    if m.fills is Some(fills) {
      for z in fills {
        if layers.contains(z.layer) {
          nodes.push(
            @svg.path(
              d=z.d,
              fill=ink(z.net, z.layer),
              attrs=@svg.Attrs::build()
                .fill_rule("evenodd")
                .data_set("t1-net", z.net),
            ),
          )
        }
      }
    }
  }
  // Join paths only within a single net, width and layer. This keeps the
  // number of DOM nodes small without replacing geometry by a bitmap.
  for layer in layers {
    let paths : Map[(String, Int32), StringBuilder] = Map([])
    for t in d.traces {
      if t.layer != layer {
        continue
      }
      let key = (t.net, t.width)
      if !paths.contains(key) {
        paths[key] = StringBuilder()
      }
      paths[key].write_string("M\{t.x} \{t.y}L\{t.u} \{t.v}")
    }
    for key, builder in paths {
      let (net, width) = key
      let path = builder.to_string()
      if (m.net == net || (net != "" && net == mate)) &&
        !isolate &&
        m.plot.enhance {
        nodes.push(
          @svg.path(
            class="t1-halo",
            d=path,
            stroke=if net == mate { "#ffd184" } else { focus },
            stroke_width=width + 280,
            fill="none",
            opacity="0.55",
            attrs=@svg.Attrs::build()
              .pointer_events("none")
              .stroke_linecap("round"),
          ),
        )
      }
      nodes.push(
        @svg.path(
          class="t1-track",
          style=["--track:\{width}px"],
          d=path,
          stroke=ink(net, layer),
          stroke_width=width,
          fill="none",
          attrs=@svg.Attrs::build()
            .data_set("t1-net", net)
            .data_set("t1-info", "\{layer} · \{net} · \{width} µm")
            .stroke_linecap("round"),
        ),
      )
    }
  }
  let labels : Array[@svg.Svg] = []
  let mut target = (part.x, part.y, part.w, part.h)
  for c in d.parts {
    let hole = c.footprint == "NPTH"
    if !map && m.plot.bodies && !hole && layers.contains(t1_face(c)) {
      let color = if c.id == m.selection { focus } else { t1_fab_ink }
      nodes.push(
        @svg.rect(
          class="t1-fab",
          x=c.x - c.w / 2,
          y=c.y - c.h / 2,
          width=c.w,
          height=c.h,
          fill="none",
          stroke=color,
          stroke_width=145,
          attrs=@svg.Attrs::build().data_set("t1-part", c.id),
        ),
      )
      let size = (c.w * 13 / (c.id.length() * 10)).min(c.h * 2 / 3).min(2030)
      let ref_y = if m.plot.pins && c.pads.length() <= 2 {
        c.y - c.h / 2 - size * 2 / 3
      } else {
        c.y
      }
      labels.push(
        @svg.svg_text(
          x=c.x,
          y=ref_y + size / 3,
          text=c.id,
          fill=color,
          stroke=paper,
          stroke_width=size / 6,
          style=["paint-order:stroke", "font-weight:700"],
          attrs=@svg.Attrs::build()
            .font_size(size.to_string())
            .text_anchor("middle")
            .data_set("t1-part", c.id),
        ),
      )
    }
    for k, a in c.pads {
      let hole = hole || (t1_io_rev(m.rev) && a.id.has_prefix("NP"))
      if m.selection == c.id && m.plot.pad == a.id {
        target = (a.x, a.y, a.w, a.h)
      }
      if a.drill == 0 && !layers.contains(t1_face(c)) {
        continue
      }
      let round = c.footprint == "FTG256" ||
        (a.drill > 0 && (k != 0 || c.id == "J3"))
      let color = ink(a.net, if a.drill == 0 { t1_face(c) } else { "via" })
      let shape : Array[@svg.Svg] = []
      if !hole {
        shape.push(
          @svg.rect(
            x=a.x - a.w / 2,
            y=a.y - a.h / 2,
            width=a.w,
            height=a.h,
            rx=if round { a.w / 2 } else { 0 },
            fill=color,
          ),
        )
      }
      if a.drill > 0 {
        shape.push(
          @svg.circle(
            cx=a.x,
            cy=a.y,
            r=a.drill / 2,
            fill=paper,
            stroke=if hole {
              if map {
                "#737e8c"
              } else {
                t1_edge_ink
              }
            } else {
              "none"
            },
            stroke_width=140,
          ),
        )
      }
      if !map &&
        ["J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U"].contains(
          m.rev,
        ) &&
        c.id == "U23" &&
        a.id == "57" &&
        m.selection == "U23" &&
        m.plot.pad == "57" {
        shape.append(t1_j_window_paths(a.x, a.y, false))
      }
      if !map && m.plot.pins && !hole {
        shape.push(t1_pad_label(a))
      }
      let label = if hole { "NPTH" } else { t1_net_label(a.net) }
      nodes.push(
        @svg.g(
          attrs=@svg.Attrs::build()
            .data_set("t1-pad", "\{c.id}:\{a.id}")
            .data_set(
              "t1-info",
              "\{c.id}.\{a.id} · \{label} · \{a.x.to_double()/1000}, \{a.y.to_double()/1000} mm",
            ),
          shape,
        ),
      )
    }
  }
  if !map && t1_io_rev(m.rev) && m.io is Some(report) {
    for row in report.rows {
      if row.section != "Opens" || row.net != m.net {
        continue
      }
      if row.info.split(" → ").collect() is [a, b] &&
        r_pad(d, a.to_owned()) is Some(start) &&
        r_pad(d, b.to_owned()) is Some(end) {
        nodes.push(
          @svg.path(
            class="r-open",
            d="M\{start.x} \{start.y}L\{end.x} \{end.y}",
            stroke="#ff9651",
            stroke_width=140,
            fill="none",
            attrs=@svg.Attrs::build()
              .stroke_dasharray("510 350")
              .pointer_events("none"),
          ),
        )
      }
    }
  }
  let returns = t1_return_sites(m, d)
  for i, t in returns {
    nodes.push(
      @svg.g(
        id="t1-return-\{i}",
        attrs=@svg.Attrs::build()
          .pointer_events("none")
          .data_set("t1-return", m.net),
        [
          @svg.path(
            d="M\{t.x} \{t.y}L\{t.gx} \{t.gy}",
            stroke=t1_return_ink,
            stroke_width=55,
            attrs=@svg.Attrs::build().stroke_dasharray("90 70"),
          ),
          @svg.circle(
            cx=t.gx,
            cy=t.gy,
            r=275,
            fill="none",
            stroke=t1_return_ink,
            stroke_width=90,
          ),
        ],
      ),
    )
  }
  // Pad copper must not paint over a drill in its own land.
  for t in d.traces {
    if t.layer == "via" {
      nodes.push(
        @svg.g(
          attrs=@svg.Attrs::build()
            .data_set("t1-net", t.net)
            .data_set(
              "t1-info",
              "Via · \{t.net} · Ø " +
              comparison_number(@opt.via_drill(t.width).to_double() / 1000) +
              " mm",
            ),
          [
            @svg.circle(cx=t.x, cy=t.y, r=t.width / 2, fill=ink(t.net, "via")),
            @svg.circle(
              cx=t.x,
              cy=t.y,
              r=@opt.via_drill(t.width) / 2,
              fill=paper,
            ),
          ],
        ),
      )
    }
  }
  nodes.append(labels)
  nodes.push(
    @svg.rect(
      x=0,
      y=0,
      width=d.width(),
      height=d.height(),
      fill="none",
      stroke=if map { "#222b39" } else { t1_edge_ink },
      stroke_width=if map { 200 } else { 395 },
    ),
  )
  let (x, y, w, h) = target
  let gap = if m.plot.pad == "" { 520 } else { 140 }
  // Keep the target available for focus even on a layer without this land.
  nodes.push(
    @svg.rect(
      id="t1-focus",
      x=x - w / 2 - gap,
      y=y - h / 2 - gap,
      width=w + 2 * gap,
      height=h + 2 * gap,
      fill="none",
      stroke=focus,
      stroke_width=if m.plot.pad == "" { 165 } else { 85 },
      opacity=if m.plot.pad == "" && map { "0.55" } else { "1" },
      attrs=@svg.Attrs::build()
        .pointer_events("none")
        .stroke_dasharray(if m.plot.pad == "" { "470 280" } else { "none" }),
    ),
  )
  let caption = (if m.synthesis {
      "T2 Compute / Rev " + m.t2_letter()
    } else if m.t2 {
      "T2 Compute"
    } else {
      "T1 Compute  /  Rev " + m.rev
    }) +
    "    ·    " +
    layers.map(t1_layer_title).join(" + ") +
    (if isolate { "    ·    " + m.net } else { "" })
  let key = if map {
    visible.map(r => (t1_net_label(r.name), ink(r.name, layers[0])))
  } else {
    let key = if isolate {
      [("Other nets", ink("", "via"))]
    } else {
      layers.map(l => {
        (
          l,
          match l {
            "F.Cu" => t1_front_ink
            "In2.Cu" => t1_inner_two
            "In3.Cu" => t1_inner_three
            _ => t1_back_ink
          },
        )
      })
    }
    if !isolate {
      key.push(("Plated holes / vias", t1_through_ink))
    }
    key.push(("Edge.Cuts", t1_edge_ink))
    if !returns.is_empty() {
      key.push(("Nearest GND · guide", t1_return_ink))
    }
    if m.plot.bodies {
      key.push(("F.Fab / refs", t1_fab_ink))
    }
    if isolate {
      key.push((m.net, focus))
      if mate != "" {
        key.push((mate, "#ffd184"))
      }
    }
    key
  }
  // One portable vector sheet, with the interactive legend replaced by a
  // printable two-column key on export.
  let text = if map { "#1d2839" } else { "#f4f5fa" }
  let print = [t1_plot_label(0, -5350, caption, 3010, text, anchor="start")]
  for i, entry in key {
    let left = d.width() + 5000 + i / 42 * 38500
    let top = 1500 + i % 42 * 3020
    print.push(
      @svg.rect(x=left, y=top - 765, width=3750, height=1530, fill=entry.1),
    )
    print.push(
      t1_plot_label(left + 4700, top, entry.0, 1980, text, anchor="start"),
    )
  }
  nodes.push(@svg.g(id="t1-print-key", style=["display:none"], print))
  @svg.svg(
    id="t1-plot-svg",
    xmlns="http://www.w3.org/2000/svg",
    view_box=if map {
      "-9000 -3750 \{d.width()+14000} \{d.height()+11000}"
    } else {
      "-4000 -4000 \{d.width()+8000} \{d.height()+8000}"
    },
    attrs=@svg.Attrs::build()
      .font_family("ui-monospace,monospace")
      .data_set(
        "t1-file",
        (if m.synthesis {
          "T2-" + m.t2_letter()
        } else if m.t2 {
          "T2"
        } else {
          "T1-" + m.rev
        }) +
        "-" +
        m.view +
        "-" +
        layers.join("-"),
      )
      .data_set(
        "t1-print",
        "-10000 -10000 \{if key.length() > 42 { 265000 } else { 226000 }} 145000",
      ),
    nodes,
  )
}

///|
fn t1_plot_view(
  d : T1Layout,
  m : T1Desk,
  part : @t1.Part,
  layers : Array[String],
  visible : Array[T1NetInk],
  colors : Map[String, String],
) -> Html {
  if layers[0].has_prefix("In") && m.fills is None {
    return div(
      class="t1-plot-message",
      if m.pending {
        "Loading copper fills…"
      } else {
        "Copper fill unavailable. Switch layers to retry."
      },
    )
  }
  div(
    class=if m.view == "nets" { "t1-plot t1-map" } else { "t1-plot t1-eda" },
    [
      div(
        id="t1-pan",
        class=if m.plot.enhance { "t1-bold" } else { "" },
        attrs=attrs([("tabindex", "0"), ("aria-label", "PCB drawing")]),
        [t1_plot_drawing(d, m, part, layers, visible, colors)],
      ),
      div(class="t1-plot-readout", [
        code(
          id="t1-hover",
          attrs=attrs([("data-summary", d.size() + " · Front projection")]),
          d.size() + " · Front projection",
        ),
        span("Scroll to zoom · Drag to pan"),
      ]),
    ],
  )
}
