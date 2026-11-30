///|
test "both sticks must be neutral before a fresh hold can start the fixture" {
  let boot = r2_initial().control(11, true).tick(0)
  assert_eq(boot.status, AwaitNeutral)
  let deflected = boot.control(11, false).axes(1, 0, 940).tick(20)
  assert_eq(deflected.status, AwaitNeutral)
  let ready = deflected.axes(1, 0, 0).tick(40)
  assert_eq(ready.status, Ready)
  let active = ready.control(11, true).tick(60)
  assert_eq(active.status, Enabled)
  let step = active.axes(0, 750, 0).axes(1, 350, -740).tick(80)
  assert_eq((step.x, step.y, step.yaw, step.pitch), (49, 67, 3, -7))
  let released = step.control(11, false).tick(100)
  assert_eq((released.status, released.x), (AwaitNeutral, 49))
  assert_eq(released.control(11, true).tick(120).status, AwaitNeutral)
}

///|
test "pause, link loss, stale ticks and stuck enable inhibit simulated movement" {
  let active = r2_initial().tick(0).control(11, true).tick(20)
  let paused = active
    .control(8, true)
    .control(8, false)
    .axes(0, 500, 0)
    .tick(40)
  assert_eq((paused.status, paused.x), (Paused, 42))
  assert_eq(paused.control(10, true).tick(60).status, Paused)
  let resumed = paused
    .control(11, false)
    .axes(0, 0, 0)
    .control(10, true)
    .tick(60)
  assert_eq(resumed.status, Ready)
  let timed_out = active.tick(120)
  assert_eq((timed_out.status, timed_out.buttons), (LinkLost, 0))
  assert_eq(r2_command(timed_out, "link").status, AwaitNeutral)
}

///|
test "a pick, carry and release completes the simulated fixture" {
  let active = r2_initial().tick(0).control(11, true).tick(20)
  let at_part = { ..active, x: 70, y: 43, }
  let picked = at_part.control(5, true).control(5, false).tick(40)
  assert_true(picked.gripping)
  let carried = { ..picked, x: 147, y: 69, }.tick(60)
  let dropped = carried.control(6, true).control(6, false).tick(80)
  assert_true(dropped.completed)
  assert_false(dropped.gripping)
}
