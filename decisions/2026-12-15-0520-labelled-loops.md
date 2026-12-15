2026-12-15  Named loops: `rows: for ...`, `break rows`, `continue rows`
  before:  var miss = false

           for axis in 1..3 {
               if s <= lo or s >= hi {
                   miss = true
                   break
               }
           }

           if not miss and enter < exit { ... }
  after:   boxes: for i in 1..boxes.len() {
               for axis in 1..3 {
                   if s <= lo or s >= hi {
                       continue boxes
                   }
               }

               if enter < exit { ... }
           }
  why:     rank 10 of the language's ranking. Luau has no named loops and no `goto` (RFC 219, named `break` and
           `continue`, is open), so Roblox code leaves two loops with a flag the outer loop tests, as Chickynoid's
           sweep does with `miss`. The name goes before the loop, as Swift and JavaScript write it; `break rows` and
           `continue rows` say which loop. A jump that crosses loops is Luau's `break` with a flag set, and after
           each loop it leaves one line reads the flag: the Luau a careful hand writes, and only where a jump
           crosses. A name that names no loop around, a name used twice around one loop, and a jump out of a
           closure are errors. Chickynoid's port uses it; the games have no flag loop to replace.
  undo:    easy: StmtKind::Label; `a_loop` and `jump_to` in check.rs; `TExprKind::Break(Option<LocalId>)`
