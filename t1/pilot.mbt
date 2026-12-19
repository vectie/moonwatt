///|
/// TI USB layout basics microstrip approximation. Inputs are micrometres,
/// not mils. This does not model a launch, mask, weave, or an adjacent bend.
pub fn usb_ohms(
  w_um : Double,
  gap_um : Double,
  h_um : Double,
  dk : Double,
) -> Double? {
  guard w_um >= 100 &&
    w_um <= 300 &&
    gap_um >= 100 &&
    gap_um <= 3000 &&
    h_um >= 70 &&
    h_um <= 150 &&
    dk >= 3 &&
    dk <= 5 else {
    return None
  }
  let z = 87.0 /
    (dk + 1.41).sqrt() *
    @math.ln(5.98 * h_um / (0.8 * w_um + 35.0))
  Some(2 * z * (1.0 - 0.48 * @math.exp(-0.96 * gap_um / h_um)))
}

///|
#derive(Eq)
pub(all) struct Timing {
  host_us : Int32
  hop_us : Int32
  can_us : Int32
  pipeline_us : Int32
  serial_us : Int32
  decision : Int32
}

///|
/// All times rounded up to a microsecond. The feedback and command
/// links are full duplex. Inject errors into the actual firmware parser.
pub fn timing(baud_k : Int32, delay_us : Int32, fault : String) -> Timing? {
  guard baud_k >= 100 &&
    baud_k <= 4000 &&
    delay_us >= 0 &&
    delay_us <= 10000 &&
    ["none", "crc", "lost", "skew", "duplicate", "reset"].contains(fault) else {
    return None
  }
  fn wire(kind) {
    (@rt.size(kind) * 10000 + baud_k - 1) / baud_k
  }
  let host_us = wire(0)
  let hop_us = wire(1)
  let can_us = 1800
  let uart = host_us + 2 * hop_us
  let pipeline_us = uart.max(can_us) + delay_us
  let serial_us = uart + can_us + delay_us
  let decision = @rt.boundary(
    0,
    if fault == "duplicate" {
      0
    } else {
      1
    },
    @rt.loop_frame(0, 91, 1, if fault == "crc" { 14 } else { -1 }),
    @rt.loop_frame(1, 91, 1, -1),
    @rt.loop_frame(2, 91, 1, -1),
    16383,
    if fault == "lost" {
      16382
    } else {
      16383
    },
    pipeline_us,
    if fault == "skew" {
      51
    } else {
      0
    },
    if fault == "reset" {
      1
    } else {
      0
    },
  )
  Some({ host_us, hop_us, can_us, pipeline_us, serial_us, decision, })
}

///|
#derive(Eq, ToJson)
pub(all) struct Capture {
  rows : Int32
  span_us : Int64
  max_jitter_us : Int64
  max_finish_us : Int32
  first_bad_line : Int32
  fault : String
}

///|
/// Check a single boot session without inferring signal quality from
/// a CSV. Require a timestamp and sequence for every cycle. A missing
/// first/last cycle cannot be hidden by averaging the reported frequency.
pub fn capture(text : String) -> Capture {
  let mut first = -1L
  let mut last = -1L
  let mut count = 0
  let mut peak = 0
  let mut jitter = 0L
  fn result(line : Int32, fault : String) -> Capture {
    {
      rows: count,
      span_us: last - first,
      max_jitter_us: jitter,
      max_finish_us: peak,
      first_bad_line: line,
      fault,
    }
  }
  let mut session = 0L
  for line in text.trim().split("\n") {
    if count == 0 &&
      first < 0 &&
      session == 0 &&
      line.trim() ==
      "session,tick,start_us,finish_us,skew_us,a_mask,b_mask,flags" {
      session = -1
      continue
    }
    let row = count + 2
    if session == 0 {
      return result(1, "Header")
    }
    let fields = line.trim().split(",").collect()
    if fields.length() != 8 {
      return result(row, "Fields")
    }
    let values = fields.map(v => {
      @string.parse_int64(v.trim()) catch {
        _ => -9999999999999999L
      }
    })
    let id = values[0]
    let at = values[2]
    if id < 1 || id > 2147483647L || (session > 0 && id != session) {
      return result(row, "Session")
    }
    if values[1] != count.to_int64() {
      return result(row, "Sequence")
    }
    if at < 0 || at > 9007199254740991L || at <= last {
      return result(row, "Timestamp")
    }
    if values[3] < 0 || values[3] >= 2500 {
      return result(row, "Deadline")
    }
    if values[4] < -50 || values[4] > 50 {
      return result(row, "Sync")
    }
    if values[5] != 16383 || values[6] != 16383 {
      return result(row, "Feedback")
    }
    if values[7] != 0 {
      return result(row, "Transport")
    }
    if first < 0 {
      first = at
    } else {
      jitter = jitter.max((at - last - 2500L).abs())
      if jitter > 50 {
        return result(row, "Period")
      }
      if (at - first - 2500L * count.to_int64()).abs() > 50 {
        return result(row, "Drift")
      }
    }
    session = id
    peak = peak.max(values[3].to_int())
    last = at
    count += 1
  }
  if count < 2 {
    return result(count + 2, "Need two cycles")
  }
  result(0, "")
}
