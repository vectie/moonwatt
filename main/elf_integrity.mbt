///|
/// Copper projections use front-datum pad centres. Sum BOTH planar distances
/// for ranking, never interpret the result as routed length or loop area.
fn PowerStudy::pad_span(s : PowerStudy, cap : Json) -> Double {
  let mut span = 0.0
  for field in ["a", "b"] {
    let a = s.pad(ps(s.site, field))
    let b = s.pad(ps(cap, field))
    let dx = pn(a, "x") - pn(b, "x")
    let dy = pn(a, "y") - pn(b, "y")
    span += (dx * dx + dy * dy).sqrt()
  }
  span
}

///|
fn PowerStudy::near_caps(s : PowerStudy) -> Array[Json] {
  if ps(s.site, "cap") != "" || ps(s.rail, "family") != "" {
    return []
  }
  let caps = s.sites().filter(c => ps(c, "cap") != "" && !power_excluded(c))
  caps.sort_by_key(c => (s.pad_span(c), ps(c, "cap")))
  caps
}

///|
fn PowerStudy::loop_source(s : PowerStudy, back : Bool) -> String {
  if s.bypass != "" {
    for cap in s.sites() {
      if ps(cap, "cap") == s.bypass && !power_excluded(cap) {
        return ps(cap, if back { "b" } else { "a" })
      }
    }
  }
  ps(s.rail, if back { "ground" } else { "source" })
}

///|
fn PowerStudy::plane(s : PowerStudy) -> Json {
  pg(s.copper, "reference")
}

///|
fn PowerStudy::tracks(s : PowerStudy) -> Array[Json] {
  let (a, b) = s.ends(false)
  let segments = pg(s.plane(), "tracks")
  pa(pg(pg(s.copper, "paths"), a + ">" + b)).filter_map(id => {
    guard id is Number(n, ..) else { return None }
    let row = pg(segments, n.to_int().to_string())
    if row == @json.null {
      None
    } else {
      Some(row)
    }
  })
}

///|
fn PowerStudy::rail_tracks(s : PowerStudy) -> Array[Json] {
  guard pg(s.plane(), "tracks") is Object(tracks) else { return [] }
  let net = ps(s.rail, "net")
  tracks.values().to_array().filter(r => ps(r, "net") == net)
}

///|
fn PowerStudy::gaps(s : PowerStudy) -> Array[Json] {
  let spans : Array[Json] = []
  let selected = if s.scan { s.rail_tracks() } else { s.tracks() }
  for track in selected {
    if s.layer == "All" ||
      s.layer == ps(track, "layer") ||
      s.layer == ps(s.plane(), "layer") {
      spans.append(pa(pg(track, "gaps")))
    }
  }
  spans
}

///|
fn PowerStudy::plane_regions(s : PowerStudy) -> Array[Json] {
  let geo = pg(s.copper, "geometry")
  pa(pg(s.plane(), "fills")).filter_map(id => {
    if id is Number(n, ..) {
      Some(pg(geo, n.to_int().to_string()))
    } else {
      None
    }
  })
}

///|
fn PowerStudy::barrels(s : PowerStudy) -> Array[(String, Json)] {
  let near = pg(s.plane(), "nearby")
  let result : Array[(String, Json)] = []
  for r in s.regions(false) {
    let line = ps(r, "line")
    let p = pg(near, line)
    if p != @json.null && !result.any(x => x.0 == line) {
      result.push((line, p))
    }
  }
  result
}

///|
fn PowerStudy::scope_evidence(s : PowerStudy) -> String {
  guard s.scope is Some(lab) &&
    lab.rail == ps(s.rail, "net") &&
    lab.bench.pair == power_site_id(s.site) &&
    lab.bench.window is Some(_) else {
    return "Design · no CSV at this pair"
  }
  match lab.bench.get("origin") {
    "bench" => "Bench CSV · user supplied"
    "synthetic" => "Synthetic CSV · simulation"
    _ => "Unverified CSV"
  }
}

///|
fn pi_round3(x : Double) -> String {
  ((x * 1000).round() / 1000).to_string()
}

///|
fn PowerStudy::projection_note(s : PowerStudy, all~ : Bool = false) -> String {
  let mut total = 0.0
  let mut missing = 0.0
  let selected = if all { s.rail_tracks() } else { s.tracks() }
  for track in selected {
    total += pn(track, "length")
    missing += pn(track, "missing")
  }
  if total == 0 {
    return "No straight feed tracks. Coverage unknown."
  }
  "\{pi_round3(missing)} of \{pi_round3(total)} mm outside In1.Cu GND fill"
}

///|
fn integrity_panel(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let s = m.desk.power
  let plane = s.plane()
  guard plane != @json.null else {
    return div([p("Reference geometry unavailable.")])
  }
  let caps = s.near_caps()
  let mut transitions = 0
  let mut previous = ""
  for r in s.regions(true) {
    let layer = ps(r, "layer")
    if previous != "" && layer != previous {
      transitions += 1
    }
    previous = layer
  }
  div([
    div(class="mw-row", [
      h3("Power integrity"),
      desk_btn(
        emit,
        Field("scope-integrity", ""),
        "Impedance",
        "",
        disabled=m.busy,
      ),
    ]),
    if !caps.is_empty() {
      div([
        label([
          span(class="ep-sheet", "Inspect loop · sorted by pad separation"),
          select(
            attrs=attrs([("aria-label", "Inspect loop")]),
            on_change=emit.map(v => Field("power", "loop/" + v)),
            [
              option(
                value="",
                selected=s.bypass == "",
                "Source · " +
                ps(s.rail, "source") +
                " / " +
                ps(s.rail, "ground"),
              ),
              ..caps.map(c => {
                let id = ps(c, "cap")
                option(
                  value=id,
                  selected=s.bypass == id,
                  id +
                  " · " +
                  ps(c, "value") +
                  " · " +
                  pi_round3(s.pad_span(c)) +
                  " mm",
                )
              }),
            ],
          ),
        ]),
        if s.bypass == "" {
          power_btn(
            emit,
            "loop/" + ps(caps[0], "cap"),
            "Trace nearest · " + ps(caps[0], "cap"),
          )
        } else {
          p(
            class="ep-note",
            "Local loop · both pad distances summed in XY. Bypass role inferred.",
          )
        },
      ])
    } else {
      span("")
    },
    strong(
      if s.scan && m.desk.page == "copper" {
        "Whole rail · " + s.projection_note(all=true)
      } else {
        s.projection_note()
      },
    ),
    p(
      class="ep-note",
      "Straight segments only · return layer changes " +
      transitions.to_string() +
      ". Clearance at a hole can be normal.",
    ),
    power_btn(
      emit,
      "projection",
      if s.project {
        "Hide ground projection"
      } else {
        "Show ground projection"
      },
      selected=s.project,
    ),
    if s.project {
      p(
        "Pink marks · gaps in projected GND fill. Blue · nearby GND barrels. In1 is separated from B.Cu by In2.",
      )
    } else {
      span("")
    },
    details(
      [
        summary("Plane and return evidence"),
        p("Whole rail · " + s.projection_note(all=true)),
        ..pa(pg(plane, "layers")).map(l => {
          p(
            ps(l, "layer") +
            " · " +
            ps(l, "fills") +
            " GND fills · " +
            pi_round3(pn(l, "area")) +
            " mm²",
          )
        }),
        p(
          class="ep-note",
          "Summed fill areas before drilling. " +
          ps(plane, "barrels") +
          " GND barrels on In1. Actual return current and impedance unknown.",
        ),
        ..s
        .tracks()
        .map(t => {
          p(
            "L" +
            ps(t, "line") +
            " · " +
            ps(t, "layer") +
            " · " +
            ps(t, "width") +
            " mm wide · " +
            pi_round3(pn(t, "missing")) +
            " mm outside",
          )
        }),
        ..s
        .barrels()
        .map(pair => {
          p(
            "L" +
            pair.0 +
            " → nearest GND barrel L" +
            ps(pair.1, "line") +
            " · " +
            pi_round3(pn(pair.1, "distance")) +
            " mm",
          )
        }),
        p(
          "A nearby barrel is a candidate. Geometry alone cannot identify the dominant return.",
        ),
      ],
    ),
    if s.sites().any(site => ps(site, "cap") != "") {
      bank_limits(s)
    } else {
      span("")
    },
    p(
      class="ep-note",
      s.scope_evidence() + " · bias, ESR, ESL and fitted parts unverified.",
    ),
  ])
}

///|
/// Tolerance at the BOM test condition only. A voltage rating is never a
/// substitute for a bias curve, a ripple limit or fitted-part evidence.
#derive(ToJson)
priv struct CapBank {
  low_uf : Double
  high_uf : Double
  lowest_rating_v : Double
  limiting_parts : Array[String]
  markings : Array[String]
}

///|
fn PowerStudy::bank(s : PowerStudy) -> CapBank? {
  let mut lowest = 1.0e9
  let mut lo = 0.0
  let mut hi = 0.0
  let parts : Array[String] = []
  let markings : Array[String] = []
  for cap in s.sites() {
    let id = ps(cap, "cap")
    if id == "" || power_excluded(cap) {
      continue
    }
    let spec = ps(cap, "spec")
    guard spec.split(",").to_array() is [_, marking, rating, tolerance, _, ..] &&
      marking.to_owned() == ps(cap, "value") &&
      rating.has_suffix("V") &&
      tolerance.has_prefix("±") &&
      (tolerance.has_suffix("％") || tolerance.has_suffix("%")) &&
      @lab.electrical_value(ps(cap, "value"), "capacitor") is Some(f) else {
      return None
    }
    let v = @string.parse_double(rating.trim(chars="V")) catch {
      _ => return None
    }
    let pct = @string.parse_double(tolerance.trim(chars="±％%")) catch {
      _ => return None
    }
    if !(v > 0 && v.is_finite() && pct >= 0 && pct <= 100) {
      return None
    }
    lo += f * 1.0e6 * (1 - pct / 100)
    hi += f * 1.0e6 * (1 + pct / 100)
    if v < lowest {
      lowest = v
      parts.clear()
    }
    if v == lowest {
      parts.push(id)
    }
    markings.push(id + " · " + spec)
  }
  if parts.is_empty() {
    return None
  }
  Some({
    low_uf: lo,
    high_uf: hi,
    lowest_rating_v: lowest,
    limiting_parts: parts,
    markings,
  })
}

///|
fn bank_limits(s : PowerStudy) -> Html {
  guard s.bank() is Some(bank) else {
    return p(
      class="ep-note",
      "No complete tolerance or voltage-rating data for this bank.",
    )
  }
  let v = rail_drive(s.rail)
  let rated = bank.lowest_rating_v
  details([
    summary("Capacitor ratings and tolerance"),
    strong(
      pi_round3(bank.low_uf) +
      "–" +
      pi_round3(bank.high_uf) +
      " µF · tolerance only",
    ),
    p(
      "Lowest rating · " +
      pi_round3(rated) +
      " V on " +
      bank.limiting_parts.join(", "),
    ),
    if v > 0 {
      p(
        "Assuming " +
        pi_round3(v) +
        " V · " +
        pi_round3(v * 100 / rated) +
        "% of rating.",
      )
    } else {
      p("Operating voltage unknown.")
    },
    p(
      class="ep-note",
      "Excludes DNP. DC bias, temperature, aging and ripple limits are unknown. This interval applies only to the marked test condition.",
    ),
  ])
}
