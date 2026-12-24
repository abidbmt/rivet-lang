# Rivet's own framework

What every game wrote again, written once in Rivet (plan step 13). A game reads a file here as it reads its own: `use rivet.note.{tell}` reads `note.rivet`, and only the files a game uses go into its Luau. The compiler holds them (`compiler/src/framework.rs`), so a game needs nothing installed.

| File | What it gives |
|---|---|
| [act.rivet](act.rivet) | A player's own actions at once on their machine and on the server, which decides: things with states since when, going back, who is told what, and others drawn smoothly. [The guide](../docs/guides/at-once.md) makes a dash with it, [another](../docs/guides/others-move.md) cars to drive, and [act.md](act.md) has every part and a whole game |
| [boxes.rivet](boxes.rivet) | `Boxes`, a ground made of boxes: what people walk on and into, what a bullet strikes and what hides somebody; `box`, `wall` with windows and doors, `stairs`. It is a `Ground` for `rivet.walk` and a `Cover` for `rivet.rifle`. [The guide](../docs/guides/soldier.md) |
| [bullet.rivet](bullet.rivet) | `shot` and `fly`, a bullet that slows and falls as a real one does, and `flies(round, ground, things, feet, limbs)`, what it meets in a step: a wall, or whose limb. [The guide](../docs/guides/soldier.md) |
| [crowd.rivet](crowd.rivet) | `Crowd[T]`, who is near whom: `clear` and `put` in each step, then `within(at, reach)`, `nearest(at, reach, fits)`, and `push_apart(ways, moved)`, which keeps everybody out of each other and out of walls. [The guide](../docs/guides/crowds.md) |
| [gaze.rivet](gaze.rivet) | `Gaze`, where a player looks, for a camera of the game's own: `gaze.run(Keys)`, then `gaze.frame()`, `gaze.yaw` and `gaze.pitch`, turned by the mouse and the right stick, slower through a sight |
| [hits.rivet](hits.rivet) | `ray(from, to, except: [body])`, the first part a ray meets as a `Hit` with the player whose body it is; `player_of(part)`; `players_near(at, reach, except: [player])`, nearest first |
| [language.rivet](language.rivet) | `Language`, Roblox's 46 languages; `Plural`, CLDR's forms; `language_of_locale("es-mx")` as `.Spanish`; `plural_of(n, language)`, and each language's signs, grouping, list words and ordinals. Written by `python3 tools/cldr.py` from CLDR 48, never by hand |
| [lives.rivet](lives.rivet) | Read without `use` by a game that names them: `on Players.spawned \|player, character, life\|`, once each life of a character, and `player.life()`, the life now or `nil` |
| [motion.rivet](motion.rivet) | How `rivet.act` draws what another machine moves: the moment a screen shows, and the curve through what it was told. A game doesn't read it itself |
| [note.rivet](note.rivet) | `tell(player, text)`, a line on a player's screen, a `Rich`, for 4 seconds, `tell.all(text)` for everyone, and `note`, the client's line now |
| [numbers.rivet](numbers.rivet) | How `rivet.act` says which step it runs, so a number changed during a match changes at one step on every side. Only `rivet dev`'s build holds it. A game doesn't read it itself |
| [parts.rivet](parts.rivet) | Read without `use` by a game that names them: `on pad.entered \|player, stay\|`, once each time a player comes into any part, and `pad.players()`, who is in it now |
| [players.rivet](players.rivet) | Read without `use` by a game that names them: `on Players.entered \|player, stay\|`, once a join, as they can play, and `Players.playing()`, who can play now |
| [prelude.rivet](prelude.rivet) | What every game reads without `use`: `every(seconds) { ... }`, a block on a schedule kept from its start, until its `until` |
| [random.rivet](random.rivet) | `pick(items, chance, roll)`, one of `items`, each as likely as its `chance`, from a roll between 0 and 1; `nil` for an empty list |
| [rifle.rivet](rifle.rivet) | A rifle in somebody's hands: `handle`, one step of its sway, trigger, kick and magazine, which says what it `Did`; `own_eye` and `gun_at`, where the eye and the gun are; `Handling`, every number, which the game keeps. [The guide](../docs/guides/soldier.md) |
| [round.rivet](round.rivet) | `count_down(seconds, shown)`, a second at a time to 0, each shown on the whole second from its start, and `wait_for_players(count)` |
| [sector.rivet](sector.rivet) | One front over several servers and evenings: `Front`, whose sectors each have one runner and one key, orders that count once whatever fails, and supplies that move from one to another. [sector.md](sector.md) has every part |
| [skyline.rivet](skyline.rivet) | `Skyline.of(from, to, height, wood:)`, who can see what over hills and through woods, asked on the server: `sees(eye, at, tall:, wide:)`, `knows` for many who ask four times a second, and `changed` when the ground is dug up. [The guide](../docs/guides/seeing.md) |
| [spring.rivet](spring.rivet) | `Spring` and `settled`, what swings and comes to rest |
| [text.rivet](text.rivet) | `grouped(n)` as `12,345`, `places: 2` for `1,234.50`; `short(n)` as `1.23K` or `45.6M`, rounded down; `count(n, "egg")` as `1 egg` or `3 eggs`, the plural named when it isn't `s` added; `ordinal(n)` as `22nd`; `listed(names)` as `Ana, Bo and Cy`; each in any language, `language: .Spanish`; `plural(n, language)`; `language_of(player)`, and a client's own, `language_here()` |
| [time.rivet](time.rivet) | `clock(seconds)` as `2:05` or `1:02:05`, `places: 2` for `0:41.37`; `clock_to(ends)` counts down to a `Moment`, `clock_since(start)` up from one |
| [walk.rivet](walk.rivet) | A body that walks, runs, crouches, leans, climbs and falls: `walk` and `lie`, one step of it; `Limits`, what holds it back now; `Walking`, every number; `Ground`, what a ground has to say, and `out_of` for one that moves. [The guide](../docs/guides/soldier.md) |
| [ways.rivet](ways.rivet) | `Ways.of(wide, deep, cell, open)`, the ways through a ground of squares, floors and ladders too, for many who walk at once: `heading(from, to)`, `far`, `leads`, `straight`, `slide`, and `changed` when a wall is built. The same answer on every side. [The guide](../docs/guides/crowds.md) |
| [witness.rivet](witness.rivet) | Keeps the last minutes of a `rivet.act` arena with one line, and plays any stretch again on a player's screen, as the server had it or as somebody's screen showed it. [witness.md](witness.md) has every part and a whole game |

What the compiler can check or make faster went into the language instead: `player struct`, `@leaderboard`, `list.sort`, `synced var` and `Moment` (language.md). Why each piece sits where it does is in decisions.md, 2026-12-15.

A file here is plain Rivet, laid out by `rivet fmt` and checked by `cargo test` like a game's. A `pub`, tag, `player` or `saved` struct here is named `Rivet…`, `RivetTrack`, since a game names each of those once and may write its own `Track`. Any other is its file's own. Changing one changes every game that uses it: run `cargo test` and the games' Roblox checks that use it.
