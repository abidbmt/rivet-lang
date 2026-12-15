2026-12-15  `let glow = Highlight(Parent: body) until round`: an Instance made `until` its owner is destroyed when the owner ends
  before:  let glow = Highlight(Parent: body, FillColor: RED)

           on round.ended {
               glow.Destroy()
           }
  after:   let glow = Highlight(Parent: body, FillColor: RED) until round

           -- Luau: local glow = Instance.new("Highlight") ... glow.Parent = body
           --       rivet_tie(glow, round)
  why:     pain 45, research/lives.md ask 3. An Instance made for a round or a life is destroyed by hand in an
           `on round.ended` block, three lines away from where it is made, and one left out stays on the next
           round: Traitor's 9 round fixes are that (highlights, red-handed marks, role colours), and Rivet's own
           garden, summit, timber and the activation port wrote it five times. `until` is Rivet's one word for
           "lasts until": it ends a handler, timer or `spawn` block, and after a call ends what the call
           started (`Heavy.animate(body) until log`); after an Instance made it destroys the Instance, so it
           takes every owner `until` takes, a `Lifetime`, an Instance or a state's case, with nothing new to
           learn. Weighed against a bag's `round.add(glow)` (Trove's and Janitor's `Add`: a line apart from the
           Instance, and a second way to say what `until` says) and a property, `Highlight(..., Until: round)`
           (read as one of Roblox's properties, which it is not). It goes before an Instance's children,
           `Model(...) until round { ... }`, as before a handler's block, and after `part.Clone()`, which it
           destroys if there is one; anything else before it is an error. The Instance is tied as a handler
           is, last tied first, so an `on round.ended` block tied after it still finds it: as a table whose
           `Disconnect` destroys it, `{ Disconnect = function() glow:Destroy() end }`, which `rivet_tie` and
           `rivet_until` hold as they hold a connection, so neither asks what it holds and the module gains
           no name. On Roblox 0.751 a part made and destroyed costs 7.2 to 7.6 µs; made `until life` 8.7 to
           9.3, by hand in `on life.ended` 10.9 to 12.7, since by hand is a function and a thread per
           Instance (python3 tools/roblox-run.py research/bench/made-until, 3 rounds, middle of 9 runs of
           5,000). Programs that tie no Instance get the same Luau as before.
           `on life.ended { x.Destroy() }` for an Instance made in the same block warns
           (`destroyed_by_hand`), naming the `until`. Its 7 tests pass off Roblox and on real servers
           (`rivet test tests/cases/made-until.rivet --roblox`), and timber's 35 checks on Roblox with the
           log's weld made `until carrying` (`python3 tests/roblox/run.py timber`).
  undo:    easy: parser.rs `let`, check.rs `lasts` and `made_until`, luau.rs `rivet_made`, lints/older.rs `destroyed_by_hand`
