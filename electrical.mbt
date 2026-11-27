///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct ElectricalPart {
  id : String
  a : String
  b : String
  kind : String
  value : Double
}

///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct NetReading {
  net : String
  volts : Double?
}

///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct BranchReading {
  id : String
  amps : Double?
  watts : Double?
}

///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct ElectricalResult {
  nets : Array[NetReading]
  branches : Array[BranchReading]
  issues : Array[String]
}

///|
/// Parse SI resistor/capacitor values, including 4K7 and 0R links.
pub fn electrical_value(raw : String, kind : String) -> Double? {
  let s = raw
    .trim()
    .to_owned()
    .to_lower()
    .replace_all(old="µ", new="u")
    .replace_all(old="μ", new="u")
    .replace_all(old="Ω", new="r")
    .replace_all(old="ω", new="r")
  if s == "" ||
    s.contains("nc") ||
    s.contains("dnp") ||
    s.contains("unspecified") {
    return None
  }
  let units : Array[(String, Double)] = if kind == "capacitor" {
    [
      ("pf", 1.0e-12),
      ("nf", 1.0e-9),
      ("uf", 1.0e-6),
      ("mf", 1.0e-3),
      ("f", 1.0),
      ("p", 1.0e-12),
      ("n", 1.0e-9),
      ("u", 1.0e-6),
    ]
  } else {
    [("ohm", 1.0), ("meg", 1.0e6), ("k", 1.0e3), ("m", 1.0e6), ("r", 1.0)]
  }
  for (unit, multiplier) in units {
    if s.contains(unit) {
      let bits = s.split(unit).to_array()
      let left = bits[0].to_owned()
      let right = bits.get(1).map(v => v.to_owned()).unwrap_or("")
      let value = if right == "" { left } else { "\{left}.\{right}" }
      let n = @string.parse_double(value) catch { _ => return None }
      return if n >= 0.0 && n < 1.0e15 { Some(n * multiplier) } else { None }
    }
  }
  let n = @string.parse_double(s) catch { _ => return None }
  if n >= 0.0 && n < 1.0e15 {
    Some(n)
  } else {
    None
  }
}

///|
pub fn hardware_electrical_parts(
  edits : Array[HardwareEdit],
) -> Array[ElectricalPart] {
  passive_electrical_parts(elf_components(), edits)
}

///|
fn passive_electrical_parts(
  components : Array[HardwareComponent],
  edits : Array[HardwareEdit],
) -> Array[ElectricalPart] {
  let parts = []
  for c in components {
    if !hardware_enabled(c.id, edits) ||
      c.pins.length() != 2 ||
      !["resistor", "capacitor"].contains(c.kind) {
      continue
    }
    if c.pins[0].net == "" || c.pins[1].net == "" {
      continue
    }
    if electrical_value(hardware_value(c, edits), c.kind) is Some(value) {
      parts.push({
        id: c.id,
        a: c.pins[0].net,
        b: c.pins[1].net,
        kind: c.kind,
        value,
      })
    }
  }
  parts
}

///|
pub fn net_voltage(readings : Array[NetReading], net : String) -> Double? {
  for r in readings {
    if r.net == net {
      return r.volts
    }
  }
  None
}

///|
/// DC nodal analysis, or backward-Euler RC analysis when dt > 0.
/// Source voltages are explicit boundary conditions. Unanchored networks
/// remain floating; semiconductor pins are not silently assigned a model.
pub fn solve_electrical(
  parts : Array[ElectricalPart],
  sources : Array[NetReading],
  previous : Array[NetReading],
  dt : Double,
) -> ElectricalResult {
  let fixed : Map[String, Double] = Map([])
  let nets : Map[String, Unit] = Map([])
  let issues : Array[String] = []
  for s in sources {
    if s.volts is Some(v) {
      if v.abs() > 1000.0 || v != v {
        issues.push("Invalid source voltage.")
        continue
      }
      if fixed.get(s.net) is Some(old) && (old - v).abs() > 1.0e-9 {
        issues.push("Conflicting voltage sources on \{s.net}.")
      }
      fixed[s.net] = v
      nets[s.net] = ()
    }
  }
  let connected : Map[String, Array[String]] = Map([])
  let links : Map[String, Array[String]] = Map([])
  for p in parts {
    if p.value < 0.0 ||
      p.value != p.value ||
      p.value > 1.0e15 ||
      !["resistor", "capacitor"].contains(p.kind) {
      issues.push("Invalid electrical model for \{p.id}.")
      continue
    }
    if p.kind == "resistor" && p.value == 0.0 {
      links.get_or_init(p.a, () => []).push(p.b)
      links.get_or_init(p.b, () => []).push(p.a)
    }
    nets[p.a] = ()
    nets[p.b] = ()
    let conducts = p.kind == "resistor" ||
      (p.kind == "capacitor" && dt > 0.0 && p.value > 0.0)
    if conducts {
      connected.get_or_init(p.a, () => []).push(p.b)
      connected.get_or_init(p.b, () => []).push(p.a)
    }
  }
  let link_voltage : Map[String, Double] = Map([])
  for start, voltage in fixed {
    let pending = [start]
    for i = 0; i < pending.length(); i = i + 1 {
      let net = pending[i]
      if link_voltage.get(net) is Some(old) {
        if (old - voltage).abs() > 1.0e-9 {
          issues.push(
            "A wire or jumper network shorts different supply voltages.",
          )
        }
        continue
      }
      link_voltage[net] = voltage
      for other in links.get(net).unwrap_or([]) {
        pending.push(other)
      }
    }
  }
  if dt < 0.0 || dt != dt {
    issues.push("Invalid analysis time step.")
  }
  let known : Map[String, Unit] = Map([])
  let queue : Array[String] = []
  for net, _ in fixed {
    known[net] = ()
    queue.push(net)
  }
  for i = 0; i < queue.length(); i = i + 1 {
    for other in connected.get(queue[i]).unwrap_or([]) {
      if !known.contains(other) {
        known[other] = ()
        queue.push(other)
      }
    }
  }
  let unknown : Map[String, Int32] = Map([])
  for net, _ in known {
    if !fixed.contains(net) {
      unknown[net] = unknown.length()
    }
  }
  let size = unknown.length()
  let matrix = [ for _ in 0..<size => [ for _ in 0..<=size => 0.0 ] ]
  for p in parts {
    let g = if p.kind == "resistor" {
      1.0 / p.value.max(0.001)
    } else if p.kind == "capacitor" && dt > 0.0 {
      p.value / dt
    } else {
      0.0
    }
    if g <= 0.0 || !known.contains(p.a) || !known.contains(p.b) {
      continue
    }
    let history = if p.kind == "capacitor" {
      g *
      (
        net_voltage(previous, p.a).unwrap_or(0.0) -
        net_voltage(previous, p.b).unwrap_or(0.0)
      )
    } else {
      0.0
    }
    for (a, b, injection) in [(p.a, p.b, history), (p.b, p.a, -history)] {
      if unknown.get(a) is Some(i) {
        matrix[i][i] += g
        matrix[i][size] += injection
        if unknown.get(b) is Some(j) {
          matrix[i][j] -= g
        } else if fixed.get(b) is Some(v) {
          matrix[i][size] += g * v
        }
      }
    }
  }
  let mut singular = false
  if issues.is_empty() {
    for col in 0..<size {
      let mut pivot = col
      for row in (col + 1)..<size {
        if matrix[row][col].abs() > matrix[pivot][col].abs() {
          pivot = row
        }
      }
      if matrix[pivot][col].abs() < 1.0e-15 {
        singular = true
        break
      }
      if pivot != col {
        let temp = matrix[col]
        matrix[col] = matrix[pivot]
        matrix[pivot] = temp
      }
      for row in (col + 1)..<size {
        let factor = matrix[row][col] / matrix[col][col]
        if factor.abs() < 1.0e-20 {
          continue
        }
        for k in (col + 1)..<=size {
          matrix[row][k] -= factor * matrix[col][k]
        }
        matrix[row][col] = 0.0
      }
    }
  }
  if singular {
    issues.push(
      "The circuit is singular; check source references and connections.",
    )
  }
  let solution = [ for _ in 0..<size => 0.0 ]
  if issues.is_empty() {
    for reverse in 0..<size {
      let row = size - reverse - 1
      let mut value = matrix[row][size]
      for col in (row + 1)..<size {
        value -= matrix[row][col] * solution[col]
      }
      solution[row] = value / matrix[row][row]
    }
  }
  let readings : Array[NetReading] = []
  for net, _ in nets {
    let value = if !issues.is_empty() {
      None
    } else if fixed.get(net) is Some(v) {
      Some(v)
    } else if unknown.get(net) is Some(i) {
      Some(solution[i])
    } else {
      None
    }
    readings.push({ net, volts: value, })
  }
  let branches : Array[BranchReading] = []
  for p in parts {
    let a = net_voltage(readings, p.a)
    let b = net_voltage(readings, p.b)
    let amps = match (a, b) {
      (Some(a), Some(b)) =>
        if p.kind == "resistor" {
          Some((a - b) / p.value.max(0.001))
        } else if dt > 0.0 {
          Some(
            p.value /
            dt *
            (
              a -
              b -
              (
                net_voltage(previous, p.a).unwrap_or(0.0) -
                net_voltage(previous, p.b).unwrap_or(0.0)
              )
            ),
          )
        } else {
          Some(0.0)
        }
      _ => None
    }
    branches.push({
      id: p.id,
      amps,
      watts: amps.map(i => {
        if p.kind == "resistor" {
          i * i * p.value.max(0.001)
        } else {
          0.0
        }
      }),
    })
  }
  { nets: readings, branches, issues, }
}
