///|
/// Oblique projection at the same XY datum as the copper and KiCad files.
/// Height is an allocation for reading the assembly, not collision evidence.
fn t1_assembly(d : T1Layout, m : T1Desk, p : @t1.Part) -> Html {
  let nodes : Array[@svg.Svg] = []
  fn point(x : Int32, y : Int32, z : Int32) -> (Int32, Int32) {
    let u = if m.rear { d.width() - x } else { x }
    (u + (d.height() - y) / 5, y * 4 / 5 + u / 10 - z * 3 / 5)
  }
  fn face(corners : Array[(Int32, Int32)], color : String) -> @svg.Svg {
    @svg.path(d=pp_line(corners) + "Z", fill=color)
  }
  fn body(
    x : Int32,
    y : Int32,
    w : Int32,
    h : Int32,
    z : Int32,
    t : Int32,
    c : String,
  ) -> Array[@svg.Svg] {
    let half = if m.rear { -w / 2 } else { w / 2 }
    let a = x - half
    let b = x + half
    let u = y - h / 2
    let v = y + h / 2
    [
      face(
        [point(b, u, z), point(b, v, z), point(b, v, t), point(b, u, t)],
        "#132e39",
      ),
      face(
        [point(a, v, z), point(b, v, z), point(b, v, t), point(a, v, t)],
        "#0e222a",
      ),
      face([point(a, u, t), point(b, u, t), point(b, v, t), point(a, v, t)], c),
    ]
  }
  fn label(
    x : Int32,
    y : Int32,
    z : Int32,
    s : String,
    size : Int32,
    color : String,
  ) -> @svg.Svg {
    let (a, b) = point(x, y, z)
    @svg.svg_text(
      x=a,
      y=b + size / 3,
      text=s,
      fill=color,
      attrs=@svg.Attrs::build()
        .font_size(size.to_string())
        .text_anchor("middle"),
    )
  }
  nodes.append(
    body(
      d.width() / 2,
      d.height() / 2,
      d.width(),
      d.height(),
      -1800,
      0,
      "#13615d",
    ),
  )
  for path in d.traces {
    if path.layer == (if m.rear { "B.Cu" } else { "F.Cu" }) {
      nodes.push(
        @svg.path(
          d=pp_line([point(path.x, path.y, 0), point(path.u, path.v, 0)]),
          stroke=if path.net == m.net { "#ffcf79" } else { "#22726b" },
          stroke_width=path.width + 80,
        ),
      )
    }
  }
  let ordered = d.parts.copy()
  ordered.sort_by((a, b) => compare(a.y + a.h / 2, b.y + b.h / 2))
  for c in ordered {
    if @opt.rear(c) != m.rear && c.footprint != "NPTH" {
      if m.rear {
        for a in c.pads {
          if a.drill > 0 {
            let (x, y) = point(a.x, a.y, 0)
            nodes.push(
              @svg.circle(
                cx=x,
                cy=y,
                r=a.w / 2,
                fill="#d6b270",
                stroke="#243634",
                stroke_width=120,
              ),
            )
          }
        }
      }
      continue
    }
    let selected = c.id == m.selection
    let active = m.net != "" && c.pads.any(a => a.net == m.net)
    let fill = if selected {
      "#ef9f46"
    } else if c.fit == "DNP" {
      "#4b7c75"
    } else if c.footprint == "Test" {
      "#d8bb70"
    } else if c.id.has_prefix("J") {
      "#d1dee0"
    } else if c.id.has_prefix("M") {
      "#264b68"
    } else if c.id.has_prefix("C") {
      "#b1956f"
    } else {
      "#28363b"
    }
    let group = body(c.x, c.y, c.w, c.h, 0, c.height, fill)
    if c.id == "MK1" {
      group.push(label(c.x, c.y, c.height, "MIC", 1500, "white"))
    } else if c.id.has_prefix("M") {
      group.append(
        body(c.x, c.y, 9800, 9800, c.height, c.height + 1100, "#192930"),
      )
      group.push(label(c.x, c.y, c.height + 1200, c.id, 3000, "white"))
      if c.h > 30000 {
        group.push(label(c.x, c.y + 11500, c.height, c.value, 2600, "white"))
        group.append(
          body(
            c.x,
            c.y - c.h / 2 + 3000,
            8000,
            6000,
            c.height,
            c.height + 2400,
            "#a2bbc1",
          ),
        )
      }
    } else if ["U20", "U21", "U22", "U23"].contains(c.id) {
      group.push(label(c.x, c.y, c.height, c.id, 1900, "white"))
      group.push(
        label(
          c.x,
          c.y + 1900,
          c.height,
          if c.id == "U22" {
            "ARTIX-7"
          } else if c.id == "U23" {
            "S3"
          } else {
            "G474"
          },
          1300,
          "#bad9ed",
        ),
      )
    } else if c.id.has_prefix("J") ||
      c.footprint == "SIP3" ||
      c.footprint == "SOIC8" {
      group.push(
        label(
          c.x,
          c.y,
          c.height,
          if t1_io_rev(m.rev) {
            r_port_label(c.id)
          } else {
            c.id
          },
          if c.w > 8000 {
            2700
          } else {
            1650
          },
          if c.id.has_prefix("J") || selected {
            "#142532"
          } else {
            "white"
          },
        ),
      )
    } else if c.footprint == "NPTH" {
      let (x, y) = point(c.x, c.y, 0)
      group.push(
        @svg.circle(
          cx=x,
          cy=y,
          r=c.pads[0].drill / 2,
          fill="#0a1b29",
          stroke="#76ada2",
          stroke_width=550,
        ),
      )
    }
    if c.id.has_prefix("M") || c.id.has_prefix("P") {
      for a in c.pads {
        let (x, y) = point(a.x, a.y, c.height)
        group.push(
          @svg.circle(
            cx=x,
            cy=y,
            r=if c.id.has_prefix("M") { 550 } else { 160 },
            fill=if a.net == m.net { "#fff0bd" } else { "#b4a376" },
          ),
        )
      }
    }
    if selected || active {
      let w = c.w / 2 + 500
      let h = c.h / 2 + 500
      group.push(
        @svg.path(
          d=pp_line([
              point(c.x - w, c.y - h, c.height),
              point(c.x + w, c.y - h, c.height),
              point(c.x + w, c.y + h, c.height),
              point(c.x - w, c.y + h, c.height),
            ]) +
            "Z",
          fill="none",
          stroke=if selected { "#fff2af" } else { "#65f5d5" },
          stroke_width=if selected { 660 } else { 300 },
        ),
      )
    }
    nodes.push(
      @svg.g(
        class="t1-device",
        attrs=@svg.Attrs::build().data_set("t1-part", c.id),
        group,
      ),
    )
  }
  if !m.lifted && !m.rear {
    let card = body(36500, 63000, 50000, 68000, 1500, 3100, "#254761")
    card.append(body(36500, 59500, 23000, 23000, 3100, 5000, "#192b3c"))
    card.push(label(36500, 59500, 5100, "RK3588", 3800, "#e5edf8"))
    card.push(label(36500, 78000, 3100, "FET3588-C", 4850, "white"))
    card.push(label(36500, 85300, 3100, "SOM boundary", 3050, "#a8cbd5"))
    for hole in d.parts {
      if hole.footprint == "NPTH" && hole.value == "M2" {
        let (hx, hy) = point(hole.x, hole.y, 3100)
        card.push(
          @svg.circle(
            cx=hx,
            cy=hy,
            r=1100,
            fill="#091b23",
            stroke="#d8bb70",
            stroke_width=510,
          ),
        )
      }
    }
    nodes.push(
      @svg.g(
        class="t1-device",
        attrs=@svg.Attrs::build().data_set("t1-part", "P3"),
        card,
      ),
    )
  }
  nodes.push(
    label(
      if t1_onboard(m.rev) {
        15500
      } else {
        33000
      },
      if t1_onboard(m.rev) {
        25200
      } else {
        d.height() - 6500
      },
      0,
      "T1   /   REV " + m.rev,
      3000,
      "#c0e4d8",
    ),
  )
  let (x, y) = point(p.x, p.y, p.height)
  let box = if m.zoomed {
    "\{x-36500} \{y-30000} 73000 60000"
  } else {
    "-4000 -6700 \{d.width()+d.height()/5+8000} \{d.height()*4/5+d.width()/10+15000}"
  }
  @svg.svg(view_box=box, class="t1-drawing", nodes)
}

///|
fn t1_copper(d : T1Layout, m : T1Desk, p : @t1.Part) -> Html {
  let nodes : Array[@svg.Svg] = [
    @svg.rect(
      x=0,
      y=0,
      width=d.width(),
      height=d.height(),
      fill="#122c3c",
      stroke="#749aa8",
      stroke_width=250,
    ),
  ]
  if m.fills is Some(fills) {
    for z in fills {
      if z.layer == m.layer {
        nodes.push(
          @svg.path(
            d=z.d,
            attrs=@svg.Attrs::build().fill_rule("evenodd"),
            fill=if z.net == m.net {
              "#986f30"
            } else if z.net == "GND" {
              "#265761"
            } else if z.net == "CTRL12" || z.net == "RT5" {
              "#395071"
            } else {
              "#266362"
            },
          ),
        )
      }
    }
  }
  for selected in [false, true] {
    for t in d.traces {
      if (t.net == m.net) != selected ||
        (t.layer != "via" && m.layer != "All" && t.layer != m.layer) {
        continue
      }
      let c = if selected {
        "#ffcf60"
      } else if t.layer == "B.Cu" {
        "#708abd"
      } else {
        "#46a497"
      }
      if t.layer == "via" {
        nodes.push(
          @svg.circle(
            cx=t.x,
            cy=t.y,
            r=t.width / 2,
            fill=c,
            stroke="#233341",
            stroke_width=60,
          ),
        )
      } else {
        nodes.push(
          @svg.path(
            d="M\{t.x} \{t.y}L\{t.u} \{t.v}",
            stroke=c,
            stroke_width=t.width + (if selected && !m.zoomed { 390 } else { 0 }),
            attrs=@svg.Attrs::build().stroke_linecap("round"),
          ),
        )
      }
    }
  }
  for c in d.parts {
    let lands : Array[@svg.Svg] = []
    for a in c.pads {
      if a.drill == 0 && m.layer != "All" && m.layer != t1_face(c) {
        continue
      }
      let on = a.net != "" && a.net == m.net
      lands.push(
        @svg.rect(
          x=a.x - a.w / 2,
          y=a.y - a.h / 2,
          width=a.w,
          height=a.h,
          rx=if a.drill > 0 && a != c.pads[0] { a.w / 2 } else { 0 },
          fill=if on { "#ffcb5c" } else { "#97acb4" },
        ),
      )
      if a.drill > 0 {
        lands.push(@svg.circle(cx=a.x, cy=a.y, r=a.drill / 2, fill="#091d2a"))
      }
    }
    if c.id == p.id {
      lands.push(
        @svg.rect(
          x=c.x - c.w / 2 - 500,
          y=c.y - c.h / 2 - 500,
          width=c.w + 1000,
          height=c.h + 1000,
          fill="none",
          stroke="#fcfbeb",
          stroke_width=if m.zoomed { 80 } else { 330 },
        ),
      )
    }
    nodes.push(
      @svg.g(
        class="t1-device",
        attrs=@svg.Attrs::build().data_set("t1-part", c.id),
        lands,
      ),
    )
  }
  let w = (p.h.max(p.w) + 5000).max(14000)
  let box = if m.zoomed {
    "\{p.x-w*2/3} \{p.y-w/2} \{w*4/3} \{w}"
  } else {
    "-3000 -3000 \{d.width()+6000} \{d.height()+6000}"
  }
  @svg.svg(view_box=box, class="t1-drawing", nodes)
}
