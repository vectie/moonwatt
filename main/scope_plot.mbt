///|
struct FrameStats {
  low : Double
  high : Double
  mean : Double
}

///|
fn scope_stats(ys : Array[Double], a : Int32, b : Int32) -> FrameStats {
  let mut low = ys[a]
  let mut high = low
  let mut sum = 0.0
  for i = a; i <= b; i = i + 1 {
    low = low.min(ys[i])
    high = high.max(ys[i])
    sum += ys[i]
  }
  { low, high, mean: sum / (b - a + 1).to_double(), }
}

///|
/// Retain extrema in time order within each horizontal pixel bucket.
/// Statistics, the cursor and the CSV always use the original samples.
fn scope_vertices(ys : Array[Double], a : Int32, b : Int32) -> Array[Int32] {
  let result : Array[Int32] = [a]
  let stride = ((b - a) / 1000).max(1)
  for i = a + 1; i < b; i = i + stride {
    let mut lo = i
    let mut hi = i
    for j = i + 1; j < (i + stride).min(b); j = j + 1 {
      if ys[j] < ys[lo] {
        lo = j
      }
      if ys[j] > ys[hi] {
        hi = j
      }
    }
    result.push(lo.min(hi))
    if lo != hi {
      result.push(lo.max(hi))
    }
  }
  result.push(b)
  result
}

///|
fn scope_text(x : Double) -> String {
  ((x * 10000).round() / 10000).to_string()
}

///|
fn scope_channel(
  emit : @rabbita.Emit[PcbMsg],
  lab : ScopeDesk,
  trace : @power.Capture,
  first : Bool,
  a : Int32,
  b : Int32,
) -> Html {
  let name = if first { lab.first } else { lab.second }
  let ch = if first { "CH1" } else { "CH2" }
  let key = if first { "first" } else { "second" }
  let unit = scope_unit(name)
  let tint = if first { "#ffbf4d" } else { "#4be1d1" }
  let ys = trace.signals[name]
  let stats = scope_stats(ys, a, b)
  let held = lab.held.map(t => t.signals[name])
  let other = held.map(data => scope_stats(data, a, b)).unwrap_or(stats)
  let mut top = stats.high.max(other.high)
  let mut bottom = stats.low.min(other.low)
  let observed = lab.observed(name)
  if observed is Some((offset, samples)) {
    let lo = (a - offset).max(0)
    let hi = (b - offset).min(samples.length() - 1)
    if hi >= lo {
      let limits = scope_stats(samples, lo, hi)
      top = top.max(limits.high)
      bottom = bottom.min(limits.low)
    }
  }
  let window = lab.mode == "fp10" &&
    (lab.title == "Rev O" || lab.title == "Rev P" || lab.title == "Rev Q") &&
    name == "U22 FP10"
  if window {
    top = top.max(1.05)
    bottom = bottom.min(0.98)
  }
  let mid = (top + bottom) * 0.5
  let half = ((top - bottom) * 0.58).max(0.0005)
  fn x(i : Int32) -> Int32 {
    (i - a) * 1200 / (b - a)
  }
  fn y(v : Double) -> Int32 {
    (120.0 - (v - mid) * 120 / half).round().to_int()
  }
  fn line(data : Array[Double]) -> String {
    let path = StringBuilder()
    path.write_string("M")
    for i in scope_vertices(data, a, b) {
      path.write_string("\{x(i)} \{y(data[i])} ")
    }
    path.to_string()
  }
  let objects : Array[@svg.Svg] = []
  if window {
    for level in [0.98, 1.05] {
      objects.push(
        @svg.path(
          d="M0 \{y(level)}h1200",
          stroke="#ff90c3",
          stroke_width=2,
          attrs=@svg.Attrs::build().stroke_dasharray("6 6"),
        ),
      )
    }
  }
  for edge in [trace.start, trace.stop] {
    let tick = (edge * trace.rate.to_double()).round().to_int()
    if tick >= a && tick <= b {
      objects.push(
        @svg.path(
          d="M\{x(tick)} 0v240",
          stroke="#91a9c0",
          stroke_width=2,
          attrs=@svg.Attrs::build().stroke_dasharray("5 6"),
        ),
      )
    }
  }
  if held is Some(data) {
    objects.push(
      @svg.path(
        d=line(data),
        stroke="#b0bccc",
        stroke_width=2,
        fill="none",
        attrs=@svg.Attrs::build().stroke_dasharray("7 5"),
      ),
    )
  }
  objects.push(@svg.path(d=line(ys), stroke=tint, stroke_width=2, fill="none"))
  let mut csv_value = ""
  if observed is Some((offset, samples)) {
    let lo = (a - offset).max(0)
    let hi = (b - offset).min(samples.length() - 1)
    if hi > lo {
      let path = StringBuilder()
      path.write_string("M")
      for k in scope_vertices(samples, lo, hi) {
        path.write_string("\{x(k+offset)} \{y(samples[k])} ")
      }
      objects.push(
        @svg.path(
          d=path.to_string(),
          stroke="#ff90c3",
          fill="none",
          stroke_width=2,
          attrs=@svg.Attrs::build().stroke_dasharray("3 3"),
        ),
      )
    }
    let index = lab.cursor - offset
    if index >= 0 && index < samples.length() {
      let value = samples[index]
      csv_value = "CSV \{scope_text(value)} \{unit} · Δ \{scope_text(value-ys[lab.cursor])}"
      objects.push(
        @svg.circle(
          cx=x(lab.cursor),
          cy=y(value),
          r=5,
          fill="#ff90c3",
          stroke="#101d29",
          stroke_width=2,
        ),
      )
    } else {
      csv_value = "Outside CSV"
    }
  }
  objects.push(
    @svg.path(d="M\{x(lab.cursor)} 0v240", stroke="#f1f7ff", stroke_width=2),
  )
  objects.push(
    @svg.circle(
      cx=x(lab.cursor),
      cy=y(ys[lab.cursor]),
      r=5,
      fill=tint,
      stroke="#101d29",
      stroke_width=2,
    ),
  )
  let pp = stats.high - stats.low
  let delta = if pp < 1 {
    "\{scope_text(pp*1000)} m\{unit}"
  } else {
    "\{scope_text(pp)} \{unit}"
  }
  let readout = if held is Some(data) {
    (if lab.mode == "fp10" {
      if lab.title == "Rev Q" {
        "Q − P "
      } else if lab.title == "Rev P" {
        "P − O "
      } else if lab.title == "Rev O" {
        "O − N "
      } else if lab.title == "Rev N" {
        "N − M "
      } else if lab.title == "Rev M" {
        "M − L "
      } else {
        "L − K "
      }
    } else {
      "Held Δ "
    }) +
    "\{scope_text(ys[lab.cursor]-data[lab.cursor])} \{unit}"
  } else {
    ""
  }
  div(class=if first { "sc-ch sc-one" } else { "sc-ch sc-two" }, [
    div(class="sc-legend", [
      strong(ch),
      scope_pick(
        emit,
        key,
        ch + " signal",
        name,
        trace.signals
        .keys()
        .to_array()
        .map(n => (n, n + " · " + scope_unit(n))),
      ),
      strong("\{scope_text(ys[lab.cursor])} \{unit}"),
      if csv_value != "" {
        span(class="sc-csv", csv_value)
      } else {
        span("")
      },
      span(readout),
    ]),
    div(class="sc-graph", [
      div(class="sc-scale", [
        span(scope_text(mid + half)),
        span(scope_text(mid)),
        span(scope_text(mid - half)),
      ]),
      div(class="sc-grid", [
        @svg.svg(
          view_box="0 0 1200 240",
          attrs=@svg.Attrs::build().preserve_aspect_ratio("none"),
          objects,
        ),
      ]),
    ]),
    div(class="sc-stats", [
      span("Min \{scope_text(stats.low)}"),
      span("Max \{scope_text(stats.high)}"),
      span("Mean \{scope_text(stats.mean)}"),
      span("Pk–pk " + delta),
    ]),
  ])
}

///|
fn scope_screen(
  emit : @rabbita.Emit[PcbMsg],
  lab : ScopeDesk,
  trace : @power.Capture,
) -> Html {
  let rate = trace.rate
  let last = trace.signals[lab.first].length() - 1
  let width = lab.span * rate
  let a = (lab.cursor - width / 2).clamp(min=0, max=last - width)
  let b = a + width
  fn time(t : Int32) -> String {
    scope_text(t.to_double() / rate.to_double())
  }
  fn edge(t : Double, title : String) -> Html {
    button(
      class="sc-edge",
      on_click=emit(
        Field(
          "scope-cursor",
          (t * rate.to_double()).round().to_int().to_string(),
        ),
      ),
      title + " " + t.to_string() + " µs",
    )
  }
  div(class="sc-screen", [
    div(class="sc-time", [
      scope_pick(
        emit,
        "span",
        "Time window",
        lab.span.to_string(),
        [
          ..if lab.mode == "fp10" {
            [("36", "36 µs · full")]
          } else {
            [("180", "180 µs · full"), ("60", "60 µs")]
          },
          ("12", "12 µs"),
          ("3", "3 µs"),
          ..if lab.mode == "fp10" {
            [("1", "1 µs")]
          } else {
            []
          },
        ],
      ),
      edge(trace.start, "Start"),
      edge(trace.stop, "End"),
      if lab.bench.window is Some(w) && !w.voltage.is_empty() {
        span(class="sc-csv", "Dotted · " + lab.bench.get("origin") + " CSV")
      } else {
        span("")
      },
      span(
        if lab.mode == "fp10" {
          if lab.title == "Rev Q" {
            "Solid Q · dashed P"
          } else if lab.title == "Rev P" {
            "Solid P · dashed O"
          } else if lab.title == "Rev O" {
            "Solid O · dashed N"
          } else if lab.title == "Rev N" {
            "Solid N · dashed M"
          } else if lab.title == "Rev M" {
            "Solid M · dashed L"
          } else {
            "Solid L · dashed K"
          }
        } else if lab.held is Some(_) {
          "Dashed · held run"
        } else {
          "Auto scale"
        },
      ),
    ]),
    scope_channel(emit, lab, trace, true, a, b),
    scope_channel(emit, lab, trace, false, a, b),
    div(
      class="sc-axis",
      Array::makei(5, i => span(time(a + i * width / 4) + " µs")),
    ),
    div(class="sc-slider", [
      code("t  " + time(lab.cursor) + " µs"),
      input(
        input_type=Range,
        min=0,
        max=last,
        value=lab.cursor.to_string(),
        attrs=attrs([("aria-label", "Time cursor")]),
        on_input=emit.map(v => Field("scope-cursor", v)),
      ),
    ]),
  ])
}
