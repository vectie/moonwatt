///|
#derive(Debug, ToJson, FromJson)
pub(all) struct Board {
  id : String
  name : String
  maker : String
  chip : String
  clock : String
  flash : String
  ram : String
  gpio : Int32
  analog : String
  wireless : String
  voltage : Int32
  summary : String
}

///|
/// Board specifications are a dated transcription of the reference lab, not current purchase advice.
pub fn boards() -> Array[Board] {
  [
    {
      id: "uno",
      name: "Arduino Uno R3",
      maker: "Arduino",
      chip: "ATmega328P",
      clock: "16 MHz",
      flash: "32 KB",
      ram: "2 KB",
      gpio: 20,
      analog: "6 × 10-bit",
      wireless: "None",
      voltage: 5,
      summary: "A friendly first step into electronics. Connect a sensor, write a sketch, and see an idea come alive.",
    },
    {
      id: "nano",
      name: "Arduino Nano",
      maker: "Arduino",
      chip: "ATmega328P",
      clock: "16 MHz",
      flash: "32 KB",
      ram: "2 KB",
      gpio: 22,
      analog: "8 inputs",
      wireless: "None",
      voltage: 5,
      summary: "The familiar AVR controller in a compact, breadboard-friendly shape.",
    },
    {
      id: "mega",
      name: "Arduino Mega 2560 R3",
      maker: "Arduino",
      chip: "ATmega2560",
      clock: "16 MHz",
      flash: "256 KB",
      ram: "8 KB",
      gpio: 54,
      analog: "16 inputs",
      wireless: "None",
      voltage: 5,
      summary: "More pins and memory for projects with many sensors and actuators.",
    },
    {
      id: "esp32",
      name: "ESP32 DevKit V1",
      maker: "Espressif / DOIT",
      chip: "ESP32 · dual LX6",
      clock: "240 MHz",
      flash: "4 MB",
      ram: "520 KB",
      gpio: 25,
      analog: "12-bit ADC",
      wireless: "Wi-Fi + Bluetooth",
      voltage: 3,
      summary: "A connected controller for wireless sensing and interactive projects.",
    },
    {
      id: "nodemcu",
      name: "NodeMCU ESP8266",
      maker: "NodeMCU",
      chip: "ESP8266EX",
      clock: "80 MHz",
      flash: "4 MB",
      ram: "≈80 KB",
      gpio: 11,
      analog: "1 input",
      wireless: "Wi-Fi",
      voltage: 3,
      summary: "A small Wi-Fi controller for simple connected devices.",
    },
    {
      id: "pico",
      name: "Raspberry Pi Pico",
      maker: "Raspberry Pi",
      chip: "RP2040",
      clock: "133 MHz",
      flash: "2 MB",
      ram: "264 KB",
      gpio: 26,
      analog: "3 × 12-bit",
      wireless: "None",
      voltage: 3,
      summary: "Two cores and programmable I/O in an accessible microcontroller.",
    },
    {
      id: "stm32",
      name: "STM32 Blue Pill",
      maker: "Generic STM32 board",
      chip: "STM32F103C8T6",
      clock: "72 MHz",
      flash: "64 KB",
      ram: "20 KB",
      gpio: 32,
      analog: "10 × 12-bit",
      wireless: "None",
      voltage: 3,
      summary: "An ARM microcontroller for exploring timers, buses, and embedded control.",
    },
    {
      id: "pi4",
      name: "Raspberry Pi 4 Model B",
      maker: "Raspberry Pi",
      chip: "BCM2711 · Cortex-A72",
      clock: "1.5 GHz",
      flash: "microSD",
      ram: "1–8 GB",
      gpio: 26,
      analog: "External ADC required",
      wireless: "Wi-Fi + Bluetooth",
      voltage: 3,
      summary: "A Linux computer for the high-level brain of a robot.",
    },
  ]
}

///|
pub fn board(id : String) -> Board {
  for b in boards() {
    if b.id == id {
      return b
    }
  }
  boards()[0]
}

///|
pub fn logic_label(voltage : Int32) -> String {
  if voltage == 3 {
    "3.3 V"
  } else {
    "\{voltage} V"
  }
}

///|
#derive(Debug, ToJson, FromJson)
pub(all) struct Robot {
  id : String
  name : String
  maker : String
  category : String
  height : Double
  mass : Double
  dof : Int32
  speed : Double
  payload : Double
  runtime : Double
  summary : String
}

///|
/// Values reproduce the reference comparison; negative values mean unpublished.
pub fn robots() -> Array[Robot] {
  [
    {
      id: "optimus",
      name: "Optimus Gen 2",
      maker: "Tesla",
      category: "Humanoid",
      height: 1.73,
      mass: 63,
      dof: 52,
      speed: -1,
      payload: 20,
      runtime: -1,
      summary: "Explore how electric actuators, tactile hands, and vision work together in a humanoid.",
    },
    {
      id: "atlas",
      name: "Atlas",
      maker: "Boston Dynamics",
      category: "Electric humanoid",
      height: 1.5,
      mass: 89,
      dof: 56,
      speed: -1,
      payload: 50,
      runtime: 4,
      summary: "Electric joints and a compact body built around dynamic whole-body movement.",
    },
    {
      id: "atlas-hd",
      name: "Atlas HD",
      maker: "Boston Dynamics",
      category: "Hydraulic humanoid",
      height: 1.5,
      mass: 89,
      dof: 28,
      speed: 2.5,
      payload: 11,
      runtime: 0.8,
      summary: "Discover hydraulic actuation and the balance system of a research humanoid.",
    },
    {
      id: "neo",
      name: "NEO Gamma",
      maker: "1X",
      category: "Home humanoid",
      height: 1.65,
      mass: 30,
      dof: 75,
      speed: 1.4,
      payload: 25,
      runtime: 4,
      summary: "A soft-covered robot designed around interaction in home environments.",
    },
    {
      id: "g1",
      name: "G1",
      maker: "Unitree",
      category: "Compact humanoid",
      height: 1.32,
      mass: 35,
      dof: 23,
      speed: 2,
      payload: 2,
      runtime: 2,
      summary: "A compact humanoid. Explore its joints, assemble its systems, and try a virtual test drive.",
    },
    {
      id: "h1",
      name: "H1",
      maker: "Unitree",
      category: "Humanoid",
      height: 1.8,
      mass: 47,
      dof: 19,
      speed: 3.3,
      payload: -1,
      runtime: -1,
      summary: "Long legs and high-torque actuators for large-scale biped movement.",
    },
    {
      id: "go2",
      name: "Go2",
      maker: "Unitree",
      category: "Quadruped",
      height: 0.4,
      mass: 15,
      dof: 12,
      speed: 2.5,
      payload: 7,
      runtime: 2,
      summary: "Four legs, twelve joints: discover how a quadruped moves and senses its surroundings.",
    },
    {
      id: "stretch",
      name: "Stretch",
      maker: "Boston Dynamics",
      category: "Mobile manipulator",
      height: 2.3,
      mass: 1300,
      dof: 7,
      speed: -1,
      payload: 23,
      runtime: 16,
      summary: "A mobile base, articulated arm, and suction gripper built for moving boxes.",
    },
    {
      id: "vector",
      name: "Vector",
      maker: "Anki",
      category: "Desktop robot",
      height: 0.07,
      mass: 0.16,
      dof: 4,
      speed: 0.2,
      payload: -1,
      runtime: -1,
      summary: "A little tracked companion with a camera, lift, and expressive display.",
    },
    {
      id: "microduck",
      name: "Microduck",
      maker: "Pollen Robotics × Hugging Face",
      category: "Desktop biped",
      height: 0.25,
      mass: 0.8,
      dof: 15,
      speed: -1,
      payload: -1,
      runtime: 1,
      summary: "An approachable miniature biped for experimenting with motion and perception.",
    },
  ]
}

///|
pub fn robot(id : String) -> Robot {
  for r in robots() {
    if r.id == id {
      return r
    }
  }
  robots()[4]
}

///|
pub fn robot_parts(id : String) -> Array[String] {
  match id {
    "go2" =>
      [
        "Body frame", "Battery", "Front legs", "Rear legs", "Joint actuators", "LiDAR",
        "Controller", "Feet",
      ]
    "stretch" =>
      [
        "Mobile base", "Battery", "Mast", "Arm", "Wrist", "Suction gripper", "Cameras",
        "Controller",
      ]
    "vector" =>
      [
        "Chassis", "Battery", "Tracks", "Lift", "Head", "Display", "Camera", "Controller",
      ]
    _ =>
      [
        "Pelvis", "Battery", "Left leg", "Right leg", "Torso", "Left arm", "Right arm",
        "Head & sensors",
      ]
  }
}
