///|
/// Use the saved track index for cross-sections. Ground distance is a
/// different observation from uncovered length under the two launches.
fn o_transfers(d : T1Layout, url : String, socket~ : Bool = false) -> Html {
  let rows = []
  for i, t in d.traces {
    if t.layer != "via" ||
      !(t.net.has_prefix("TYPEC0_RX1_") ||
      t.net.has_prefix("USB3_OTG0_SSRX1_") ||
      (t.net == "VBUS_TYPEC0" && t.x < 5500 && t.y > 66000 && t.y < 68000)) {
      continue
    }
    let link = url + "copper&net=" + pcb_encode(t.net) + "&via=" + i.to_string()
    let (at, gap) = match @opt.nearest_ground(t, d.parts, d.traces) {
      Some((x, y, mm)) => (u_xy(x, y), pi_round3(mm))
      None => ("Unknown", "—")
    }
    rows.push(
      tr([
        td([a(escape=true, href=link, t.net)]),
        td(u_xy(t.x, t.y)),
        td(at),
        td(gap),
      ]),
    )
  }
  details([
    summary("SSRX1 and adjacent VBUS · inspect through vias"),
    p(
      if socket {
        "Select a transfer to inspect its cross-section. The two VBUS transfers share a ground via near J33."
      } else {
        "Select a transfer to open its cross-section. The J33 ground relocation increases the distance to the nearest ground barrel for two VBUS vias. Check the supply return separately from the signal screen."
      },
    ),
    table([
      thead([
        tr([
          th("Open via"),
          th("Transfer"),
          th("Nearest ground"),
          th("Distance · mm"),
        ]),
      ]),
      tbody(rows),
    ]),
    p(
      "Ground width totals use routed segments. The sum of their estimated resistances excludes parallel paths through the pours. It cannot predict the voltage drop at J33.",
    ),
  ])
}
