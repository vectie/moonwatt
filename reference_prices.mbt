///|
/// Dated values transcribed from the reference app, not current offers.
pub fn board_reference_price(id : String) -> String {
  match id {
    "uno" => "≈ $25"
    "nano" => "≈ $4–25"
    "mega" => "≈ $45"
    "esp32" => "≈ $5"
    "nodemcu" => "≈ $3"
    "pico" => "≈ $4"
    "stm32" => "≈ $2–3"
    "pi4" => "≈ $35–75"
    _ => "Not published"
  }
}

///|
/// Negative means absent in the source comparison.
pub fn robot_reference_price(id : String) -> Int32 {
  match id {
    "neo" => 20000
    "g1" => 16000
    "h1" => 90000
    "go2" => 1600
    "vector" => 250
    "microduck" => 399
    _ => -1
  }
}
