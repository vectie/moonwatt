///|
// Header-only fixture: the registration engine reads dimensions, not pixels.
// No photograph or visual detection is claimed by these tests.
fn png_header() -> Bytes {
  b"\x89PNG\r\n\x1a\n\x00\x00\x00\x0dIHDR\x00\x00\x03\xe8\x00\x00\x03\xe8"
}

///|
fn photo_manifest(
  bad_check~ : Bool = false,
  collinear~ : Bool = false,
  reflected~ : Bool = false,
) -> Json {
  let landmarks : Array[Json] = []
  let positions = [
    (100.0, 100.0),
    (900.0, 100.0),
    (900.0, 900.0),
    (100.0, 900.0),
    (500.0, 500.0),
  ]
  for i in 0..<positions.length() {
    let (u, v) = positions[i]
    let v = if collinear { u } else { v }
    let w = 1.0 + u * 0.0002 + v * 0.0001
    let x = (if reflected { -u * 0.1 } else { u * 0.1 }) / w
    let y = v * 0.1 / w + (if bad_check && i == 4 { 10.0 } else { 0.0 })
    landmarks.push({
      "id": "datum-\{i}",
      "pixel_x": u,
      "pixel_y": v,
      "board_x_mm": x,
      "board_y_mm": y,
      "check": i == 4,
    })
  }
  {
    "datum_source": "synthetic authored projective fixture, not a measured PCB",
    "side": if reflected {
      "back"
    } else {
      "front"
    },
    "pixel_uncertainty": 0.5,
    "datum_uncertainty_mm": 0.01,
    "max_check_error_mm": 0.1,
    "landmarks": landmarks,
    "observations": [
      {
        "id": "feature",
        "pixel_x": 500,
        "pixel_y": 500,
        "basis": "observed_surface_feature",
        "claim": "synthetic test point",
      },
      {
        "id": "hypothesis",
        "pixel_x": 600,
        "pixel_y": 400,
        "basis": "inferred_hypothesis",
        "claim": "possible connection; not established",
      },
    ],
  }
}

///|
fn num(value : Json) -> Double raise {
  guard value is Number(n, ..) else { fail("Expected number") }
  n
}

///|
test "projective photo mapping validates an independent point and preserves hypotheses" {
  let result = @pcb.photo_report(
    photo_manifest(),
    png_header(),
    image_path="synthetic-header",
  )
  let observations = array(get(result, "observations"))
  let expected = 50.0 / 1.15
  assert_true(
    (num(get(observations[0], "board_x_mm")) - expected).abs() < 1.0e-8,
  )
  assert_true(
    (num(get(observations[0], "board_y_mm")) - expected).abs() < 1.0e-8,
  )
  assert_true(get(observations[1], "basis") is String("inferred_hypothesis"))
  assert_true(
    get(observations[1], "electrical_status")
    is String("unverified; annotation does not establish a net"),
  )
  assert_true(num(get(observations[0], "estimated_error_mm")) > 0.01)
  assert_eq(int(get(get(result, "image"), "width")), 1000)
}

///|
test "backside photo reflection comes from datums, with no automatic second flip" {
  let result = @pcb.photo_report(
    photo_manifest(reflected=true),
    png_header(),
    image_path="synthetic-back",
  )
  let observation = array(get(result, "observations"))[0]
  assert_true(
    (num(get(observation, "board_x_mm")) + 50.0 / 1.15).abs() < 1.0e-8,
  )
}

///|
test "photo mapping rejects bad independent checks, collinear datums and bad images" {
  assert_true(
    try {
      ignore(
        @pcb.photo_report(
          photo_manifest(bad_check=true),
          png_header(),
          image_path="bad",
        ),
      )
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(
        @pcb.photo_report(
          photo_manifest(collinear=true),
          png_header(),
          image_path="bad",
        ),
      )
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(
        @pcb.photo_report(photo_manifest(), b"not an image", image_path="bad"),
      )
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(
        @pcb.photo_report(
          photo_manifest(),
          b"\xff\xd8\xff\xe0\x00\x10",
          image_path="bad",
        ),
      )
      false
    } catch {
      _ => true
    },
  )
}

///|
test "photo mapping requires a holdout and rejects out-of-frame coordinates" {
  guard photo_manifest() is Object(fields) else { fail("fixture") }
  let datums = array(fields.get("landmarks").unwrap())
  fields["landmarks"] = Json::array(datums[:4].to_owned())
  assert_true(
    try {
      ignore(
        @pcb.photo_report(Json::object(fields), png_header(), image_path="bad"),
      )
      false
    } catch {
      _ => true
    },
  )
  guard photo_manifest() is Object(fields) else { fail("fixture") }
  fields["observations"] = Json::array([
    {
      "id": "out",
      "basis": "observed_surface_feature",
      "claim": "test",
      "pixel_x": 1000,
      "pixel_y": 500,
    },
  ])
  assert_true(
    try {
      ignore(
        @pcb.photo_report(Json::object(fields), png_header(), image_path="bad"),
      )
      false
    } catch {
      _ => true
    },
  )
}

///|
test "JPEG size uses frame markers and skips metadata" {
  let jpeg = b"\xff\xd8\xff\xe0\x00\x04\x00\x00\xff\xc0\x00\x0b\x08\x03\xe8\x03\xe8\x01\x01\x11\x00\xff\xd9"
  let result = @pcb.photo_report(
    photo_manifest(),
    jpeg,
    image_path="synthetic-jpeg-header",
  )
  assert_eq(int(get(get(result, "image"), "height")), 1000)
}
