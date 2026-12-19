///|
/// Keep source pin identity in the same namespace as the 3D selection.
fn power_short(key : String) -> String {
  key.replace_all(old="PRX100.", new="").replace_all(old="S3.", new="")
}

///|
fn prx_rails(choices : Map[String, String]) -> Array[Json] {
  let pins : Map[String, String] = Map([])
  let by_net : Map[String, Array[String]] = Map([])
  let caps : Map[String, Array[Json]] = Map([])
  let grounds = [
    "PRX100.GND", "PRX100.XADCGND", "PRX100.NetC170_2", "PRX100.NetC175_2",
  ]
  for c in @lab.connected_components("prx100") {
    for p in c.pins {
      let id = c.id + ":" + p.number
      pins[id] = p.net
      let list = by_net.get(p.net).unwrap_or([])
      list.push(id)
      by_net[p.net] = list
    }
    guard c.kind == "capacitor" && c.pins.length() == 2 else { continue }
    for i, p in c.pins {
      let back = c.pins[1 - i]
      guard !grounds.contains(p.net) && grounds.contains(back.net) else {
        continue
      }
      let group = caps.get(p.net).unwrap_or([])
      let mark = c.value
      group.push({
        "a": c.id + ":" + p.number,
        "b": c.id + ":" + back.number,
        "cap": c.id,
        "value": mark,
        "starred": mark.has_prefix("*"),
        "return": back.net,
        "basis": "Schematic pair",
        "page": c.source
        .split(" schematic PDF ")
        .to_array()
        .last()
        .unwrap()
        .split(":")
        .to_array()[0].to_owned(),
      })
      caps[p.net] = group
    }
  }
  prx_legs(choices).map(leg => {
    let source = "PRX100." + leg.source
    let ground = "PRX100." + leg.ground
    let input = if leg.input == "" { "" } else { "PRX100." + leg.input }
    let net = pins[source]
    let parent = pins.get(input).unwrap_or("")
    let sites = caps.get(net).unwrap_or([]).copy()
    let terminals = by_net[net]
    for contact in terminals {
      let id = contact.split(":").to_array()[0].to_owned()
      if id.has_prefix("PRX100.C") || id.has_prefix("PRX100.R") {
        continue
      }
      let mut ret = ground
      for g in [pins[ground], "PRX100.GND"] {
        if by_net[g].iter().find_first(x => x.has_prefix(id + ":"))
          is Some(contact_gnd) {
          ret = contact_gnd
          break
        }
      }
      sites.push({
        "a": contact,
        "b": ret,
        "return": pins[ret],
        "basis": if id == "PRX100.U7" || id == "PRX100.U3" {
          "BGA · logical only"
        } else {
          "Reference pair"
        },
      })
    }
    let result : Json = {
      "family": "prx100",
      "net": net,
      "name": leg.name,
      "stage": leg.stage,
      "sheet": leg.sheet,
      "source": source,
      "ground": ground,
      "ground_net": pins[ground],
      "input": input,
      "parent": parent,
      "selector": leg.selector,
      "volts": leg.volts,
      "inferred_parent": leg.inferred,
      "detail": leg.note,
      "pins": @json.to_json(terminals),
      "sites": sites,
    }
    result
  })
}

///|
/// Header pairs include comparison-only assignments where glare hides labels. Landmarks without
/// pad numbers MUST stay outside the carrier and PRX netlist machinery.
fn s3_rails() -> Array[Json] {
  let rows : Array[Json] = []
  fn add(
    net : String,
    title : String,
    stage : String,
    up : String,
    volts : Double,
    source : String,
    points : Array[(String, String)],
    detail : String,
  ) {
    let sites : Array[Json] = points.map(pair => {
      let x : Json = {
        "a": "S3." + pair.0,
        "b": "S3." + pair.1,
        "return": "S3.GND",
        "basis": if pair.0 is ("J1:1" | "J1:2" | "J1:3") {
          "Inferred header"
        } else if pair.0.contains(":") {
          "Header labels"
        } else {
          "Landmark only"
        },
      }
      x
    })
    rows.push({
      "family": "s3",
      "net": "S3." + net,
      "name": title,
      "stage": stage,
      "sheet": "Photo",
      "source": "S3." + source,
      "ground": "S3." + points[0].1,
      "ground_net": "S3.GND",
      "parent": if up == "" {
        ""
      } else {
        "S3." + up
      },
      "inferred_parent": up != "",
      "volts": volts,
      "detail": detail,
      "sites": sites,
    })
  }
  add(
    "VCC_5V",
    "5 V header",
    "J1:21",
    "",
    5,
    "J1:21",
    [("J1:21", "J1:22"), ("J1:21", "J3:22")],
    "5V / GND labels at the cable end. Compare each USB socket separately against J1:21. No diode, fuse or source selection is established.",
  )
  add(
    "VCC_3V3",
    "3.3 V header",
    "Regulator candidate",
    "VCC_5V",
    3.3,
    "REGULATOR",
    [("J1:1", "J3:1"), ("J1:2", "J3:1"), ("J1:1", "J1:22")],
    "J1:1 and J1:2 are 3V3 candidates from a header comparison. Glare obscures these labels. Regulator pinout, dropout and return pins unknown.",
  )
  add(
    "MODULE_SUPPLY",
    "Radio module",
    "S3-N16R8",
    "VCC_3V3",
    3.3,
    "MODULE",
    [("J1:2", "J3:1")],
    "Header measurement is a proxy only. RF burst current, module supply pads, VDD_SPI voltage and internal flash / PSRAM decoupling are unknown.",
  )
  add(
    "EN",
    "Enable bias",
    "EN / RESET",
    "VCC_3V3",
    3.3,
    "RESET",
    [("J1:3", "J3:1")],
    "EN at J1:3 is inferred. Pull-up, reset switch routing, capacitor and time constant are unknown.",
  )
  add(
    "USB_LEFT",
    "Left USB-C",
    "Left socket",
    "",
    5,
    "USB_UART",
    [("USB_UART", "J1:22")],
    "Photo shows a cable here. VBUS and connector return pins are unidentified. The catalog USB_UART role is provisional. Shell continuity cannot establish the return path.",
  )
  add(
    "USB_RIGHT",
    "Right USB-C",
    "Right socket",
    "",
    5,
    "USB_NATIVE",
    [("USB_NATIVE", "J3:22")],
    "No assigned VBUS or ground pads. Native USB role and any connection to the other socket or J1:21 are unknown.",
  )
  add(
    "BRIDGE_BIAS",
    "USB bridge",
    "Bridge candidate",
    "",
    0,
    "UART_BRIDGE",
    [("UART_BRIDGE", "J3:21")],
    "Device marking, power input and any internal regulator are unknown. A USB identity alone cannot identify this IC.",
  )
  add(
    "LEDS",
    "Indicator supply",
    "RGB / power LED",
    "",
    0,
    "PWR_LED",
    [("PWR_LED", "J3:22"), ("RGB", "J1:22")],
    "A lit LED is visible. Its feed, resistor, RGB supply voltage and current are unknown.",
  )
  rows
}

///|
fn catalog_power(family : String, choices : Map[String, String]) -> PowerStudy {
  let rails = if family == "s3" { s3_rails() } else { prx_rails(choices) }
  let start = { ..PowerStudy::new(), active: true, rails, choices, }
  start.choose(if family == "s3" { "S3.VCC_3V3" } else { "PRX100.VCC5V0" })
}

///|
fn PowerStudy::set_selector(s : PowerStudy, pin : String) -> PowerStudy {
  let choices = s.choices.copy()
  let id = ps(s.rail, "selector")
  choices[id] = pin
  let updated = catalog_power("prx100", choices)
    .choose(ps(s.rail, "net"))
    .choose(ps(s.site, "a"))
  { ..updated, verified_only: s.verified_only, }
}

///|
/// Positive labels select their own study. A ground label can change the
/// reference without implying that the returns are shorted together.
fn PowerStudy::header(s : PowerStudy, key : String) -> PowerStudy {
  let net = @lab.hardware_pad_net(key)
  if net == "S3.GND" {
    if s
      .sites()
      .iter()
      .find_first(site => {
        ps(site, "b") == key && ps(site, "a") == ps(s.site, "a")
      })
      is Some(pair) {
      return { ..s.select(s.rail, pair), focus: key, }
    }
    return { ..s, focus: key, }
  }
  s.choose(net).choose(key)
}
