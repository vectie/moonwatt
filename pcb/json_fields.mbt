///|
fn property(value : Json, key : String) -> Json raise InvestigationError {
  guard value is Object(fields) else { raise Invalid("Expected JSON object") }
  fields.get(key).unwrap_or_else(() => raise Invalid("Missing field: \{key}"))
}

///|
fn text_property(value : Json, key : String) -> String raise InvestigationError {
  guard property(value, key) is String(text) && !text.is_empty() else {
    raise Invalid("Expected nonempty string: \{key}")
  }
  text
}

///|
fn number_property(
  value : Json,
  key : String,
) -> Double raise InvestigationError {
  guard property(value, key) is Number(number, ..) && number.is_finite() else {
    raise Invalid("Expected finite number: \{key}")
  }
  number
}

///|
fn array_property(
  value : Json,
  key : String,
) -> Array[Json] raise InvestigationError {
  guard property(value, key) is Array(items) else {
    raise Invalid("Expected array: \{key}")
  }
  if items.length() > 1000 {
    raise Invalid("Array \{key} exceeds 1000 items")
  }
  items
}
