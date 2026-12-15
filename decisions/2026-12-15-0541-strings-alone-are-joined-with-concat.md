2026-12-15  A string built only from strings is joined with `..`, not interpolated
  before:  return `{side_name(side)} wins!`
  after:   return side_name(side) .. " wins!"
  why:     an interpolation calls string.format, where `..` is one CONCAT. Both give the same text: `%*` and `..` copy a string as it is (Luau 0.750, VM/src/laux.cpp and lvmutils.cpp). On the clocks job it cut 4% of a frame's instructions interpreted and 9% native. Only strings: an int or a number costs the same either way (64 ns each), so those stay interpolated.
  undo:    easy: one branch where luau.rs writes an interpolation
