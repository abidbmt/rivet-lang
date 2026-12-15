2026-12-15  A press the server hears takes `@limit`, and a stop in its handler names the player and the press
  before:  client input struct Fishing {            -- examples/harbor
               @keys(.MouseLeftButton, .ButtonR2)
               cast: Aim
           }

           @limit(per_second: 4)
           pub server remote fn cast(player: Player, at: Vector3) {
               ...
           }

           client {
               on Fishing.cast.Pressed |aim| {
                   cast(aim.at)
               }
           }

           fishing.rivet:87: the body is gone
             at fishing.rivet:87
             in the `on` at fishing.rivet:77
  after:   input struct Fishing {
               @keys(.MouseLeftButton, .ButtonR2)
               @limit(per_second: 4)
               cast: Aim
           }

           on Fishing.cast.Pressed |player, aim| {
               let at = aim.at
               ...
           }

           fishing.rivet:87: the body is gone
             at fishing.rivet:87
             in the `on` at fishing.rivet:77, sent by Ava (9911): Fishing.cast.Pressed(at: Vector3(12, 0.5, -90), part: Workspace.Harbor.Sea)
             the last calls the server heard, oldest first:
               Ava (9911): sell(), 2.2 s before
               Ava (9911): Fishing.cast.Pressed(at: Vector3(12, 0.5, -90), part: Workspace.Harbor.Sea), 0.0 s before
  why:     a server-heard press already sends what a remote did, checked, with the player first; the two things a remote still gave were its own rate (a struct's actions shared 60 a second) and a stop that named its call, so eight aiming games kept a `client input struct` and a remote that only passed `aim.at` on. Now `@limit(per_second: n)` goes on the action, written as a remote's is, and counts presses: one past it is dropped before any handler runs, and since the server's state for it stays released, the release that follows changes nothing. A `number` or `Vector2` takes no limit (an error): each change carries its state, so a dropped one would leave the server's state wrong until the next, and a client sends them at most 20 times a second already. A press and a release go among the last twelve calls the server heard, written by event, `Fishing.cast.Pressed(at: ..., part: ...)`, and a stop in a handler of one names it, as a remote's call is; a `number`'s or `Vector2`'s changes, up to 20 a second, are named by a stop in their `StateChanged` handler but kept out of the twelve, which they would fill in under a second. On real Roblox: harbor's check finds Ava and her press, with its point and part, in the stop and among the last calls (35 of 35); the threads check names a bool's press and a number's change (`Hands.tilt.StateChanged(0.75)`), the change kept out of the last calls; the limit check drops a third press in a second and hears the next a second later.
  undo:    easy: check.rs `action_limit`; typed.rs `ActionDef::limit`, `heard_events`; luau.rs `heard_inputs`, `input_limits`, the `rivet_said` lines in `inputs`; runtime.rs INPUT_HEARD's `@ring` lines and `allowed`'s limit, HEARD's `a`; harbor's cast back to a remote
