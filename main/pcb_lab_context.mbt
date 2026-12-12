///|
/// The fragment contains proposed assumptions. It carries no authority
/// to connect terminals or to modify a loaded study.
fn lab_fragment(m : Model) -> String {
  if m.page != "explore" || m.board != "elf" {
    return ""
  }
  let context : Json = {
    "supply": m.hardware_supply_net,
    "volts": m.hardware_supply,
    "edits": m.hardware_edits.filter(e => @lab.hardware_family(e.id) == "elf"),
    "jumpers": active_jumpers(m).map(pair => pair.1.a + " ↔ " + pair.1.b),
  }
  "&study=" + pcb_encode(context.stringify())
}

///|
fn PcbInspector::lab_target(
  m : PcbInspector,
  result : Json,
  edit : Json,
) -> Json? {
  let id = ps(edit, "id")
  guard m.loaded &&
    known_elf(pcb_digest(m.catalog)) &&
    pcb_digest(m.circuit.report) == pcb_digest(m.catalog) &&
    m.circuit.settings.get("node-mode") == Some("copper") &&
    pa(pg(pg(m.catalog, "result"), "components")).filter(p => {
      ps(p, "reference") == id
    })
    is [_] &&
    pa(pg(result, "rows")).filter(r => ps(pg(r, "land"), "reference") == id)
    is [row] &&
    pg(row, "dnp") == Json::boolean(false) &&
    ps(row, "to") != "" &&
    @lab.elf_components().filter(x => x.id == id) is [c] &&
    c.pins.length() == 2 &&
    m.circuit.pin() is Some(pin) else {
    return None
  }
  let land = pg(row, "land")
  let far = pg(land, "far")
  let near = pa(pg(result, "nodes")).filter(n => pg(n, "id") == pg(row, "from"))
  guard near is [node] &&
    c.value == ps(land, "value") &&
    c.kind == ps(land, "kind") &&
    ps(land, "pin") != ps(far, "pin") &&
    ps(pin, "net") != "" &&
    c.pins.any(p => p.number == ps(land, "pin") && p.net == ps(node, "net")) &&
    c.pins.any(p => p.number == ps(far, "pin") && p.net == ps(far, "net")) &&
    (
      edit is { "enabled": false, .. } ||
      (
        edit is { "enabled": true, .. } &&
        @lab.electrical_value(ps(edit, "value"), c.kind) is Some(_)
      )
    ) else {
    return None
  }
  Some(land)
}

///|
fn PcbInspector::apply_lab_edit(m : PcbInspector, i : Int32) -> PcbInspector {
  guard i >= 0 &&
    pa(pg(m.lab_context, "edits")).get(i) is Some(edit) &&
    m.circuit.node_record() is Some(record) &&
    m.lab_target(pg(record, "after"), edit) is Some(land) else {
    return m
  }
  let id = ps(land, "offset")
  let c = m.circuit
    .set(
      "node-remove-" + id,
      if edit is { "enabled": true, .. } {
        "no"
      } else {
        "yes"
      },
    )
    .set("node-value-" + id, ps(edit, "value"))
  { ..m, circuit: c, notice: "Applied one verified lab edit to the model.", }
}

///|
fn lab_comparison(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  result : Json,
) -> Html {
  let ctx = m.lab_context
  guard ps(ctx, "supply") != "" else { return span("") }
  let edits = pa(pg(ctx, "edits"))
  div(
    class="pcb-source-card",
    [
      strong(
        "3D lab assumptions · \{ps(ctx,"supply")} = \{ps(ctx,"volts")} V · GND = 0 V",
      ),
      p(
        "The lab uses catalog assignments. The local study below uses saved copper. Supplies and jumpers stay separate. Apply a value or removal only after both terminals match.",
      ),
      ..pa(pg(ctx, "jumpers")).map(w => {
        p(
          match w {
            String(s) => "Lab jumper · " + s
            _ => ""
          },
        )
      }),
      ..edits.mapi((i, e) => {
        let label = ps(e, "id") +
          " · " +
          (if e is { "enabled": false, .. } {
            "removed"
          } else {
            ps(e, "value")
          })
        if m.lab_target(result, e) is Some(_) {
          pcb_button(emit, "lab-edit:\{i}", "Apply " + label, disabled=m.busy)
        } else {
          p(label + " · no verified editable match in this selection")
        }
      }),
    ],
  )
}
