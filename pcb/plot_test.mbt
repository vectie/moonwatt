///|
fn sample_artwork() -> Array[(String, String)] {
  let g =
    #|%FSLAX46Y46*%
    #|%MOMM*%
    #|%TF.FileFunction,Copper,L1,Top*%
    #|%LPD*%
    #|%ADD10C,0.20*%
    #|D10*
    #|X1000000Y2000000D03*
    #|G36*
    #|X1Y1D02*
    #|X2Y2D01*
    #|X1Y2D01*
    #|X1Y1D01*
    #|G37*
    #|M02*
  let d =
    #|M48
    #|; FORMAT metric decimal
    #|; #@! TF.FileFunction,Plated,1,4,PTH
    #|METRIC
    #|T1C0.500
    #|%
    #|T1
    #|X1.0Y2.0G85X1.3Y2.0
    #|M30
  [("front.gtl", g), ("plated.drl", d)]
}

///|
test "artwork delta detects changed flashes, fills, slot endpoints, layers, polarity and units" {
  let base = sample_artwork()
  assert_true(@pcb.compare_plots(base, base) is { "difference_signals": 0, .. })
  for
    (a, b) in [
      ("0.20", "0.30"),
      ("X2Y2", "X3Y2"),
      ("X1.3", "X1.4"),
      ("L1,Top", "L2,Bot"),
      ("LPD", "LPC"),
    ] {
    let copy = base.map(pair => (pair.0, pair.1.replace_all(old=a, new=b)))
    assert_true(
      get(@pcb.compare_plots(base, copy), "difference_signals") !=
      Json::number(0),
    )
  }
  let wrong = base.map(pair => {
    (pair.0, pair.1.replace_all(old="MOMM", new="MOIN"))
  })
  assert_true(
    try {
      ignore(@pcb.compare_plots(base, wrong))
      false
    } catch {
      @pcb.Invalid(_) => true
    },
  )
}

///|
test "a revision with the same labels and moved land cannot inherit review" {
  let a = @pcb.Board::parse(fixture(), path="A")
  let b = @pcb.Board::parse(
    fixture().replace_all(old="10 20 90", new="11 20 90"),
    path="B",
  )
  let result = get(a.compare_revision(b), "result")
  assert_true(result is { "same_source": false, "differences": [_, ..], .. })
}
