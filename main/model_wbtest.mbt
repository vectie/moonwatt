///|
test "manual wiring can be undone and a mission cannot run incomplete" {
  let base = initial()
  let partial = update(Pin("elf.P1"), base)
  let wired = update(Pin("bus.3V3"), partial)
  assert_eq(wired.wires.length(), 1)
  assert_true(!update(Run, wired).running)
  assert_eq(update(Undo, wired).wires.length(), 0)
  let ready = update(WireAll, base)
  let running = update(Run, ready)
  assert_true(running.running)
  assert_eq(running.completed, [0])
  assert_eq(update(Run, running).completed, [0])
  assert_true(!update(Clear, running).running)
  assert_true(!update(RemoveWire(0), running).running)
}

///|
test "changing workspace stops simulation and resets activities" {
  let running = update(Run, update(WireAll, initial()))
  let robots = update(Workspace("robots"), running)
  assert_true(!robots.running)
  assert_eq(robots.page, "explore")
  assert_eq(robots.drive, "idle")
}

///|
test "the T1 console checks its own nets and keeps the free-build route" {
  let console = update(Mission(13), initial())
  assert_eq(console.board, "t1-feather")
  assert_true(!update(Run, console).running)
  let checked = update(Run, update(WireAll, console))
  assert_eq(checked.wires.length(), 16)
  assert_eq(checked.notice, "Static wiring check passed.")
  assert_eq(checked.completed, [13])
  assert_eq(@lab.mission(12).name, "Free build")
}

///|
test "hint and wrong answer do not award first try credit" {
  let quiz = update(Quiz, update(Workspace("robots"), initial()))
  let correct = update(Answer(0), quiz)
  assert_eq(correct.score, 1)
  assert_eq(update(Answer(0), correct).score, 1)
  let wrong = update(Answer(1), quiz)
  assert_eq(update(Answer(0), wrong).score, 0)
  let hinted = update(Hint, quiz)
  assert_eq(update(Answer(0), hinted).score, 0)
}

///|
test "assembly progresses only in order" {
  let model = update(Build, initial())
  assert_eq(update(Place(1), model).assembly, 0)
  assert_eq(update(Place(0), model).assembly, 1)
  assert_eq(update(AutoBuild, model).assembly, 8)
}

///|
test "removing a component removes every attached wire and stops simulation" {
  let model = update(Run, update(WireAll, initial()))
  let removed = update(RemoveNode("pan"), model)
  assert_true(!removed.running)
  assert_true(!removed.nodes.any(n => n.id == "pan"))
  assert_true(
    !removed.wires.any(w => w.a.has_prefix("pan.") || w.b.has_prefix("pan.")),
  )
}
