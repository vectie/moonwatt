///|
test "console axis bounds combine pointer inputs radially" {
  assert_eq(console_axis(0, 0), (0, 0))
  assert_eq(console_axis(-0.25, 0.5), (-250, 500))
  assert_eq(console_axis(3, 4), (600, 800))
}

///|
test "empty browser selections preserve the library route" {
  assert_eq(
    route_read("?view=&source=local", "view", fallback="library"),
    "library",
  )
  assert_eq(route_read("?view=copper&source=local", "source"), "local")
  assert_eq(route_read("workspace=circuits&page=kit", "page"), "kit")
}
