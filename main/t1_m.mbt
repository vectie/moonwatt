///|
fn t1_m_preset(id : String) -> Map[String, String]? {
  match id {
    "nominal" => Some({ "high": "1" })
    "heavy" => Some({})
    "open" => Some({ "CFF0": "0" })
    "stress" =>
      Some({
        "pole": "1600",
        "retain": "0.75",
        "rise": "20",
        "phase": "180",
        "esr": "0.5",
        "via": "1.5",
        "plane": "1.5",
        "esl": "1.5",
      })
    _ => None
  }
}

///|
fn t1_band_summary(
  a : @power.PdnBand,
  b : @power.PdnBand,
  target : Double?,
) -> Html {
  fn value(label : String, x : String, y : String, over : Bool) -> Html {
    div(class=if over { "t1-pdn-higher" } else { "" }, [
      span(if over { label + " · over" } else { label }),
      strong(x + " → " + y),
    ])
  }
  fn exceeds(z : Double) -> Bool {
    target is Some(limit) && z > limit
  }
  fn z(x : Double) -> String {
    comparison_number(x) + " mΩ"
  }
  fn margin(b : @power.PdnBand) -> String {
    if b.crossings == 0 {
      "No crossing"
    } else {
      comparison_number(b.margin_deg) + "°"
    }
  }
  div([
    div(class="t1-pdn-metrics", [
      value(
        "At 2.370 MHz",
        z(a.at_237_mohm),
        z(b.at_237_mohm),
        exceeds(b.at_237_mohm),
      ),
      value(
        "Max · 1–5 MHz",
        z(a.peak_mohm),
        z(b.peak_mohm),
        exceeds(b.peak_mohm),
      ),
      value(
        "Max · 5 kHz–10 MHz",
        z(a.worst_10m),
        z(b.worst_10m),
        exceeds(b.worst_10m),
      ),
      value("Model phase margin", margin(a), margin(b), false),
    ]),
    p(
      (if target is Some(limit) { "Target " + z(limit) + ". " } else { "" }) +
      "1–5 MHz maximum at " +
      pi_frequency(a.peak_hz) +
      " → " +
      pi_frequency(b.peak_hz) +
      " on a 5 kHz grid. The plot uses a logarithmic grid.",
    ),
    details([
      summary("Feedback model"),
      p(
        "Averaged return ratio at LP0. Unity crossings · " +
        a.crossings.to_string() +
        " → " +
        b.crossings.to_string() +
        ". " +
        (if a.crossings > 0 && b.crossings > 0 {
          "Lowest margin at " +
          pi_frequency(a.cross_hz) +
          " → " +
          pi_frequency(b.cross_hz) +
          ". "
        } else {
          ""
        }) +
        "Validate the converter loop on hardware.",
      ),
    ]),
  ])
}
