///|
test "virtual drive integrates bounded elapsed time and holds at the yard boundary" {
  let origin = @moonwatt.drive_origin()
  let run = @moonwatt.drive_tick(origin, "run", 0.1)
  assert_eq(run.z, 0.12)
  assert_eq(run.distance, 0.12)
  assert_eq(@moonwatt.drive_tick(run, "idle", 0.1).distance, run.distance)
  let mut pose = origin
  for _ in 0..<100 {
    pose = @moonwatt.drive_tick(pose, "run", 0.2)
  }
  assert_eq(pose.z, 3)
  assert_eq(pose.speed, 0)
  assert_eq(pose.distance, 3)
}

///|
test "jump peaks and returns to ground without replaying itself" {
  let mut pose = @moonwatt.drive_origin()
  for _ in 0..<5 {
    pose = @moonwatt.drive_tick(pose, "jump", 0.1)
  }
  assert_eq(pose.height, 0.6)
  for _ in 0..<10 {
    pose = @moonwatt.drive_tick(pose, "jump", 0.1)
  }
  assert_eq(pose.height, 0)
  assert_eq(pose.best_jump, 0.6)
}
