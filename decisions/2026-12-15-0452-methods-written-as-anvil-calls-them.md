2026-12-15  Hover and `anvil doc` write a method as Anvil calls it, `Vector3.Dot(other)`, not `Vector3:Dot(other)`
  before:  Humanoid:MoveTo(location: Vector3, part?: Instance)
  after:   Humanoid.MoveTo(location: Vector3, part?: Instance)
  why:     Anvil calls every method with `.`, so `:` taught a form Anvil doesn't have, and an agent copied it.
  undo:    easy: two format strings in compiler/src/editor/analysis.rs, two in doc.rs
