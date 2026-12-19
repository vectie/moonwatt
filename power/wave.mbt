///|
/// Original samples stay in the inspection worker. Column labels are
/// descriptive only. The operator maps the instrument to the actual probe.
pub struct WaveTable {
  columns : Array[String]
  data : Array[Array[Double]]
  generated : Bool
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct WaveMap {
  time : Int32
  voltage : Int32
  current : Int32
  us_per_unit : Double
  volts_per_unit : Double
  amps_per_unit : Double
  trigger_us : Double
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct WaveWindow {
  offset : Int32
  voltage : Array[Double]
  current : Array[Double]
  first_us : Double
  last_us : Double
  largest_gap_us : Double
  raw_min : Double
  raw_max : Double
  raw_mean : Double
  mean_watts : Double?
  joules : Double?
  overview : Array[(Double, Double)]
}

///|
fn wave_cells(line : StringView, sep : String) -> Array[String] {
  let fields : Array[String] = []
  let mut open = false
  let mut cell = ""
  for token in line.split(sep) {
    let part = token.trim().to_owned()
    if open {
      cell = cell + sep + part
      if !part.has_suffix("\"") {
        continue
      }
      open = false
    } else {
      cell = part
      if part.has_prefix("\"") && (part.length() == 1 || !part.has_suffix("\"")) {
        open = true
        continue
      }
    }
    fields.push(cell.trim(chars="\"").trim().to_owned())
  }
  if open {
    fields.push(cell)
  }
  while fields.last() == Some("") {
    ignore(fields.pop())
  }
  fields
}

///|
fn wave_number(cell : String) -> Double? {
  let x = @string.parse_double(cell) catch { _ => return None }
  if x.is_finite() {
    Some(x)
  } else {
    None
  }
}

///|
/// Numeric time series with optional metadata, header, unit row, or
/// RIGOL X,CH1,...,Start,Increment index layout.
///
/// ```mbt check
/// test {
///   let table = @power.read_wave("Time,CH1\ns,V\n0,5\n1e-6,4.98\n2e-6,5")
///   assert_eq(table.data[1][1], 4.98)
/// }
/// ```
pub fn read_wave(raw : String) -> WaveTable raise SimulationError {
  let mut sep = ","
  let mut labels : Array[String] = []
  let mut units : Array[String] = []
  let mut start = 0.0
  let mut step = 0.0
  let mut indexed = false
  let mut generated = false
  let mut width = 0
  let data : Array[Array[Double]] = []
  let mut line_no = 0
  for line in raw.trim(chars="\u{FEFF}").split("\n") {
    line_no += 1
    let row = line.trim()
    if row.is_empty() {
      continue
    }
    if width == 0 {
      let lower = row.to_owned().to_lower()
      if lower.contains("synthetic") ||
        lower.contains("simulation_us") ||
        lower.contains("moonwatt simulation") {
        generated = true
      }
      if row.has_prefix("#") {
        continue
      }
      sep = if row.contains("\t") {
        "\t"
      } else if row.contains(";") {
        ";"
      } else {
        ","
      }
    }
    let cells = wave_cells(row, sep)
    if width == 0 {
      if cells.length() < 2 {
        if !labels.is_empty() {
          raise Invalid("Expected columns at row \{line_no}.")
        }
        continue
      }
      let x = cells[0].to_lower()
      if labels.is_empty() &&
        x
        is ("model"
        | "firmware"
        | "serial number"
        | "record length"
        | "sample interval"
        | "sample rate"
        | "timebase"
        | "time base"
        | "trigger point"
        | "source"
        | "date"
        | "units"
        | "horizontal scale"
        | "vertical scale") {
        continue
      }
      if x.has_prefix("time") ||
        x.has_prefix("second") ||
        x == "x" ||
        x == "t" ||
        x.has_prefix("t(") ||
        x == "simulation_us" ||
        x == "s" ||
        x == "us" ||
        x == "µs" ||
        x == "ms" ||
        x == "ns" ||
        x.has_prefix("时间") {
        if !labels.is_empty() &&
          (
            x == "second" ||
            x == "seconds" ||
            x == "s" ||
            x == "us" ||
            x == "µs" ||
            x == "ms" ||
            x == "ns"
          ) {
          units = cells
          let n = labels.length()
          if n >= 4 &&
            labels[n - 2].to_lower() == "start" &&
            labels[n - 1].to_lower() == "increment" &&
            cells.length() == n {
            indexed = true
            start = wave_number(cells[n - 2]).unwrap_or(0.0)
            step = wave_number(cells[n - 1]).unwrap_or(0.0)
            guard wave_number(cells[n - 2]) is Some(_) && step > 0 else {
              raise Invalid("Check Start and Increment in the CSV.")
            }
            labels = labels[:n - 2].to_owned()
          }
        } else {
          labels = cells
          units = []
          indexed = false
        }
        continue
      }
      if wave_number(cells[0]) is None {
        if !labels.is_empty() {
          raise Invalid("Expected numeric samples at row \{line_no}.")
        }
        if wave_number(cells[1]) is None {
          labels = cells
        } else {
          raise Invalid("Expected a time or channel header at row \{line_no}.")
        }
        continue
      }
      width = cells.length()
      guard width <= 16 else { raise Invalid("Export at most 16 columns.") }
      if labels.is_empty() {
        labels = Array::makei(width, i => if i == 0 { "Time" } else { "CH\{i}" })
      }
      guard labels.length() == width else {
        raise Invalid("Header and samples disagree at row \{line_no}.")
      }
      for j in 0..<width {
        if units.get(j) is Some(u) && u != "" {
          labels[j] = labels[j] + " (" + u + ")"
        }
        data.push([])
      }
    }
    guard cells.length() == width else {
      raise Invalid("Wrong column count at row \{line_no}.")
    }
    if data[0].length() >= 500000 {
      raise Invalid("Export a shorter record (up to 500,000 samples).")
    }
    for j, cell in cells {
      guard wave_number(cell) is Some(x) else {
        raise Invalid("Invalid sample at row \{line_no}, column \{j+1}.")
      }
      data[j].push(if indexed && j == 0 { start + x * step } else { x })
    }
  }
  guard width >= 2 && data[0].length() >= 3 else {
    raise Invalid("Export time and voltage with at least three samples.")
  }
  { columns: labels, data, generated, }
}

///|
/// Convert the original time base to trigger-relative µs and resample only
/// its intersection with the virtual scope. No padding or extrapolation.
pub fn WaveTable::align(
  self : WaveTable,
  m : WaveMap,
  anchor_us : Double,
) -> WaveWindow raise SimulationError {
  guard self.data.get(m.time) is Some(time) &&
    self.data.get(m.voltage) is Some(volt) &&
    m.voltage != m.time &&
    (
      m.current == -1 ||
      (
        m.current >= 0 &&
        m.current < self.data.length() &&
        m.current != m.voltage &&
        m.current != m.time
      )
    ) else {
    raise Invalid("Choose distinct time, voltage and optional current columns.")
  }
  guard [m.us_per_unit, m.volts_per_unit, m.amps_per_unit].all(x => {
      x.is_finite() && x > 0
    }) &&
    m.trigger_us.is_finite() &&
    anchor_us.is_finite() else {
    raise Invalid("Check units and trigger time.")
  }
  let t = time.map(x => x * m.us_per_unit - m.trigger_us + anchor_us)
  let n = t.length()
  let mut gap = 0.0
  let mut low = volt[0]
  let mut high = volt[0]
  let mut sum = 0.0
  let mut overlap = 0
  let mut energy = 0.0
  for i in 0..<n {
    guard t[i].is_finite() && (i == 0 || t[i] > t[i - 1]) else {
      raise Invalid(
        "Time must increase at every sample. Check the time column or export one segment.",
      )
    }
    if i > 0 && t[i] >= 0 && t[i - 1] <= 180 {
      gap = gap.max(t[i] - t[i - 1])
    }
    if t[i] >= 0 && t[i] <= 180 {
      overlap += 1
    }
    let v = volt[i]
    if (v * m.volts_per_unit).abs() > 1000 ||
      (
        m.current >= 0 &&
        (self.data[m.current][i] * m.amps_per_unit).abs() > 1000
      ) {
      raise Invalid("Check the probe units and gain.")
    }
    if m.current >= 0 && i > 0 {
      let amps = self.data[m.current]
      energy += (t[i] - t[i - 1]) *
        0.5e-6 *
        (v * amps[i] + volt[i - 1] * amps[i - 1]) *
        m.volts_per_unit *
        m.amps_per_unit
    }
    low = low.min(v)
    high = high.max(v)
    sum += v
  }
  // Preserve extrema and actual timestamps in the whole-record preview.
  let overview : Array[(Double, Double)] = []
  let stride = (n + 499) / 500
  for j = 0; j < n; j = j + stride {
    let mut lo = j
    let mut hi = j
    for k in j..<(j + stride).min(n) {
      if volt[k] < volt[lo] {
        lo = k
      }
      if volt[k] > volt[hi] {
        hi = k
      }
    }
    for i in [lo.min(hi), lo.max(hi)] {
      overview.push((t[i] - anchor_us, volt[i] * m.volts_per_unit))
    }
  }
  let voltage : Array[Double] = []
  let current : Array[Double] = []
  let mut offset = 0
  let mut i = 1
  if overlap >= 3 {
    for k in 0..<10801 {
      let us = k.to_double() / 60
      if us < t[0] - 1.0e-9 || us > t[n - 1] + 1.0e-9 {
        continue
      }
      while i < n - 1 && t[i] < us {
        i += 1
      }
      let ratio = ((us - t[i - 1]) / (t[i] - t[i - 1])).max(0.0).min(1.0)
      if voltage.is_empty() {
        offset = k
      }
      voltage.push(
        (volt[i - 1] * (1 - ratio) + volt[i] * ratio) * m.volts_per_unit,
      )
      if m.current >= 0 {
        let col = self.data[m.current]
        current.push(
          (col[i - 1] * (1 - ratio) + col[i] * ratio) * m.amps_per_unit,
        )
      }
    }
  }
  {
    offset,
    voltage,
    current,
    first_us: t[0] - anchor_us,
    last_us: t[n - 1] - anchor_us,
    largest_gap_us: gap,
    mean_watts: if m.current >= 0 {
      Some(energy * 1.0e6 / (t[n - 1] - t[0]))
    } else {
      None
    },
    joules: if m.current >= 0 {
      Some(energy)
    } else {
      None
    },
    raw_min: low * m.volts_per_unit,
    raw_max: high * m.volts_per_unit,
    raw_mean: sum / n.to_double() * m.volts_per_unit,
    overview,
  }
}
