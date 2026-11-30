///|
test "pixel detector returns candidates without component or connectivity claims" {
  let pixels = Bytes::makei(32 * 32 * 4, i => {
    let x = i / 4 % 32
    let y = i / (32 * 4)
    if x >= 10 && x < 16 && y >= 10 && y < 16 {
      b'\xff'
    } else {
      b'\x00'
    }
  })
  let report = @pcb.photo_candidates(pixels, 32, 32)
  let candidates = array(get(report, "candidates"))
  assert_eq(candidates.length(), 1)
  assert_eq(num(get(candidates[0], "x")), 12.5)
  assert_eq(num(get(candidates[0], "y")), 12.5)
  assert_eq(int(get(candidates[0], "area_pixels")), 36)
  assert_true(
    get(candidates[0], "basis")
    is String("unreviewed_metal_or_silkscreen_candidate"),
  )
  assert_true(
    try {
      ignore(@pcb.photo_candidates(b"", 32, 32))
      false
    } catch {
      _ => true
    },
  )
}
