///|
#derive(Debug, ToJson, FromJson)
pub(all) struct Mission {
  name : String
  level : String
  minutes : Int32
  description : String
  learn : String
  nodes : Array[Node]
  wires : Array[Wire]
}

///|
fn n(id : String, kind : String) -> Node {
  { id, kind, }
}

///|
fn w(a : String, b : String) -> Wire {
  { a, b, }
}

///|
pub fn missions() -> Array[Mission] {
  [
    {
      name: "ELF neck interface",
      level: "Your project",
      minutes: 12,
      description: "Trace the ELF 2 V1.2 UART9 through an automatic half-duplex interface to two STS3215 servos.",
      learn: "P26 uses physical pin numbers. Logic power is 3.3 V; motor V+ has its own rated supply. This lesson checks external wiring, not buffer timing or physical readiness.",
      nodes: [
        n("elf", "elf"),
        n("bus", "interface"),
        n("pan", "sts"),
        n("tilt", "sts"),
        n("power", "servo-power"),
      ],
      wires: [
        w("elf.P1", "bus.3V3"),
        w("elf.P6", "bus.GND"),
        w("elf.P8", "bus.TX"),
        w("elf.P10", "bus.RX"),
        w("bus.DATA", "pan.DATA"),
        w("pan.DATA", "tilt.DATA"),
        w("power.V+", "pan.VMOTOR"),
        w("pan.VMOTOR", "tilt.VMOTOR"),
        w("power.GND", "pan.GND"),
        w("pan.GND", "tilt.GND"),
        w("power.GND", "bus.GND"),
      ],
    },
    {
      name: "Hello, LED",
      level: "Beginner",
      minutes: 3,
      description: "Your first circuit: blink an LED module with an Uno.",
      learn: "A digital output switches HIGH and LOW. The LED module includes a series resistor; a bare LED requires one.",
      nodes: [n("b", "uno"), n("led", "led")],
      wires: [w("b.D13", "led.SIG"), w("b.GND", "led.GND")],
    },
    {
      name: "Push to light",
      level: "Beginner",
      minutes: 4,
      description: "Hold a button to light an LED with an Arduino Nano.",
      learn: "Read a digital input and use its value to control an output.",
      nodes: [n("b", "nano"), n("button", "button"), n("led", "led")],
      wires: [
        w("b.VCC", "button.VCC"),
        w("b.GND", "button.GND"),
        w("button.OUT", "b.D2"),
        w("b.D13", "led.SIG"),
        w("b.GND", "led.GND"),
      ],
    },
    {
      name: "Knob dimmer",
      level: "Beginner",
      minutes: 5,
      description: "Turn a potentiometer to change LED brightness.",
      learn: "An analog input samples a voltage. PWM changes the average output power.",
      nodes: [n("b", "uno"), n("pot", "pot"), n("led", "led")],
      wires: [
        w("b.VCC", "pot.VCC"),
        w("b.GND", "pot.GND"),
        w("pot.OUT", "b.A0"),
        w("b.D9", "led.SIG"),
        w("b.GND", "led.GND"),
      ],
    },
    {
      name: "Servo follows the knob",
      level: "Beginner",
      minutes: 5,
      description: "Map an analog reading to a virtual servo angle.",
      learn: "The control pulse and the motor power are different connections. Use an independent motor supply and common ground.",
      nodes: [
        n("b", "uno"),
        n("pot", "pot"),
        n("servo", "servo"),
        n("power", "battery"),
      ],
      wires: [
        w("b.VCC", "pot.VCC"),
        w("b.GND", "pot.GND"),
        w("pot.OUT", "b.A0"),
        w("b.D9", "servo.SIG"),
        w("power.V+", "servo.VCC"),
        w("power.GND", "servo.GND"),
        w("power.GND", "b.GND"),
      ],
    },
    {
      name: "Parking sensor",
      level: "Intermediate",
      minutes: 6,
      description: "Use a distance reading to control a buzzer.",
      learn: "Time an ultrasonic echo and convert time of flight to distance.",
      nodes: [n("b", "uno"), n("sonar", "ultrasonic"), n("buzzer", "buzzer")],
      wires: [
        w("b.VCC", "sonar.VCC"),
        w("b.GND", "sonar.GND"),
        w("b.D9", "sonar.TRIG"),
        w("sonar.ECHO", "b.D8"),
        w("b.D3", "buzzer.SIG"),
        w("b.GND", "buzzer.GND"),
      ],
    },
    {
      name: "Night light on 3.3 V",
      level: "Intermediate",
      minutes: 6,
      description: "Read a light sensor on an STM32 and switch an LED.",
      learn: "Stay within 3.3 V I/O levels. A threshold turns an analog reading into an on/off decision.",
      nodes: [n("b", "stm32"), n("ldr", "ldr"), n("led", "led")],
      wires: [
        w("b.VCC", "ldr.VCC"),
        w("b.GND", "ldr.GND"),
        w("ldr.OUT", "b.PA0"),
        w("b.PC13", "led.SIG"),
        w("b.GND", "led.GND"),
      ],
    },
    {
      name: "Two boards talking",
      level: "Intermediate",
      minutes: 8,
      description: "Send a button state from an Uno to a Nano over UART.",
      learn: "Connect TX to RX and share ground. Both ends agree on the baud rate.",
      nodes: [
        n("b", "uno"),
        n("b2", "nano"),
        n("button", "button"),
        n("led", "led"),
      ],
      wires: [
        w("b.VCC", "button.VCC"),
        w("b.GND", "button.GND"),
        w("button.OUT", "b.D2"),
        w("b.TX", "b2.RX"),
        w("b.GND", "b2.GND"),
        w("b2.D13", "led.SIG"),
        w("b2.GND", "led.GND"),
      ],
    },
    {
      name: "5 V meets 3.3 V",
      level: "Intermediate",
      minutes: 10,
      description: "Connect an Uno transmitter to an ESP32 through a level shifter.",
      learn: "A level shifter separates the high and low voltage signal domains.",
      nodes: [n("b", "uno"), n("b2", "esp32"), n("shift", "shifter")],
      wires: [
        w("b.VCC", "shift.HV"),
        w("b2.VCC", "shift.LV"),
        w("b.GND", "shift.GND"),
        w("b2.GND", "shift.GND"),
        w("b.TX", "shift.H1"),
        w("shift.L1", "b2.RX"),
      ],
    },
    {
      name: "Pico weather screen",
      level: "Intermediate",
      minutes: 8,
      description: "Send a temperature and humidity reading to an OLED display.",
      learn: "I²C devices share SDA and SCL. Power this exercise at 3.3 V.",
      nodes: [n("b", "pico"), n("dht", "dht"), n("oled", "oled")],
      wires: [
        w("b.VCC", "dht.VCC"),
        w("b.GND", "dht.GND"),
        w("dht.DATA", "b.GP2"),
        w("b.VCC", "oled.VCC"),
        w("b.GND", "oled.GND"),
        w("b.GP4", "oled.SDA"),
        w("b.GP5", "oled.SCL"),
      ],
    },
    {
      name: "Wi-Fi weather node",
      level: "Advanced",
      minutes: 10,
      description: "Represent a NodeMCU weather reading with RGB light and a virtual network message.",
      learn: "The simulated network event stays in this browser; no real device or cloud request is made.",
      nodes: [n("b", "nodemcu"), n("dht", "dht"), n("rgb", "rgb")],
      wires: [
        w("b.VCC", "dht.VCC"),
        w("b.GND", "dht.GND"),
        w("dht.DATA", "b.D4"),
        w("b.D1", "rgb.R"),
        w("b.D2", "rgb.G"),
        w("b.D3", "rgb.B"),
        w("b.GND", "rgb.GND"),
      ],
    },
    {
      name: "Robot: brain and muscle",
      level: "Advanced",
      minutes: 15,
      description: "A Pi sends commands to a Mega, which controls a motor driver.",
      learn: "A 3.3 V transmitter can feed the Mega's RX. Motor current runs through the external supply and H-bridge.",
      nodes: [
        n("b", "mega"),
        n("b2", "pi4"),
        n("driver", "driver"),
        n("motor", "motor"),
        n("power", "battery"),
      ],
      wires: [
        w("b2.TX", "b.RX"),
        w("b2.GND", "b.GND"),
        w("b.D9", "driver.IN1"),
        w("b.D8", "driver.IN2"),
        w("b.GND", "driver.GND"),
        w("power.V+", "driver.VM"),
        w("power.GND", "driver.GND"),
        w("driver.OUT1", "motor.PLUS"),
        w("driver.OUT2", "motor.MINUS"),
      ],
    },
    {
      name: "Free build",
      level: "Sandbox",
      minutes: 0,
      description: "An open bench. Choose boards and parts, then connect their pins.",
      learn: "Static wiring checks identify power shorts, output conflicts, and obvious voltage mismatches. Free build does not execute arbitrary firmware.",
      nodes: [n("b", "uno")],
      wires: [],
    },
    t1_console_mission(),
    t1_console_carrier_mission(),
  ]
}

///|
pub fn mission(index : Int32) -> Mission {
  let all = missions()
  all[index.clamp(min=0, max=all.length() - 1)]
}

///|
fn t1_console_mission() -> Mission {
  {
    name: "Vectie T1 handheld console",
    level: "Your project",
    minutes: 10,
    description: "Wire the USB-powered input board for the Vectie T1 console prototype.",
    learn: "A 3.3 V rail feeds the stick. Enable and Grip close to ground; Pause opens its normally closed contact. The 10 kΩ pull-ups give open contacts a defined HIGH level. MoonRobo owns the interpretation of these inputs.",
    nodes: [
      n("feather", "t1-feather"),
      n("stick", "t1-stick"),
      n("enable", "t1-enable"),
      n("grip", "t1-grip"),
      n("pause", "t1-pause"),
      n("r_enable", "t1-pullup"),
      n("r_grip", "t1-pullup"),
      n("r_pause", "t1-pullup"),
    ],
    wires: [
      w("feather.3V3", "stick.VCC"),
      w("feather.GND", "stick.GND"),
      w("stick.X", "feather.A0"),
      w("stick.Y", "feather.A1"),
      w("feather.GND", "enable.COM"),
      w("feather.GND", "grip.COM"),
      w("feather.GND", "pause.COM"),
      w("feather.D5", "enable.NO"),
      w("feather.D6", "grip.NO"),
      w("feather.D9", "pause.NC"),
      w("feather.3V3", "r_enable.A"),
      w("feather.3V3", "r_grip.A"),
      w("feather.3V3", "r_pause.A"),
      w("r_enable.B", "feather.D5"),
      w("r_grip.B", "feather.D6"),
      w("r_pause.B", "feather.D9"),
    ],
  }
}

///|
fn t1_console_carrier_mission() -> Mission {
  let study = t1_console_mission()
  {
    ..study,
    name: "Vectie T1 console carrier R1",
    description: "Trace the carrier's analog range guards and three switch inputs.",
    learn: "The stick supply and return each pass through 1 kΩ. Two 100 kΩ pull-downs bring open wipers toward ground. The switch pull-ups retain the R0 assignments. The OLED connects to the Feather's onboard STEMMA QT.",
    nodes: study.nodes +
    [
      n("r_v", "t1-series"),
      n("r_return", "t1-series"),
      n("r_x", "t1-pulldown"),
      n("r_y", "t1-pulldown"),
    ],
    wires: study.wires[2:].to_owned() +
    [
      w("feather.3V3", "r_v.A"),
      w("r_v.B", "stick.VCC"),
      w("feather.GND", "r_return.B"),
      w("r_return.A", "stick.GND"),
      w("feather.GND", "r_x.A"),
      w("r_x.B", "feather.A0"),
      w("feather.GND", "r_y.A"),
      w("r_y.B", "feather.A1"),
    ],
  }
}

///|
pub fn completed_connections(mission : Mission, wires : Array[Wire]) -> Int32 {
  mission.wires.filter(w => connected(wires, w.a, w.b)).length()
}

///|
pub fn ready(
  mission : Mission,
  nodes : Array[Node],
  wires : Array[Wire],
) -> Bool {
  validate(nodes, wires).is_empty() &&
  completed_connections(mission, wires) == mission.wires.length()
}

///|
pub fn board_parts() -> Array[String] {
  [
    "Microcontroller", "USB connector", "Voltage regulator", "Power header", "Digital I/O header",
    "Analog inputs", "Reset button", "Clock crystal",
  ]
}

///|
/// Board-specific anatomy: the ELF is a carrier/core-module assembly, not an AVR board.
pub fn board_parts_for(id : String) -> Array[String] {
  if id == "elf" {
    [
      "FET3588 core module", "Ethernet & stacked USB", "Carrier power circuitry",
      "P26 40-pin header", "P28 expansion header", "Board-to-board & FPC sockets",
      "Buttons & right-edge ports", "Separate antenna panel",
    ]
  } else {
    board_parts()
  }
}

///|
pub fn part_description(name : String) -> String {
  match name {
    "FET3588 core module" =>
      "The 50 × 68 mm FET3588-C module carries the diagonal RK3588, two diagonal memory packages, eMMC and power components. Its outline follows Forlinx's specification; package details are reconstructed from your photograph. Lift it with Explode to inspect the carrier underneath."
    "Ethernet & stacked USB" =>
      "P13 is the RJ45 connector; P22 and P8 are the USB-A connectors. Their embedded STEP bodies and placements come directly from the ELF V1.2 PCB design."
    "Carrier power circuitry" =>
      "The carrier uses the original component placements, top and bottom pads, copper tracks, vias and silkscreen from the Altium design. Embedded STEP bodies are retained; components without one use a simplified body at the original footprint location."
    "P26 40-pin header" =>
      "The 2 × 20 header uses the original 2.54 mm pitch and numbered pad coordinates. In the photographed orientation, pin 1 is at the right end. Schematic pins 1, 6, 8 and 10 provide 3.3 V, GND, UART9 TX and RX. Locate the physical pin-1 marker before wiring."
    "P28 expansion header" =>
      "P28 is the shorter 2 × 10, 2.54 mm header beside P26. Its geometry and placement come from the original footprint and embedded STEP model."
    "Board-to-board & FPC sockets" =>
      "P1–P4 are four 100-pin, 0.4 mm board-to-board sockets beneath the core module. They are distinct from the FPC display/camera sockets P14–P16. Explode separates the module so these connections can be inspected."
    "Buttons & right-edge ports" =>
      "K1–K3 are the three buttons. The source identifies P5 as USB power, P10 as USB debug, P18 as USB OTG and P17 as HDMI. Positions and rotations follow their PCB footprints; bodies missing from the source are simplified."
    "Separate antenna panel" =>
      "The separate blue strip above the main board carries six coaxial bulkhead connectors, two attached black antennas, and thin coax cables. It is not the servo interface circuit."
    "Microcontroller" =>
      "Stores the program, reads inputs, and drives outputs. Its architecture and memory determine which firmware it can run."
    "USB connector" =>
      "Provides a computer connection and, on many boards, power. A USB bridge translates serial communication."
    "Voltage regulator" =>
      "Converts the input rail to a stable logic supply. Its current and thermal limits matter."
    "Power header" =>
      "Exposes logic power and ground. Motor power belongs on its own rated supply."
    "Digital I/O header" =>
      "Connects digital signals. Some pins support PWM or a serial bus; pin assignments vary by board."
    "Analog inputs" =>
      "An ADC samples input voltage. Never exceed the selected board's allowed input voltage."
    "Reset button" => "Restarts execution without erasing the stored program."
    "Clock crystal" =>
      "Provides the timing reference for the controller or its USB bridge."
    _ =>
      "Inspect this assembly's role in structure, power, actuation, sensing, or control."
  }
}
