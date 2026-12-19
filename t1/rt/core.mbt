///|
/// CRC-16/CCITT-FALSE, initial state 65535. Invalid state stays invalid.
pub fn crc_step(state : Int32, byte : Int32) -> Int32 {
  guard state >= 0 && state <= 65535 && byte >= 0 && byte < 256 else {
    return -1
  }
  let mut reg = state ^ (byte << 8)
  for _ in 0..<8 {
    reg = ((reg << 1) ^ (if (reg & 32768) != 0 { 0x1021 } else { 0 })) & 65535
  }
  reg
}

///|
/// 0 host → A, 1 A → B, 2 B → A, 3 A → host. A frame is 14 bytes
/// of header, 8 bytes per joint and two CRC bytes, high byte first.
pub fn size(kind : Int32) -> Int32 {
  match kind {
    0 | 3 => 240
    1 | 2 => 128
    _ => -1
  }
}

///|
/// Encode or independently check a byte. Payload is indexed by ascending
/// joint ID, not CAN arbitration order. The board adapter owns the buffers.
pub fn octet(
  kind : Int32,
  session : Int32,
  tick : Int32,
  i : Int32,
  payload : Int32,
  crc : Int32,
) -> Int32 {
  let n = size(kind)
  guard session > 0 && tick >= 0 && i >= 0 && i < n && crc >= 0 && crc <= 65535 else {
    return -1
  }
  match i {
    0 => 0x54
    1 => 0x31
    2 => 1
    3 => kind
    4..<=7 => (session >> ((i - 4) * 8)) & 255
    8..<=11 => (tick >> ((i - 8) * 8)) & 255
    12 => if n == 240 { 28 } else { 14 }
    13 => 0
    _ if i == n - 2 => crc >> 8
    _ if i == n - 1 => crc & 255
    _ => if payload >= 0 && payload < 256 { payload } else { -1 }
  }
}

///|
/// Start at 65535. The state carries both byte count and CRC, so a prefix
/// or an extra byte cannot satisfy the completion test. Do not commit
/// scratch bytes to the live bank until complete AND the tick is accepted.
pub fn feed(
  state : Int32,
  kind : Int32,
  session : Int32,
  tick : Int32,
  byte : Int32,
) -> Int32 {
  guard state >= 0 && byte >= 0 && byte <= 255 else { return -1 }
  let i = state >> 16
  let crc = state & 65535
  guard octet(kind, session, tick, i, byte, crc) == byte else { return -1 }
  ((i + 1) << 16) | (if i < size(kind) - 2 { crc_step(crc, byte) } else { crc })
}

///|
pub fn complete(state : Int32, kind : Int32) -> Bool {
  state >= 0 && size(kind) > 0 && state >> 16 == size(kind)
}

///|
/// Slot order follows MoonLink R03. All six trunks operate concurrently.
/// Each pair reserves 180 bit times in each direction at 1 Mbit/s.
pub fn joint(bus : Int32, slot : Int32) -> Int32 {
  guard slot >= 0 && slot < 5 else { return -1 }
  match bus {
    0 => if slot == 0 { 13 } else { slot - 1 }
    1 => 6 + slot
    2 => if slot == 4 { -1 } else if slot < 2 { slot + 4 } else { slot + 9 }
    3 => 14 + slot
    4 => 21 + slot
    5 => if slot == 4 { -1 } else if slot < 2 { slot + 19 } else { slot + 24 }
    _ => -1
  }
}

///|
/// Accept only the scheduled response in its receive window. The masks are
/// local to the A and B halves, with 14 bits each. Stale/duplicate ID latches.
pub fn reply(
  mask : Int32,
  bus : Int32,
  slot : Int32,
  id : Int32,
  at_us : Int32,
) -> Int32 {
  guard mask >= 0 &&
    mask < 16384 &&
    id >= 0 &&
    id == joint(bus, slot) &&
    at_us >= slot * 360 &&
    at_us < (slot + 1) * 360 else {
    return -1
  }
  let bit = 1 << (id % 14)
  if (mask & bit) != 0 {
    -1
  } else {
    mask | bit
  }
}

///|
/// One tick per 2500 us boundary. Use a fresh positive session and previous
/// = -1 on explicit reset. Negative fault codes never clear by themselves.
/// UART is double buffered: this tick stages commands for the NEXT boundary.
/// A must observe B's readiness through a validated return frame.
pub fn boundary(
  previous : Int32,
  tick : Int32,
  host : Int32,
  peer : Int32,
  ack : Int32,
  a : Int32,
  b : Int32,
  elapsed_us : Int32,
  skew_us : Int32,
  flags : Int32,
) -> Int32 {
  if previous < -1 {
    return previous
  }
  if flags != 0 {
    return -2
  }
  if tick < 0 || previous == 2147483647 || tick != previous + 1 {
    return -3
  }
  if !complete(host, 0) || !complete(peer, 1) || !complete(ack, 2) {
    return -4
  }
  if a != 16383 || b != 16383 {
    return -5
  }
  if elapsed_us < 0 || elapsed_us >= 2500 || skew_us < -50 || skew_us > 50 {
    return -6
  }
  tick
}

///|
/// Synthetic frames exercise the same byte functions as a stream. No
/// hardware transport. flip = -1 sends an intact deterministic pattern.
pub fn loop_frame(
  kind : Int32,
  session : Int32,
  tick : Int32,
  flip : Int32,
) -> Int32 {
  let mut rx = 65535
  let mut crc = 65535
  let n = size(kind)
  for i in 0..<n {
    let byte = octet(kind, session, tick, i, (i + tick) & 255, crc)
    if i < n - 2 {
      crc = crc_step(crc, byte)
    }
    rx = feed(rx, kind, session, tick, if flip == i { byte ^ 1 } else { byte })
  }
  rx
}

///|
/// Standalone self test for the compiled target. Exercises all four UART
/// directions and 28 concurrent simulated replies per cycle, then faults.
pub fn self_test(cycles : Int32) -> Int32 {
  guard cycles > 0 && cycles <= 1440000 else { return -1 }
  let mut prev = -1
  for tick in 0..<cycles {
    let mut a = 0
    let mut b = 0
    for bus in 0..<6 {
      let mut sent = 0
      for slot in 0..<5 {
        let id = joint(bus, slot)
        if id < 0 {
          continue
        }
        let at = slot * 360 + 350
        sent = dispatch(sent, bus, slot, slot * 360, 0)
        if sent < 0 {
          return -4
        }
        if bus < 3 {
          a = reply(a, bus, slot, id, at)
        } else {
          b = reply(b, bus, slot, id, at)
        }
      }
    }
    prev = boundary(
      prev,
      tick,
      loop_frame(0, 77, tick, -1),
      loop_frame(1, 77, tick, -1),
      loop_frame(2, 77, tick, -1),
      a,
      b,
      2250,
      10,
      0,
    )
    if prev != tick || !complete(loop_frame(3, 77, tick, -1), 3) {
      return -2
    }
  }
  if loop_frame(0, 77, cycles, 14) != -1 ||
    boundary(prev, cycles, -1, 0, 0, 0, 0, 0, 0, 0) != -4 {
    return -3
  }
  prev + 1
}

///|
/// Match the explicit tick slot before consuming a feedback frame. A
/// duplicate call with the same slot is rejected by the sent bit mask.
pub fn dispatch(
  sent : Int32,
  bus : Int32,
  slot : Int32,
  at_us : Int32,
  inhibit : Int32,
) -> Int32 {
  guard inhibit == 0 &&
    joint(bus, slot) >= 0 &&
    sent == (1 << slot) - 1 &&
    at_us >= 360 * slot &&
    at_us <= 360 * slot + 20 else {
    return -1
  }
  sent | (1 << slot)
}
