# Game 9: Lanterns

A meadow by a lake at night. Write a wish and release it: it rises from above your head as a paper
lantern carrying the wish and your name, sways on the wind, and fades after 70 seconds. A lantern
costs 10 sparks; walk into the sparks along the shore to gather more. Click someone else's lantern to
light it brighter: you get 2 sparks and they get a point of light. Sparks buy lantern colors (rose,
jade, sky), some opened by how many lanterns you have released. Your sparks, colors and light are
saved, and the light names your title, from Ember to Star. About 600 lines of Rivet, in seven files:

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | The rules on plain values, each giving back a `Result`, and the nine tests that check them |
| [look.rivet](look.rivet) | Colors |
| [keeper.rivet](keeper.rivet) | The saved `Keeper`, the color shop, and the leaderboard |
| [meadow.rivet](meadow.rivet) | Night, the grass, the lake, the dock, the lamps and the sparks |
| [lanterns.rivet](lanterns.rivet) | Releasing a wish through Roblox's text filter, the lanterns in the sky, lighting one |
| [screen.rivet](screen.rivet) | Each player's screen |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/lanterns     # the nine tests, off Roblox
cargo run -- place ../examples/lanterns    # build/place.rbxl: open it in Studio and press Play
cargo run -- fmt --check ../examples/lanterns
python3 ../tests/roblox/run.py lanterns    # two test players play on real Roblox
```

Wishes go through Roblox's text filter, which reads only a real player's text: in Studio's Play,
wishes may come back as "The wind took that wish"; in a published place, with two players, they fly.
Saving needs a published place with Studio access to API services on.

The pains it removes (plan.md):

8. **Errors are plain text; `pcall` loses what went wrong, and a failure is easy to ignore.** A rule
   gives back `Result[T, E]`, its error an enum the screen turns into words. `try` passes an error up;
   before a Roblox call it catches the call's error, so the filter's failure is a value to `match`,
   not a `pcall` pair. A Result nobody looks at is a compile error.

```rivet
fn shown_wish(player: Player, wish: string) -> Result[string, string] {
    let filtered = try await TextService.FilterStringAsync(wish, player.UserId) ?? return Err("no filter result")
    Ok(try await filtered.GetNonChatStringForBroadcastAsync())
}
```

19. **`FindFirstChild` chains need a `nil` check at every step.** `?.` reads through a `nil`; `!`
    says the value is there, and stops naming it if not.

```rivet
let head = player.Character?.FindFirstChild("Head") as? BasePart
launch(player, shown, keeper.hue, head?.Position ?? DOCK)
let player = Players.LocalPlayer!
```

30. **Tooling is a kit you put together yourself.** `rivet fmt` is the formatter, in the same
    command as the compiler and the tests, with one layout and nothing to set up. Every Rivet file in
    the repository is in that layout, and `cargo test` keeps it so.

It also uses: 21 (the keeper is saved), 40 (the screen follows the keeper), 11 and 16 (`release` and
`pick_hue` check every value, with `@limit`), 28, 31 and 35 (the rules' tests run off Roblox).

Checked on real Roblox, 2026-12-14, through `tests/roblox/run.py lanterns`: the meadow is built at
night, two test players load with 20 sparks and gold, empty and long wishes are turned away, a wish
the filter can't read gives the sparks back and flies nothing, a read wish flies above Ava's head
carrying the trimmed wish and her name and climbs, the next waits, Bo lights it once and Ava can't
light her own, a spark gives one and comes back, a part that is nobody's gathers nothing, the color
shop sells and opens sky after five lanterns, the client's screen follows, and leaving saves: 36
checks, all passed. The place itself ran 30 s with no error. The first run found a bug in the check:
its stand-in fired a touch on a spark whose `CanTouch` was off, which Roblox never does.
