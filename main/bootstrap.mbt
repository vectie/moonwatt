///|
fn toggle_audio(button : V, session : Ref[(V, V, Bool)?]) -> Unit {
  let (audio, master, playing) = match session.val {
    Some(state) => state
    None => {
      let key = if present(g("AudioContext")) {
        "AudioContext"
      } else {
        "webkitAudioContext"
      }
      if !present(g(key)) {
        put(button, "title", "Audio is unavailable in this browser")
        return
      }
      let audio = construct(key, [])
      let master = c(audio, "createGain", [])
      put(@host.p(master, "gain"), "value", 0)
      run(master, "connect", [@host.p(audio, "destination")])
      for i, frequency in [130.81, 196.0, 261.63, 329.63] {
        let oscillator = c(audio, "createOscillator", [])
        put(oscillator, "type", "sine")
        put(@host.p(oscillator, "frequency"), "value", frequency)
        let gain = c(audio, "createGain", [])
        put(@host.p(gain, "gain"), "value", 0.035 / (i + 1).to_double())
        run(oscillator, "connect", [gain])
        run(gain, "connect", [master])
        run(oscillator, "start", [])
      }
      (audio, master, false)
    }
  }
  run(audio, "resume", [])
  session.val = Some((audio, master, !playing))
  run(@host.p(master, "gain"), "setTargetAtTime", [
    v(if playing { 0 } else { 1 }),
    @host.p(audio, "currentTime"),
    v(0.3),
  ])
  attr(button, "aria-pressed", (!playing).to_string())
  put(
    button,
    "title",
    if playing {
      "Ambient sound off"
    } else {
      "Ambient sound on"
    },
  )
}

///|
fn viewport_loader() -> () -> Unit {
  let mut loaded = false
  () => {
    if loaded {
      return
    }
    loaded = true
    let doc = g("document")
    let script = c(doc, "createElement", [v("script")])
    put(script, "src", "/moonwatt-viewport.generated.js")
    put(script, "onerror", () => {
      let host = by_id("viewport")
      if present(host) {
        put(host, "textContent", "3D view unavailable. Reload to retry.")
      }
    })
    run(@host.p(doc, "head"), "appendChild", [script])
  }
}

///|
fn start_browser() -> Unit {
  let doc = g("document")
  let theme = @host.p(@host.p(doc, "documentElement"), "dataset")
  if storage_read("moonwatt.theme") == "dark" {
    put(theme, "theme", "dark")
  }
  if t1_requested() {
    bind_t1_plot(doc)
    on(doc, "click", event => {
      let selected = closest(@host.p(event, "target"), "[data-t1-part]")
      if present(selected) {
        dispatch_input(
          by_id("t1-pick"),
          s(@host.p(selected, "dataset"), "t1Part"),
        )
      }
    })
    return
  }
  if console_r2_requested() {
    start_console_controls()
  } else if !pcb_inspector_requested() {
    let load = viewport_loader()
    if present(query(doc, ".mw-desk")) ||
      (!lab_requested() && !s(g("location"), "hash").contains("workspace=")) {
      bind_board_views(load)
    } else {
      load()
    }
  }
  let session : Ref[(V, V, Bool)?] = Ref(None)
  on(doc, "click", event => {
    let button = closest(@host.p(event, "target"), "[data-action]")
    if !present(button) {
      return
    }
    match s(@host.p(button, "dataset"), "action") {
      "audio" => toggle_audio(button, session)
      "theme" => {
        let next = if s(theme, "theme") == "dark" { "light" } else { "dark" }
        put(theme, "theme", next)
        ignore(storage_write("moonwatt.theme", next))
      }
      "fullscreen" =>
        ignore(
          @js.Promise::from_async(() => {
            try {
              let promise = if yes(doc, "fullscreenElement") {
                checked(doc, "exitFullscreen", [])
              } else {
                checked(
                  query(doc, ".bench-main, .explore-main"),
                  "requestFullscreen",
                  [],
                )
              }
              ignore(wait_for(promise))
            } catch {
              _ =>
                put(
                  button, "title", "Full screen is unavailable in this browser",
                )
            }
          }),
        )
      "copy-code" =>
        ignore(
          @js.Promise::from_async(() => {
            try {
              let text = s(by_id("reference-code"), "textContent")
              ignore(
                wait_for(
                  checked(@host.p(g("navigator"), "clipboard"), "writeText", [
                    v(text),
                  ]),
                ),
              )
              put(query(button, "span:last-child"), "textContent", "Copied")
            } catch {
              _ => put(button, "title", "Select the sketch text to copy it")
            }
          }),
        )
      _ => ()
    }
  })
  let keys : Map[String, String] = {
    "w": "forward",
    "a": "left",
    "s": "backward",
    "d": "right",
    "Shift": "run",
    " ": "jump",
    "f": "flip",
    "q": "punch",
    "e": "kungfu",
    "r": "idle",
  }
  fn now() -> Double {
    c(g("performance"), "now", []).cast()
  }
  let mut last = now()
  let tick = () => {
    let time = now()
    let dt = ((time - last) / 1000).min(0.2)
    last = time
    if yes(doc, "hidden") {
      return
    }
    let drive = by_id("drive-tick")
    dispatch_input(
      if present(drive) {
        drive
      } else {
        by_id("hardware-tick")
      },
      dt.to_string(),
    )
  }
  run(@js.globalThis, "setInterval", [v(tick), v(100)])
  on(doc, "keydown", event => {
    if yes(event, "repeat") ||
      matches(@host.p(event, "target"), "input, textarea, select, button, a") {
      return
    }
    guard keys.get(s(event, "key")) is Some(drive) else { return }
    let button = query(doc, "[data-drive=\"\{drive}\"]")
    if present(button) {
      run(event, "preventDefault", [])
      run(button, "click", [])
    }
  })
  on(doc, "keyup", event => {
    if s(event, "key") is ("w" | "a" | "s" | "d" | "Shift") &&
      !matches(@host.p(event, "target"), "input, textarea") {
      let hold = query(doc, "[data-drive=\"hold\"]")
      if present(hold) {
        run(hold, "click", [])
      }
    }
  })
}
