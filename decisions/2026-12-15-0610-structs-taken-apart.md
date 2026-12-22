2026-12-15  A struct taken apart into names: `let Tile(x, y: row) = tile`; a case's values by name
  before:  fn tracer(shot: Shot) -> number {
               let from = shot.from
               let to = shot.to
               (to - from).Magnitude
           }

           match goal {
               Hitting(_, next_swing) if next_swing > 2 => wait()
               ...
           }
  after:   fn tracer(shot: Shot) -> number {
               let Shot(from, to) = shot
               (to - from).Magnitude
           }

           match goal {
               Hitting(next_swing: t) if t > 2 => wait()
               ...
           }
  why:     rank 11 of the language's ranking (L11). The pattern is the struct as it is made, `Tile(x: 1, y: 2)`,
           so it reads both ways: a name alone is the field of that name, and `y: row` puts the field `y` in
           `row`, as `y: row` gives `row` to `y` when one is made. Rust writes `Tile { x, y: row }`, Gleam
           `Tile(x:, y: row)`; braces after a name are a block in Anvil, and `x:` alone reads as a value left
           out. Fields are named, never counted, so adding a field changes no pattern, and a pattern takes only
           the fields it names (Rust needs `..` for the rest; here a struct's pattern can't fail, so nothing is
           hidden by leaving one out). It goes where a tuple's pattern goes: after `let`, `for` and `if let`,
           and among a case's values, `Ok(Tile(x, y))`, built on the same code. The same `name: pattern`
           among a case's values takes that value by name, `Hitting(next_swing: t)`, and only those named;
           values in order still name them all. `let Tile(x, y) = tile` reads `tile.x` and `tile.y` with no
           name for the whole; any other value is held once in a name first. A value to test, `Tile(x: 0)`,
           is planned; until then `if` tests it.
  undo:    easy: `PatKind::Named` (syntax/tree.rs), `take_struct_apart` and `struct_pat` (check.rs), the
           named arm in `pattern`
