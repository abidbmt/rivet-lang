2026-12-15  `until gem.hold` ends with the case a state machine's place holds
  before:  gem.hold = .Dropped(at)
           gem.drops += 1
           let drop = gem.drops

           after(DROPPED_FOR) {
               if gem.drops == drop and gem.hold == .Dropped {   -- picked up and dropped since?
                   gem.hold = .Stand
               }
           }
  after:   gem.hold = .Dropped(at)

           after(DROPPED_FOR) until gem.hold {
               gem.hold = .Stand
           }
  why:     pain 45 in part, and 60. prooheckcp's machine cleans a Trove on each change, which is the same
           idea by hand. Each set of the place ends what was tied to its case, a set to the same case
           too, so a gem dropped, taken and dropped again starts its 12 seconds again. Inside the block
           Rivet knows the case, so the move to Stand is checked before the game runs. Roblox defers
           signals (checked on the test place, version 19: a handler of an event fired and then
           disconnected in the same thread never ran), so a tied handler never runs after the move. The
           place is a struct's field or a top-level `var`; a local `var` is an error, since nothing else
           can move it.
  undo:    easy: `state_life` in check.rs and `rivet_state_life` in runtime.rs; the games write the
           counter again
