///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct Node {
  id : String
  kind : String
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct Wire {
  a : String
  b : String
}

///|
#derive(Debug, ToJson, FromJson)
pub(all) struct Pin {
  id : String
  label : String
  role : String
  voltage : Int32
}

///|
pub fn component_name(kind : String) -> String {
  match kind {
    "led" => "LED module"
    "rgb" => "RGB LED"
    "buzzer" => "Piezo buzzer"
    "oled" => "OLED SSD1306"
    "button" => "Push button"
    "pot" => "Potentiometer"
    "ultrasonic" => "HC-SR04"
    "dht" => "DHT11"
    "ldr" => "Light sensor"
    "servo" => "SG90 servo"
    "motor" => "TT gear motor"
    "driver" => "L298N driver"
    "battery" => "External supply"
    "servo-power" => "External servo supply"
    "shifter" => "Logic level shifter"
    "elf" => "ELF 2 V1.2 · P26"
    "interface" => "Auto half-duplex interface"
    "resistor" => "Resistor"
    "capacitor" => "Capacitor"
    "sts" => "STS3215 · neck servo"
    "t1-feather" => "Feather RP2040 · T1 console"
    "t1-stick" => "3.3 V analog stick"
    "t1-enable" => "Enable · normally open"
    "t1-grip" => "Grip · normally open"
    "t1-pause" => "Pause · normally closed"
    "t1-pullup" => "10 kΩ pull-up"
    "t1-series" => "1 kΩ in series"
    "t1-pulldown" => "100 kΩ pull-down"
    _ => board(kind).name
  }
}

///|
pub fn parts_catalog() -> Array[(String, String)] {
  [
    ("led", "Outputs"),
    ("rgb", "Outputs"),
    ("buzzer", "Outputs"),
    ("oled", "Outputs"),
    ("button", "Inputs"),
    ("pot", "Inputs"),
    ("ultrasonic", "Sensors"),
    ("dht", "Sensors"),
    ("ldr", "Sensors"),
    ("servo", "Actuators"),
    ("motor", "Actuators"),
    ("driver", "Actuators"),
    ("battery", "Power"),
    ("shifter", "Interface"),
    ("elf", "ELF study"),
    ("interface", "ELF study"),
    ("resistor", "Passives"),
    ("capacitor", "Passives"),
    ("sts", "ELF study"),
  ]
}

///|
pub fn pins(node : Node) -> Array[Pin] {
  if node.kind == "elf" {
    if hardware_component("P26") is Some(header) {
      return header.pins.map(p => {
        let role = if p.net == "GND" {
          "ground"
        } else if p.net.has_prefix("VCC") {
          "power"
        } else if p.number == "8" {
          "output"
        } else if p.number == "10" {
          "input"
        } else {
          "signal"
        }
        let voltage = if role == "ground" {
          0
        } else if p.net.contains("5V") {
          5
        } else {
          3
        }
        { id: "\{node.id}.P\{p.number}", label: "P\{p.number}", role, voltage, }
      })
    }
  }
  let defs : Array[(String, String, Int32)] = match node.kind {
    "resistor" | "capacitor" | "t1-pullup" | "t1-series" | "t1-pulldown" =>
      [("A", "passive", 0), ("B", "passive", 0)]
    "t1-feather" =>
      [
        ("3V3", "power", 3),
        ("GND", "ground", 0),
        ("A0", "input", 3),
        ("A1", "input", 3),
        ("D5", "input", 3),
        ("D6", "input", 3),
        ("D9", "input", 3),
      ]
    "t1-stick" =>
      [
        ("VCC", "supply", 3),
        ("GND", "ground", 0),
        ("X", "passive", 0),
        ("Y", "passive", 0),
      ]
    "t1-enable" | "t1-grip" => [("COM", "passive", 0), ("NO", "passive", 0)]
    "t1-pause" => [("COM", "passive", 0), ("NC", "passive", 0)]
    "led" | "buzzer" => [("SIG", "input", 5), ("GND", "ground", 0)]
    "rgb" =>
      [
        ("R", "input", 5),
        ("G", "input", 5),
        ("B", "input", 5),
        ("GND", "ground", 0),
      ]
    "oled" =>
      [
        ("VCC", "supply", 5),
        ("GND", "ground", 0),
        ("SDA", "bus", 3),
        ("SCL", "bus", 3),
      ]
    "pot" | "ldr" =>
      [("VCC", "supply", 5), ("GND", "ground", 0), ("OUT", "passive", 0)]
    "button" =>
      [("VCC", "supply", 5), ("GND", "ground", 0), ("OUT", "passive", 0)]
    "ultrasonic" =>
      [
        ("VCC", "supply", 5),
        ("GND", "ground", 0),
        ("TRIG", "input", 5),
        ("ECHO", "output", 5),
      ]
    "dht" => [("VCC", "supply", 5), ("GND", "ground", 0), ("DATA", "bus", 5)]
    "servo" => [("VCC", "motor", 6), ("GND", "ground", 0), ("SIG", "input", 5)]
    "motor" => [("PLUS", "motor", 6), ("MINUS", "motor", 6)]
    "driver" =>
      [
        ("VM", "motor", 6),
        ("GND", "ground", 0),
        ("IN1", "input", 5),
        ("IN2", "input", 5),
        ("OUT1", "motor", 6),
        ("OUT2", "motor", 6),
      ]
    "battery" => [("V+", "external", 6), ("GND", "ground", 0)]
    "servo-power" => [("V+", "external", 12), ("GND", "ground", 0)]
    "shifter" =>
      [
        ("HV", "supply", 5),
        ("LV", "supply", 3),
        ("GND", "ground", 0),
        ("H1", "bus", 5),
        ("L1", "bus", 3),
      ]
    "elf" =>
      [
        ("P1", "power", 3),
        ("P6", "ground", 0),
        ("P8", "output", 3),
        ("P10", "input", 3),
      ]
    "interface" =>
      [
        ("3V3", "supply", 3),
        ("GND", "ground", 0),
        ("TX", "input", 3),
        ("RX", "output", 3),
        ("DATA", "bus", 3),
      ]
    "sts" => [("DATA", "bus", 3), ("VMOTOR", "motor", 12), ("GND", "ground", 0)]
    "pico" =>
      [
        ("VCC", "power", 3),
        ("3V3", "power", 3),
        ("GND", "ground", 0),
        ("GP0", "output", 3),
        ("GP1", "input", 3),
        ("GP2", "signal", 3),
        ("GP4", "bus", 3),
        ("GP5", "bus", 3),
        ("GP26", "input", 3),
      ]
    "stm32" =>
      [
        ("VCC", "power", 3),
        ("3V3", "power", 3),
        ("GND", "ground", 0),
        ("PA0", "input", 3),
        ("PC13", "signal", 3),
        ("PA9", "output", 3),
        ("PA10", "input", 3),
        ("PB6", "bus", 3),
        ("PB7", "bus", 3),
      ]
    "nodemcu" =>
      [
        ("VCC", "power", 3),
        ("3V3", "power", 3),
        ("GND", "ground", 0),
        ("D1", "signal", 3),
        ("D2", "signal", 3),
        ("D3", "signal", 3),
        ("D4", "signal", 3),
        ("D5", "signal", 3),
        ("D6", "signal", 3),
        ("D7", "signal", 3),
        ("D8", "signal", 3),
        ("A0", "input", 3),
        ("TX", "output", 3),
        ("RX", "input", 3),
      ]
    "esp32" =>
      [
        ("VCC", "power", 3),
        ("3V3", "power", 3),
        ("GND", "ground", 0),
        ("GPIO2", "signal", 3),
        ("GPIO4", "signal", 3),
        ("GPIO5", "signal", 3),
        ("GPIO18", "signal", 3),
        ("GPIO19", "signal", 3),
        ("GPIO21", "bus", 3),
        ("GPIO22", "bus", 3),
        ("GPIO32", "input", 3),
        ("GPIO33", "input", 3),
        ("TX", "output", 3),
        ("RX", "input", 3),
      ]
    "pi4" =>
      [
        ("3V3", "power", 3),
        ("GND", "ground", 0),
        ("TX", "output", 3),
        ("RX", "input", 3),
        ("SDA", "bus", 3),
        ("SCL", "bus", 3),
        ("D13", "signal", 3),
      ]
    _ => {
      let v = board(node.kind).voltage
      [
        ("VCC", "power", v),
        ("3V3", "power", 3),
        ("GND", "ground", 0),
        ("D13", "signal", v),
        ("D9", "signal", v),
        ("D8", "signal", v),
        ("D7", "signal", v),
        ("D6", "signal", v),
        ("D5", "signal", v),
        ("D3", "signal", v),
        ("D2", "signal", v),
        ("A0", "input", v),
        ("TX", "output", v),
        ("RX", "input", v),
        ("SDA", "bus", v),
        ("SCL", "bus", v),
      ]
    }
  }
  defs.map(d => {
    id: "\{node.id}.\{d.0}",
    label: d.0,
    role: d.1,
    voltage: d.2,
  })
}

///|
/// A wire-only net; no invented conductive path through a component.
pub fn net(wires : Array[Wire], start : String) -> Array[String] {
  let seen = [start]
  let mut index = 0
  while index < seen.length() {
    let current = seen[index]
    for wire in wires {
      let other = if wire.a == current {
        wire.b
      } else if wire.b == current {
        wire.a
      } else {
        ""
      }
      if other != "" && !seen.contains(other) {
        seen.push(other)
      }
    }
    index += 1
  }
  seen
}

///|
pub fn connected(wires : Array[Wire], a : String, b : String) -> Bool {
  net(wires, a).contains(b)
}

///|
/// Static educational checks. This is not SPICE or an electrical qualification.
pub fn validate(nodes : Array[Node], wires : Array[Wire]) -> Array[String] {
  let all : Map[String, Pin] = Map([])
  for node in nodes {
    for pin in pins(node) {
      all[pin.id] = pin
    }
  }
  let issues : Array[String] = []
  for wire in wires {
    if !all.contains(wire.a) || !all.contains(wire.b) {
      issues.push("Unknown pin in \{wire.a} / \{wire.b}")
      continue
    }
    let group = net(wires, wire.a)
    let mut source = 0
    let mut ground = false
    let mut motor = false
    let mut logic = false
    let mut outputs = 0
    for id in group {
      guard all.get(id) is Some(pin) else { continue }
      if (
          pin.role == "power" ||
          pin.role == "external" ||
          pin.role == "output" ||
          pin.role == "signal"
        ) &&
        pin.voltage > source {
        source = pin.voltage
      }
      if pin.role == "ground" {
        ground = true
      }
      if pin.role == "motor" || pin.role == "external" {
        motor = true
      }
      if pin.role == "power" ||
        pin.role == "signal" ||
        pin.role == "output" ||
        pin.role == "input" ||
        pin.role == "bus" {
        logic = true
      }
      if pin.role == "output" {
        outputs += 1
      }
    }
    let issue = if ground && source > 0 {
      "Power or output shorted to ground. Remove this connection."
    } else if motor && logic {
      "Motor power must stay separate from logic pins. Use the external supply and driver."
    } else if outputs > 1 {
      "Two outputs share a net. Connect a transmitter to an input."
    } else {
      let mut low_voltage = false
      for id in group {
        if all.get(id) is Some(pin) && pin.voltage > 0 && pin.voltage < source {
          low_voltage = true
        }
      }
      if low_voltage {
        "Voltage mismatch. A 3.3 V pin needs a level shifter on a 5 V signal."
      } else {
        ""
      }
    }
    if issue != "" && !issues.contains(issue) {
      issues.push(issue)
    }
  }
  issues
}
