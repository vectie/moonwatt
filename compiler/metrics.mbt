///|
#derive(FromJson, ToJson, Eq)
pub(all) struct Metrics {
  parts : Int32
  fitted : Int32
  nets : Int32
  pads : Int32
  mm : Double
  vias : Int32
  segments : Int32
  can_mm : Double
  supply_mm : Double
  return_risks : Int32
  hold : Int32
  tbd : Int32
}

///|
pub fn measure(d : Design, spec : Spec) -> Metrics {
  let mut mm = 0.0
  let mut supply = 0.0
  let mut can = 0.0
  let mut vias = 0
  let mut risks = 0
  for t in d.traces {
    if t.layer == "via" {
      vias += 1
      if (spec.signals.contains(t.net) || @opt.can_control(t.net)) &&
        @opt.reference_gap(t, d.parts, d.traces).unwrap_or(999.0) > 1.5 {
        risks += 1
      }
    } else {
      let len = @opt.length(t)
      mm += len
      if spec.rails.any(r => r.0 == t.net) {
        supply += len
      }
      if @opt.can_control(t.net) {
        can += len
      }
    }
  }
  let parts = d.parts
  {
    parts: parts.length(),
    fitted: parts.filter(p => p.fit == "FIT" || p.fit == "HOLD").length(),
    nets: d.nets.length(),
    pads: d.pins.length(),
    mm,
    vias,
    segments: d.traces.length() - vias,
    can_mm: can,
    supply_mm: supply,
    return_risks: risks,
    hold: parts.filter(p => p.fit == "HOLD").length(),
    tbd: parts.filter(p => p.mpn.has_prefix("TBD")).length(),
  }
}

///|
pub fn score(m : Metrics, w : Weights) -> Double {
  m.mm * w.mm +
  m.vias.to_double() * w.via +
  m.fitted.to_double() * w.part +
  m.segments.to_double() * w.corner
}

///|
pub fn improve(base : Metrics, m : Metrics, w : Weights) -> Bool {
  m.vias <= base.vias &&
  m.mm <= base.mm &&
  m.supply_mm <= base.supply_mm + 0.001 &&
  m.can_mm <= base.can_mm + 0.001 &&
  m.return_risks <= base.return_risks &&
  score(m, w) < score(base, w)
}
