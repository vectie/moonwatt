///|
#derive(FromJson)
struct LoadCase {
  id : String
  host_a : Double
  screen_a : Double
  mcu_a : Double
  screen_open : Bool
  expected : String
}

///|
#derive(FromJson)
struct Fixture {
  schema : String
  source_min_v : Double
  source_budget_a : Double
  minimum_rail_v : Double
  common_loop_ohm : Double
  host_loop_ohm : Double
  screen_loop_ohm : Double
  mcu_usb_loop_ohm : Double
  cases : Array[LoadCase]
}

///|
fn resistor(
  id : String,
  a : String,
  b : String,
  value : Double,
) -> @lab.ElectricalPart {
  { id, a, b, kind: "resistor", value, }
}

///|
fn solve(fixture : Fixture, load : LoadCase) -> Json raise {
  guard [load.host_a, load.screen_a, load.mcu_a].all(n => n > 0) else {
    fail("Invalid load in " + load.id)
  }
  let branches = [
    resistor("common-cable", "SOURCE", "BUS", fixture.common_loop_ohm),
    resistor("host-cable", "BUS", "HOST_5V", fixture.host_loop_ohm),
    resistor("usb-cable", "HOST_5V", "INPUT_5V", fixture.mcu_usb_loop_ohm),
    resistor(
      "host-load",
      "HOST_5V",
      "GND",
      fixture.minimum_rail_v / load.host_a,
    ),
    resistor("mcu-load", "INPUT_5V", "GND", fixture.minimum_rail_v / load.mcu_a),
    resistor(
      "screen-load",
      "SCREEN_5V",
      "GND",
      fixture.minimum_rail_v / load.screen_a,
    ),
  ]
  if !load.screen_open {
    branches.push(
      resistor("screen-cable", "BUS", "SCREEN_5V", fixture.screen_loop_ohm),
    )
  }
  let budget = load.host_a +
    load.mcu_a +
    (if load.screen_open { 0.0 } else { load.screen_a })
  let result = @lab.solve_electrical(
    branches,
    [
      { net: "SOURCE", volts: Some(fixture.source_min_v), },
      { net: "GND", volts: Some(0), },
    ],
    [],
    0,
  )
  let host = @lab.net_voltage(result.nets, "HOST_5V").unwrap_or(-1)
  let screen = @lab.net_voltage(result.nets, "SCREEN_5V").unwrap_or(-1)
  let input = @lab.net_voltage(result.nets, "INPUT_5V").unwrap_or(-1)
  let source_current = result.branches[0].amps.unwrap_or(-1)
  let observed = if !result.issues.is_empty() {
    "solver-error"
  } else if budget > fixture.source_budget_a ||
    source_current > fixture.source_budget_a {
    "out-of-budget"
  } else if host < fixture.minimum_rail_v || input < fixture.minimum_rail_v {
    "undervoltage"
  } else if load.screen_open && screen.abs() < 1.0e-7 {
    "screen-unpowered"
  } else if screen < fixture.minimum_rail_v {
    "undervoltage"
  } else {
    "powered"
  }
  guard observed == load.expected else {
    fail("Unexpected electrical result for \{load.id}: \{observed}")
  }
  {
    "id": load.id,
    "status": observed,
    "requested_load_a": budget,
    "modeled_source_a": source_current,
    "host_v": host,
    "screen_v": screen,
    "input_v": input,
    "solver": ToJson::to_json(result),
  }
}

///|
fn joystick_sweep() -> Json raise {
  let readings : Array[Json] = []
  let mut last = -1.0
  for position in [0.0001, 0.25, 0.50, 0.75, 0.9999] {
    let result = @lab.solve_electrical(
      [
        resistor("R1-or-R3-high-rail", "3V3", "HIGH", 1000),
        resistor("R2-or-R4-low-rail", "LOW", "GND", 1000),
        resistor("active-pot-top", "HIGH", "ADC", (1.0 - position) * 10000),
        resistor("active-pot-bottom", "ADC", "LOW", position * 10000),
        resistor("other-pot-top", "HIGH", "OTHER", 5000),
        resistor("other-pot-bottom", "OTHER", "LOW", 5000),
        resistor("active-adc-pulldown", "ADC", "GND", 100000),
        resistor("other-adc-pulldown", "OTHER", "GND", 100000),
      ],
      [{ net: "3V3", volts: Some(3.3), }, { net: "GND", volts: Some(0), }],
      [],
      0,
    )
    let voltage = @lab.net_voltage(result.nets, "ADC").unwrap_or(-1)
    guard result.issues.is_empty() &&
      voltage > last &&
      voltage > 0 &&
      voltage < 3.3 else {
      fail("The R2 joystick model did not yield a bounded monotonic response")
    }
    last = voltage
    readings.push({
      "position": position,
      "wiper_v": voltage,
      "ideal_12bit_count": (voltage / 3.3 * 4095).round().to_int(),
    })
  }
  {
    "scope": "One stick's two 10 kΩ pots, the shared 1 kΩ rail resistors and two 100 kΩ pulldowns. Sweep one wiper while holding the other centered. Both R2 sticks use this topology.",
    "status": "monotonic",
    "readings": readings,
  }
}

///|
fn main raise {
  guard @env.args() is [_, path] else {
    fail(
      "Usage: moon run --target native cmd/console_electrical -- POWER_FIXTURE.json",
    )
  }
  let model : Fixture = @json.from_json(
    @json.parse(@fs.read_file_to_string(path), reject_duplicate_keys=true),
  )
  guard model.schema == "vectie.console-dc-fixture.v1" &&
    !model.cases.is_empty() &&
    [
      model.source_min_v,
      model.source_budget_a,
      model.minimum_rail_v,
      model.common_loop_ohm,
      model.host_loop_ohm,
      model.screen_loop_ohm,
      model.mcu_usb_loop_ohm,
    ].all(n => n > 0) else {
    fail("Invalid console DC fixture")
  }
  let cases : Array[Json] = [ for load in model.cases => solve(model, load) ]
  let report : Json = {
    "schema": "moonwatt.robot-console-dc-result.v1",
    "status": "pass",
    "cases": cases,
    "joystick": joystick_sweep(),
    "scope": "Static resistive load equivalents and an open branch. Current budget is a separate limit check. No transient, regulator, USB or bench evidence.",
    "physical_release": false,
  }
  println(report.stringify(indent=2))
}
