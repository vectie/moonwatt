///|
#export_name("t1_crc")
pub fn crc(state : Int32, byte : Int32) -> Int32 {
  @rt.crc_step(state, byte)
}

///|
#export_name("t1_octet")
pub fn octet(
  k : Int32,
  s : Int32,
  t : Int32,
  i : Int32,
  x : Int32,
  c : Int32,
) -> Int32 {
  @rt.octet(k, s, t, i, x, c)
}

///|
#export_name("t1_feed")
pub fn feed(
  state : Int32,
  k : Int32,
  s : Int32,
  t : Int32,
  byte : Int32,
) -> Int32 {
  @rt.feed(state, k, s, t, byte)
}

///|
#export_name("t1_joint")
pub fn joint(bus : Int32, slot : Int32) -> Int32 {
  @rt.joint(bus, slot)
}

///|
#export_name("t1_reply")
pub fn reply(
  mask : Int32,
  bus : Int32,
  slot : Int32,
  id : Int32,
  us : Int32,
) -> Int32 {
  @rt.reply(mask, bus, slot, id, us)
}

///|
#export_name("t1_boundary")
pub fn boundary(
  prev : Int32,
  t : Int32,
  h : Int32,
  p : Int32,
  ack : Int32,
  a : Int32,
  b : Int32,
  us : Int32,
  skew : Int32,
  flags : Int32,
) -> Int32 {
  @rt.boundary(prev, t, h, p, ack, a, b, us, skew, flags)
}

///|
#export_name("t1_bist")
pub fn bist() -> Int32 {
  @rt.self_test(400)
}

///|
#export_name("t1_dispatch")
pub fn dispatch(
  sent : Int32,
  bus : Int32,
  slot : Int32,
  us : Int32,
  inhibit : Int32,
) -> Int32 {
  @rt.dispatch(sent, bus, slot, us, inhibit)
}

///|
#export_name("t1_complete")
pub fn complete(state : Int32, k : Int32) -> Int32 {
  if @rt.complete(state, k) {
    1
  } else {
    0
  }
}
