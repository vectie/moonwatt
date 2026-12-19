///|
/// Keep rapid pointer movements and zoom out of the board render loop.
fn t1_plot_zoom(svg : V, tool : String, event : V) -> Unit {
  let box = by_id("t1-pan")
  let rect = c(box, "getBoundingClientRect", [])
  let w = n(box, "clientWidth")
  let h = n(box, "clientHeight")
  let old = n(svg, "clientWidth") / w
  let mut scale = old
  let mut x = w / 2
  let mut y = h / 2
  let mut sx = n(box, "scrollLeft") + x
  let mut sy = n(box, "scrollTop") + y
  match tool {
    "fit" => scale = 1
    "find" | "escape" | "return-0" | "return-1" => {
      let target = by_id(
        if tool == "find" || tool == "escape" {
          "t1-focus"
        } else {
          "t1-" + tool
        },
      )
      if !present(target) {
        return
      }
      let r = c(target, "getBoundingClientRect", [])
      sx += n(r, "left") + n(r, "width") / 2 - n(rect, "left") - x
      sy += n(r, "top") + n(r, "height") / 2 - n(rect, "top") - y
      scale = old * 0.62 * (w / n(r, "width")).min(h / n(r, "height"))
    }
    "wheel" => {
      x = n(event, "clientX") - n(rect, "left")
      y = n(event, "clientY") - n(rect, "top")
      sx = n(box, "scrollLeft") + x
      sy = n(box, "scrollTop") + y
      scale = old * (if n(event, "deltaY") < 0 { 1.2 } else { 1.0 / 1.2 })
    }
    "in" => scale = old * 2
    "out" => scale = old / 2
    _ => return
  }
  scale = scale.max(1).min(if tool == "escape" { 24 } else { 48 })
  put(@host.p(svg, "style"), "width", "\{scale*100}%")
  put(@host.p(svg, "style"), "height", "\{scale*100}%")
  run(@host.p(svg, "style"), "setProperty", [
    v("--hairline"),
    v("\{420.0/scale}px"),
  ])
  put(box, "scrollLeft", sx * scale / old - x)
  put(box, "scrollTop", sy * scale / old - y)
}

///|
fn t1_plot_save(svg : V) -> Unit {
  let drawing = c(svg, "cloneNode", [v(true)])
  let data = @host.p(svg, "dataset")
  attr(drawing, "viewBox", s(data, "t1Print"))
  run(drawing, "removeAttribute", [v("style")])
  for
    marker in items(
      c(drawing, "querySelectorAll", [
        v(".t1-halo,#t1-focus,#sheet-local-photo"),
      ]),
    ) {
    run(marker, "remove", [])
  }
  attr(query(drawing, "#t1-print-key"), "style", "display:inline")
  let xml = c(construct("XMLSerializer", []), "serializeToString", [drawing])
  pcb_download(s(data, "t1File") + ".svg", xml.to_string(), "image/svg+xml")
}

///|
fn bind_t1_plot(doc : V) -> Unit {
  let mut drag : (Double, Double, Double, Double)? = None
  let mut moved = false
  on(doc, "pointerdown", e => {
    moved = false
    let box = closest(@host.p(e, "target"), "#t1-pan")
    if present(box) && int(e, "button") == 0 && s(e, "pointerType") == "mouse" {
      drag = Some(
        (
          n(e, "clientX"),
          n(e, "clientY"),
          n(box, "scrollLeft"),
          n(box, "scrollTop"),
        ),
      )
    }
  })
  on(doc, "pointerup", _ => drag = None)
  on(doc, "pointercancel", _ => drag = None)
  on(doc, "pointermove", e => {
    let target = @host.p(e, "target")
    if drag is Some((x, y, left, top)) {
      let dx = n(e, "clientX") - x
      let dy = n(e, "clientY") - y
      if moved || dx * dx + dy * dy > 16 {
        let box = by_id("t1-pan")
        if present(box) {
          if !moved {
            run(box, "setPointerCapture", [@host.p(e, "pointerId")])
          }
          moved = true
          put(box, "scrollLeft", left - dx)
          put(box, "scrollTop", top - dy)
        }
      }
      return
    }
    let hit = closest(target, "[data-t1-info],[data-t1-net],[data-t1-part]")
    let readout = by_id("t1-hover")
    if !present(readout) {
      return
    }
    let text = if present(hit) {
      let data = @host.p(hit, "dataset")
      if yes(data, "t1Info") {
        s(data, "t1Info")
      } else if yes(data, "t1Net") {
        s(data, "t1Net")
      } else {
        s(data, "t1Part")
      }
    } else {
      s(@host.p(readout, "dataset"), "summary")
    }
    if s(readout, "textContent") != text {
      put(readout, "textContent", text)
    }
  })
  run(doc, "addEventListener", [
    v("wheel"),
    v((e : V) => {
      if present(closest(@host.p(e, "target"), "#t1-pan")) && !yes(e, "ctrlKey") {
        run(e, "preventDefault", [])
        t1_plot_zoom(by_id("t1-plot-svg"), "wheel", e)
      }
    }),
    obj({ "passive": v(false) }),
  ])
  on(doc, "click", e => {
    let target = @host.p(e, "target")
    let tool = closest(target, "[data-t1-tool]")
    if present(tool) {
      let svg = by_id("t1-plot-svg")
      if !present(svg) {
        return
      }
      let action = s(@host.p(tool, "dataset"), "t1Tool")
      if action == "export" {
        t1_plot_save(svg)
      } else {
        t1_plot_zoom(svg, action, e)
      }
      return
    }
    if moved {
      return
    }
    let pick = closest(target, "[data-t1-pad],[data-t1-net]")
    if present(pick) {
      let data = @host.p(pick, "dataset")
      if yes(data, "sheetOffset") {
        dispatch_input(
          by_id("sheet-land"),
          s(data, "sheetOffset") + ":" + s(data, "t1Pad"),
        )
      } else if yes(data, "t1Pad") {
        dispatch_input(by_id("t1-pad"), s(data, "t1Pad"))
      } else {
        dispatch_input(by_id("t1-net"), s(data, "t1Net"))
      }
    }
  })
}

///|
/// Wait for the layout panel to replace the scrolled comparison. Measure
/// the selected ball again after zoom, once the SVG has its final size.
fn t1_escape_focus() -> Unit {
  let svg = by_id("t1-plot-svg")
  let target = by_id("t1-focus")
  let box = by_id("t1-pan")
  let center = () => {
    if !yes(target, "isConnected") {
      return
    }
    let rect = c(box, "getBoundingClientRect", [])
    let r = c(target, "getBoundingClientRect", [])
    run(box, "scrollBy", [
      v(
        n(r, "left") -
        n(rect, "left") +
        (n(r, "width") - n(box, "clientWidth")) / 2,
      ),
      v(
        n(r, "top") -
        n(rect, "top") +
        (n(r, "height") - n(box, "clientHeight")) / 2,
      ),
    ])
  }
  run(@js.globalThis, "requestAnimationFrame", [
    v(() => {
      if !present(target) || !yes(target, "isConnected") {
        return
      }
      t1_plot_zoom(svg, "escape", g("undefined"))
      run(@js.globalThis, "requestAnimationFrame", [v(center)])
    }),
  ])
}
