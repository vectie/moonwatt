///|
/// A reference must be a specific land on a verified, driven island.
/// Reading this list cannot add a source or alter the branch calculation.
fn observation_refs(result : Json) -> Array[(String, String)] {
  let refs : Array[(String, String)] = [("", "Select a driven far pad")]
  for r in pa(pg(result, "rows")) {
    let land = pg(r, "land")
    let far = pg(land, "far")
    if ps(r, "to") != "" &&
      pg(r, "dnp") == Json::boolean(false) &&
      pg(r, "removed") == Json::boolean(false) &&
      voltage_input(ps(r, "boundary")) is Some(v) {
      refs.push(
        (
          ps(far, "offset"),
          "\{ps(land,"reference")}:\{ps(far,"pin")} · L\{ps(pg(far,"evidence"),"line")} · \{node_voltage(Some(v))}",
        ),
      )
    }
  }
  refs
}

///|
fn CircuitStudy::observation(c : CircuitStudy, result : Json) -> Json {
  let get = fn(key : String) {
    c.settings.get("node-observe-" + key).unwrap_or("")
  }
  let raw = get("volts")
  let reference_id = get("reference")
  let note = get("conditions")
  let err = get("uncertainty")
  if raw == "" &&
    reference_id == "" &&
    note == "" &&
    err == "" &&
    get("match") != "same" {
    return @json.null
  }
  fn pending(why : String) -> Json {
    { "state": "incomparable", "message": why }
  }
  guard pg(result, "volts") is Number(v, ..) else {
    return pending("A solved DC model is required.")
  }
  guard reference_id != "" &&
    observation_refs(result).filter(p => p.0 == reference_id) is [(_, title)] &&
    pa(pg(result, "rows")).filter(r => {
      ps(pg(pg(r, "land"), "far"), "offset") == reference_id
    })
    is [row] &&
    voltage_input(ps(row, "boundary")) is Some(zero) else {
    return pending("Choose the exact driven reference pad.")
  }
  guard voltage_input(raw) is Some(measured) &&
    voltage_input(err) is Some(uncertainty) &&
    uncertainty >= 0 else {
    return pending(
      "Enter a finite voltage and nonnegative absolute uncertainty in V.",
    )
  }
  guard !note.trim().is_empty() && get("match") == "same" else {
    return pending(
      "Describe the conditions and confirm the same DC supply and load.",
    )
  }
  let expected = v - zero
  let delta = measured - expected
  {
    "state": "comparable",
    "reference": title,
    "offset": reference_id,
    "conditions": note,
    "measured_v": measured,
    "uncertainty_v": uncertainty,
    "predicted_v": expected,
    "difference_v": delta,
    "message": "\{title} · observed \{node_voltage(Some(measured))} ± \{node_voltage(Some(uncertainty))} · predicted \{node_voltage(Some(expected))} · observed minus predicted \{node_voltage(Some(delta))}",
  }
}

///|
fn observation_view(
  emit : @rabbita.Emit[PcbMsg],
  c : CircuitStudy,
  item : Json,
) -> Html {
  let get = fn(key : String) {
    c.settings.get("node-observe-" + key).unwrap_or("")
  }
  let observation = pg(item, "observation")
  let result = pg(item, "after")
  details(class="pcb-source-card", [
    summary(
      if observation == @json.null {
        "Compare a DC observation"
      } else {
        "DC observation · " + ps(observation, "state")
      },
    ),
    p(
      "Optional manual record for the selected probe. Compare probe minus reference. The voltage and uncertainty stay outside the solver.",
    ),
    pcb_select(
      emit,
      "node-observe-reference",
      "Reference land",
      get("reference"),
      observation_refs(result),
    ),
    div(class="pcb-row", [
      pcb_input(emit, "node-observe-volts", "Observed DC · V", get("volts")),
      pcb_input(
        emit,
        "node-observe-uncertainty",
        "Uncertainty · ± V",
        get("uncertainty"),
      ),
    ]),
    pcb_input(
      emit,
      "node-observe-conditions",
      "Conditions · supply, load and instrument",
      get("conditions"),
    ),
    pcb_select(
      emit,
      "node-observe-match",
      "Operating conditions",
      get("match"),
      [("", "Unknown or different"), ("same", "Same DC supply and load")],
    ),
    if observation != @json.null {
      div([
        strong(
          if ps(observation, "state") == "comparable" {
            "Manual comparison"
          } else {
            "Not comparable"
          },
        ),
        p(ps(observation, "message")),
        pcb_button(emit, "clear-observation", "Clear observation"),
      ])
    } else {
      span("")
    },
  ])
}
