///|
fn power_um(point : Json, axis : String) -> Int32 {
  (pn(point, axis) * 1000).round().to_int()
}

///|
/// Same KiCad datum as carrier_xy. Rotate the front to the catalog view.
/// Layer filters never change the across-stack continuity result.
fn power_copper(emit : @rabbita.Emit[PcbMsg], s : PowerStudy) -> Html {
  let objects : Array[@svg.Svg] = [
    @svg.path(
      d=ps(s.copper, "pad_centres"),
      stroke="#415d75",
      stroke_width=340,
      fill="none",
      attrs=@svg.Attrs::build().stroke_linecap("round"),
    ),
    @svg.path(
      d=ps(s.copper, "outline"),
      stroke="#68839b",
      fill="none",
      attrs=@svg.Attrs::build().transform("scale(1000)").stroke_width("0.2"),
    ),
  ]
  let mut count = 0
  let projection = s.project &&
    (s.layer == "All" || s.layer == ps(s.plane(), "layer"))
  if projection {
    for plane in s.plane_regions() {
      objects.push(
        @svg.path(
          d=ps(plane, "d"),
          fill="#2a928a",
          attrs=@svg.Attrs::build().fill_rule("evenodd").opacity("0.36"),
        ),
      )
      count += 1
    }
  }
  if s.scan && s.leg != "Return" {
    for t in s.rail_tracks() {
      if s.layer != "All" && s.layer != ps(t, "layer") {
        continue
      }
      let x = power_um(t, "x")
      let y = power_um(t, "y")
      let u = power_um(t, "u")
      let v = power_um(t, "v")
      objects.push(
        @svg.path(
          d="M\{x} \{y} L\{u} \{v}",
          stroke="#eabf73",
          stroke_width=power_um(t, "width"),
          attrs=@svg.Attrs::build().stroke_linecap("round").opacity("0.7"),
        ),
      )
      count += 1
    }
  }
  for returning in [true, false] {
    if (returning && s.leg == "Supply") || (!returning && s.leg == "Return") {
      continue
    }
    for r in s.regions(returning) {
      if returning &&
        projection &&
        ps(r, "layer") == ps(s.plane(), "layer") &&
        ps(r, "kind") == "filled_polygon" {
        continue
      }
      if s.layer != "All" && ps(r, "layer") != s.layer {
        continue
      }
      count += 1
      let fill = if returning { "#43d9d0" } else { "#ffb64a" }
      objects.push(
        @svg.g([
          @svg.node("title", @svg.Attrs::build(), [
            @svg.text(
              ps(r, "layer") + " · " + ps(r, "kind") + " · L" + ps(r, "line"),
            ),
          ]),
          @svg.path(
            d=ps(r, "d"),
            fill~,
            attrs=@svg.Attrs::build()
              .fill_rule("evenodd")
              .opacity(
                if ps(r, "kind") == "filled_polygon" {
                  "0.32"
                } else {
                  "0.95"
                },
              ),
          ),
        ]),
      )
    }
  }
  let a = s.pad(ps(s.site, "a"))
  let b = s.pad(ps(s.site, "b"))
  let x = power_um(a, "x")
  let y = power_um(a, "y")
  let u = power_um(b, "x")
  let v = power_um(b, "y")
  let w = (x - u).abs().max(6200) + 4500
  let h = (y - v).abs().max(3800) + 4000
  let view = if s.detail {
    "\{(-x-u-w)/2} \{(-y-v-h)/2} \{w} \{h}"
  } else {
    "-212000 -146000 127000 82000"
  }
  let marks : Array[@svg.Svg] = []
  if s.project {
    for gap in (if s.leg == "Return" { [] } else { s.gaps() }) {
      let x1 = -power_um(gap, "x")
      let y1 = -power_um(gap, "y")
      let x2 = -power_um(gap, "u")
      let y2 = -power_um(gap, "v")
      marks.push(
        @svg.path(
          d="M\{x1} \{y1} L\{x2} \{y2}",
          stroke="#ff5899",
          stroke_width=if s.detail { 125 } else { 700 },
          attrs=@svg.Attrs::build().stroke_linecap("round"),
        ),
      )
    }
    if projection {
      for (_, p) in s.barrels() {
        marks.push(
          @svg.circle(
            cx=-power_um(p, "x"),
            cy=-power_um(p, "y"),
            r=if s.detail { 180 } else { 680 },
            stroke="#7aaaff",
            stroke_width=if s.detail { 65 } else { 230 },
            fill="none",
          ),
        )
      }
    }
  }
  for site in s.sites() {
    if ps(site, "cap") == "" ||
      pg(site, "dnp") == Json::boolean(true) ||
      site == s.site {
      continue
    }
    let key = ps(site, "a")
    let pad = s.pad(key)
    let cx = -power_um(pad, "x")
    let cy = -power_um(pad, "y")
    marks.push(
      @svg.g(attrs=@svg.Attrs::build().data_set("power-site", key), [
        @svg.node("title", @svg.Attrs::build(), [
          @svg.text(key + " · " + ps(site, "value")),
        ]),
        @svg.circle(
          cx~,
          cy~,
          r=if s.detail { 150 } else { 540 },
          fill="#f8f4d8",
          stroke="#182433",
          stroke_width=80,
        ),
      ]),
    )
  }
  for (field, color) in [("source", "#ffb64a"), ("ground", "#43d9d0")] {
    let pad = s.pad(s.loop_source(field == "ground"))
    let px = -power_um(pad, "x")
    let py = -power_um(pad, "y")
    let size = if s.detail { 360 } else { 1400 }
    marks.push(
      @svg.rect(
        x=px - size / 2,
        y=py - size / 2,
        width=size,
        height=size,
        fill="none",
        stroke=color,
        stroke_width=size / 6,
      ),
    )
  }
  for (key, positive) in [(ps(s.site, "a"), true), (ps(s.site, "b"), false)] {
    let pad = s.pad(key)
    let px = -power_um(pad, "x")
    let py = -power_um(pad, "y")
    let radius = if s.detail { 300 } else { 1080 }
    let tint = if positive { "#ffb64a" } else { "#43d9d0" }
    marks.push(
      @svg.g([
        @svg.circle(
          cx=px,
          cy=py,
          r=radius,
          stroke=tint,
          stroke_width=radius / 4,
          fill="none",
        ),
        @svg.circle(cx=px, cy=py, r=radius / 4, fill=tint),
      ]),
    )
  }
  let layers = ["All"] +
    pa(pg(s.copper, "layers")).filter_map(layer => {
      if layer is String(n) {
        Some(n)
      } else {
        None
      }
    })
  section(class="ep-map", [
    input(id="ep-pick", hidden=true, on_input=v => emit(Field("power", v))),
    div(
      class="ep-bar",
      [
        select(
          attrs=attrs([("aria-label", "Power copper layer")]),
          on_change=emit.map(v => Field("power", v)),
          layers.map(k => {
            option(
              value=k,
              selected=s.layer == k,
              if k == "All" {
                "All layers"
              } else {
                k
              },
            )
          }),
        ),
        ..["Loop", "Supply", "Return"].map(k => {
          power_btn(emit, k, k, selected=s.leg == k)
        }),
        power_btn(emit, "rail-scan", "Rail scan", selected=s.scan),
        desk_btn(
          emit,
          Field("power", "detail"),
          if s.detail {
            "Fit board"
          } else {
            "Probe detail"
          },
          "fit",
        ),
      ],
    ),
    div(class="ep-drawing", [
      @svg.svg(
        view_box=view,
        [
          @svg.node("title", @svg.Attrs::build(), [
            @svg.text("ELF power copper and probe locations"),
          ]),
          @svg.g(attrs=@svg.Attrs::build().transform("rotate(180)"), objects),
          ..marks,
        ],
      ),
      if count == 0 {
        span(
          class="ep-empty",
          "No path regions on this layer. Rings mark projected probes.",
        )
      } else {
        span("")
      },
    ]),
    div(class="ep-legend", [
      strong("+  " + ps(s.site, "a")),
      strong("GND  " + ps(s.site, "b")),
      span(
        if s.project {
          "Pink · outside In1 GND   Blue · GND barrel"
        } else if s.bypass != "" {
          "□ " + s.bypass + " · ○ Probes"
        } else {
          "□ Source pair · ○ Probes · ● Other capacitors"
        },
      ),
      span(
        if s.scan {
          "All straight tracks · " + ps(s.rail, "net")
        } else {
          "Front projection · " + count.to_string() + " regions"
        },
      ),
    ]),
  ])
}

///|
fn PowerStudy::overlay(s : PowerStudy) -> Json {
  if !s.active {
    return @json.null
  }
  if ps(s.rail, "family") != "" {
    return {
      "catalog": true,
      "a": ps(s.site, "a"),
      "b": ps(s.site, "b"),
      "source": if s.verified_only && ps(s.rail, "family") == "s3" {
        ""
      } else {
        ps(s.rail, "source")
      },
      "ground": ps(s.rail, "ground"),
      "caps": s
      .sites()
      .filter(p => ps(p, "cap") != "" && !power_excluded(p))
      .map(p => ps(p, "a")),
    }
  }
  // Planes are shown in full in Copper. In the model show real outlines
  // of tracks, vias and lands only. Never bridge a plane with a jumper.
  fn contours(back : Bool) -> Array[Json] {
    s.regions(back).filter(p => ps(p, "kind") != "filled_polygon")
  }
  {
    "supply": contours(false),
    "return": contours(true),
    "local": if s.bypass != "" {
      [s.loop_source(false), s.loop_source(true)]
    } else {
      []
    },
    "gaps": if s.project {
      { ..s, layer: "All", scan: false, }.gaps()
    } else {
      []
    },
    "barrels": if s.project {
      s.barrels().map(p => p.1)
    } else {
      []
    },
    "a": ps(s.site, "a"),
    "b": ps(s.site, "b"),
  }
}
