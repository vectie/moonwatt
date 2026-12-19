///|
fn board_divider(divider : V, x : Double, page : String) -> Unit {
  let work = @host.p(divider, "parentElement")
  let rect = c(work, "getBoundingClientRect", [])
  let width = if page == "circuit" {
    x - n(rect, "left")
  } else {
    n(rect, "right") - x
  }
  let limit = (n(rect, "width") * 0.45).min(500)
  let next = width.max(290).min(limit).round()
  run(@host.p(work, "style"), "setProperty", [v("--rail-width"), v("\{next}px")])
  let percent = if limit <= 290 {
    0
  } else {
    ((next - 290) * 100 / (limit - 290)).round().to_int()
  }
  attr(divider, "aria-valuenow", percent.to_string())
  attr(divider, "aria-valuetext", "\{next} pixels")
}

///|
fn reveal_pin(pin : V) -> Unit {
  let bank = @host.p(pin, "parentElement")
  let row = c(pin, "getBoundingClientRect", [])
  let box = c(bank, "getBoundingClientRect", [])
  let heading = n(@host.p(bank, "firstElementChild"), "offsetHeight")
  if matches(bank, ".mw-bank") {
    if n(row, "left") < n(box, "left") || n(row, "right") > n(box, "right") {
      put(
        bank,
        "scrollLeft",
        n(bank, "scrollLeft") +
        n(row, "left") -
        n(box, "left") -
        (n(box, "width") - n(row, "width")) / 2,
      )
    }
  } else if n(row, "top") < n(box, "top") + heading ||
    n(row, "bottom") > n(box, "bottom") {
    put(
      bank,
      "scrollTop",
      n(bank, "scrollTop") +
      n(row, "top") -
      n(box, "top") -
      (n(box, "height") + heading - n(row, "height")) / 2,
    )
  }
}

///|
/// Scale displayed labels only. Uploaded geometry and exported SVG retain
/// source coordinates. Navigation never carries private file content.
fn bind_board_views(load_scene : () -> Unit) -> Unit {
  bind_t1_plot(g("document"))
  let app = by_id("app")
  on(app, "click", event => {
    let pad = closest(@host.p(event, "target"), "[data-power-site]")
    if present(pad) {
      dispatch_input(by_id("ep-pick"), s(@host.p(pad, "dataset"), "powerSite"))
    }
    let hit = closest(@host.p(event, "target"), "[data-pp-select]")
    if present(hit) {
      dispatch_input(by_id("pp-pick"), s(@host.p(hit, "dataset"), "ppSelect"))
    }
  })
  let empty = g("undefined")
  let mut drawing = empty
  let mut dialog = empty
  let mut opener = empty
  let mut selected = empty
  let mut active = empty
  let mut page = ""
  let resize = (entries : V) => {
    let entry = at(entries, 0)
    if !same(@host.p(entry, "target"), drawing) {
      return
    }
    let box = @host.p(@host.p(drawing, "viewBox"), "baseVal")
    let rect = @host.p(entry, "contentRect")
    let scale = (n(rect, "width") / n(box, "width")).min(
      n(rect, "height") / n(box, "height"),
    )
    if scale > 0 {
      run(@host.p(drawing, "style"), "setProperty", [
        v("--net-label"),
        v("\{13.0/scale}px"),
      ])
    }
  }
  let labels = construct("ResizeObserver", [v(resize)])
  fn refresh() -> Unit {
    let svg = query(app, ".mw-traces .pcb-diagram svg:not(.mw-context)")
    if !same(svg, drawing) {
      run(labels, "disconnect", [])
      drawing = svg
      if present(svg) {
        let box = @host.p(@host.p(svg, "viewBox"), "baseVal")
        for text in items(c(svg, "querySelectorAll", [v("g text[x]")])) {
          if number(c(text, "getAttribute", [v("x")])) >
            n(box, "x") + n(box, "width") / 2 {
            attr(text, "text-anchor", "end")
          }
        }
        run(labels, "observe", [svg])
      }
    }
    let next = s(@host.p(query(app, ".mw-desk"), "dataset"), "page")
    if next != page {
      if page != "" {
        run(g("window"), "scrollTo", [v(0), v(0)])
      }
      page = next
      if page != "" {
        let title = s(
          query(app, ".mw-tab[aria-pressed=true], .mw-intro h1"),
          "textContent",
        )
        put(
          g("document"),
          "title",
          (if title == "" { "Boards" } else { title }) + " · MoonWatt",
        )
      }
    }
    if present(query(app, "#viewport,[data-board-preview]")) {
      load_scene()
    }
    let popup = query(app, ".mw-dialog")
    if !same(popup, dialog) {
      if present(popup) {
        opener = @host.p(g("document"), "activeElement")
        let input = query(popup, "#mw-find")
        let target = if present(input) { input } else { query(popup, "button") }
        if present(target) {
          run(target, "focus", [])
        }
      } else if yes(opener, "isConnected") {
        run(opener, "focus", [obj({ "preventScroll": v(true) })])
      }
      dialog = popup
    }
    let pin = query(app, ".mw-pin[aria-pressed=true]")
    if present(pin) && !same(pin, selected) {
      reveal_pin(pin)
    }
    selected = pin
  }
  let observer = construct("MutationObserver", [v(refresh)])
  run(observer, "observe", [
    app,
    obj({
      "subtree": v(true),
      "childList": v(true),
      "attributes": v(true),
      "attributeFilter": list([v("aria-pressed"), v("data-page")]),
    }),
  ])
  refresh()
  on(app, "keydown", e => {
    let key = s(e, "key")
    let target = @host.p(e, "target")
    if present(dialog) {
      if key == "Escape" {
        run(e, "preventDefault", [])
        run(query(app, ".mw-dismiss"), "click", [])
      } else if key == "Tab" {
        let controls = items(
          c(dialog, "querySelectorAll", [
            v("button:enabled,input:enabled,a[href]"),
          ]),
        )
        if !controls.is_empty() {
          let last = controls.length() - 1
          let (from, to) = if yes(e, "shiftKey") {
            (0, last)
          } else {
            (last, 0)
          }
          if same(target, controls[from]) {
            run(e, "preventDefault", [])
            run(controls[to], "focus", [])
          }
        }
      }
    }
    if matches(target, ".mw-divider") && key is ("ArrowLeft" | "ArrowRight") {
      run(e, "preventDefault", [])
      let rect = c(target, "getBoundingClientRect", [])
      board_divider(
        target,
        n(rect, "left") +
        n(rect, "width") / 2 +
        (if key == "ArrowLeft" { -20.0 } else { 20.0 }),
        page,
      )
    }
  })
  on(app, "pointerdown", e => {
    let target = @host.p(e, "target")
    if int(e, "button") == 0 && matches(target, ".mw-divider") {
      run(target, "setPointerCapture", [@host.p(e, "pointerId")])
    }
  })
  on(app, "pointermove", e => {
    let target = @host.p(e, "target")
    if matches(target, ".mw-divider") &&
      c(target, "hasPointerCapture", [@host.p(e, "pointerId")]).cast() {
      board_divider(target, n(e, "clientX"), page)
    }
  })
  for name in ["pointerover", "focusin", "pointerout", "focusout"] {
    on(app, name, e => {
      let row = closest(@host.p(e, "target"), ".mw-steps details[data-region]")
      if !present(row) {
        return
      }
      if present(active) {
        run(@host.p(active, "classList"), "remove", [v("mw-hot")])
      }
      active = empty
      if name is ("pointerover" | "focusin") {
        fn escape(key : String) -> String {
          c(g("CSS"), "escape", [@host.p(@host.p(row, "dataset"), key)]).to_string()
        }
        let offset = escape("region")
        let layer = escape("layer")
        active = query(
          app,
          ".mw-traces [data-pcb-offset=\"\{offset}\"][data-pcb-layer=\"\{layer}\"]",
        )
        if present(active) {
          run(@host.p(active, "classList"), "add", [v("mw-hot")])
        }
      }
    })
  }
}
