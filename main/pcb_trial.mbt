///|
fn pullup_signal(part : Json) -> Json? {
  let pads = pa(pg(part, "pads"))
  guard ps(part, "reference").has_prefix("R") &&
    pads.length() == 2 &&
    pn(part, "total_pads") == 2 &&
    pads.any(p => ps(p, "net") == "VCC_3V3") &&
    pads.filter(p => ps(p, "net") != "VCC_3V3") is [signal] &&
    !["", "GND"].contains(ps(signal, "net")) &&
    @lab.electrical_value(ps(part, "value"), "resistor") is Some(r) &&
    r.is_finite() &&
    r > 0 else {
    return None
  }
  Some(signal)
}

///|
fn dc_outcome(s : Study, value : String) -> Json? {
  guard ["open", "low", "removed", "removed-low"].contains(s.load) &&
    pcb_resistor(s, value) is Some(result) &&
    result.issues.is_empty() else {
    return None
  }
  let current = if result.branches is [b] {
    b.amps.map(a => a.abs() * 1000)
  } else {
    Some(0.0)
  }
  let v = @lab.net_voltage(result.nets, "node")
  Some({
    "voltage": measured(v, "V"),
    "current": measured(current, "mA"),
    "volts": match v {
      Some(n) => Json::number(n)
      None => @json.null
    },
    "milliamps": match current {
      Some(n) => Json::number(n)
      None => @json.null
    },
  })
}

///|
fn copper_record(trial : Json, report : Json) -> Json {
  let result = pg(report, "result")
  let item : Json = {
    "solver": "saved-copper/2",
    "trial": trial,
    "boundary": "Saved fills and all copper layers. No zone refill or device internals.",
    "edit": pg(result, "edit"),
    "before": ps(result, "before"),
    "after": ps(result, "after"),
    "copy_sha256": pcb_digest(pg(result, "copy")),
  }
  if trial is { "scope": "pair", .. } && item is Object(fields) {
    fields["solver"] = "saved-copper/3"
    fields["pair"] = pg(result, "pair")
    fields["question"] = Json::string(copper_question(ps(trial, "change")))
    fields["scored"] = if ps(trial, "change") == "bridge" {
      "whole"
    } else {
      "pair"
    }
  }
  item
}

///|
fn dc_record(part : Json, study : Study, legacy~ : Bool = false) -> Json? {
  let load = if !legacy && ["low", "removed-low"].contains(study.load) {
    "low"
  } else {
    "open"
  }
  let baseline = { ..Study::new(), load, }
  // A removed resistor has no substitute value. Keep the draft in the editor.
  let study = if !legacy && study.load.has_prefix("removed") {
    { ..study, resistance: "", }
  } else {
    study
  }
  let value = ps(part, "value")
  guard pullup_signal(part) is Some(signal) &&
    dc_outcome(study, value) is Some(after) &&
    dc_outcome(baseline, value) is Some(before) else {
    return None
  }
  let trial : Json = {
    "kind": "pullup",
    "reference": ps(part, "reference"),
    "original": value,
    "span": pg(part, "evidence"),
    "rail_volts": 3.3,
    "signal": ps(signal, "net"),
    "load": study.load,
    "resistance": study.resistance,
  }
  if !legacy && trial is Object(fields) {
    fields["baseline_load"] = Json::string(load)
    let delta = pn(after, "milliamps") - pn(before, "milliamps")
    return Some({
      "question": "How do node voltage and resistor current change with the same load?",
      "solver": "moonwatt-linear-dc/2",
      "trial": trial,
      "boundary": "Ideal 3.3 V rail. Original and edited resistor under the same load. No other loads or module internals.",
      "before": before,
      "after": after,
      "delta_ma": delta,
    })
  }
  Some({
    "solver": "moonwatt-linear-dc/1",
    "trial": trial,
    "boundary": "Ideal 3.3 V rail. Baseline is the original resistor and high impedance. No other loads or module internals.",
    "before": before,
    "after": after,
  })
}

///|
fn copper_question(change : String) -> String {
  if change == "bridge" {
    "What will happen to the whole TX net?"
  } else {
    "Will these two lands still connect in the edited copy?"
  }
}

///|
fn Journal::remember(j : Journal, item : Json) -> Journal {
  let history = j.history.filter(previous => previous != item)
  if history.length() >= 12 {
    ignore(history.remove(0))
  }
  history.push(item)
  { ..j, history, }
}

///|
fn PcbInspector::keep_dc(m : PcbInspector) -> PcbInspector {
  guard m.loaded &&
    !m.busy &&
    pcb_digest(m.catalog) == pcb_digest(m.component) &&
    dc_record(pg(m.component, "result"), m.study) is Some(item) else {
    return m
  }
  {
    ..m,
    journal: m.journal.remember(item),
    notice: "DC comparison kept. Export the case to save this session.",
  }
}

///|
fn PcbInspector::active_experiments(m : PcbInspector) -> Array[Json] {
  let entries = []
  if m.loaded &&
    pcb_digest(m.circuit.report) == pcb_digest(m.catalog) &&
    m.circuit.node_record() is Some(e) &&
    ps(pg(e, "after"), "state") != "invalid" {
    entries.push(e)
  }
  if m.loaded &&
    m.study.experiment != @json.null &&
    pcb_digest(m.study.experiment) == pcb_digest(m.catalog) {
    entries.push(copper_record(m.copper_trial(), m.study.experiment))
  }
  if m.loaded &&
    pcb_digest(m.component) == pcb_digest(m.catalog) &&
    dc_record(pg(m.component, "result"), m.study) is Some(dc) {
    entries.push(dc)
  }
  entries
}

///|
fn PcbInspector::experiment_records(m : PcbInspector) -> Array[Json] {
  if !m.loaded {
    return []
  }
  let saved = m.journal.history
  let prior = m.inherited()
  let current = saved + m.active_experiments().filter(e => !saved.contains(e))
  prior + current.filter(e => !prior.contains(e))
}

///|
fn PcbInspector::inherited(m : PcbInspector) -> Array[Json] {
  if m.journal.continuing && m.can_replay() {
    m.journal.trials()
  } else {
    []
  }
}

///|
fn PcbInspector::with_origin(
  m : PcbInspector,
  c : CircuitStudy,
) -> CircuitStudy {
  for item in m.inherited() {
    let trial = pg(item, "trial")
    if pg(trial, "view") == c.view() {
      return { ..c, parent: pcb_hash(trial.stringify()), }
    }
  }
  c
}

///|
fn PcbInspector::continue_case(m : PcbInspector) -> PcbInspector {
  if !m.can_replay() || m.journal.trials().is_empty() {
    return m
  }
  let next = { ..m, journal: { ..m.journal, continuing: true, }, }
  {
    ..next,
    circuit: next.with_origin(next.circuit),
    notice: "Historical trials included. Inspect a saved model, change it and keep the new trial.",
  }
}

///|
fn Journal::trials(j : Journal) -> Array[Json] {
  if ps(j.record, "schema") == "moonwatt.case.v2" {
    pa(pg(j.record, "experiments"))
  } else {
    []
  }
}

///|
fn PcbInspector::rerun_trial(
  m : PcbInspector,
  index : Int32,
  emit : @rabbita.Emit[PcbMsg],
) -> (PcbInspector, @rabbita.Cmd) {
  guard !m.busy &&
    m.can_replay() &&
    index >= 0 &&
    m.journal.trials().get(index) is Some(item) else {
    return (
      {
        ..m,
        error: "Open the recorded source and report before running the experiment.",
      },
      @rabbita.none,
    )
  }
  let command : Json = {
    "command": "replay",
    "digest": pcb_digest(m.catalog),
    "trial": pg(item, "trial"),
    "case": index,
  }
  (
    {
      ..m,
      busy: true,
      error: "",
      journal: { ..m.journal, rerun: @json.null, },
      notice: "Recomputing the saved experiment on the matching source…",
    },
    pcb_effect(command, emit),
  )
}

///|
fn PcbInspector::receive_trial(m : PcbInspector, reply : Json) -> PcbInspector {
  let trial = pg(reply, "trial")
  let report = pg(reply, "report")
  let index = pn(reply, "case").to_int()
  let invalid = {
    ..m,
    busy: false,
    journal: { ..m.journal, rerun: @json.null, },
    error: "This experiment no longer matches its source, model or settings.",
  }
  guard m.can_replay() &&
    index >= 0 &&
    m.journal.trials().get(index) is Some(saved) &&
    pg(saved, "trial") == trial &&
    pcb_digest(report) == pcb_digest(m.catalog) else {
    return invalid
  }
  let result = pg(report, "result")
  let fresh = match ps(trial, "kind") {
    "copper" => {
      guard ps(result, "net") == ps(trial, "net") &&
        ps(result, "change") == ps(trial, "change") &&
        ps(result, "offset") == ps(trial, "offset") else {
        return invalid
      }
      copper_record(trial, report)
    }
    "island" => {
      guard CircuitStudy::restore(pg(trial, "view")) is Some(c) &&
        { ..c, report, }.node_record() is Some(item) &&
        pg(item, "trial") == trial else {
        return invalid
      }
      item
    }
    "pullup" => {
      let s = {
        ..Study::new(),
        resistance: ps(trial, "resistance"),
        load: ps(trial, "load"),
      }
      guard dc_record(
          result,
          s,
          legacy=pg(trial, "baseline_load") == @json.null,
        )
        is Some(value) &&
        pg(value, "trial") == trial else {
        return invalid
      }
      value
    }
    _ => return invalid
  }
  let rerun : Json = { "index": index, "same": fresh == saved, "result": fresh }
  {
    ..m,
    tab: "compare",
    busy: false,
    error: "",
    journal: { ..m.journal, rerun, },
    notice: "Fresh calculation complete. No source data changed.",
  }
}
