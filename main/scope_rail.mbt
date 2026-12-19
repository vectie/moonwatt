///|
/// Use an explicit operating scenario. Names like DVDDL, RTC or even
/// BANK15_VCC3V3 do not by themselves establish a voltage.
fn rail_drive(r : Json) -> Double {
  if ps(r, "family") != "" {
    return pn(r, "volts")
  }
  match ps(r, "net") {
    "VCC12V_DCIN" => 12
    "VCC_5V"
    | "NetF2_1"
    | "DEBUG_5V"
    | "VCC5V_HDMI_TX0"
    | "NetD5_2"
    | "VBUS_TYPEC0"
    | "USB22"
    | "USB23"
    | "USB30" => 5
    "VCC_3V3"
    | "VCC_3V3_SD"
    | "NetC38_2"
    | "NetFB5_2"
    | "VCC_3V3_CODEC"
    | "HUB_3V3" => 3.3
    "VCC_1V8" | "VCC1V8_CAM" | "VCC_1V8_CODEC" | "ETH0_VDDIO_1.8V" => 1.8
    "VCC2V8_CAM" | "NetC60_2" => 2.8
    "VCC1V2_CAM" | "NetFB4_2" => 1.2
    _ => 0
  }
}

///|
fn rail_profile(net : String) -> Int32 {
  match net {
    "NetC7_2"
    | "NetC19_2"
    | "NetD3_2"
    | "VCC_RTC"
    | "NetC112_2"
    | "MICBIAS"
    | "NetD5_2"
    | "PRX100.NetC259_1"
    | "PRX100.MICBIAS"
    | "PRX100.NetC306_1"
    | "PRX100.VTTVREF_PL"
    | "PRX100.XADCVREF"
    | "PRX100.NetC33_2"
    | "S3.EN" => 1
    "PRX100.VCC1V" | "PRX100.VCC1V_INT_L16" | "PRX100.VCC1V_INT_L28" => 2
    "S3.MODULE_SUPPLY" | "S3.VCC_3V3" => 3
    _ => 0
  }
}

///|
fn rail_parts(s : PowerStudy) -> Array[Dial] {
  let v = rail_drive(s.rail)
  let rows = [
    dial("drive", "Assumed source", "V", v, 0.01, 24),
    dial("rf", "Feed resistance", "mΩ", 40, 0.01, 10000),
    dial("lf", "Feed inductance", "nH", 12, 0, 2000),
    dial("rr", "Return resistance", "mΩ", 20, 0.01, 10000),
    dial("lr", "Return inductance", "nH", 6, 0, 2000),
    dial("esr", "ESR per capacitor", "mΩ", 8, 0, 1000),
    dial("esl", "ESL per capacitor", "nH", 0.6, 0, 100),
  ]
  let net = ps(s.rail, "net")
  if prx_divider(net) is Some((upper, lower, reference)) {
    rows[0] = dial("feedback", "Feedback reference", "V", reference, 0.1, 1.2)
    for (role, part) in [("upper", upper), ("lower", lower)] {
      let id = "PRX100." + part
      let value = @lab.hardware_component(id).unwrap().passive_spec([]).nominal.unwrap()
      rows.push(
        dial(
          id,
          part + " · " + role + " divider",
          "kΩ",
          scope_round(value * 0.001),
          0.1,
          1000,
        ),
      )
    }
  }
  let extra = if net == "S3.VCC_3V3" ||
    net == "S3.VCC_5V" ||
    net == "S3.MODULE_SUPPLY" {
    10.0
  } else {
    0.0
  }
  rows.push(
    dial(
      "extra",
      "Extra capacitor · model only",
      "µF",
      extra,
      0,
      2000,
      bank="shunt",
    ),
  )
  for site in s.sites() {
    let id = ps(site, "cap")
    guard id != "" &&
      !power_excluded(site) &&
      @lab.electrical_value(ps(site, "value"), "capacitor") is Some(f) else {
      continue
    }
    let remote = ps(site, "return") != ps(s.rail, "ground_net")
    let name = power_short(id) +
      " · " +
      (if remote { "source return" } else { "local return" })
    rows.push(
      dial(
        id,
        name,
        "µF",
        scope_round(f * 1.0e6),
        0,
        2000,
        bank=if remote { "remote" } else { "shunt" },
      ),
    )
  }
  rows
}
