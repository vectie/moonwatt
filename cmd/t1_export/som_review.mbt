///|
/// The ELF alias, the module's pin definition and our actual carrier net
/// are independent evidence. Do not synthesize a net from a pin name.
fn SheetReview::som(
  a : SheetReview,
  d : @compiler.Design,
  rows : Array[Json],
) -> Array[Json] raise {
  let audited = Map([])
  for r in rows {
    if r
      is {
        "section": "Pins",
        "name": String(key),
        "net": String(net),
        "state": String(state),
        ..
      } &&
      key.contains(":") {
      guard !audited.contains(key) else { fail("Duplicate SOM contact " + key) }
      audited[key] = (net, state)
    }
  }
  guard audited.length() == 400 else { fail("Incomplete SOM pin audit") }
  let contacts : Array[Json] = []
  let mut no_label = 0
  let mut unknown = 0
  let mut conflict = 0
  let mut idle = 0
  for connector in ["P1", "P2", "P3", "P4"] {
    guard d.by_ref.get(connector) is Some({ value: "FET3588-C mate", .. }) else {
      fail("Unexpected module at " + connector)
    }
    for i in 1..<=100 {
      let key = connector + ":" + i.to_string()
      guard d.pins.get(key) is Some(pad) &&
        audited.get(key) is Some((net, state)) &&
        net == pad.net else {
        fail("Missing or stale pin " + key)
      }
      if pad.name == "" {
        no_label += 1
      }
      let pin = @compiler.fet_contact(key)
      if pin is Some(contact) {
        let ground = contact.signal == "GND"
        let supply = contact.signal == "VCC_DCIN"
        if state == "Conflict" ||
          ground != (net == "GND") ||
          supply != (net == "SOM12") ||
          (pad.name == "" && net != "") {
          conflict += 1
        }
        if net == "" && pad.name == "" {
          idle += 1
        }
        if contact.signal == "PWRON_L" {
          a.add(
            "时序",
            "P3:88 PWRON_L 未接，复核启动策略",
            if net == "" {
              1
            } else {
              0
            },
            "项",
            3,
            rule="screen",
            limit=0,
          )
        }
      } else {
        unknown += 1
      }
      contacts.push({
        "ref": connector,
        "pin": i,
        "module": if pin is Some(p) {
          @json.to_json(p)
        } else {
          @json.null
        },
        "elf": pad.name,
        "net": net,
        "x_mm": pad.x.to_double() / 1000,
        "y_mm": pad.y.to_double() / 1000,
      })
    }
  }
  a.add("软硬件", "ELF 缺少网络标签", no_label.to_double(), "脚", 2)
  a.add("软硬件", "手册补全且载板未接", idle.to_double(), "脚", 2)
  a.add(
    "软硬件",
    "Pins · Unknown",
    unknown.to_double(),
    "项",
    2,
    rule="gate",
    limit=0,
  )
  a.add(
    "软硬件",
    "模块电源、地或分配冲突",
    conflict.to_double(),
    "脚",
    3,
    rule="gate",
    limit=0,
  )
  a.missing("软硬件", "实装模块版本、引脚复用与悬空条件")
  contacts
}

///|
/// Preserve the original pinmap schema and export module evidence separately.
fn som_csv(d : @compiler.Design) -> String raise {
  let out = StringBuilder()
  out.write_string(
    row([
      "Ref", "Contact", "FET3588-C V1.6 signal", "RK3588 ball", "Manual voltage",
      "ELF alias", "Carrier net", "Top X mm", "Top Y mm", "Manual table", "Review",
    ]),
  )
  for index, connector in ["P1", "P2", "P3", "P4"] {
    guard d.by_ref.get(connector) is Some({ value: "FET3588-C mate", .. }) else {
      fail("Unexpected module at " + connector)
    }
    for i in 1..<=100 {
      let key = connector + ":" + i.to_string()
      guard d.pins.get(key) is Some(pad) &&
        @compiler.fet_contact(key) is Some(pin) else {
        fail("Incomplete module pinout at " + key)
      }
      let action = if pad.net != "" {
        "Check assignment on fitted module"
      } else if pin.signal == "PWRON_L" {
        "Check startup without power key"
      } else {
        "Check unused-pin requirements"
      }
      out.write_string(
        row([
          connector,
          pad.id,
          pin.signal,
          pin.ball,
          pin.voltage,
          pad.name,
          if pad.net == "" {
            "NC"
          } else {
            pad.net
          },
          mm(pad.x),
          mm(pad.y),
          (2 * index + 2 - i % 2).to_string(),
          action,
        ]),
      )
    }
  }
  out.to_string()
}
