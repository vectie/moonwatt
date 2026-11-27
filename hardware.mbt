///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct HardwarePin {
  number : String
  net : String
  x : Double
  y : Double
}

///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct HardwareComponent {
  id : String
  value : String
  footprint : String
  side : String
  group : Int32
  source : String
  kind : String
  pins : Array[HardwarePin]
}

///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct HardwareEdit {
  id : String
  value : String
  enabled : Bool
}

///|
pub fn hardware_component(id : String) -> HardwareComponent? {
  for
    c in (if id.has_prefix("ECB.") {
      ecb_components()
    } else if id.has_prefix("PRX100.") {
      prx100_components()
    } else if id.has_prefix("S3.") {
      s3_components()
    } else {
      elf_components()
    }) {
    if c.id == id {
      return Some(c)
    }
  }
  None
}

///|
pub fn hardware_value(
  c : HardwareComponent,
  edits : Array[HardwareEdit],
) -> String {
  for e in edits {
    if e.id == c.id {
      return e.value
    }
  }
  c.value
}

///|
pub fn hardware_enabled(id : String, edits : Array[HardwareEdit]) -> Bool {
  for e in edits {
    if e.id == id {
      return e.enabled
    }
  }
  true
}

///|
pub fn elf_essential_components_present(edits : Array[HardwareEdit]) -> Bool {
  ["CORE.RK3588", "CORE.EMMC", "CORE.RAM1", "CORE.RAM2", "CORE.PMIC", "P26"].all(id => {
      hardware_enabled(id, edits)
    },
  )
}

///|
pub fn hardware_net_members(net : String) -> Array[String] {
  if net == "" {
    return []
  }
  (match hardware_family(net) {
    "ecb" => ecb_components()
    "prx100" => prx100_components()
    "s3" => s3_components()
    _ => elf_components()
  })
  .filter(c => c.pins.any(p => p.net == net))
  .map(c => c.id)
}

///|
pub fn bench_hardware_component(node : Node) -> HardwareComponent {
  {
    id: "NODE.\{node.id}",
    value: if node.kind == "resistor" {
      "1K"
    } else {
      "1uF"
    },
    footprint: component_name(node.kind),
    side: "Workbench",
    group: 2,
    source: "Editable bench component",
    kind: node.kind,
    pins: pins(node).map(p => { number: p.label, net: p.id, x: 0.0, y: 0.0, }),
  }
}

///|
pub fn hardware_endpoint(pin : String, nodes : Array[Node]) -> String {
  for node in nodes {
    if node.kind == "elf" && pin.has_prefix("\{node.id}.P") {
      if hardware_component("P26") is Some(header) {
        for p in header.pins {
          if pin == "\{node.id}.P\{p.number}" {
            return p.net
          }
        }
      }
    }
    if ["uno", "nano", "mega", "esp32", "nodemcu", "pico", "stm32", "pi4"].contains(
        node.kind,
      ) {
      for p in pins(node) {
        if p.id == pin && p.role == "ground" {
          return "GND"
        }
      }
    }
  }
  pin
}

///|
pub fn bench_electrical_parts(
  nodes : Array[Node],
  wires : Array[Wire],
  edits : Array[HardwareEdit],
) -> Array[ElectricalPart] {
  let parts = if nodes.any(n => n.kind == "elf") {
    hardware_electrical_parts(edits)
  } else {
    []
  }
  for node in nodes {
    if !["resistor", "capacitor"].contains(node.kind) ||
      !hardware_enabled("NODE.\{node.id}", edits) {
      continue
    }
    let component = bench_hardware_component(node)
    if electrical_value(hardware_value(component, edits), node.kind)
      is Some(value) {
      parts.push({
        id: component.id,
        a: "\{node.id}.A",
        b: "\{node.id}.B",
        kind: node.kind,
        value,
      })
    }
  }
  for i, wire in wires {
    let a = hardware_endpoint(wire.a, nodes)
    let b = hardware_endpoint(wire.b, nodes)
    if a != "" && b != "" {
      parts.push({ id: "WIRE.\{i}", a, b, kind: "resistor", value: 0, })
    }
  }
  parts
}
