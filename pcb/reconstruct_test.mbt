///|
fn reconstruction_fixture() -> Json raise {
  let identity = @pcb.photo_identity(png_header(), path="synthetic-header")
  {
    "schema": "moonwatt.photo-project.v1",
    "side": "front",
    "image_sha256": get(identity, "sha256"),
    "datum_source": "authored affine fixture, not a real board survey",
    "pixel_uncertainty": 0.5,
    "datum_uncertainty_mm": 0.01,
    "max_check_error_mm": 0.1,
    "landmarks": [
      {
        "id": "a",
        "pixel_x": 100,
        "pixel_y": 100,
        "board_x_mm": 0,
        "board_y_mm": 0,
        "check": false,
      },
      {
        "id": "b",
        "pixel_x": 900,
        "pixel_y": 100,
        "board_x_mm": 80,
        "board_y_mm": 0,
        "check": false,
      },
      {
        "id": "c",
        "pixel_x": 900,
        "pixel_y": 900,
        "board_x_mm": 80,
        "board_y_mm": 80,
        "check": false,
      },
      {
        "id": "d",
        "pixel_x": 100,
        "pixel_y": 900,
        "board_x_mm": 0,
        "board_y_mm": 80,
        "check": false,
      },
      {
        "id": "e",
        "pixel_x": 500,
        "pixel_y": 500,
        "board_x_mm": 40,
        "board_y_mm": 40,
        "check": true,
      },
    ],
    "observations": [],
    "pads": [
      {
        "reference": "J1",
        "pin": "1",
        "value": "header",
        "pixel_x": 300,
        "pixel_y": 400,
        "identity_confirmed": true,
      },
      {
        "reference": "J2",
        "pin": "1",
        "value": "header",
        "pixel_x": 500,
        "pixel_y": 400,
        "identity_confirmed": true,
      },
      {
        "reference": "D1",
        "pin": "1",
        "value": "unidentified diode",
        "pixel_x": 700,
        "pixel_y": 400,
        "identity_confirmed": false,
      },
    ],
    "traces": [
      {
        "from": "J1:1",
        "to": "J2:1",
        "basis": "manual_visible_trace",
        "note": "manually reviewed authored line",
        "points": [{ "x": 300, "y": 400 }, { "x": 500, "y": 400 }],
      },
      {
        "from": "J2:1",
        "to": "D1:1",
        "basis": "hypothesis",
        "note": "hidden connection, unverified",
        "points": [],
      },
    ],
  }
}

///|
test "photo reconstruction exports accepted connectivity while hypotheses stay separate" {
  let report = @pcb.photo_reconstruct(
    reconstruction_fixture(),
    png_header(),
    image_path="synthetic",
  )
  assert_eq(array(get(report, "nets")).length(), 2)
  assert_eq(array(get(report, "hypotheses")).length(), 1)
  assert_eq(array(get(report, "accepted_connections")).length(), 1)
  let nets = array(get(report, "nets"))
  assert_eq(array(get(nets[0], "members")).length(), 2)
  assert_eq(array(get(nets[1], "members")).length(), 1)
  guard get(report, "svg") is String(svg) &&
    get(report, "netlist") is String(netlist) else {
    fail("exports")
  }
  assert_true(svg.contains("stroke-dasharray"))
  assert_true(!netlist.contains("Hypothesis"))
  assert_true(netlist.contains("(ref \"J1\")"))
  assert_true(netlist.contains("(ref \"J2\")"))
}

///|
test "photo reconstruction rejects unconfirmed identities, wrong image and bad trace endpoints" {
  for mode in ["identity", "image", "path"] {
    guard reconstruction_fixture() is Object(fields) else { fail("fixture") }
    if mode == "image" {
      fields["image_sha256"] = Json::string("wrong")
    } else if mode == "identity" {
      let pads = array(fields["pads"])
      guard pads[0] is Object(p) else { fail("pad") }
      p["identity_confirmed"] = Json::boolean(false)
    } else {
      let traces = array(fields["traces"])
      guard traces[0] is Object(t) else { fail("trace") }
      t["points"] = Json::array([{ "x": 310, "y": 400 }, { "x": 500, "y": 400 }])
    }
    assert_true(
      try {
        ignore(
          @pcb.photo_reconstruct(
            Json::object(fields),
            png_header(),
            image_path="synthetic",
          ),
        )
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
fn reconstructed_source(connected : Bool) -> @pcb.Copper raise {
  let body = "(footprint \"F\" (at 20 30) (layer \"F.Cu\") (property \"Reference\" \"J1\") (pad \"1\" smd rect (at 0 0) (size 1 1) (layers \"F.Cu\") (net \"N\"))) (footprint \"F\" (at 40 30) (layer \"F.Cu\") (property \"Reference\" \"J2\") (pad \"1\" smd rect (at 0 0) (size 1 1) (layers \"F.Cu\") (net \"N\")))"
  copper_fixture(
    body +
    (if connected {
      " (segment (start 20 30) (end 40 30) (width 0.2) (layer \"F.Cu\") (net \"N\"))"
    } else {
      ""
    }),
  )
}

///|
test "source-assisted photo wiring requires image registration, source hash and geometric path" {
  let copper = reconstructed_source(true)
  guard reconstruction_fixture() is Object(fields) else { fail("fixture") }
  fields["source_sha256"] = get(get(copper.coverage(), "source"), "sha256")
  let traces = array(fields["traces"])
  guard traces[0] is Object(t) else { fail("trace") }
  t["basis"] = Json::string("source_copper")
  let report = @pcb.photo_reconstruct(
    Json::object(fields),
    png_header(),
    image_path="synthetic",
    source=Some(copper),
  )
  assert_eq(array(get(report, "accepted_connections")).length(), 1)
  assert_true(
    get(array(get(report, "nets"))[0], "basis") is String("copper_geometry"),
  )
  fields["source_sha256"] = Json::string("different-board")
  assert_true(
    try {
      ignore(
        @pcb.photo_reconstruct(
          Json::object(fields),
          png_header(),
          image_path="synthetic",
          source=Some(copper),
        ),
      )
      false
    } catch {
      _ => true
    },
  )
  let disconnected = reconstructed_source(false)
  fields["source_sha256"] = get(
    get(disconnected.coverage(), "source"),
    "sha256",
  )
  assert_true(
    try {
      ignore(
        @pcb.photo_reconstruct(
          Json::object(fields),
          png_header(),
          image_path="synthetic",
          source=Some(disconnected),
        ),
      )
      false
    } catch {
      _ => true
    },
  )
}

///|
test "repeated check features are not independent photo validation" {
  guard reconstruction_fixture() is Object(fields) else { fail("fixture") }
  let landmarks = array(fields["landmarks"])
  guard landmarks[4] is Object(check) else { fail("check") }
  check["pixel_x"] = Json::number(100)
  check["pixel_y"] = Json::number(100)
  assert_true(
    try {
      ignore(
        @pcb.photo_reconstruct(
          Json::object(fields),
          png_header(),
          image_path="synthetic",
        ),
      )
      false
    } catch {
      _ => true
    },
  )
}

///|
test "schematic reconstruction preserves disconnected source islands" {
  let result = get(reconstructed_source(false).schematic("N"), "result")
  assert_eq(array(get(result, "nets")).length(), 2)
  assert_true(get(result, "continuity_status") is String("disconnected"))
}

///|
test "nearby competing references stay ambiguous and measurement notes make no edges" {
  let body =
    #|(footprint "F" (at 20 30) (layer "F.Cu") (property "Reference" "J1") (pad "1" smd rect (at 0 0) (size 0.1 0.1) (layers "F.Cu") (net "N")))
    #|(footprint "F" (at 20.2 30) (layer "F.Cu") (property "Reference" "J3") (pad "2" smd rect (at 0 0) (size 0.1 0.1) (layers "F.Cu") (net "N")))
  let copper = copper_fixture(body)
  guard reconstruction_fixture() is Object(fields) else { fail("fixture") }
  fields["source_sha256"] = get(get(copper.coverage(), "source"), "sha256")
  fields["traces"] = [
    {
      "from": "J1:1",
      "to": "J2:1",
      "basis": "measurement_note",
      "note": "unverified reading",
    },
  ]
  let report = @pcb.photo_reconstruct(
    Json::object(fields),
    png_header(),
    image_path="fixture",
    source=Some(copper),
  )
  assert_true(
    report
    is {
      "nodes": [
        {
          "source_match": { "status": "ambiguous", "candidates": [_, _], .. },
          ..
        },
        ..,
      ],
      "measurement_notes": [_],
      "accepted_connections": [],
      ..
    },
  )
}
