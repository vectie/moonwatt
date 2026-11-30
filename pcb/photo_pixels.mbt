///|
/// Find small bright/metal-colored connected regions in decoded RGBA pixels.
/// These are review candidates, including possible silkscreen and reflections;
/// the detector never assigns component identity or electrical connectivity.
pub fn photo_candidates(
  pixels : Bytes,
  width : Int32,
  height : Int32,
) -> Json raise InvestigationError {
  if width <= 0 ||
    height <= 0 ||
    width > 8000 ||
    height > 8000 ||
    width.to_int64() * height.to_int64() > 16000000L ||
    pixels.length().to_int64() != width.to_int64() * height.to_int64() * 4L {
    raise Invalid("Photo detector expects at most 16 million RGBA pixels")
  }
  let mask = FixedArray::make(width * height, false)
  for i in 0..<mask.length() {
    let r = pixels[i * 4].to_int()
    let g = pixels[i * 4 + 1].to_int()
    let b = pixels[i * 4 + 2].to_int()
    mask[i] = pixels[i * 4 + 3].to_int() > 128 &&
      (
        (
          r > 150 &&
          g > 150 &&
          b > 150 &&
          r.max(g).max(b) - r.min(g).min(b) < 55
        ) ||
        (r > 150 && g > 100 && b < g * 3 / 4)
      )
  }
  let candidates : Array[Json] = []
  let queue : Array[Int32] = []
  for seed in 0..<mask.length() {
    if !mask[seed] {
      continue
    }
    queue.clear()
    queue.push(seed)
    mask[seed] = false
    let mut pos = 0
    let mut sx = 0.0
    let mut sy = 0.0
    let mut left = width
    let mut right = 0
    let mut top = height
    let mut bottom = 0
    while pos < queue.length() {
      let i = queue[pos]
      pos += 1
      let x = i % width
      let y = i / width
      sx += x.to_double()
      sy += y.to_double()
      left = left.min(x)
      right = right.max(x)
      top = top.min(y)
      bottom = bottom.max(y)
      for (nx, ny) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)] {
        if nx >= 0 && nx < width && ny >= 0 && ny < height {
          let next = ny * width + nx
          if mask[next] {
            mask[next] = false
            queue.push(next)
          }
        }
      }
    }
    let area = queue.length()
    if area >= 6 &&
      area <= 1600 &&
      right - left <= 80 &&
      bottom - top <= 80 &&
      candidates.length() < 1000 {
      candidates.push({
        "id": "candidate-\{candidates.length()+1}",
        "x": sx / area.to_double(),
        "y": sy / area.to_double(),
        "area_pixels": area,
        "bounds": [left, top, right, bottom],
        "basis": "unreviewed_metal_or_silkscreen_candidate",
      })
    }
  }
  {
    "candidates": candidates,
    "limit": 1000,
    "truncated": candidates.length() == 1000,
    "method": "color threshold and four-connected components; not a component or net classifier",
  }
}
