///|
/// Pin multiset and gross routed length, without exposing a golden layout
/// to the placer. Count board-owned segments and vias, excluding pours.
pub fn Board::benchmark(
  self : Board,
) -> (
  Array[(String, String, String, Int32, Int32)],
  Array[(String, Double)],
  Int32,
) raise InvestigationError {
  let pins = []
  for fp in self.footprints {
    for p in fp.fields("pad") {
      let (x, y, _) = anchor_nm(fp, p)
      pins.push(
        (
          refdes(fp),
          p.word(1),
          self.net_name(p).unwrap_or(""),
          (x / 1000).to_int(),
          (y / 1000).to_int(),
        ),
      )
    }
  }
  let lines = []
  let mut holes = 0
  for (n, _) in self.copper {
    match n.tag() {
      "segment" => {
        let a = node_point(n.field("start").unwrap())
        let b = node_point(n.field("end").unwrap())
        let x = a.x - b.x
        let y = a.y - b.y
        lines.push((self.net_name(n).unwrap_or(""), (x * x + y * y).sqrt()))
      }
      "via" => holes += 1
      _ => ()
    }
  }
  (pins, lines, holes)
}
