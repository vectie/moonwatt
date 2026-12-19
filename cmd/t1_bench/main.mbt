///|
/// Host pacing only. Never compress missed periods into a burst. Start
/// the next test session independently after a miss; no command is sent.
fn main {
  if @env.args() is [_, "--soak", path] {
    let cycles = @rt.self_test(1440000)
    guard cycles == 1440000 else { fail("Synthetic endurance fault") }
    let report : Json = {
      "scope": "Accelerated protocol simulation. No clock, hardware, or transport.",
      "cycles": cycles,
      "uart_frames": cycles * 4,
      "joint_replies": cycles * 28,
      "corrupt_frame_rejected": true,
    }
    @fs.write_string_to_file(path, report.stringify(indent=2) + "\n")
    println(report.stringify())
    return
  }
  if @env.args() is [_, "--capture", path] {
    let r = @t1.capture(@fs.read_file_to_string(path))
    println(@json.to_json(r).stringify())
    if r.first_bad_line > 0 || r.rows < 1440000 {
      fail("Incomplete one-hour capture or timing fault")
    }
    return
  }
  guard @env.args() is [_, path] else { fail("Expected report path") }
  let samples = 4000
  let mut previous = -1
  let mut fails = 0
  let mut late = 0
  let mut maximum = 0.0
  let mut total = 0.0
  let mut release = 0.0
  let mut session = 1
  let mut deadline = 0.0
  let mut tick = 0
  let clock = @bench.monotonic_clock_start()
  for _ in 0..<samples {
    while @bench.monotonic_clock_end(clock) < deadline {

    }
    let start = @bench.monotonic_clock_end(clock)
    release = release.max(start - deadline)
    let mut a = 0
    let mut b = 0
    for bus in 0..<6 {
      let mut sent = 0
      for slot in 0..<5 {
        let id = @rt.joint(bus, slot)
        if id < 0 {
          continue
        }
        sent = @rt.dispatch(sent, bus, slot, slot * 360, 0)
        if sent < 0 {
          fail("slot")
        }
        if bus < 3 {
          a = @rt.reply(a, bus, slot, id, slot * 360 + 350)
        } else {
          b = @rt.reply(b, bus, slot, id, slot * 360 + 350)
        }
      }
    }
    let host = @rt.loop_frame(0, session, tick, -1)
    let peer = @rt.loop_frame(1, session, tick, -1)
    let ack = @rt.loop_frame(2, session, tick, -1)
    if !@rt.complete(@rt.loop_frame(3, session, tick, -1), 3) {
      fail("reply")
    }
    let end = @bench.monotonic_clock_end(clock)
    let elapsed = (end - deadline).to_int()
    previous = @rt.boundary(
      previous, tick, host, peer, ack, a, b, elapsed, 0, 0,
    )
    maximum = maximum.max(end - start)
    total += end - start
    deadline += 2500.0
    if previous < 0 {
      if previous == -6 {
        late += 1
      } else {
        fails += 1
      }
      previous = -1
      tick = 0
      session += 1
      deadline = end + 2500.0
    } else {
      tick += 1
    }
  }
  let report : Json = {
    "scope": "Host monotonic pacing, synthetic UART and CAN buffers only. No physical bus.",
    "ticks": samples,
    "period_us": 2500,
    "deadline_misses": late,
    "protocol_errors": fails,
    "sessions": session,
    "max_release_delay_us": release,
    "max_work_us": maximum,
    "mean_work_us": total / samples.to_double(),
    "wall_us": @bench.monotonic_clock_end(clock),
  }
  println(report.stringify())
  @fs.write_string_to_file(path, report.stringify(indent=2) + "\n")
  if fails > 0 {
    fail("protocol error")
  }
}
