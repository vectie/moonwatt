///|
test "disputed drawings never connect split source islands, even through a third observation" {
  for mode in ["direct", "indirect", "different", "repeat"] {
    let copper = if mode == "different" || mode == "indirect" {
      copper_fixture(
        (
          #|(footprint "F" (at 20 30) (layer "F.Cu") (property "Reference" "J1") (pad "1" smd rect (at 0 0) (size 1 1) (layers "F.Cu") (net "TX")))
          #|(footprint "F" (at 40 30) (layer "F.Cu") (property "Reference" "J2") (pad "1" smd rect (at 0 0) (size 1 1) (layers "F.Cu") (net "RX")))
        ),
      )
    } else {
      reconstructed_source(false)
    }
    guard reconstruction_fixture() is Object(fields) else { fail("project") }
    fields["source_sha256"] = get(get(copper.coverage(), "source"), "sha256")
    let pads = array(fields["pads"])
    if mode == "indirect" {
      guard pads[2] is Object(p) else { fail("pad") }
      p["identity_confirmed"] = true
      fields["traces"] = [
        {
          "from": "D1:1",
          "to": "J2:1",
          "basis": "manual_visible_trace",
          "note": "B",
          "points": [{ "x": 700, "y": 400 }, { "x": 500, "y": 400 }],
        },
        {
          "from": "J1:1",
          "to": "D1:1",
          "basis": "manual_visible_trace",
          "note": "A",
          "points": [{ "x": 300, "y": 400 }, { "x": 700, "y": 400 }],
        },
      ]
    } else if mode == "repeat" {
      fields["pads"] = [
        pads[0],
        {
          "mark_id": "other",
          "reference": "J1",
          "pin": "1",
          "identity_confirmed": true,
          "pixel_x": 300,
          "pixel_y": 400,
        },
      ]
      fields["traces"] = [
        {
          "from": "J1:1",
          "to": "other",
          "basis": "manual_visible_trace",
          "note": "same",
          "points": [{ "x": 300, "y": 400 }, { "x": 300, "y": 400 }],
        },
      ]
    }
    let project = Json::object(fields)
    let r = @pcb.photo_reconstruct(
      project,
      png_header(),
      image_path="test",
      source=Some(copper),
    )
    assert_eq(
      array(get(r, "conflicts")).length(),
      if mode == "indirect" {
        2
      } else {
        1
      },
    )
    assert_true(r is { "accepted_connections": [], .. })
    assert_eq(get(r, "project"), project)
    for n in array(get(r, "nets")) {
      assert_eq(array(get(n, "members")).length(), 1)
    }
  }
}
