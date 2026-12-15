2026-12-15  A sort's `>=` and a lerp written out warn, and `rivet fix` makes a warning's fix that is sure
  before:  board.sort(|a, b| a.score >= b.score)        -- no word; ties come out turned around

           -- examples/harbor/rules.rivet
           math.max(0.1, math.round((range.X + (range.Y - range.X) * roll) * 10) / 10)
  after:   $ rivet check my-game
           main.rivet:7:27: warning: a sort's `>=` puts a tie both ways, so the sort turns tied items around
             7 | board.sort(|a, b| a.score >= b.score)
               |                           ^^
              help: write `>`: items it puts neither way keep the order they had
           rules.rivet:94:30: warning: a lerp written out can miss its end by the last digit
             help: write `math.lerp(range.X, range.Y, roll)`: exact at both ends, at the same cost

           $ rivet fix my-game
           my-game/main.rivet:7:27: Write `>`
           my-game/rules.rivet:94:30: Write `math.lerp(range.X, range.Y, roll)`
           rewrote 2 warnings in 2 files

           board.sort(|a, b| a.score > b.score)
           math.max(0.1, math.round(math.lerp(range.X, range.Y, roll) * 10) / 10)

           -- in the linter, a warning whose fix is sure:
           Diagnostic::warning(Lint::SortTie, span, message)
               .sure(Fix::Replace { title: "Write `>`", span, text: ">" })
  why:     research/helpers.md, asks 1 and 2 (pain 58). A sort's function that is one `>=` or `<=` says yes both
           ways for a tie; Luau's `table.sort` stops on it, so no project in the collection writes it, but Rivet's
           merge sort goes on and turned 900 of 999 tied pairs around on a board of 1,000. `a + (b - a) * t` gives
           0.8999999999999999 for lerp(0.2, 0.9, 1); `math.lerp` is exact at both ends and costs the same on Roblox
           (22.9 µs a 1,000 against 22.6); the collection writes the form out 375 times in 70 projects. Both warnings
           are `sort_tie` and `lerp_by_hand`. The sort's is for a function that is one `>=` or `<=`, written in place
           or named. The lerp's is for numbers, with `a` a name or a field read twice, and its `+` or `*` either way
           round; not for a start written as a number (`1 + (level - 1) * 0.12` grows from 1, and is no lerp: beacons
           writes it), not for ints alone (`math.lerp` gives a number), and only where nothing in `b`, or in `t` when
           the order changes, runs a call that could change what the rewrite reads. Both fixes are sure: they write
           what the code means, with nothing left to pick. So `rivet fix` makes them, as cargo fix makes every
           suggestion rustc marks MachineApplicable, warnings' too: `Diagnostic::sure` marks the fix, as
           `Diagnostic::old_form` does an old form's, and `rivet fix` makes them once the game checks, since a
           program with errors has no warnings. Other warnings' fixes stay the editor's until each is read for being
           sure. research/bench/helpers.rivet keeps its `>=`, which the research measures.
  undo:    easy: `Lint::SortTie`, `Lint::LerpByHand`, `Diagnostic::sure`; harbor's line by hand
