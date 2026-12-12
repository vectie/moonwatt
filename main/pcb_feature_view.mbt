///|
fn Review::feature_rows(r : Review) -> Array[Int32] {
  let ids = if r.feature == "individual" {
    pg(r.features, "individual")
  } else {
    let group = pa(pg(r.features, "groups"))
      .iter()
      .filter(g => ps(g, "uuid") == r.feature)
      .next()
      .unwrap_or(@json.null)
    pg(group, "indices")
  }
  pa(ids).filter_map(x => {
    match x {
      Number(n, ..) => Some(n.to_int())
      _ => None
    }
  })
}

///|
fn pcb_feature_view(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let r = m.review
  if r.features == @json.null {
    return pcb_button(
      emit,
      "features",
      "Group errors by physical feature",
      disabled=m.busy,
    )
  }
  let groups = pa(pg(r.features, "groups"))
  let counts : Map[String, Int32] = Map([])
  let choices = [("", "All physical features")]
  let mut selected = ""
  for g in groups {
    let title = ps(g, "title")
    counts[title] = counts.get(title).unwrap_or(0) + 1
    let obj = pg(g, "object")
    let id = ps(g, "uuid")
    let name = "\{title} · \{ps(obj,"reference")}\{ps(obj,"net")} · L\{ps(pg(obj,"evidence"),"line")} · \{pa(pg(g,"indices")).length()} rows"
    choices.push((id, name))
    if id == r.feature {
      selected = ps(g, "rule")
    }
  }
  let remaining = pa(pg(r.features, "individual")).length()
  choices.push(("individual", "Individual checks · \{remaining} rows"))
  div(class="pcb-source-card", [
    strong(
      "\{counts.get("Non-plated hole").unwrap_or(0)} holes · \{counts.get("Copper zone").unwrap_or(0)} zones · \{counts.get("Mask polygon").unwrap_or(0)} mask polygons",
    ),
    pcb_select(emit, "feature", "Physical feature", r.feature, choices),
    p(
      match selected {
        "hole_clearance" =>
          "Compare the drill edge against each nearby layer. The reported position may be an anchor."
        "starved_thermal" =>
          "Inspect each pad and its retained thermal spokes. Recheck after refilling in the source tool."
        "solder_mask_bridge" =>
          "Compare the pink mask opening with each affected item and the final plotted mask."
        _ =>
          "One group can explain several reports. Every original row remains open. Choose All findings to include warnings."
      },
    ),
  ])
}
