///|
/// The via's physical barrel is the interval in the board file. Tracks on
/// one of the inner layers alone do not prove that a bore ends there.
#derive(Eq, ToJson)
pub struct ViaBarrel {
  net : String
  x_nm : Int64
  y_nm : Int64
  pad_nm : Int64
  drill_nm : Int64
  first : String
  last : String
}

///|
pub fn Board::via_barrels(
  self : Board,
) -> Array[ViaBarrel] raise InvestigationError {
  let stack = copper_layers(self)
  let result = []
  for (n, _) in self.copper {
    if n.tag() != "via" {
      continue
    }
    let layers = layers_of(n, stack, via=true)
    let at = n.required("at")
    guard layers.length() >= 2 else { raise Invalid("Unknown via layer pair") }
    let pad = millimetres_to_nm(n.value("size"))
    let drill = millimetres_to_nm(n.value("drill"))
    guard drill > 0 && pad > drill else { raise Invalid("Bad via dimensions") }
    result.push(ViaBarrel::{
      net: self.net_name(n).unwrap_or(""),
      x_nm: millimetres_to_nm(at.word(1)),
      y_nm: millimetres_to_nm(at.word(2)),
      pad_nm: pad,
      drill_nm: drill,
      first: layers[0],
      last: layers.last().unwrap(),
    })
  }
  result
}
