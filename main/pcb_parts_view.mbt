///|
fn part_question(part : Json) -> String {
  let value = ps(part, "value")
  let symbol = ps(pg(part, "source_fields"), "symbol")
  let reference = ps(part, "reference")
  let prefix = "\{reference} · value \{if value=="" {"unspecified"} else {value}} · library symbol \{symbol}. "
  if ps(part, "footprint").to_lower().contains("socket") {
    prefix + "Check the mating connector, height, keying and pin 1."
  } else if value != symbol && value != "" && symbol != "" {
    prefix +
    "Labels differ. Check the marking or original BOM before deciding the variant. A symbol can cover several parts."
  } else {
    prefix + "Missing specification. Check the source BOM, marking and package."
  }
}

///|
fn pcb_library_view(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  parts : Array[Json],
) -> Html {
  let lib = m.library
  let missing = parts
    .mapi((i, _) => i)
    .filter(i => {
      ps(parts[i], "populate") == "assemble" &&
      ps(parts[i], "specification") == ""
    })
  div(class="pcb-results", [
    details(
      [
        summary(
          "Parts research · local records \{lib.entries.length()} · import or export",
        ),
        p(
          "Records are unverified references. A match reuses research only. No purchasing code, placement or simulation is changed.",
        ),
        label(class="pcb-field", [
          span("Parts library JSON"),
          input(id="pcb-part-library", input_type=@html.File, accept=".json"),
        ]),
        div(class="pcb-row", [
          pcb_button(emit, "import-research", "Merge library", disabled=m.busy),
          pcb_button(
            emit,
            "export-research",
            "Export parts library",
            disabled=lib.entries.is_empty(),
          ),
        ]),
        if lib.removed != @json.null {
          pcb_button(
            emit,
            "undo-removal",
            "Undo removal of \{ps(pg(lib.removed,"fields"),"part-mpn")}",
            disabled=m.busy,
          )
        } else {
          span("")
        },
        ..lib.entries.mapi((i, e) => {
          details([
            summary("\{ps(pg(e,"fields"),"part-mpn")} · \{ps(e,"reference")}"),
            pcb_candidate(e),
            pcb_button(
              emit,
              "remove-candidate:\{i}",
              "Remove candidate \{ps(pg(e,"fields"),"part-mpn")} · \{ps(e,"reference")}",
              disabled=m.busy,
            ),
          ])
        }),
      ],
    ),
    if !missing.is_empty() {
      details(
        [
          summary(
            "Resolve missing specifications · \{missing.map(i=>ps(parts[i],"reference")).join(", ")}",
          ),
          ..missing.map(i => {
            div(class="pcb-entry", [
              p(part_question(parts[i])),
              pcb_button(
                emit,
                "research:\{i}",
                "Review \{ps(parts[i],"reference")}",
                disabled=!m.matched(),
              ),
            ])
          }),
        ],
      )
    } else {
      span("")
    },
    if lib.position >= 0 &&
      m.matched() &&
      parts.get(lib.position) is Some(part) &&
      ps(part, "populate") == "assemble" {
      let key = @investigation.research_signature(part)
      let matches = lib.lookup(part, m.journal.report_hash)
      let complete = can_share_research(part)
      let refs = parts.filter(p => {
        ps(p, "populate") == "assemble" &&
        @investigation.research_signature(p) == key
      })
      div(
        id="part-research",
        class="pcb-source-card",
        [
          h3("Research · \{ps(part,"reference")} · \{ps(part,"value")}"),
          p(
            "\{ps(part,"footprint")} · \{ps(part,"specification")} · stock \{ps(pg(part,"source_fields"),"存货编码")} · symbol \{ps(pg(part,"source_fields"),"symbol")}",
          ),
          if complete {
            p(
              "Exact specification · \{refs.length()} positions · \{refs.map(p=>ps(p,"reference")).join(", ")}",
            )
          } else {
            p(
              part_question(part) +
              " Research stays with this position and report.",
            )
          },
          p(
            "Check side, rotation, pad fit and pin 1 separately on each position. Record the result on its source object.",
          ),
          div(class="pcb-row", [
            pcb_button(
              emit,
              "part:\{lib.position}",
              "Inspect position \{ps(part,"reference")}",
              disabled=m.busy,
            ),
            pcb_button(emit, "research:-1", "Close research"),
          ]),
          ..matches.map(pcb_candidate),
          h3("Add candidate evidence"),
          div(
            class="pcb-detail",
            research_fields.map(pair => {
              pcb_input(
                emit,
                pair.0,
                pair.1,
                lib.draft.get(pair.0).unwrap_or(""),
              )
            }),
          ),
          pcb_button(
            emit,
            "save-research",
            "Save candidate research",
            disabled=m.busy,
          ),
        ],
      )
    } else {
      span("")
    },
  ])
}

///|
fn pcb_candidate(e : Json) -> Html {
  let fields = pg(e, "fields")
  div(
    class="pcb-source-card",
    [
      strong("Unverified candidate · \{ps(fields,"part-mpn")}"),
      ..research_fields
      .filter(pair => ps(fields, pair.0) != "")
      .map(pair => p("\{pair.1} · \{ps(fields,pair.0)}")),
      p("Recorded at \{ps(e,"reference")} · source and report"),
      code(ps(e, "design")),
      code(ps(e, "report")),
      code(pg(e, "signature").stringify()),
    ],
  )
}
