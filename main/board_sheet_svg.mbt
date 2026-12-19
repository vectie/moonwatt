///|
fn SheetScope::color(s : SheetScope, net : String, side : String) -> String {
  if s.state.options.isolate && s.net != "" && net != s.net {
    if s.map {
      "#d8dfe7"
    } else {
      "#30394b"
    }
  } else if s.map {
    s.data.colors.get(net).unwrap_or("#aab3bf")
  } else if s.net == net && net != "" {
    "#6cfce4"
  } else if s.data.family != "elf" {
    if side == "B.Cu" {
      "#9f91e8"
    } else {
      "#63a4d6"
    }
  } else if side == "F.Cu" {
    t1_front_ink
  } else {
    t1_back_ink
  }
}

///|
fn SheetScope::copper(s : SheetScope, nodes : Array[@svg.Svg]) -> Unit {
  if !s.state.verified && !s.state.unknown {
    return
  }
  let paths : Map[(String, String, Int32), StringBuilder] = Map([])
  let shapes : Array[@svg.Svg] = []
  let pads : Array[@svg.Svg] = []
  let both = s.layers.length() > 1
  for layer in s.layers {
    for r in s.data.regions {
      let kind = ps(r, "kind")
      let net = ps(r, "net")
      if ps(r, "layer") != layer {
        continue
      }
      if (net == "" && !s.state.unknown) || (net != "" && !s.state.verified) {
        continue
      }
      let width = power_um(r, "width")
      if width > 0 {
        let path = paths.get_or_init((layer, net, width), () => StringBuilder())
        path.write_string(
          "M\{power_um(r,"x")} \{power_um(r,"y")}L\{power_um(r,"u")} \{power_um(r,"v")}",
        )
        continue
      }
      if kind == "pad" && s.data.excerpt {
        continue
      }
      let id = if kind == "pad" {
        ps(r, "ref") + ":" + ps(r, "pin")
      } else {
        kind
      }
      let label = "\{layer} · \{t1_net_label(net)} · \{id} · L\{ps(r,"line")}"
      let props = @svg.Attrs::build()
        .fill_rule("evenodd")
        .data_set("t1-info", label)
      if kind == "pad" && ps(r, "ref") != "" {
        ignore(
          props
          .data_set("t1-pad", ps(r, "ref") + ":" + ps(r, "pin"))
          .data_set("sheet-offset", ps(r, "offset")),
        )
      } else if net != "" {
        ignore(props.data_set("t1-net", net))
      }
      let fill = kind == "filled_polygon"
      let d = ps(r, "d")
      // Even-odd fill alone lets the underlying plane show through the
      // plated barrel. Paint each drill with the sheet background as well.
      if kind is ("pad" | "via") &&
        d.split("Z").to_array() is [_, hole, ..] &&
        !hole.is_empty() {
        pads.push(
          @svg.g(attrs=props, [
            @svg.path(d~, fill=s.color(net, layer)),
            @svg.path(
              class="sheet-drill",
              d=hole.to_owned() + "Z",
              fill=if s.map { "#fff" } else { "#080b11" },
            ),
          ]),
        )
        continue
      }
      let shape = @svg.path(
        d~,
        fill=s.color(net, layer),
        opacity=if fill && both {
          "0.29"
        } else if fill && net != s.net {
          "0.64"
        } else {
          "1"
        },
        attrs=props,
      )
      if fill {
        nodes.push(shape)
      } else if kind == "pad" || kind == "via" {
        pads.push(shape)
      } else {
        shapes.push(shape)
      }
    }
  }
  nodes.append(shapes)
  for key, path in paths {
    let (layer, net, width) = key
    nodes.push(
      @svg.path(
        class="t1-track",
        style=["--track:\{width}px"],
        d=path.to_string(),
        fill="none",
        stroke=s.color(net, layer),
        stroke_width=width,
        attrs=@svg.Attrs::build()
          .stroke_linecap("round")
          .data_set("t1-net", net)
          .data_set(
            "t1-info",
            "\{layer} · \{t1_net_label(net)} · \{width} µm",
          ),
      ),
    )
  }
  nodes.append(pads)
}

///|
fn SheetScope::endpoints(s : SheetScope, nodes : Array[@svg.Svg]) -> Unit {
  let opts = s.state.options
  let b = s.data
  let elf = b.family == "elf"
  let s3 = b.family == "s3"
  let paper = if s.map { "#ffffff" } else { "#080b11" }
  let unknown = if s.map { "#737f92" } else { "#97a6bb" }
  let focus = if s.map { "#112538" } else { "#62f3e2" }
  let guess = if s.map { "#ad5905" } else { "#ffc659" }
  let labels : Array[@svg.Svg] = []
  let highlights : Array[@svg.Svg] = []
  for c in b.parts {
    let on = c.id == s.part.id
    let face = s.layers.contains(c.side)
    let unassigned = c.pins.all(p => p.net == "")
    let edge = if unassigned {
      unknown
    } else if on {
      focus
    } else if s.map {
      "#8593a9"
    } else {
      t1_fab_ink
    }
    let body = (!s.map && opts.bodies) || (s.map && s3)
    if face &&
      body &&
      (if unassigned { s.state.unknown } else { s.state.inferred }) {
      nodes.push(
        @svg.rect(
          x=c.x - c.w / 2,
          y=c.y - c.h / 2,
          width=c.w,
          height=c.h,
          stroke=edge,
          stroke_width=if s3 { 92 } else { 145 },
          fill=if elf { "none" } else if s.map { "#f3f6fa" } else { "#111d2d" },
          attrs=@svg.Attrs::build()
            .stroke_dasharray(if unassigned { "245 160" } else { "none" })
            .data_set("t1-pad", c.id)
            .data_set(
              "t1-info",
              c.id + " · " + c.title + " · placement guide",
            ),
        ),
      )
      let label = power_short(c.id)
      let size = (c.w * 14 / (label.length() * 10))
        .min(c.h * 2 / 3)
        .min(if s3 { 1090 } else { 2040 })
      if !s3 || c.id != "S3.MODULE" {
        let y = if c.w > 14000 && c.pins.length() > 40 {
          c.y - c.h / 2 - 1380
        } else if c.id is ("S3.J1" | "S3.J3") {
          c.y - c.h / 2 - 920
        } else {
          c.y
        }
        labels.push(
          @svg.svg_text(
            x=c.x,
            y=y + size / 3,
            text=label,
            fill=edge,
            stroke=paper,
            stroke_width=size / 5,
            style=["paint-order:stroke", "font-weight:650"],
            attrs=@svg.Attrs::build()
              .font_size(size.to_string())
              .text_anchor("middle")
              .data_set("t1-pad", c.id)
              .data_set("t1-info", c.id + " · " + c.title),
          ),
        )
      } else {
        labels.push(t1_plot_label(c.x, c.y - c.h / 3, "S3-N16R8", 1370, edge))
        labels.push(
          t1_plot_label(c.x, c.y - c.h / 3 + 1680, "Logical ports", 900, edge),
        )
      }
    }
    if face && unassigned && s.state.unknown && !body {
      nodes.push(
        @svg.circle(
          cx=c.x,
          cy=c.y,
          r=380,
          fill="none",
          stroke=unknown,
          stroke_width=100,
          attrs=@svg.Attrs::build().data_set("t1-pad", c.id),
        ),
      )
    }
    for a in c.pins {
      if !face && a.drill == 0 {
        continue
      }
      let selected = a.net == s.net && s.net != ""
      let no_net = a.net == ""
      let missing = no_net || (elf && !a.known)
      let show = if missing {
        s.state.unknown
      } else if a.known {
        s.state.verified
      } else {
        s.state.inferred
      }
      let ink = if missing {
        unknown
      } else if !a.known {
        guess
      } else {
        s.color(a.net, a.side)
      }
      let mark = if missing {
        "Unknown"
      } else if !a.known {
        if a.owner == "S3.MODULE" {
          "Inferred port"
        } else {
          "Inferred label"
        }
      } else if elf {
        "PCB pad"
      } else if s3 {
        "Photo label"
      } else {
        "Schematic pin"
      }
      let label = "\{a.key()} · \{t1_net_label(a.net)} · \{mark}"
      if show && (!elf || b.excerpt) {
        let shape : Array[@svg.Svg] = []
        if !a.known || missing {
          let r = (a.w.min(a.h) / 2).max(135)
          shape.push(
            @svg.path(
              d="M\{a.x-r} \{a.y}l\{r} -\{r} \{r} \{r} -\{r} \{r}Z",
              fill=paper,
              stroke=ink,
              stroke_width=(r / 3).max(50),
            ),
          )
        } else {
          shape.push(
            @svg.rect(
              x=a.x - a.w / 2,
              y=a.y - a.h / 2,
              width=a.w,
              height=a.h,
              rx=if a.round { a.w.min(a.h) / 2 } else { 0 },
              fill=ink,
            ),
          )
          if a.drill > 0 {
            shape.push(@svg.circle(cx=a.x, cy=a.y, r=a.drill / 2, fill=paper))
          }
        }
        nodes.push(
          @svg.g(
            attrs=@svg.Attrs::build()
              .data_set("t1-pad", a.key())
              .data_set("t1-info", label),
            shape,
          ),
        )
      }
      if show && selected {
        highlights.push(
          @svg.circle(
            cx=a.x,
            cy=a.y,
            r=a.w.max(a.h) / 2 + (if s3 { 200 } else { 300 }),
            fill="none",
            stroke=focus,
            stroke_width=if s3 { 110 } else { 168 },
            attrs=@svg.Attrs::build().pointer_events("none"),
          ),
        )
      }
      if show && s3 && a.owner != "S3.MODULE" {
        let left = a.owner == "S3.J1"
        let dir = if left { -1 } else { 1 }
        let name = power_short(a.net)
        let title = if left {
          name + "   " + a.pin
        } else {
          a.pin + "   " + name
        }
        let tint = if selected {
          focus
        } else if s.map {
          "#42536c"
        } else {
          "#d0dae9"
        }
        labels.push(
          @svg.path(
            d="M\{a.x+dir*1500} \{a.y}h\{dir*3550}",
            stroke=if selected || s.map { ink } else { "#4a6075" },
            stroke_width=if selected { 185 } else { 100 },
            attrs=@svg.Attrs::build().pointer_events("none"),
          ),
        )
        labels.push(
          @svg.svg_text(
            x=a.x + dir * 5900,
            y=a.y + 530,
            text=title,
            fill=tint,
            style=["white-space:pre"],
            attrs=@svg.Attrs::build()
              .font_size("1590")
              .font_weight(if selected { "750" } else { "500" })
              .text_anchor(if left { "end" } else { "start" })
              .data_set("t1-pad", a.key())
              .data_set("t1-info", label),
          ),
        )
      }
      if show && !s.map && opts.pins {
        let size = (a.w * 14 / (a.pin.length().max(1) * 10))
          .min(a.h * 2 / 3)
          .min(650)
        labels.push(
          t1_plot_label(
            a.x,
            a.y,
            a.pin,
            size,
            if a.known {
              "#fff"
            } else {
              guess
            },
          ),
        )
      }
    }
  }
  if s.terminal is Some(a) {
    for peer in s.guides() {
      nodes.push(
        @svg.path(
          class="sheet-guide",
          d="M\{a.x} \{a.y}L\{peer.x} \{peer.y}",
          fill="none",
          stroke=guess,
          stroke_width=if s3 { 108 } else { 285 },
          attrs=@svg.Attrs::build()
            .stroke_dasharray(if s3 { "455 305" } else { "1200 800" })
            .pointer_events("none"),
        ),
      )
    }
    if s.state.unknown &&
      (!elf || (b.excerpt && !s.counts.contains(s.net))) &&
      (s.layers.contains(a.side) || a.drill > 0) {
      let r = a.w.max(a.h) / 2 + (if s3 { 390 } else { 760 })
      highlights.push(
        @svg.circle(
          cx=a.x,
          cy=a.y,
          r~,
          fill="none",
          stroke=unknown,
          stroke_width=r / 7,
          attrs=@svg.Attrs::build()
            .stroke_dasharray("\{r/5} \{r/5}")
            .pointer_events("none"),
        ),
      )
    }
  }
  nodes.append(labels)
  nodes.append(highlights)
  let c = s.part
  let gap = if s3 { 240 } else { 460 }
  nodes.push(
    @svg.rect(
      id="t1-focus",
      x=c.x - c.w / 2 - gap,
      y=c.y - c.h / 2 - gap,
      width=c.w + 2 * gap,
      height=c.h + 2 * gap,
      stroke=focus,
      stroke_width=if s3 { 85 } else { 180 },
      fill="none",
      opacity=if s.layers.contains(c.side) { "1" } else { "0" },
      attrs=@svg.Attrs::build()
        .stroke_dasharray("460 260")
        .pointer_events("none"),
    ),
  )
}

///|
fn SheetScope::drawing(s : SheetScope) -> Html {
  let b = s.data
  if s.state.trace_view && b.family != "elf" {
    return s.photo_drawing()
  }
  let paper = if s.map { "#ffffff" } else { "#080b11" }
  let edge = if s.map { "#2d3d54" } else { t1_edge_ink }
  let text = if s.map { "#28394a" } else { "#f0f4ff" }
  let elf = b.family == "elf"
  let s3 = b.family == "s3"
  let margin = if s3 { 2900 } else if elf && s.map { 7100 } else { 4900 }
  let size = if s3 { 1300 } else { 2190 }
  let horizontal = if s3 {
    21000
  } else if b.family == "prx100" {
    10400
  } else {
    margin
  }
  let left = b.left - horizontal
  let top = b.top - margin
  let w = b.width + horizontal * 2
  let h = b.height + margin * 2
  let total = w + size * 33
  let nodes = [
    @svg.rect(
      x=left,
      y=top - 5 * size,
      width=total,
      height=h + 5 * size,
      fill=paper,
    ),
  ]
  if elf {
    s.copper(nodes)
    nodes.push(
      @svg.path(
        d=b.outline,
        transform="scale(1000)",
        fill="none",
        stroke=edge,
        attrs=@svg.Attrs::build().stroke_width("0.19"),
      ),
    )
    if s.map {
      for i in 0..<13 {
        let x = i * 10000
        nodes.push(
          @svg.path(
            d="M\{b.left+x} \{b.top+b.height}v860",
            stroke=edge,
            stroke_width=142,
          ),
        )
        nodes.push(
          t1_plot_label(
            b.left + x,
            b.top + b.height + 2500,
            (i * 10).to_string(),
            1790,
            text,
          ),
        )
        if x <= b.height {
          nodes.push(
            @svg.path(
              d="M\{b.left} \{b.top+x}h-860",
              stroke=edge,
              stroke_width=142,
            ),
          )
          nodes.push(
            t1_plot_label(
              b.left - 1700,
              b.top + x,
              (i * 10).to_string(),
              1790,
              text,
              anchor="end",
            ),
          )
        }
      }
      nodes.push(
        t1_plot_label(b.left - 3200, b.top + b.height + 2500, "mm", 1740, text),
      )
    }
  } else {
    nodes.push(
      @svg.rect(
        x=0,
        y=0,
        width=b.width,
        height=b.height,
        rx=if s3 { 1550 } else { 2250 },
        fill="none",
        stroke=edge,
        stroke_width=if s3 { 148 } else { 275 },
        attrs=@svg.Attrs::build().stroke_dasharray("1450 480"),
      ),
    )
  }
  s.endpoints(nodes)
  let key = [
    t1_plot_label(
      left + size,
      top - 3 * size,
      s.caption(),
      size * 6 / 5,
      text,
      anchor="start",
    ),
    t1_plot_label(
      left + size,
      top - size,
      s.data.basis(),
      size,
      text,
      anchor="start",
    ),
  ]
  let x = b.left + b.width + horizontal
  key.push(
    t1_plot_label(
      x,
      b.top,
      "Dashed links = inferred",
      size,
      text,
      anchor="start",
    ),
  )
  key.push(
    t1_plot_label(
      x,
      b.top + size * 2,
      "Dotted ring = route unknown",
      size,
      text,
      anchor="start",
    ),
  )
  if s.map {
    let names = if s.net != "" { [s.net] } else { [] }
    for n in s.names {
      if names.length() >= (b.height / size - 8) / 2 {
        break
      }
      if n != s.net {
        names.push(n)
      }
    }
    for i, n in names {
      let y = b.top + size * (5 + 2 * i)
      key.push(
        @svg.rect(
          x~,
          y=y - size / 3,
          width=size * 2,
          height=size * 2 / 3,
          fill=s.color(n, "F.Cu"),
        ),
      )
      key.push(
        t1_plot_label(
          x + size * 3,
          y,
          power_short(n),
          size.min(43 * size / n.length().max(1)),
          text,
          anchor="start",
        ),
      )
    }
    if names.length() < s.names.length() {
      key.push(
        t1_plot_label(
          x,
          b.top + b.height - size,
          "Full key in SVG metadata",
          size,
          text,
          anchor="start",
        ),
      )
    }
    let palette : Map[String, String] = Map([])
    for n in s.names {
      palette[n] = s.color(n, "F.Cu")
    }
    let metadata : Json = {
      "scope": b.basis(),
      "net_colors": palette,
      "selection": s.net,
    }
    key.push(
      @svg.node("metadata", @svg.Attrs::build().id("net-key"), [
        @svg.text(metadata.stringify()),
      ]),
    )
  } else {
    let items = if elf {
      ["Red · front", "Blue · back", "Gold · estimated body"]
    } else {
      ["Estimated package outlines", "Physical copper unknown"]
    }
    for i, item in items {
      key.push(
        t1_plot_label(
          x,
          b.top + size * (6 + 2 * i),
          item,
          size,
          text,
          anchor="start",
        ),
      )
    }
  }
  nodes.push(@svg.g(id="t1-print-key", style=["display:none"], key))
  let name = if s.map { "nets" } else { "layout" }
  @svg.svg(
    id="t1-plot-svg",
    xmlns="http://www.w3.org/2000/svg",
    view_box="\{left} \{top} \{w} \{h}",
    attrs=@svg.Attrs::build()
      .font_family("ui-monospace,monospace")
      .data_set(
        "t1-file",
        b.family +
        "-" +
        name +
        (if elf { "-" + s.layers.join("-") } else { "-reconstructed" }),
      )
      .data_set("t1-print", "\{left} \{top-size*5} \{total} \{h+size*5}"),
    nodes,
  )
}
