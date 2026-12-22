# Anvil's own framework

What every game wrote again, written once in Anvil (plan step 13). A game reads a file here as it reads its own: `use anvil.note.{tell}` reads `note.av`, and only the files a game uses go into its Luau. The compiler holds them (`compiler/src/framework.rs`), so a game needs nothing installed.

| File | What it gives |
|---|---|
| [hits.av](hits.av) | `ray(from, to, except: [body])`, the first part a ray meets as a `Hit` with the player whose body it is; `player_of(part)`; `players_near(at, reach, except: [player])`, nearest first |
| [language.av](language.av) | `Language`, Roblox's 46 languages; `Plural`, CLDR's forms; `language_of_locale("es-mx")` as `.Spanish`; `plural_of(n, language)`, and each language's signs, grouping, list words and ordinals. Written by `python3 tools/cldr.py` from CLDR 48, never by hand |
| [note.av](note.av) | `tell(player, text)`, a line on a player's screen, a `Rich`, for 4 seconds, `tell.all(text)` for everyone, and `note`, the client's line now |
| [prelude.av](prelude.av) | What every game reads without `use`: `every(seconds) { ... }`, a block on a schedule kept from its start, until its `until` |
| [random.av](random.av) | `pick(items, chance, roll)`, one of `items`, each as likely as its `chance`, from a roll between 0 and 1; `nil` for an empty list |
| [round.av](round.av) | `count_down(seconds, shown)`, a second at a time to 0, each shown on the whole second from its start, and `wait_for_players(count)` |
| [text.av](text.av) | `grouped(n)` as `12,345`, `places: 2` for `1,234.50`; `short(n)` as `1.23K` or `45.6M`, rounded down; `count(n, "egg")` as `1 egg` or `3 eggs`, the plural named when it isn't `s` added; `ordinal(n)` as `22nd`; `listed(names)` as `Ana, Bo and Cy`; each in any language, `language: .Spanish`; `plural(n, language)`; `language_of(player)`, and a client's own, `language_here()` |
| [time.av](time.av) | `clock(seconds)` as `2:05` or `1:02:05`, `places: 2` for `0:41.37`; `clock_to(ends)` counts down to a `Moment`, `clock_since(start)` up from one |

What the compiler can check or make faster went into the language instead: `player struct`, `@leaderboard`, `list.sort`, `synced var` and `Moment` (language.md). Why each piece sits where it does is in decisions.md, 2026-12-15.

A file here is plain Anvil, laid out by `anvil fmt` and checked by `cargo test` like a game's. Changing one changes every game that uses it: run `cargo test` and the games' Roblox checks that use it.
