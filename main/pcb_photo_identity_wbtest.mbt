///|
test "labeling an unknown does not rewire an old trace or relabel its neighbor" {
  let initial : Json = {
    "pads": [{ "reference": "P18", "pin": "E1" }],
    "traces": [{ "from": "P18:E1", "to": "mark-2" }],
  }
  let m = {
    ..pcb_initial(),
    project: initial.stringify(),
    mode: "unknown",
    photo_url: "blob:example",
    photo_width: 400,
    photo_height: 400,
  }
  let placed = pcb_point(m, { "x": 200, "y": 201 })
  assert_true(
    pj(placed.project)
    is {
      "pads": [_, { "mark_id": "mark-2", "identity_confirmed": false, .. }],
      ..
    },
  )
  let labeled = { ..placed, photo_ref: "P18", pin: "E1", }.identify_mark(
    1, false,
  )
  let corrected = { ..labeled, pin: "E2", }.identify_mark(1, false)
  assert_true(
    pj(corrected.project)
    is {
      "pads": [
        { "mark_id": "P18:E1", "pin": "E1", .. },
        { "mark_id": "mark-2", "pin": "E2", .. },
      ],
      "traces": [{ "from": "P18:E1", "to": "mark-2", .. }],
      ..
    },
  )
}
