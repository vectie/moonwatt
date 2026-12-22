///|
/// The bus is one named electrical node. Each branch terminates on the
/// matching pins of one footprint. No series order is inferred from XY.
fn u_circuit(
  emit : @rabbita.Emit[T1Msg],
  d : T1Layout,
  m : T1Desk,
  piece : @t1.Part,
) -> Html {
  let net = m.net
  let mate = t1_mate(m)
  let rows = []
  let mut pads = 0
  for part in d.parts {
    if net == "" && piece.id != part.id {
      continue
    }
    let pins = part.pads.filter(a => {
      a.net == net && (net != "" || a.id == m.plot.pad)
    })
    if pins.is_empty() {
      continue
    }
    pads += pins.length()
    let next : Set[String] = Set([])
    for a in part.pads {
      if a.net != "" && a.net != net {
        next.insert(a.net)
      }
    }
    let links = next.to_array()
    links.sort()
    let active = part.id == piece.id
    let branch = div(
      class="u-branch" + (if active { " selected" } else { "" }),
      [
        div(
          class="u-ends",
          pins.map(a => {
            button(
              title=part.id + ":" + a.id + " · " + a.name,
              attrs=attrs([
                ("aria-pressed", (active && a.id == m.plot.pad).to_string()),
              ]),
              on_click=emit(SetT1("pad", part.id + ":" + a.id)),
              [
                strong(a.id),
                ..if a.name == a.id || a.name == "" {
                  []
                } else {
                  [span(a.name)]
                },
              ],
            )
          }),
        ),
        button(class="u-device", on_click=emit(PickT1(part.id)), [
          strong([span(part.id), u_symbol(@studio.family(part))]),
          span(part.value),
          code(part.footprint + " · " + part.fit),
        ]),
        if links.length() > 1 {
          select(
            attrs=attrs([("aria-label", "Other nets on " + part.id)]),
            on_change=emit.map(s => SetT1("pad", s)),
            [
              option(
                value="",
                selected=true,
                disabled=true,
                links.length().to_string() + " other nets",
              ),
              ..links.map(n => {
                let pad = part.pads.iter().find_first(a => a.net == n).unwrap()
                option(value=part.id + ":" + pad.id, n)
              }),
            ],
          )
        } else if links is [n] {
          let pad = part.pads.iter().find_first(a => a.net == n).unwrap()
          button(
            class="u-beyond",
            title="Follow " + part.id + ":" + pad.id,
            on_click=emit(SetT1("pad", part.id + ":" + pad.id)),
            [desk_icon("arrow"), span(n)],
          )
        } else {
          span("")
        },
      ],
    )
    if active {
      rows.insert(0, branch)
    } else {
      rows.push(branch)
    }
  }
  div(class="u-work", [
    div(class="u-tools", [
      h2([
        desk_icon("circuit"),
        span(if net == "" { "Unassigned pad" } else { net }),
      ]),
      span(
        pads.to_string() +
        " pads · " +
        rows.length().to_string() +
        " footprints",
      ),
      if mate != "" {
        let pad = t1_mate_pin(m, piece, mate)
        button(
          on_click=emit(
            if pad is Some(a) {
              SetT1("pad", piece.id + ":" + a.id)
            } else {
              SetT1("net", mate)
            },
          ),
          "Pair · " + mate,
        )
      } else {
        span("")
      },
    ]),
    div(class="u-schematic", [
      if net == "" {
        p(
          "No electrical net is assigned. Choose a connected pin to follow its circuit.",
        )
      } else {
        div(class="u-root", [
          span(net),
          code(
            if m.synthesis {
              "T2 / " + m.t2_letter()
            } else if m.t2 {
              "T2"
            } else {
              "T1 / U"
            },
          ),
        ])
      },
      div(class=if net != "" { "u-bus" } else { "u-nc" }, rows),
    ]),
    div(class="u-status", [
      span("Design netlist"),
      span("Pick a pad or follow a branch to the next net"),
    ]),
  ])
}

///|
fn u_symbol(kind : String) -> Html {
  let shape = match kind {
    "Resistor" => "M0 9H9L12 3 18 15 24 3 30 15 36 3 39 9H48"
    "Capacitor" | "Radial" => "M0 9H21M21 1V17M27 1V17M27 9H48"
    "Inductor" | "Ferrite bead" =>
      "M0 9H6a6 6 0 0 1 12 0a6 6 0 0 1 12 0a6 6 0 0 1 12 0H48"
    "Fuse" => "M0 9H48M10 4H38V14H10Z"
    _ => return span("")
  }
  @svg.svg(width=48, height=18, view_box="0 0 48 18", [
    @svg.path(d=shape, fill="none", stroke="currentColor", stroke_width=2),
  ])
}
