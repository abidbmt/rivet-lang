2026-12-15  `Players.entered`, `playing()`, `spawned` and `life()` are the framework's, written in Rivet
  before:  on Players.entered |player, stay| {          -- the compiler's own event, `rivet_game_entered()`
               print(player.Name)
           }

           let here = Players.playing                   -- the compiler's own member, `rivet_playing()`
           let life = player.life ?? return             -- `rivet_live.of(player)`
  after:   on Players.entered |player, stay| {          -- the same line, a method of rivet/players.rivet's
               print(player.Name)
           }

           let here = Players.playing()                 -- a call: a new list each time
           let life = player.life() ?? return           -- rivet/lives.rivet's

           impl Players {
               fn entered(self, heard: block(Player, Lifetime)) until life {
                   ...
               }

               fn playing(self) -> [Player] {
                   ...
               }
           }
  why:     plan step 23, after `impl` (2026-12-15-1723). Who can play and each character's life were the
           compiler's runtime; now they are Rivet code a game reads without `use`, as `pad.entered` is.
           `playing` and `life` become calls for the reason `players()` did: a method is called, and the
           call says it works it out. This undoes the second condensing pass's "`Players.playing` is a
           read" (2026-12-15-1253) for that reason. `rivet fix` writes both, and the old forms say so. Two
           files, not one: `players.rivet` (entered, playing) and `lives.rivet` (spawned, life), so a game
           that only hears joins carries no lives, and lives come from a `Players.entered` of the
           framework's own. The given files run before the game's own, so the server hears joins before
           any game line, and a leaver is out of `playing()` before the game's `PlayerRemoving` runs, as
           before. `playing()` and `life()` only read, as far as the optimizer can tell: `life()` reads a
           map, and `playing()`'s first start adds those here already without running anyone's lines, so
           Gallery's guards still have their state changes proven at compile time; for its gems, a change
           of `Player.Presence`, which only the engine sets, is an event between steps, as `Touched` is, so
           the framework's watch on it runs no game lines inside a call. A given file's function
           nothing on the server reaches is left out of the server's module. `Died` is heard where
           `RunService.IsRunning()`, which is false on a Luau execution task and on the stand-in, where
           tests kill by health. What it costs: a game that read only `Players.playing` now carries the
           `Lifetime` runtime, about 180 lines of Luau, since a loading player's watch is a `Lifetime`.
           A client hears lives from its first `on Players.spawned`, so a client's `player.life()` is `nil`
           before one; no game reads it there.
  undo:    medium: framework/players.rivet and lives.rivet, `framework::GIVEN`'s order and `uses_of`'s
           players and lives; `runtime::playing`, `LIVES`, `check.rs` `game_field` and `life_member` back
