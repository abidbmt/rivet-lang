2026-12-15  A character's life: `on Players.spawned |player, character, life|` and `player.life`, ending at death, removal or leaving
  before:  -- examples/timber/round.rivet: the log stays on a dead woodcutter until the next spawn
           on Net.lift.Pressed |player| {
               let cutter = Cutter.of(player) ?? return
               let body = player.Character ?? return
               ...
               lift(cutter, body, log)
           }

           fn lift(cutter: Cutter, body: Character, log: Log) {
               ...
               let carrying = Lifetime(within: body)
               ...
           }

           on Players.PlayerRemoving |player| {
               board.retain(|row| row.name != player.Name)
               Cutter.of(player)?.carrying?.end()
           }

           -- examples/clocktower/climbers.rivet: the wound timer runs on in a dead climber
           after(WOUND) until body {
               humanoid.JumpHeight = JUMP
           }

           -- per-life work from a spawn, ended at death by hand (research/bench/lives.rivet)
           on player.CharacterAdded until player |body| {
               let character = body as? Character ?? return
               let life = Lifetime(within: body)

               on character.Humanoid.Died until life {
                   life.end()
               }

               on RunService.Heartbeat until life {
                   regen(character)
               }
           }
  after:   on Net.lift.Pressed |player| {
               let cutter = Cutter.of(player) ?? return
               let body = player.Character ?? return
               let life = player.life ?? return
               ...
               lift(cutter, body, life, log)
           }

           fn lift(cutter: Cutter, body: Character, life: Lifetime, log: Log) {
               ...
               let carrying = Lifetime(within: life)
               ...
           }

           on Players.PlayerRemoving |player| {
               board.retain(|row| row.name != player.Name)
           }

           after(WOUND) until life {
               humanoid.JumpHeight = JUMP
           }

           on Players.spawned |player, character, life| {
               on RunService.Heartbeat until life {
                   regen(character)
               }
           }

           -- the old way warns:
           until-body.rivet:9:39: warning: `character` is destroyed seconds after the character dies, at its next spawn, so what ends with it runs on in a dead body
              help: end it with the character's life: `on Players.spawned |player, character, life|`, then `until life`; a life ends at death, a respawn or leaving
  why:     Pain 45, research/lives.md ask 1: 9 of 15 library ways, and timber and clocktower, ran a dead body's
           work until the next spawn; Nevermore's living-humanoid brio, the one design that ended every life with
           nothing by hand, is here a `Lifetime`, so `until`, `Lifetime(within:)` and `on life.ended` work on it
           as on any other. A life ends at the first of: Health at 0 or `Died` (the docs say `Died` fires
           "usually" at 0 health, so both), `CharacterRemoving` of its body, the body's `Destroying`, or the
           player leaving; it begins only for a player who can play, as `Players.entered` and `part.entered`
           count only them. `player.life` was added beside the event because the work that outlived its body in
           both games starts from a press, not a spawn: a handler that has the player reads the life now, and
           a dead player's press does nothing, which both games wanted anyway. It is `Lifetime?`, nil while
           dead, so `?? return` says what a dead player's press does. One idea, two ends: `spawned` hears each
           life start, `life` reads the one now; `entered`/`stay` has no `player.stay` only because `until
           player` already ends at leaving. A test kills by `Humanoid.Health = 0`, since neither the stand-in
           nor a Luau execution task fires `Died`, and test builds don't hear it (reading it there sets the test
           aside); `await ana.LoadCharacterAsync()` respawns a test player. `until` a body from `CharacterAdded`
           warns (`until_body`); outside such a handler `until body` still means "as long as the body", a
           corpse's glow. Server only for now: a client's own character's parts stream in after the spawn, and
           no game needs per-life work there yet. The runtime is one Luau local, `rivet_live`, since
           language.md's program sits near Luau's 200 locals.
  undo:    easy: check.rs `game_field` and `life_member`, runtime.rs `LIVES`, lints/older.rs `until_body`; timber and
           clocktower go back to `until body` and `Lifetime(within: body)`
