///|
using @host {
  type V,
  v,
  g,
  c,
  run,
  present,
  put,
  at,
  s,
  n,
  int,
  number,
  yes,
  same,
  obj,
  items,
  list,
  construct,
  wait_for,
}

///|
fn checked(obj : V, key : String, args : FixedArray[V]) -> V raise {
  @js.Error_::wrap(() => c(obj, key, args))
}

///|
fn by_id(id : String) -> V {
  c(g("document"), "getElementById", [v(id)])
}

///|
fn query(el : V, selector : String) -> V {
  c(el, "querySelector", [v(selector)])
}

///|
fn closest(el : V, selector : String) -> V {
  c(el, "closest", [v(selector)])
}

///|
fn matches(el : V, selector : String) -> Bool {
  c(el, "matches", [v(selector)]).cast()
}

///|
fn on(target : V, event : String, callback : (V) -> Unit) -> Unit {
  run(target, "addEventListener", [v(event), v(callback)])
}

///|
fn attr(el : V, key : String, value : String) -> Unit {
  run(el, "setAttribute", [v(key), v(value)])
}

///|
fn later(callback : () -> Unit, delay : Int32) -> V {
  c(@js.globalThis, "setTimeout", [v(callback), v(delay)])
}

///|
fn dispatch_input(target : V, value : String) -> Unit {
  if !present(target) {
    return
  }
  put(target, "value", value)
  run(target, "dispatchEvent", [
    construct("Event", [v("input"), obj({ "bubbles": v(true) })]),
  ])
}

///|
fn storage_read(key : String) -> String {
  let result : V = @js.Error_::wrap(() => {
    c(g("localStorage"), "getItem", [v(key)])
  }) catch {
    _ => return ""
  }
  if present(result) {
    result.to_string()
  } else {
    ""
  }
}

///|
fn storage_write(key : String, text : String) -> Bool {
  try {
    let _ : V = @js.Error_::wrap(() => {
      c(g("localStorage"), "setItem", [v(key), v(text)])
    })
    true
  } catch {
    _ => false
  }
}

///|
fn read_storage() -> String {
  storage_read("moonwatt.v1")
}

///|
fn write_storage(value : String) -> Unit {
  ignore(storage_write("moonwatt.v1", value))
}

///|
fn read_parts() -> String {
  storage_read("moonwatt.parts.v1")
}

///|
fn save_parts(raw : String) -> Bool {
  storage_write("moonwatt.parts.v1", raw)
}

///|
fn pcb_case_save(value : String) -> Unit {
  let packet = @json.parse(value) catch { _ => return }
  let hash = ps(packet, "image_sha256")
  if hash != "" {
    ignore(
      storage_write(
        "moonwatt.pcb.case." + ps(packet, "side") + "." + hash,
        value,
      ),
    )
  }
}

///|
fn pcb_case_read(hash : String, side : String) -> String {
  let key = "moonwatt.pcb.case."
  let text = storage_read(key + side + "." + hash)
  if text == "" {
    storage_read(key + hash)
  } else {
    text
  }
}

///|
fn pcb_encode(text : String) -> String {
  c(@js.globalThis, "encodeURIComponent", [v(text)]).to_string()
}

///|
fn route_read(query : String, key : String, fallback~ : String = "") -> String {
  let result = c(construct("URLSearchParams", [v(query)]), "get", [v(key)])
  if present(result) && result.to_string() != "" {
    result.to_string()
  } else {
    fallback
  }
}

///|
fn route_value(key : String) -> String {
  route_read(s(g("location"), "hash").trim_start(chars="#").to_owned(), key)
}

///|
fn route_param(key : String, fallback~ : String = "") -> String {
  route_read(s(g("location"), "search"), key, fallback~)
}

///|
fn write_route(
  workspace : String,
  page : String,
  board : String,
  robot : String,
  mission : Int32,
  device : String,
) -> Unit {
  let fields = obj({
    "workspace": v(workspace),
    "page": v(page),
    "board": v(board),
    "robot": v(robot),
    "mission": v(mission.to_string()),
    "device": v(device),
  })
  let params = construct("URLSearchParams", [fields])
  run(g("history"), "replaceState", [
    g("undefined"),
    v(""),
    v("#" + params.to_string()),
  ])
}

///|
fn lab_requested() -> Bool {
  c(construct("URLSearchParams", [@host.p(g("location"), "search")]), "has", [
    v("lab"),
  ]).cast()
}

///|
fn console_r2_requested() -> Bool {
  route_param("console") == "r2"
}

///|
fn pcb_inspector_requested() -> Bool {
  route_param("inspect") == "pcb"
}

///|
fn desk_route() -> String {
  route_param("view", fallback="library")
}

///|
fn desk_source_route() -> String {
  route_param("source")
}

///|
fn desk_start(on_back : (String, String) -> Unit, ready : () -> Unit) -> Unit {
  on(g("window"), "popstate", _ => on_back(desk_route(), desk_source_route()))
  ignore(later(ready, 0))
}

///|
fn desk_navigate(page : String, source : String) -> Unit {
  if !present(g("window")) {
    return
  }
  let params = construct("URLSearchParams", [obj({ "view": v(page) })])
  if source != "" && page != "library" {
    run(params, "set", [v("source"), v(source)])
  }
  let url = if page == "library" { "/" } else { "/?" + params.to_string() }
  run(g("history"), "pushState", [g("undefined"), v(""), v(url)])
}

///|
let return_row : Ref[(String, Double)?] = Ref(None)

///|
fn pcb_scroll_to(id : String) -> Unit {
  if !present(g("window")) {
    return
  }
  let jump = () => {
    let el = by_id(id)
    if !present(el) {
      return
    }
    run(el, "focus", [obj({ "preventScroll": v(true) })])
    if return_row.val is Some((key, top)) && id == key {
      run(g("window"), "scrollBy", [
        v(0),
        v(n(c(el, "getBoundingClientRect", []), "top") - top),
      ])
    } else {
      run(el, "scrollIntoView", [obj({ "block": v("center") })])
    }
  }
  run(@js.globalThis, "requestAnimationFrame", [
    v(() => run(@js.globalThis, "requestAnimationFrame", [v(jump)])),
  ])
}
