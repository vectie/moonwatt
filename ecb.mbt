///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct BoardLink {
  id : String
  title : String
  a : String
  b : String
  pins : Int32
}

///|
pub fn ecb_links() -> Array[BoardLink] {
  [
    ..[1, 2, 3, 4].map(i => {
      (
        {
          id: "btb\{i}",
          title: "Core / carrier BTB \{i}",
          a: "ECB.core.BTB_\{i}",
          b: "ECB.base.BTB_\{i}",
          pins: 100,
        } : BoardLink)
    }),
    {
      id: "lcd",
      title: "MIPI display cable",
      a: "ECB.base.J14",
      b: "ECB.lcd.FPC1",
      pins: 30,
    },
    {
      id: "camera",
      title: "IMX415 camera cable",
      a: "ECB.base.J1",
      b: "ECB.camera.FPC1",
      pins: 24,
    },
  ]
}

///|
pub fn hardware_pad_net(endpoint : String) -> String {
  let bits = endpoint.split(":").to_array()
  if bits.length() != 2 {
    return ""
  }
  if hardware_component(bits[0].to_owned()) is Some(c) {
    for p in c.pins {
      if p.number == bits[1].to_owned() {
        return p.net
      }
    }
  }
  ""
}

///|
pub fn ecb_link_wires(
  active : Array[String],
  edits : Array[HardwareEdit],
) -> Array[Wire] {
  let wires = []
  for link in ecb_links() {
    if !active.contains(link.id) ||
      !hardware_enabled(link.a, edits) ||
      !hardware_enabled(link.b, edits) {
      continue
    }
    for i in 1..<=link.pins {
      let a = "\{link.a}:\{i}"
      let b = "\{link.b}:\{i}"
      if hardware_pad_net(a) != "" && hardware_pad_net(b) != "" {
        wires.push({ a, b, })
      }
    }
  }
  wires
}

///|
pub fn ecb_electrical_parts(
  edits : Array[HardwareEdit],
  active : Array[String],
) -> Array[ElectricalPart] {
  let parts = passive_electrical_parts(ecb_components(), edits)
  for i, w in ecb_link_wires(active, edits) {
    parts.push({
      id: "ECB.LINK.\{i}",
      a: hardware_pad_net(w.a),
      b: hardware_pad_net(w.b),
      kind: "resistor",
      value: 0,
    })
  }
  parts
}
