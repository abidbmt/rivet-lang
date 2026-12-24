2026-12-24  A `saved remote fn` changes a save on the server that has it, and the save's own key carries the ask and the answer
  before:  let soldier = await Soldier.hold(user, until: ruling) ?? return nil   -- nil while he plays on another server
  after:   saved remote fn strike(soldier: Soldier, why: string) -> int { ... }
           let left = await strike(user, why)                                    -- nil: no server did it, now or later
  why:     The other way was a block, `Soldier.on(user, |soldier| { ... })`, but its lines can't go to another server.
           A key of its own for the asks was the other place: then a server that stops between two writes does one
           and not the other. In the save's key one write holds what was done, its answer, or neither.
  undo:    hard once games have asks under way: `rivet_asks` in a save, `--rivet:ask` in `SAVED`; tests/saving's `asks`
           and `edges` hold what must be true
