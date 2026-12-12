///|
let pcb_page_size = 12

///|
fn[T] pcb_page(rows : Array[T], start : Int32) -> ArrayView[T] {
  rows[start.min(rows.length()):(start + pcb_page_size).min(rows.length())]
}

///|
fn pcb_pager(
  emit : @rabbita.Emit[PcbMsg],
  kind : String,
  start : Int32,
  count : Int32,
) -> Html {
  div(class="pcb-row", [
    pcb_button(
      emit,
      "\{kind}:\{start-pcb_page_size}",
      "Previous",
      disabled=start == 0,
    ),
    span(
      if count == 0 {
        "No matches"
      } else {
        "\{start+1}–\{(start+pcb_page_size).min(count)} of \{count}"
      },
    ),
    pcb_button(
      emit,
      "\{kind}:\{start+pcb_page_size}",
      "Next",
      disabled=start + pcb_page_size >= count,
    ),
  ])
}

///|
fn pcb_findings(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let r = m.review
  let matches = r.matches()
  let active = m.matched()
  section(class="pcb-analysis pcb-results", [
    h3("Design rule findings"),
    if active {
      pcb_feature_view(emit, m)
    } else {
      span("")
    },
    p(
      if active {
        "Locate the exact objects on copper. Coordinates mark reported anchors and can differ from the point of minimum clearance."
      } else {
        "Historical report only. Import the matching PCB in Copper & continuity to locate objects."
      },
    ),
    div(class="pcb-row", [
      pcb_select(emit, "rule", "Severity / rule", r.rule, r.rules),
      pcb_input(emit, "drc_query", "Reference, net or text", r.query),
    ]),
    pcb_pager(emit, "findings", r.page, matches.length()),
    div(
      class="pcb-list",
      pcb_page(matches, r.page).map(i => {
        let row = r.rows[i]
        let items = pa(pg(row, "items"))
        div(
          id="finding-\{i}",
          attrs=attrs([("tabindex", "-1")]),
          class=if i == m.finding { "pcb-entry current" } else { "pcb-entry" },
          [
            div(
              [
                strong("#\{i+1} · \{pcb_rule(row)}"),
                p(ps(row, "description")),
                ..items.map(item => {
                  let pos = pg(item, "pos")
                  p(
                    class="muted",
                    "\{ps(item,"description")} · \{ps(pos,"x")}, \{ps(pos,"y")} mm",
                  )
                }),
                details([
                  summary("Report record"),
                  pre(class="pcb-json", row.stringify(indent=2)),
                ]),
              ],
            ),
            pcb_button(
              emit,
              "finding:\{i}",
              "Locate #\{i+1}",
              disabled=!active || m.busy || items.is_empty(),
            ),
          ],
        )
      }),
    ),
  ])
}

///|
fn pcb_inventory(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  assembly : Json,
) -> Html {
  let r = m.review
  let parts = pa(pg(assembly, "parts"))
  let research = r.research
  let groups = pa(pg(research, "groups"))
  let grouped = r.inventory == "groups" || r.inventory == "split"
  let q = m.fabrication_query.to_lower()
  let entries : Array[(Array[Int32], Json)] = []
  if grouped {
    for group in groups {
      if r.inventory == "split" && pg(group, "split") != Json::boolean(true) {
        continue
      }
      let ids = pa(pg(group, "indices")).filter_map(n => {
        match n {
          Number(x, ..) => Some(x.to_int())
          _ => None
        }
      })
      if ids.any(i => r.part_terms[i].contains(q)) {
        entries.push((ids, group))
      }
    }
  } else {
    for i, part in parts {
      if !r.part_terms[i].contains(q) {
        continue
      }
      if r.inventory == "all" ||
        r.inventory == ps(part, "populate") ||
        (
          r.inventory == "missing" &&
          ps(part, "populate") == "assemble" &&
          ps(part, "specification") == ""
        ) {
        entries.push(([i], @json.null))
      }
    }
  }
  section(
    id="pcb-inventory",
    class="pcb-analysis pcb-results",
    [
      h3("Assembly inventory · \{parts.length()} positions"),
      pcb_library_view(emit, m, parts),
      p(
        "\{ps(research,"placements")} fitted candidates in \{groups.length()} research groups · \{ps(assembly,"dnp")} DNP · \{ps(assembly,"mechanical")} mechanical · \{pa(pg(research,"missing")).length()} missing specifications · \{ps(research,"split_codes")} stock codes across multiple groups",
      ),
      p(
        class="muted",
        "Groups share value, footprint, raw specification, stock code and symbol. Verify purchasing identity, orientation and alternatives separately for each position.",
      ),
      div(class="pcb-row", [
        pcb_select(emit, "inventory", "Show", r.inventory, [
          ("all", "All positions"),
          ("groups", "Research groups"),
          ("split", "Split stock codes"),
          ("missing", "Missing specification"),
          ("assemble", "Fitted candidates"),
          ("DNP", "DNP"),
          ("mechanical", "Mechanical"),
        ]),
        pcb_input(
          emit,
          "fabrication_query",
          "Reference, part or stock code",
          m.fabrication_query,
        ),
      ]),
      pcb_pager(emit, "inventory", r.part_page, entries.length()),
      ..pcb_page(entries, r.part_page).map(pair => {
        let (ids, group) = pair
        let part = parts[ids[0]]
        div(class="pcb-entry", [
          div([
            strong("\{ps(part,"value")} · \{ps(part,"footprint")}"),
            p(ps(part, "specification")),
            if ps(part, "populate") == "assemble" {
              let count = m.library.lookup(part, m.journal.report_hash).length()
              div(class="pcb-row", [
                pcb_button(
                  emit,
                  "research:\{ids[0]}",
                  "Research \{ps(part,"reference")}",
                  disabled=!m.matched(),
                ),
                if count > 0 {
                  badge("\{count} candidate records")
                } else {
                  span("")
                },
                if ps(part, "specification") == "" {
                  p(part_question(part))
                } else {
                  span("")
                },
              ])
            } else {
              span("")
            },
            if grouped {
              p(
                class="muted",
                "\{ids.length()} positions · stock \{ps(group,"stock")} · \{ps(group,"symbol")}\{if pg(group,"split")==Json::boolean(true) {" · split code"}else{""}}",
              )
            } else {
              p(
                class="muted",
                "\{ps(part,"populate")} · \{ps(part,"procurement_status")} · \{ps(part,"mpn")}",
              )
            },
            div(
              class="pcb-row",
              ids.map(i => {
                pcb_button(
                  emit,
                  "part:\{i}",
                  ps(parts[i], "reference"),
                  disabled=m.busy || !m.matched(),
                )
              }),
            ),
            if grouped {
              span("")
            } else {
              details([
                summary(
                  "\{ps(part,"side")} · \{ps(part,"rotation_degrees")}° · Position evidence",
                ),
                pre(class="pcb-json", part.stringify(indent=2)),
              ])
            },
          ]),
        ])
      }),
    ],
  )
}

///|
fn pcb_focus_view(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let svg = ps(pg(m.focus, "result"), "svg")
  let related = m.related()
  let row = m.review.rows.get(m.finding).unwrap_or(@json.null)
  div(id="pcb-focus", attrs=attrs([("tabindex", "-1")]), class="pcb-results", [
    if m.finding >= 0 {
      div(class="pcb-source-card", [
        h3("Finding #\{m.finding+1} · \{pcb_rule(row)}"),
        p(ps(row, "description")),
        div(
          class="pcb-row",
          [
            pcb_button(emit, "return-finding", "Back to findings"),
            ..related
            .filter(i => i != m.finding)
            .map(i => {
              pcb_button(emit, "finding:\{i}", "Also #\{i+1}", disabled=m.busy)
            }),
          ],
        ),
      ])
    } else {
      h3("Selected source objects")
    },
    div(class="pcb-detail", [
      if svg.is_empty() {
        p("No drawable anchor. See source and report evidence.")
      } else {
        pcb_svg(svg, "100")
      },
      div(
        class="pcb-results",
        [
          ..m
          .objects()
          .mapi((i, obj) => {
            let item = pg(obj, "item")
            let ev = pg(obj, "evidence")
            let start = pn(ev, "start_utf16").to_int()
            let end = pn(ev, "end_utf16_exclusive").to_int()
            if pg(obj, "resolved") != Json::boolean(true) {
              return div(class="pcb-source-card", [
                strong("Unresolved · missing or ambiguous ID"),
                p("Reported anchor only. Check the object in the source."),
                code(item.stringify()),
              ])
            }
            div(class="pcb-source-card", [
              strong(
                "\{i+1} · \{ps(obj,"kind")} \{ps(obj,"reference")} \{ps(obj,"pin")} · \{ps(obj,"net")}",
              ),
              p(
                "\{ps(item,"description")} \{pg(obj,"layers").stringify()} \{m.pick_layer}",
              ),
              p(
                "Anchor \{pg(obj,"anchor_mm").stringify()} mm · \{ps(obj,"regions")} copper fragments",
              ),
              if ps(obj, "kind") == "fp_poly" && pn(obj, "mask_vertices") > 0 {
                p(
                  "Pink · filled source mask polygon over nearby copper. Inspect final artwork separately.",
                )
              } else if ps(obj, "kind") == "fp_poly" {
                p(
                  "Unsupported graphic contour. Check the layer and original declaration.",
                )
              } else if pn(obj, "regions") == 0 {
                p("No copper shape modeled for this object.")
              } else {
                span("")
              },
              code(ps(obj, "uuid")),
              div(class="pcb-row", [
                pcb_button(
                  emit,
                  "evidence:\{start}:\{end.min(start+4096)}",
                  "Source line \{ps(ev,"line")}\{if end-start>4096 {" · excerpt"}else{""}}",
                  disabled=m.busy,
                ),
                if !ps(obj, "reference").is_empty() {
                  pcb_button(
                    emit,
                    "bom:\{i}",
                    "Inventory",
                    disabled=!m.matched(),
                  )
                } else {
                  span("")
                },
                if !ps(obj, "net").is_empty() {
                  pcb_button(emit, "follow:\{i}", "Follow net", disabled=m.busy)
                } else {
                  span("")
                },
              ]),
            ])
          }),
        ],
      ),
    ]),
    if m.excerpt != "" {
      pre(class="pcb-json", m.excerpt)
    } else {
      span("")
    },
    if known_elf(pcb_digest(m.catalog)) &&
      m.objects().get(0) is Some(o) &&
      !ps(o, "reference").is_empty() {
      a(
        class="button",
        target=Blank,
        rel="noopener",
        escape=true,
        href="/#workspace=circuits&page=explore&board=elf&land=\{pcb_encode(ps(o,"reference"))}&pin=\{pcb_encode(ps(o,"pin"))}",
        "Open in 3D lab ↗",
      )
    } else {
      span("")
    },
    details([
      summary("Record a finding or part alternative"),
      pcb_input(
        emit,
        "alternative",
        "Candidate manufacturer / MPN, if any",
        m.journal.alternative,
      ),
      pcb_input(
        emit,
        "review_note",
        "Source, footprint, orientation or follow-up",
        m.journal.note,
      ),
      p(
        "Applies only to this exact selection. Purchasing and fabrication remain on hold.",
      ),
      pcb_button(
        emit,
        "annotate",
        "Save review note",
        disabled=m.busy || m.journal.note.trim().is_empty(),
      ),
    ]),
    pcb_button(emit, "clear-focus", "Clear selection", disabled=m.busy),
  ])
}
