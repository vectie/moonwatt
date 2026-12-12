///|
test "two image marks preserve a repeated terminal and a third can be anonymous" {
  guard reconstruction_fixture() is Object(fields) else { fail("fixture") }
  let pads : Array[Json] = [
    {
      "mark_id": "left",
      "reference": "P18",
      "pin": "E1",
      "pixel_x": 300,
      "pixel_y": 400,
      "identity_confirmed": true,
    },
    {
      "mark_id": "right",
      "reference": "P18",
      "pin": "E1",
      "pixel_x": 500,
      "pixel_y": 400,
      "identity_confirmed": true,
    },
    { "mark_id": "unknown", "pixel_x": 550, "pixel_y": 450 },
  ]
  fields["pads"] = Json::array(pads)
  fields["traces"] = [
    {
      "basis": "hypothesis",
      "from": "left",
      "to": "right",
      "note": "unverified",
    },
  ]
  let saved = @json.parse(Json::object(fields).stringify())
  let result = @pcb.photo_reconstruct(saved, png_header(), image_path="fixture")
  assert_true(
    result
    is {
      "netlist": "",
      "accepted_connections": [],
      "nodes": [
        { "id": "left", .. },
        { "id": "right", .. },
        { "id": "unknown", "identity_confirmed": false, .. },
      ],
      ..
    },
  )
  assert_eq(get(result, "project"), saved)
  let legacy : Array[Json] = [
    { "reference": "P18", "pin": "E1" },
    { "reference": "P18", "pin": "E1" },
    { "reference": "P26", "pin": "8" },
  ]
  let keys = @pcb.photo_mark_ids(legacy)
  assert_true(keys[0] != keys[1] && keys[2] == "P26:8")
}

///|
test "unknown photo candidate needs confirmation and must keep its original span" {
  let copper = reconstructed_source(true)
  guard reconstruction_fixture() is Object(fields) else { fail("fixture") }
  fields["source_sha256"] = get(get(copper.coverage(), "source"), "sha256")
  fields["traces"] = []
  fields["pads"] = [{ "mark_id": "test", "pixel_x": 300, "pixel_y": 400 }]
  let a = @pcb.photo_reconstruct(
    Json::object(fields),
    png_header(),
    image_path="sample",
    source=Some(copper),
  )
  assert_true(
    a
    is {
      "nodes": [
        {
          "source_match": { "candidates": [{ "reference": "J1", .. }], .. },
          ..
        },
      ],
      ..
    },
  )
  fields["pads"] = [
    {
      "mark_id": "test",
      "reference": "J1",
      "pin": "1",
      "source_owner": "999",
      "pixel_x": 300,
      "pixel_y": 400,
    },
  ]
  let b = @pcb.photo_reconstruct(
    Json::object(fields),
    png_header(),
    image_path="sample",
    source=Some(copper),
  )
  assert_true(
    b
    is {
      "nodes": [{ "source_match": { "status": "source land changed", .. }, .. }],
      ..
    },
  )
}
