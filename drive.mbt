///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct DrivePose {
  x : Double
  z : Double
  height : Double
  distance : Double
  speed : Double
  jump_time : Double
  best_jump : Double
}

///|
pub fn drive_origin() -> DrivePose {
  { x: 0, z: 0, height: 0, distance: 0, speed: 0, jump_time: 0, best_jump: 0, }
}

///|
/// Kinematic teaching model, in virtual metres. Not a dynamics solver.
pub fn drive_tick(pose : DrivePose, action : String, dt : Double) -> DrivePose {
  let dt = dt.clamp(min=0, max=0.2)
  if action == "jump" {
    let t = (pose.jump_time + dt).clamp(min=0, max=1)
    let height = 4.0 * 0.6 * t * (1.0 - t)
    return {
      ..pose,
      speed: 0,
      jump_time: t,
      height,
      best_jump: if height > pose.best_jump {
        height
      } else {
        pose.best_jump
      },
    }
  }
  let speed = match action {
    "run" => 1.2
    "walk" | "forward" | "backward" | "left" | "right" => 0.5
    _ => 0
  }
  let dx = if action == "left" {
    -speed * dt
  } else if action == "right" {
    speed * dt
  } else {
    0
  }
  let dz = if action == "backward" {
    -speed * dt
  } else if action == "run" || action == "walk" || action == "forward" {
    speed * dt
  } else {
    0
  }
  let x = (pose.x + dx).clamp(min=-3, max=3)
  let z = (pose.z + dz).clamp(min=-3, max=3)
  let distance = (x - pose.x).abs() + (z - pose.z).abs()
  {
    ..pose,
    x,
    z,
    height: 0,
    jump_time: 0,
    speed: if dt > 0 {
      distance / dt
    } else {
      0
    },
    distance: pose.distance + distance,
  }
}
