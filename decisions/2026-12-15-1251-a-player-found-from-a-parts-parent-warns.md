2026-12-15  A player found from a part's `Parent` warns, naming `entered` and `player_of`; the starters take a touch with `entered`
  before:  -- starters/round/main.rivet, what `rivet new my-game round` writes
           on coin.Touched |hit| {
               let character = hit.Parent as? Model ?? return
               let player = Players.GetPlayerFromCharacter(character) ?? return
               let score = Score.of(player) ?? return
               score.coins += 1
               coin.Destroy()
           }

           -- starters/obby/main.rivet
           fn player_of(hit: BasePart) -> Player? {
               let character = hit.Parent as? Model ?? return nil
               Players.GetPlayerFromCharacter(character)
           }

           on checkpoint.Touched |hit| {
               let player = player_of(hit) ?? return
               let course = Course.of(player) ?? return
               course.stage = reached(course.stage, stage)
           }

           -- language.md, "Game forms"
           on coin.Touched |hit| {
               let character = hit.Parent as? Model ?? return
               let player = Players.GetPlayerFromCharacter(character) ?? return
               print(player.Name)
               ...
           }
  after:   on coin.entered |player| {
               let score = Score.of(player) ?? return
               score.coins += 1
               coin.Destroy()
           }

           on checkpoint.entered |player| {
               let course = Course.of(player) ?? return
               course.stage = reached(course.stage, stage)
           }

           on coin.entered |player| {
               print(player.Name)
               ...
           }

           -- the old way warns:
           main.rivet:47:22: warning: a player found from a part's parent: an accessory's handle, or a part deeper in a character, has another parent, so this finds nobody
              help: a player coming into a part is `on part.entered |player, stay|`; the player whose character holds a part, however deep, is `player_of(part)` from `rivet.hits`
  why:     plan.md's second condensing pass, question 1: one idea, a player coming into a part, written two ways.
           Game 23 brought `part.entered` and `rivet.hits`' `player_of`, PR 157 moved seven games to them, and
           docs/style.md and the tour mark `Touched` with `GetPlayerFromCharacter` to avoid; but the two
           starters `rivet new` writes, and the first `on` in language.md, still taught it. It is also a slip:
           an accessory's handle, or the handle of a tool in hand, has the accessory or the tool as
           its `Parent`, so the player is missed. The warning (`player_from_parent`) follows `Parent` through
           `as?`, `??` and `let`s, so it finds the obby's helper too, and it names both forms: `entered` runs
           once as a player comes in, the same off Roblox, so a test can play it; `player_of(part)` is the one
           for a part already in hand. `Touched` itself stays: it is Roblox's event for any part that bumps.
           The simple-game and Vesteria ports keep their originals' way, and their warnings.out gains the
           line; `rivet convert`'s Simple Roblox Game lists it `by hand`.
  undo:    easy: lints/older.rs `reads_parent` and the `GetPlayerFromCharacter` arm; the starters' two handlers
