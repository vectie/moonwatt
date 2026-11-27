///|
pub fn connected_components(board : String) -> Array[HardwareComponent] {
  if board == "s3" {
    s3_components()
  } else {
    prx100_components()
  }
}

///|
pub fn hardware_family(id : String) -> String {
  if id.has_prefix("ECB.") {
    "ecb"
  } else if id.has_prefix("PRX100.") {
    "prx100"
  } else if id.has_prefix("S3.") {
    "s3"
  } else {
    "elf"
  }
}

///|
pub fn connected_electrical_parts(
  board : String,
  edits : Array[HardwareEdit],
) -> Array[ElectricalPart] {
  passive_electrical_parts(connected_components(board), edits)
}
