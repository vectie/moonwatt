///|
/// Catalog evidence never sets PcbInspector.loaded. That flag is reserved
/// for real source bytes held by the current inspection worker.
fn PcbInspector::catalog_only(m : PcbInspector) -> Bool {
  !m.loaded && (m.desk.family == "s3" || m.desk.family == "prx100")
}

///|
fn PcbInspector::has_board(m : PcbInspector) -> Bool {
  m.loaded || m.catalog_only() || m.is_pp()
}

///|
fn PcbInspector::has_catalog(m : PcbInspector) -> Bool {
  m.is_elf() || m.catalog_only()
}

///|
fn PcbInspector::is_excerpt(m : PcbInspector) -> Bool {
  m.loaded &&
  pcb_digest(m.catalog) ==
  "9e1283e3a40fc0da8ac686c36f97d6ff98a2ba0d95132225645a78d9c8ebd5fb"
}

///|
fn PcbInspector::catalog_parts(
  m : PcbInspector,
) -> Array[@lab.HardwareComponent] {
  if m.catalog_only() {
    @lab.connected_components(m.desk.family)
  } else if m.is_elf() {
    @lab.elf_components()
  } else {
    []
  }
}

///|
fn PcbInspector::device_session(
  m : PcbInspector,
  family : String,
  page : String,
) -> PcbInspector {
  if family == "pp002111" {
    let desk = BoardDesk::new(page)
    let book = ProbeBook::load(storage_read(pp_store_key))
    return {
      ..pcb_initial(),
      library: m.library,
      reference: "U1",
      net: "",
      desk: { ..desk, family, pin: "", pp: { ..desk.pp, book, }, },
    }
  }
  let s3 = family == "s3"
  // A new physical board has its own empty source and modeling session.
  {
    ..pcb_initial(),
    library: m.library,
    reference: if s3 {
      "S3.J1"
    } else {
      "PRX100.U7"
    },
    net: "",
    desk: { ..BoardDesk::new(page), family, pin: if s3 { "1" } else { "L17" }, },
  }
}

///|
fn PcbInspector::desk_open(
  m : PcbInspector,
  source : String,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  let fresh = { ..m, busy: false, }
  if m.desk.page == "library" || m.desk.page == "investigations" {
    return ({ ..fresh, tab: "cases", }, @rabbita.none)
  }
  match source {
    "s3" | "prx100" | "pp002111" =>
      (m.device_session(source, m.desk.page), @rabbita.none)
    "local" =>
      (
        {
          ..fresh,
          desk: BoardDesk::new("library"),
          error: "Reopen your local design to start another session.",
        },
        @rabbita.none,
      )
    "rc" => pcb_action(fresh, "demo-rc", emit)
    _ => pcb_action(fresh, "demo", emit)
  }
}

///|
fn PcbInspector::move_view(
  m : PcbInspector,
  target : String,
  push : Bool,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  let page = desk_page(target)
  let tool = page == "investigations"
  let d = m.desk
  let next = {
    ..m,
    tab: if tool && d.page != page {
      "cases"
    } else {
      m.tab
    },
    desk: { ..d, page, popup: "", search: "", },
  }
  if push && d.page != page {
    desk_navigate(page, d.family)
  }
  if !tool && page != "library" && !m.busy && !m.has_board() {
    return ({ ..next, desk: BoardDesk::new("library"), }, @rabbita.none)
  }
  if (d.page == "investigations" || d.page == "library") &&
    m.loaded &&
    !m.busy &&
    !tool &&
    page != "library" {
    // Reopening a copper case can change the starting land without a
    // saved model. Re-resolve the exact offset and keep the selected end.
    if m.tab == "copper" && m.study.start != "" && m.study.start != d.offset {
      let start = m.desk_terminal(m.study.start)
      if start != @json.null {
        let (pending, cmd) = next.desk_select(
          ps(start, "reference"),
          ps(start, "pin"),
          m.study.start,
          emit,
        )
        return (
          {
            ..pending,
            layer: m.layer,
            study: { ..pending.study, finish: m.study.finish, },
          },
          cmd,
        )
      }
    }
    // A case may probe the second column. The verified source land is
    // authoritative even when its printed pin name occurs more than once.
    if m.circuit.pin() is Some(pad) &&
      m.circuit.probe != "" &&
      (
        m.circuit.probe != d.offset ||
        m.circuit.probe != m.study.start ||
        m.net != ps(pad, "net")
      ) {
      let changed = {
        ..next,
        reference: ps(pg(pad, "land"), "reference"),
        net: ps(pad, "net"),
        report: @json.null,
        overview: "",
        copper_svg: "",
        schematic: @json.null,
        desk: {
          ..next.desk,
          pin: ps(pad, "pin"),
          offset: m.circuit.probe,
          branch: "",
        },
        study: { ..Study::new(), start: m.circuit.probe, },
      }
      if changed.net != "" {
        return pcb_action(changed, "analyze", emit)
      }
      return (changed, @rabbita.none)
    }
  }
  (next, @rabbita.none)
}

///|
fn PcbInspector::evidence_note(m : PcbInspector) -> String {
  if m.is_pp() {
    return "T1 reference only · no verified nets"
  }
  if m.catalog_only() {
    if m.desk.family == "s3" {
      "Photo + header comparison · routing unknown"
    } else {
      "V1.2 photo · 2021 schematic · estimated placement"
    }
  } else if m.is_excerpt() {
    "UART TX and RX only"
  } else if m.is_elf() {
    "ELF carrier · reconstructed core"
  } else if m.loaded {
    "KiCad · footprint origins"
  } else {
    ""
  }
}
