///|
#derive(Eq, Debug)
enum R2Status {
  AwaitNeutral
  Ready
  Enabled
  Paused
  LinkLost
}

///|
#derive(Eq)
struct R2Sim {
  buttons : Int32
  edges : Int32
  left : (Int32, Int32)
  right : (Int32, Int32)
  status : R2Status
  time : Int32
  x : Int32
  y : Int32
  yaw : Int32
  pitch : Int32
  block_x : Int32
  block_y : Int32
  gripping : Bool
  waypoint : (Int32, Int32)?
  completed : Bool
  diagnostics : Bool
}

///|
fn r2_initial() -> R2Sim {
  {
    buttons: 0,
    edges: 0,
    left: (0, 0),
    right: (0, 0),
    status: AwaitNeutral,
    time: -1,
    x: 42,
    y: 67,
    yaw: 0,
    pitch: 0,
    block_x: 70,
    block_y: 43,
    gripping: false,
    waypoint: None,
    completed: false,
    diagnostics: false,
  }
}

///|
fn r2_bit(mask : Int32, bit : Int32) -> Bool {
  (mask & (1 << bit)) != 0
}

///|
fn r2_status(status : R2Status) -> String {
  match status {
    AwaitNeutral => "Release and centre"
    Ready => "Ready"
    Enabled => "Enabled"
    Paused => "Paused"
    LinkLost => "Link lost"
  }
}

///|
fn r2_neutral(state : R2Sim) -> Bool {
  state.left.0.abs() <= 80 &&
  state.left.1.abs() <= 80 &&
  state.right.0.abs() <= 80 &&
  state.right.1.abs() <= 80 &&
  (state.buttons & 0x6f) == 0 // D-pad and gripper switches must also be released.
}

///|
fn R2Sim::control(self : R2Sim, bit : Int32, pressed : Bool) -> R2Sim {
  let previous = r2_bit(self.buttons, bit)
  if previous == pressed || bit < 0 || bit >= 15 {
    return self
  }
  let mask = 1 << bit
  let buttons = if pressed {
    self.buttons | mask
  } else {
    self.buttons & (32767 ^ mask)
  }
  let edges = if pressed { self.edges | mask } else { self.edges }
  let status = if bit == 8 && pressed && self.status != LinkLost {
    Paused
  } else if bit == 11 && !pressed && self.status == Enabled {
    AwaitNeutral
  } else {
    self.status
  }
  {
    ..self,
    buttons,
    edges,
    status,
    diagnostics: if bit == 9 && pressed {
      !self.diagnostics
    } else {
      self.diagnostics
    },
  }
}

///|
fn R2Sim::axes(self : R2Sim, index : Int32, x : Int32, y : Int32) -> R2Sim {
  let pair = (x.clamp(min=-1000, max=1000), y.clamp(min=-1000, max=1000))
  if index == 0 {
    { ..self, left: pair, }
  } else {
    { ..self, right: pair, }
  }
}

///|
fn R2Sim::lost(self : R2Sim) -> R2Sim {
  {
    ..self,
    status: LinkLost,
    buttons: 0,
    edges: 0,
    left: (0, 0),
    right: (0, 0),
    time: -1,
  }
}

///|
fn r2_axis(value : Int32) -> Int32 {
  if value.abs() <= 80 {
    0
  } else {
    value
  }
}

///|
fn r2_move(state : R2Sim, edges : Int32) -> R2Sim {
  let (lx, ly) = state.left
  let (rx, ry) = state.right
  let move_x = r2_axis(lx) +
    (if r2_bit(state.buttons, 3) { 450 } else { 0 }) -
    (if r2_bit(state.buttons, 2) { 450 } else { 0 })
  let move_y = r2_axis(ly) +
    (if r2_bit(state.buttons, 1) { 450 } else { 0 }) -
    (if r2_bit(state.buttons, 0) { 450 } else { 0 })
  let divisor = if r2_bit(state.buttons, 12) { 230 } else { 100 }
  let x = (state.x + move_x.clamp(min=-1000, max=1000) / divisor).clamp(
    min=8,
    max=179,
  )
  let y = (state.y + move_y.clamp(min=-1000, max=1000) / divisor).clamp(
    min=8,
    max=101,
  )
  let yaw = (state.yaw + r2_axis(rx) / divisor).clamp(min=-90, max=90)
  let pitch = (state.pitch + r2_axis(ry) / divisor).clamp(min=-45, max=45)
  let close = r2_bit(edges, 5)
  let opened = r2_bit(edges, 6)
  let near = (x - state.block_x).abs() <= 11 && (y - state.block_y).abs() <= 11
  let gripping = !opened && (state.gripping || (close && near))
  let (block_x, block_y) = if gripping {
    (x, y)
  } else {
    (state.block_x, state.block_y)
  }
  let waypoint = if r2_bit(edges, 4) {
    Some((x, y))
  } else if r2_bit(edges, 7) {
    None
  } else {
    state.waypoint
  }
  {
    ..state,
    x,
    y,
    yaw,
    pitch,
    block_x,
    block_y,
    gripping,
    waypoint,
    completed: (block_x - 147).abs() <= 13 &&
    (block_y - 69).abs() <= 13 &&
    !gripping,
  }
}

///|
fn R2Sim::tick(self : R2Sim, now : Int32) -> R2Sim {
  if self.status == LinkLost {
    return self
  }
  if self.time >= 0 && (now < self.time || now - self.time >= 100) {
    return self.lost()
  }
  let state = { ..self, time: now, edges: 0, }
  let enable = r2_bit(self.buttons, 11)
  let neutral = r2_neutral(self)
  if self.status == Paused {
    return if r2_bit(self.edges, 10) &&
      !enable &&
      neutral &&
      !r2_bit(self.buttons, 8) {
      { ..state, status: Ready, }
    } else {
      state
    }
  }
  if !enable {
    return { ..state, status: if neutral { Ready } else { AwaitNeutral }, }
  }
  match self.status {
    Ready if neutral => { ..state, status: Enabled, }
    Enabled => r2_move(state, self.edges)
    _ => { ..state, status: AwaitNeutral, }
  }
}
