///|
test "review escapes labels and distinguishes unknown from measured zero" {
  assert_eq(safe("<x & \"y\">"), "&lt;x &amp; &quot;y&quot;&gt;")
  let unknown = cell({ "level": 0, "state": "unknown" })
  let pass = cell({ "level": 3, "state": "pass", "value": 0, "unit": "mV" })
  assert_true(unknown.contains("待验证") && !unknown.contains("通过"))
  assert_true(pass.contains("0 mV") && pass.contains("通过"))
}
