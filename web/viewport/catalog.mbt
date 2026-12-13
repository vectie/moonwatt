///|
let catalog : Ref[V] = Ref(g("undefined"))

///|
async fn load_catalog() -> Unit {
  let response = wait_for(
    c(@js.globalThis, "fetch", [
      v("/moonwatt-catalog.generated.json"),
      obj({ "redirect": v("error") }),
    ]),
  )
  guard yes(response, "ok") else {
    fail("Could not read the packaged viewport catalog")
  }
  let source = wait_for(c(response, "json", []))
  for name in ["s3", "prx", "carrier", "core", "kit"] {
    guard yes(source, name) else { fail("Incomplete viewport catalog") }
  }
  catalog.val = source
}
