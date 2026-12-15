2026-12-15  A player struct's field that lasts `until life` goes back to its default when each life ends; a round's fields stay `reset()`
  before:  player struct Soldier {
               kills: int = 0
               shield: number = 0
               fire_ready: Moment = Moment.now()
           }

           -- Luau, by hand, as Traitor's disguise fix:
           -- char.Destroying:Once(function() player:SetAttribute("IsDisguised", false) end)
           -- or nothing, and Beacons' shield stays up into the next life
  after:   player struct Soldier {
               kills: int = 0
               shield: number = 0 until life
               fire_ready: Moment = Moment.now() until life
           }

           fn new_round() {
               Soldier.reset()
           }
  why:     pain 45, research/lives.md ask 2: 12 of the 26 fixes read are one life's state left on
           after a death. Judged on the sheet beside `@life` (the brief's form) on Beacons' Soldier:
           `until` is the word Rivet has for "lasts until" (`on x until life`, `every(5) until arena`,
           `Highlight(...) until round`, step 23's `fn every(...) until life`), so a second word for
           it, an `@` marker, would be one idea in two forms; the field reads as what it is, a value
           and how long it lasts. The owner asked for one form for lives and rounds: rounds need no
           marker, since Rivet can tell when a life ends (Roblox says so) but not when a game's round
           does, and the game's round code already says it with `Soldier.reset()`, which sets every
           field back, `until life` ones too; what must outlast a round goes in a player struct of
           its own, as Keep's `Score` and `Ready`. `until round` stays free for a field that lasts
           a game's own `Lifetime`, which is an error today naming `reset()`. A life ends at the
           Humanoid's health reaching 0 or `Died`, the character removed or destroyed, whichever
           comes first, once each character; the fields go back once every handler of that end has
           run (deferred, as a player struct goes after `PlayerRemoving`), so a `Died` handler still
           reads the combo. The reset is a handler `check` writes, so a client's `.mine` and the
           leaderboard follow it back as any change. A test's build hears 0 health, not `Died`,
           which neither the stand-in nor a Luau execution task fires. Found on the way: a game
           with a client's `.mine` of a player struct and no saved struct had no `rivet_same`, so
           the copy stopped at its second send ("attempt to call a nil value"); now written.
           Beacons' shield, fire and ability waits are `until life`. Checked: tests/cases/
           players-life (6 tests: a death, a reload, a removal, the leaderboard, a reset) and Beacons' test.
  undo:    easy: check.rs `field_until` and `life_handlers`, runtime.rs PER_PLAYER's life lines
