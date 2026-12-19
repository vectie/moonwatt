///|
/// The board views share a single session. Local bytes never enter
/// history, URLs or persistent storage.
#derive(Eq)
struct BoardDesk {
  sheet : SheetState
  power : PowerStudy
  page : String
  family : String
  collapsed : Bool
  isolated : Bool
  backdrop : String
  drawn_layer : String
  side : String
  branch : String
  pin : String
  offset : String
  search : String
  popup : String
  camera : String
  fit : Int32
  core : Bool
  zoom : Int32
  pending : Bool
  pp : ReferenceDisplay
}

///|
fn BoardDesk::new(page : String) -> BoardDesk {
  {
    sheet: SheetState::new(),
    power: PowerStudy::new(),
    page: if page == "" {
      ""
    } else {
      desk_page(page)
    },
    family: "",
    collapsed: false,
    isolated: false,
    backdrop: "",
    drawn_layer: "",
    side: "front",
    branch: "",
    pin: "8",
    offset: "",
    search: "",
    popup: "",
    camera: "iso",
    fit: 0,
    core: true,
    zoom: 0,
    pending: false,
    pp: {
      front: "",
      back: "",
      overlay: false,
      detail: false,
      opposite: false,
      terminal: "",
      orientations: [],
      route: "",
      mode: "pins",
      book: ProbeBook::empty(),
      guide: { key: "H01", a: "", b: "", zoom: "Detail", mask: false, },
      pmic_corner: "NW",
      bundle: "Ethernet PHY",
      corner: "",
    },
  }
}

///|
fn desk_page(s : String) -> String {
  match s {
    "library" | "investigations" | "copper" | "circuit" | "nets" | "layout" => s
    _ => "board"
  }
}

///|
fn PcbInspector::is_elf(m : PcbInspector) -> Bool {
  m.loaded && known_elf(pcb_digest(m.catalog))
}

///|
fn PcbInspector::desk_parts(m : PcbInspector) -> Array[Json] {
  pa(pg(pg(m.catalog, "result"), "components"))
}

///|
fn PcbInspector::desk_pin_rows(m : PcbInspector) -> Array[Json] {
  if m.loaded {
    for col in m.circuit.columns() {
      if ps(col, "reference") == m.reference {
        return pa(pg(col, "pins"))
      }
    }
  }
  []
}

///|
fn PcbInspector::desk_choice(m : PcbInspector) -> Json? {
  guard m.has_catalog() &&
    m.desk.pin != "" &&
    @lab.hardware_component(m.reference) is Some(part) &&
    part.pins.filter(p => p.number == m.desk.pin) is [pin] else {
    return None
  }
  Some({ "pin": pin.number, "net": pin.net })
}

///|
fn PcbInspector::camera_side(
  m : PcbInspector,
  reference : String,
  camera : String,
) -> String {
  if (camera == "component" || camera == "iso") &&
    m.is_pp() &&
    @pp.part(reference) is Some(part) {
    return if part.back { "back" } else { "front" }
  }
  if camera == "component" &&
    m.has_catalog() &&
    @lab.hardware_component(reference) is Some(part) {
    return if part.side == "Bottom" { "back" } else { "front" }
  }
  if camera == "bottom" {
    "back"
  } else {
    "front"
  }
}

///|
fn PcbInspector::desk_select(
  m : PcbInspector,
  reference : String,
  pin : String,
  offset : String,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  if m.busy || !m.has_board() {
    return (m, @rabbita.none)
  }
  if m.is_pp() {
    return (m.pp_select(reference, pin), @rabbita.none)
  }
  if m.catalog_only() {
    guard @lab.hardware_component(reference) is Some(part) &&
      @lab.hardware_family(reference) == m.desk.family else {
      return (m, @rabbita.none)
    }
    let n = if pin == "" {
      part.pins.get(0).map(p => p.number).unwrap_or("")
    } else {
      pin
    }
    return (
      {
        ..m,
        reference,
        desk: {
          ..m.desk,
          side: m.camera_side(reference, m.desk.camera),
          pin: n,
          collapsed: false,
          popup: "",
          search: "",
        },
      },
      @rabbita.none,
    )
  }
  let next = {
    ..m,
    reference,
    desk: {
      ..m.desk,
      side: m.camera_side(reference, m.desk.camera),
      pin,
      offset,
      search: "",
      popup: "",
      branch: "",
      collapsed: false,
      pending: false,
    },
    circuit: m.circuit.change(reference, ""),
    study: Study::new(),
    component: @json.null,
    net: "",
    error: "",
    report: @json.null,
    overview: "",
    copper_svg: "",
    schematic: @json.null,
    zoom: "100",
    layer: "All",
  }
  if !m.desk_parts().any(p => ps(p, "reference") == reference) {
    return (next, @rabbita.none)
  }
  let next = { ..next, busy: true, desk: { ..next.desk, pending: true, }, }
  (next, pcb_effect(next.circuit_request(), emit))
}

///|
/// Resolve a catalog number only when unique. An explicit physical offset
/// always takes precedence over pin text (e.g. the two P18:E1 lands).
fn PcbInspector::desk_target(m : PcbInspector) -> Json? {
  let pins = m.desk_pin_rows()
  if m.desk.offset != "" {
    guard pins.filter(p => ps(p, "offset") == m.desk.offset) is [p] else {
      return None
    }
    return Some(p)
  }
  if m.desk.pin == "" {
    for p in pins {
      if ps(p, "net") != "" {
        return Some(p)
      }
    }
    return pins.get(0)
  }
  guard pins.filter(p => ps(p, "pin") == m.desk.pin) is [p] else { return None }
  if m.desk_choice() is Some(candidate) && ps(candidate, "net") != ps(p, "net") {
    return None
  }
  Some(p)
}

///|
fn desk_read(
  m : PcbInspector,
  reply : Json,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  let (bound, _) = m.receive_circuit(reply)
  let ready = { ..bound, desk: { ..bound.desk, pending: false, }, }
  guard bound.circuit.report == pg(reply, "report") &&
    m.circuit_request() == pg(reply, "request") &&
    pcb_digest(bound.circuit.report) == pcb_digest(m.catalog) else {
    return (ready, @rabbita.none)
  }
  if !m.desk.pending {
    return (ready, @rabbita.none)
  }
  guard bound.desk_target() is Some(pad) else { return (ready, @rabbita.none) }
  let offset = ps(pad, "offset")
  let net = ps(pad, "net")
  let selected = {
    ..bound,
    net,
    desk: { ..bound.desk, pin: ps(pad, "pin"), offset, },
  }
  if net == "" {
    return (
      { ..selected, desk: { ..selected.desk, pending: false, }, },
      @rabbita.none,
    )
  }
  if bound.circuit.probe == "" {
    let c = bound.circuit.switch_probe(offset)
    let next = {
      ..selected,
      busy: true,
      circuit: { ..c, expanded: [pn(pad, "offset").to_int()], },
    }
    return (next, pcb_effect(next.circuit_request(), emit))
  }
  let next = {
    ..selected,
    desk: { ..selected.desk, pending: false, },
    study: { ..Study::new(), start: offset, finish: bound.study.finish, },
  }
  pcb_action(next, "analyze", emit)
}

///|
fn desk_after_load(
  m : PcbInspector,
  reply : Json,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  let (fresh, _) = pcb_reply({ ..m, lab_pin: "", }, reply, emit)
  let family = if reply is { "rc": true, .. } {
    "rc"
  } else if fresh.is_excerpt() {
    "elf"
  } else {
    "local"
  }
  let page = if m.desk.page == "library" ||
    (m.desk.page is ("nets" | "layout") && !fresh.is_elf()) {
    if family == "rc" {
      "circuit"
    } else {
      "board"
    }
  } else {
    m.desk.page
  }
  if m.desk.page != page || (m.desk.family != "" && m.desk.family != family) {
    desk_navigate(page, family)
  }
  let initial = { ..fresh, desk: { ..BoardDesk::new(page), family, }, }
  if initial.is_elf() {
    let retain = m.is_elf() &&
      initial.desk_parts().any(p => ps(p, "reference") == m.reference)
    return initial.desk_select(
      if retain {
        m.reference
      } else {
        "P26"
      },
      if retain {
        m.desk.pin
      } else {
        "8"
      },
      "",
      emit,
    )
  }
  if reply is { "rc": true, .. } {
    return initial.desk_select("R1", "2", "", emit)
  }
  let parts = initial.desk_parts()
  let first = parts
    .filter(p => pn(p, "pads") > 0 && ps(p, "reference") != "")
    .get(0)
  if first is Some(p) {
    return initial.desk_select(ps(p, "reference"), "", "", emit)
  }
  (
    { ..initial, reference: "", net: "", desk: { ..initial.desk, pin: "", }, },
    @rabbita.none,
  )
}

///|
fn PcbInspector::background_request(m : PcbInspector) -> Json {
  { "command": "backdrop", "digest": pcb_digest(m.catalog), "layer": m.layer }
}

///|
/// Request context once per layer, only while looking at copper. Reuse it
/// across changes of net and destination and keep it out of case exports.
fn desk_update(
  m : PcbInspector,
  msg : PcbMsg,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  let (next, cmd) = desk_step(m, msg, emit)
  let sheet = next.desk.sheet
  if next.desk.page is ("nets" | "layout") &&
    next.has_catalog() &&
    !next.busy &&
    !sheet.loading &&
    !sheet.failed &&
    sheet.board is None {
    let pending = { ..next.desk, sheet: { ..sheet, loading: true, }, }
    return (
      { ..next, desk: pending, },
      @commands.batch([cmd, sheet_request(next, emit)]),
    )
  }
  if next.desk.page == "copper" &&
    !next.desk.power.active &&
    next.loaded &&
    !next.busy &&
    next.error == "" &&
    !next.desk.isolated &&
    next.desk.drawn_layer != next.layer &&
    (next.copper_svg != "" || next.overview != "") {
    return (
      { ..next, busy: true, },
      pcb_effect(next.background_request(), emit),
    )
  }
  (next, cmd)
}

///|
fn desk_step(
  m : PcbInspector,
  msg : PcbMsg,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  let d = m.desk
  fn show(desk : BoardDesk) -> (PcbInspector, @rabbita.Cmd) {
    ({ ..m, desk, }, @rabbita.none)
  }
  match msg {
    Field("sheet-ready", data) => show({ ..d, sheet: m.read_sheet(pj(data)), })
    Field("sheet-photo-view", "layout") if m.catalog_only() => {
      let next = {
        ..m,
        desk: { ..d, sheet: { ..d.sheet, trace_view: true, }, },
      }
      next.move_view("layout", true, emit)
    }
    Action("sheet-photo") if m.catalog_only() && !m.busy =>
      (
        { ..m, busy: true, error: "", },
        pcb_effect(
          {
            "command": "file",
            "kind": "sheet-photo",
            "family": d.family,
            "input": "sheet-photo-file",
          },
          emit,
        ),
      )
    Field("sheet", option) => {
      let sheet = d.sheet.change(option)
      if m.is_excerpt() &&
        d.page == "nets" &&
        sheet.layer != d.sheet.layer &&
        present(g("window")) {
        run(g("history"), "replaceState", [
          g("undefined"),
          v(""),
          v("/?view=nets&source=elf&layer=" + sheet.layer),
        ])
      }
      show({ ..d, sheet, })
    }
    Field("sheet-land", address) if m.is_elf() && !m.is_excerpt() => {
      guard address.split(":").to_array() is [offset, id, pin] &&
        d.sheet.board is Some(b) &&
        b.regions.any(r => {
          ps(r, "offset") == offset.to_owned() &&
          ps(r, "ref") == id.to_owned() &&
          ps(r, "pin") == pin.to_owned()
        }) else {
        return (m, @rabbita.none)
      }
      let next = { ..m, desk: { ..d, power: { ..d.power, active: false, }, }, }
      next.desk_select(id.to_owned(), pin.to_owned(), offset.to_owned(), emit)
    }
    Field("sheet-net", net) => {
      guard d.sheet.board is Some(board) &&
        board.nets.get(net) is Some([pad, ..]) else {
        return (m, @rabbita.none)
      }
      let point = board.nets[net]
        .iter()
        .find_first(p => p.owner == m.reference)
        .unwrap_or(pad)
      desk_step(m, Field("desk-part", point.key()), emit)
    }
    Action("elf-power") if d.page is ("nets" | "layout") &&
      m.has_catalog() &&
      !m.busy => {
      let (next, _) = m.move_view("copper", true, emit)
      if d.power.active {
        (next, @rabbita.none)
      } else {
        next.toggle_power(emit)
      }
    }
    Action("elf-power") if m.has_catalog() && !m.busy => m.toggle_power(emit)
    Field("power-selector", pin) if m.catalog_only() &&
      d.family == "prx100" &&
      d.power.active &&
      !m.busy => show({ ..d, power: d.power.set_selector(pin), })
    Field("power-focus", key) if m.has_catalog() && d.power.active =>
      show({ ..d, power: { ..d.power, focus: key, }, fit: d.fit + 1, })
    Field("power-board", key) if m.catalog_only() && d.power.active => {
      let focused = {
        ..m,
        desk: {
          ..d,
          power: { ..d.power, focus: key, },
          camera: "component",
          fit: d.fit + 1,
          zoom: 0,
        },
      }
      focused.move_view("board", true, emit)
    }
    Field("power-header", key) if d.family == "s3" && d.power.active =>
      show({ ..d, power: d.power.header(key), fit: d.fit + 1, })
    Field(key, value) if key.has_prefix("scope-") &&
      m.has_catalog() &&
      d.power.active &&
      !m.busy => m.scope_step(key, value, emit)
    Field("power", value) if m.has_catalog() && d.power.active => {
      let study = d.power.choose(value)
      show({
        ..d,
        power: study,
        collapsed: false,
        popup: "",
        fit: d.fit + 1,
        zoom: 0,
      })
    }
    Field("desk-part", value) if m.has_catalog() && d.power.active => {
      if d.power.locate(value) is Some(study) {
        return show({
          ..d,
          power: study,
          collapsed: false,
          popup: "",
          fit: d.fit + 1,
          zoom: 0,
        })
      }
      let next = { ..m, desk: { ..d, power: { ..d.power, active: false, }, }, }
      desk_step(next, msg, emit)
    }
    Field("desk-node", id) => {
      if m.busy || !m.loaded {
        return (m, @rabbita.none)
      }
      let nodes = m.desk_nodes()
      guard nodes.filter(n => ps(n, "offset") == id) is [n] else {
        return (m, @rabbita.none)
      }
      m.desk_select(ps(n, "reference"), ps(n, "pin"), id, emit)
    }
    Action("desk-pins") =>
      ({ ..m, desk: { ..d, collapsed: false, }, }, pcb_jump("mw-pins"))
    Action("desk-model") => (m, pcb_jump("node-study"))
    Action("desk-init") => m.desk_open(desk_source_route(), emit)
    Field("desk-history", s) => m.move_view(s, false, emit)
    Field("desk-previous", source) =>
      if source == d.family {
        m.move_view(desk_route(), false, emit)
      } else {
        m.move_view("library", false, emit)
      }
    Field("desk-page", s) => m.move_view(s, true, emit)
    Field("desk-review", tab) => {
      let (next, cmd) = m.move_view("investigations", true, emit)
      ({ ..next, tab, }, cmd)
    }
    Field("desk-board", family) if !m.busy => {
      if m.has_board() && family == d.family {
        return m.move_view(
          if family == "rc" {
            "circuit"
          } else {
            "board"
          },
          true,
          emit,
        )
      }
      if family is ("s3" | "prx100" | "pp002111") {
        desk_navigate("board", family)
        return (m.device_session(family, "board"), @rabbita.none)
      }
      pcb_action(m, if family == "rc" { "demo-rc" } else { "demo" }, emit)
    }
    Field(key, value) if m.is_pp() &&
      d.pp.mode == "probe" &&
      key is ("pp-lead" | "pp-margin" | "pp-forward" | "pp-reverse" | "pp-note") => {
      let book = d.pp.book.edit(d.pp.guide.pair(), key, value)
      show({ ..d, pp: { ..d.pp, book, }, })
    }
    Action(action) if m.is_pp() &&
      d.pp.mode == "probe" &&
      action
      is ("pp-save" | "pp-discard" | "pp-remove" | "pp-erase" | "pp-cancel") => {
      let book = d.pp.book.commit(d.pp.guide.pair(), action).persist(d.pp.book)
      show({ ..d, pp: { ..d.pp, book, }, })
    }
    Field("pp-log", key) if m.is_pp() =>
      show({ ..d, collapsed: false, pp: d.pp.journal(key), })
    Field("pp-reopen", key) if m.is_pp() =>
      show({ ..d, collapsed: false, pp: d.pp.reopen(key), })
    Field("pp-log-face", face) if m.is_pp() && d.pp.mode == "readings" =>
      show({
        ..d,
        pp: { ..d.pp, book: { ..d.pp.book, back: face == "back", }, },
      })
    Action("pp-backup") if m.is_pp() => {
      pcb_download(
        "PP002111.02-readings.json",
        @pp.reading_log(d.pp.book.rows).stringify(indent=2),
        "application/json",
      )
      (m, @rabbita.none)
    }
    Action("pp-import") if m.is_pp() && !m.busy =>
      (
        { ..m, busy: true, error: "", },
        pcb_effect(
          { "command": "file", "kind": "pp-readings", "input": "pp-log-file" },
          emit,
        ),
      )
    Action("pp-mask") if m.is_pp() && d.pp.mode == "probe" =>
      show({
        ..d,
        pp: { ..d.pp, guide: { ..d.pp.guide, mask: !d.pp.guide.mask, }, },
      })
    Action("pp-worksheet") if m.is_pp() => {
      pcb_download(
        "PP002111.02-probes.csv",
        @pp.probe_sheet(readings=d.pp.book.rows),
        "text/csv;charset=utf-8",
      )
      (m, @rabbita.none)
    }
    Field("pp-check", key) if m.is_pp() && @pp.probe_pair(key) is Some(_) =>
      show({
        ..d,
        collapsed: false,
        pp: {
          ..d.pp,
          mode: "probe",
          book: { ..d.pp.book, confirm: "", },
          guide: { ..d.pp.guide, key, a: "", b: "", },
        },
      })
    Field("pp-probe-zoom", zoom) if m.is_pp() &&
      zoom is ("Detail" | "Region" | "Board") =>
      show({ ..d, pp: { ..d.pp, guide: { ..d.pp.guide, zoom, }, }, })
    Field(which, id) if m.is_pp() &&
      d.pp.mode == "probe" &&
      which is ("pp-a" | "pp-b") &&
      @pp.probe_site(id) is Some(_) => {
      let g = d.pp.guide
      let pair = g.pair()
      if (which == "pp-a" && id == pair.b) || (which == "pp-b" && id == pair.a) {
        return (m, @rabbita.none)
      }
      let next = if which == "pp-a" {
        { ..g, a: id, b: pair.b, }
      } else {
        { ..g, a: pair.a, b: id, }
      }
      show({
        ..d,
        pp: { ..d.pp, guide: next, book: { ..d.pp.book, confirm: "", }, },
      })
    }
    Action("pp-table") if m.is_pp() => {
      pcb_download(
        "PP002111.02-pin-study.csv",
        @pp.pin_table(),
        "text/csv;charset=utf-8",
      )
      (m, @rabbita.none)
    }
    Action("pp-export") if m.is_pp() => {
      pcb_download(
        "PP002111.02-reference.json",
        @pp.manifest(readings=d.pp.book.rows).stringify(indent=2),
        "application/json",
      )
      (m, @rabbita.none)
    }
    Field("pp-compare", focus) if m.is_pp() =>
      (m.pp_compare(focus), @rabbita.none)
    Field("pp-fit", corner) if m.is_pp() &&
      @pp.f3_fits.any(f => f.corner == corner) =>
      show({ ..d, pp: { ..d.pp, pmic_corner: corner, }, })
    Field("pp-bundle", bundle) if m.is_pp() &&
      @pp.signal_groups.any(g => g.name == bundle) =>
      show({ ..d, pp: { ..d.pp, bundle, }, })
    Field("pp-source-corner", corner) if m.is_pp() &&
      d.pp.mode == "Ports" &&
      @pp.corners(d.pp.signals().chip).contains(corner) => {
      let turned = d.pp.orient(d.pp.signals().chip, corner)
      show({ ..d, pp: { ..turned, corner: d.pp.corner, }, })
    }
    Field("pp-mode", mode) if m.is_pp() &&
      mode is ("pins" | "verified" | "blocks") =>
      show({ ..d, pp: { ..d.pp, mode, }, })
    Field("pp-route", id) if m.is_pp() && d.pp.mode != "verified" =>
      (m.pp_route(id), @rabbita.none)
    Field("pp-corner", corner) if m.is_pp() &&
      @pp.corners(m.reference).contains(corner) =>
      show({ ..d, pp: d.pp.orient(m.reference, corner), })
    Field("pp-terminal", number) if m.is_pp() =>
      (m.pp_select(m.reference, number), @rabbita.none)
    Field("pp-facing", id) if m.is_pp() => {
      guard @pp.estimate(m.reference, d.pp.terminal, d.pp.corner) is Some(point) &&
        @pp.facing(point) is Some(peer) &&
        peer.owner + ":" + peer.number == id else {
        return (m, @rabbita.none)
      }
      let next = m.pp_select(peer.owner, peer.number)
      (
        {
          ..next,
          desk: {
            ..next.desk,
            pp: next.desk.pp.orient(peer.owner, peer.pin_one),
          },
        },
        @rabbita.none,
      )
    }
    Action("pp-locate") if m.is_pp() => {
      let next = { ..m, desk: { ..d, pp: { ..d.pp, detail: true, }, }, }
      next.move_view("copper", true, emit)
    }
    Field("pp-group", id) if m.is_pp() => {
      let next = m.pp_select(id, "")
      (
        {
          ..next,
          desk: { ..next.desk, pp: { ..next.desk.pp, detail: true, }, },
        },
        @rabbita.none,
      )
    }
    Action("pp-detail") if m.is_pp() =>
      show({ ..d, pp: { ..d.pp, detail: !d.pp.detail, }, })
    Action("pp-opposite") if m.is_pp() =>
      show({ ..d, pp: { ..d.pp, opposite: !d.pp.opposite, }, })
    Action("pp-overlay") if m.is_pp() =>
      show({ ..d, pp: { ..d.pp, overlay: !d.pp.overlay, }, })
    Action("pp-photo") if m.is_pp() && !m.busy =>
      (
        { ..m, busy: true, error: "", },
        pcb_effect(
          { "command": "file", "kind": "pp-photo", "input": "pp-photo-file" },
          emit,
        ),
      )
    Action("desk-toggle") => show({ ..d, collapsed: !d.collapsed, })
    Action("desk-isolate") => show({ ..d, isolated: !d.isolated, })
    Action("desk-flip") =>
      desk_update(
        m,
        Field("desk-camera", if d.side == "back" { "top" } else { "bottom" }),
        emit,
      )
    Field("desk-branch", s) =>
      show({
        ..d,
        branch: if s == d.branch {
          ""
        } else {
          s
        },
        collapsed: false,
      })
    Field("desk-popup", s) =>
      show({ ..d, popup: if d.popup == s { "" } else { s }, search: "", })
    Field("desk-find", s) => show({ ..d, popup: "search", search: s, })
    Field("desk-camera", s) if m.is_pp() && (s == "top" || s == "bottom") => {
      let part = @pp.part(m.reference).unwrap()
      let next = if part.back == (s == "bottom") {
        m
      } else {
        m.pp_select(if s == "bottom" { "U6" } else { "U1" }, "")
      }
      (
        { ..next, desk: { ..next.desk, camera: s, zoom: 0, fit: d.fit + 1, }, },
        @rabbita.none,
      )
    }
    Field("desk-camera", s) =>
      show({
        ..d,
        camera: s,
        side: m.camera_side(m.reference, s),
        fit: d.fit + 1,
        zoom: 0,
      })
    Action("desk-core") => show({ ..d, core: !d.core, })
    Action("desk-in") => show({ ..d, zoom: d.zoom + 1, })
    Action("desk-out") => show({ ..d, zoom: d.zoom - 1, })
    Field("desk-part", s) => {
      if s.split(":").to_array() is [part, pin] &&
        (m.has_catalog() || !m.desk_parts().any(c => ps(c, "reference") == s)) {
        return m.desk_select(part.to_owned(), pin.to_owned(), "", emit)
      }
      m.desk_select(s, "", "", emit)
    }
    Field("desk-pin", s) => m.desk_select(m.reference, s, "", emit)
    Field("desk-land", s) => m.desk_select(m.reference, "", s, emit)
    Field("desk-layer", s) if !m.busy =>
      pcb_action(pcb_field(m, "layer", s), "analyze", emit)
    Field("desk-end", s) if !m.busy =>
      pcb_action(pcb_field(m, "finish", s), "analyze", emit)
    Action("demo" | "demo-rc" | "board-file") =>
      pcb_update({ ..m, desk: { ..d, popup: "", }, }, msg, emit)
    Reply(raw) => {
      let reply = pj(raw)
      match ps(reply, "command") {
        "sheet-photo" => {
          guard m.catalog_only() &&
            ps(reply, "family") == d.family &&
            ps(reply, "source") == board_photo_hash(d.family) &&
            ps(reply, "url").has_prefix("blob:") else {
            return (m, @rabbita.none)
          }
          let sheet = {
            ..d.sheet,
            photograph: ps(reply, "url"),
            trace_view: true,
          }
          (
            { ..m, busy: false, error: "", desk: { ..d, sheet, }, },
            @rabbita.none,
          )
        }
        "elf-power" if m.is_elf() => (m.receive_power(reply), @rabbita.none)
        "power-scope" => (m.receive_scope(reply), @rabbita.none)
        "wave-open" | "wave-align" | "wave-fit" | "wave-drive" | "wave-error" if m.is_elf() =>
          (m.receive_wave(reply), @rabbita.none)
        "backdrop" => {
          let ready = { ..m, busy: false, }
          if m.loaded && pg(reply, "request") == m.background_request() {
            (
              {
                ..ready,
                desk: { ..d, drawn_layer: m.layer, backdrop: ps(reply, "svg"), },
              },
              @rabbita.none,
            )
          } else {
            (ready, @rabbita.none)
          }
        }
        "pp-readings" if m.is_pp() => {
          let merged = d.pp.book.merge(pg(reply, "log"))
          let book = merged.persist(d.pp.book)
          (
            {
              ..m,
              busy: false,
              error: "",
              desk: { ..d, pp: { ..d.pp, book, }, },
            },
            @rabbita.none,
          )
        }
        "pp-photo" if m.is_pp() => (m.pp_attach(reply), @rabbita.none)
        "loaded" => desk_after_load(m, reply, emit)
        "neighborhood" if d.pending => desk_read(m, reply, emit)
        "neighborhood" if d.page == "investigations" && m.tab == "circuit" => {
          let (next, cmd) = m.receive_circuit(reply)
          if next.circuit.pin() is Some(_) &&
            pg(reply, "request") == m.circuit_request() &&
            pcb_digest(pg(reply, "report")) == pcb_digest(m.catalog) &&
            m.loaded {
            return next.move_view("circuit", true, emit)
          }
          (next, cmd)
        }
        "neighborhood" if d.page == "circuit" => {
          let (next, _) = m.receive_circuit(reply)
          (next, @rabbita.none)
        }
        "select-pad" if d.page != "investigations" =>
          desk_update(m, Field("desk-node", ps(reply, "offset")), emit)
        _ => pcb_reply(m, reply, emit)
      }
    }
    _ => pcb_update(m, msg, emit)
  }
}
