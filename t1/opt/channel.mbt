///|
#derive(Eq, ToJson, FromJson)
pub(all) struct ControlRun {
  net : String
  mm : Double
  vias : Int32
  gap_mm : Double
}

///|
/// All eighteen logic connections. The reference gap is sampled on
/// the re-filled ground polygon, not the distance to a GND barrel.
pub fn controls(
  ts : Array[@t1.Track],
  coverage : Coverage,
) -> Array[ControlRun] raise {
  let rows = []
  for i in 0..<6 {
    for prefix in ["TX", "RX", "STB"] {
      let net = prefix + i.to_string()
      guard coverage.by_net.get(net) is Some(gap_mm) else {
        fail("No sampled reference for " + net)
      }
      let mut mm = 0.0
      let mut vias = 0
      for t in ts {
        if t.net != net {
          continue
        }
        if t.layer == "via" {
          vias += 1
        } else {
          mm += length(t)
        }
      }
      guard mm > 0 else { fail("No routing on " + net) }
      rows.push({ net, mm, vias, gap_mm, })
    }
  }
  rows
}

///|
pub fn link_groups() -> Array[(String, Array[String])] {
  [
    ("Host UART", ["A_TX", "A_RX", "RK_TX", "RK_RX"]),
    ("Peer UART", ["AB", "BA"]),
    ("IMU", ["IMU_CS", "IMU_MISO", "IMU_MOSI", "IMU_SCK"]),
    ("Telemetry", ["MON_TX", "RADIO_RX"]),
    (
      "Timing",
      ["TICK", "A_EVENT", "B_EVENT", "OBS_TICK", "OBS_A", "OBS_B", "OBS_CS"],
    ),
  ]
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct EAudit {
  drills : DrillStats
  logic : Array[ControlRun]
  bypass_max : Array[Double]
  switch_mm : Array[Double]
  secondary_mm : Array[Double]
}

///|
/// Centreline length per functional group, excluding barrel depth.
pub fn link_lengths(ts : Array[@t1.Track]) -> Array[Double] {
  link_groups().map(group => {
    ts
    .filter(t => group.1.contains(t.net) && t.layer != "via")
    .fold(init=0.0, fn(sum, t) { sum + length(t) })
  })
}

///|
pub fn e_audit(
  ps : Array[@t1.Part],
  ts : Array[@t1.Track],
  c : Coverage,
) -> EAudit raise {
  let bypass_max = ["U20", "U21", "U22", "U23"].map(id => {
    let spans = bypass_spans(ps, id)
    spans.fold(init=0.0, fn(m, v) { m.max(v.2) })
  })
  let switch_mm = ["SW0", "SW1", "SW2", "SW3"].map(net => {
    ts.filter(t => t.net == net).fold(init=0.0, fn(m, t) { m + length(t) })
  })
  let secondary_mm = link_lengths(ts)
  {
    drills: drill_stats(ps, ts),
    logic: controls(ts, c),
    bypass_max,
    switch_mm,
    secondary_mm,
  }
}
