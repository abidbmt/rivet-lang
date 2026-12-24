2026-12-24  `await Soldier.save(player)` answers when the store has it, however long that takes
  before:  -- the game could not ask: it told the death, and the save came up to a minute later
           soldier.dead = true
           tell(player, "He is dead, for good.")

           -- a save that did not load
           Soldier.of(player)            -- a new player's, made up and never saved
  after:   soldier.dead = true

           if await Soldier.save(player) {
               tell(player, "He is dead, for good.")
           }

           -- a save that did not load
           Soldier.of(player)            -- nil; after a minute they are asked to join again,
           on Soldier.not_loaded |player, why| { ... }    -- unless the game hears it
  why:     Tried on the same death: an answer after so many tries (`false` in an outage) makes every game write
           what to put back, and most forget; one that waits needs nothing put back. The struct's name holds all
           the store does (`of`, `trade`, `save`), so a save's own fields stay the game's: no `soldier.save()`.
  undo:    easy before games use it: `save_now` and `load` in `rivet_saved_start`; tests/saving holds what must stay true
