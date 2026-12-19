///|
/// Index into the audited supply-cell sweep in T1-G.search.json.
pub const G_SELECTED : Int32 = 0

///|
/// VIO selector row (µm), end of the VIO diagonal and probe ordinate.
/// Keep USB, controllers, all connector locations, clock and buck cells fixed.
pub fn placements_g() -> Array[(Int32, Int32, Int32)] {
  let trials = []
  for row in [83400, 83800, 84200] {
    for x in [66200, 65800] {
      trials.push((row, x, row - (x - 63800)))
    }
  }
  trials
}

///|
/// Move the translator supply cell, input bank and CAN bypasses.
/// Footprint orientations and both sides use the board's front datum.
pub fn rev_g(index~ : Int32 = G_SELECTED) -> Array[@t1.Part] {
  let (row, x, probe) = placements_g()[index]
  rev_f().map(p => {
    match p.id {
      "R4" => place(p, 68600, row)
      "R5" => place(p, x, row + 800)
      "TP11" => place(p, 63800, probe)
      "C15" => place(p, 71600, row + 800)
      "C30" | "C32" | "C34" | "C36" | "C38" | "C40" =>
        place(p, (p.x + 100) / 200 * 200, 87000)
      "C24" => place(p, 89900, p.y)
      "C25" => place(p, 87500, p.y)
      _ => p
    }
  })
}

///|
pub fn local_returns() -> Array[String] {
  ["IMU_SCK", "IMU_MISO", "IMU_MOSI", "IMU_CS", "AB", "BA"]
}
