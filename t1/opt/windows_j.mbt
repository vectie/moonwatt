///|
/// Keep one continuous 4.8 mm ground land. Place the nine thermal
/// barrels at the intersections of the 4 × 4 mask / stencil grid.
pub fn ep_windows(paste : Bool) -> Array[Array[(Int32, Int32)]] {
  let windows = []
  let h = if paste { 500 } else { 525 }
  let k = h - 250
  for x in [-1800, -600, 600, 1800] {
    for y in [-1800, -600, 600, 1800] {
      windows.push(
        [(-k, -h), (k, -h), (h, -k), (h, k), (k, h), (-k, h), (-h, k), (-h, -k)].map(q => {
            (q.0 + x, q.1 + y)
          },
        ),
      )
    }
  }
  windows
}
