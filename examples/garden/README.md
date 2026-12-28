# Game 5: Garden

Each player gets a plot. Click it to plant a seed, click a ripe plant to sell it. Carrots ripen in 20
seconds, pumpkins in a minute, sunflowers in three. 1, 2 and 3 pick a seed, B buys one, C paints
your plot. Plants keep growing while you're away: leave, come back later, and your garden is as you
left it, ripe. About 320 lines of Rivet, in [main.rivet](main.rivet).

```sh
cd compiler
cargo run -- place ../examples/garden     # build/place.rbxl: open it in Studio and press Play
python3 ../tests/roblox/run.py garden     # a test player plays it on real Roblox
```

Saving needs a published place with Studio access to API services on; in an unpublished place the
game says so in the output and plays without saving.

The pains it removes ([pains.md](../../pains.md)):

21. **Data stores need retries, budgets and session locks.** `saved struct Garden` is the whole of
    it. Two servers never hold one garden: a join waits for the other server to let go, and takes
    over after 30 seconds; the old server's late save is refused. Retries back off, one player's
    saves go one at a time, and autosaves are spread over the minute.
22. **Changing a save's shape breaks old saves.** A field added starts from its default, a field
    removed stays in the save, a value that no longer fits takes the default, and `@was(old)` loads
    a renamed field.
23. **`Vector3`, `CFrame` and Instances can't be saved by hand.** `plants: [Plant]` holds each
    plant's `spot: Vector3`, `seeds: [Seed: int]` a map keyed by an enum, and `color: Color3` the
    plot's paint, with no conversion code. Saving a `Part` is a compile error.
4. **Real enums.** `Seed` is three cases, and every `match` on it covers all three.
40. **Screens kept in step by hand.** The line at the bottom of the screen reads `Garden.mine`, and
    shows the coins and seeds as they change; `@leaderboard` keeps the Harvested column in step.

Checked on real Roblox, 2026-12-14, through `tests/roblox/run.py garden`: a test player joins, plants
a carrot, is told a spot is too close or not theirs, buys and plants a pumpkin, can't buy with too
few coins, has a click whose point isn't one dropped, paints the plot, sells the ripe carrot, leaves,
and comes back to the pumpkin where it was, the same coins and the same paint: 20 checks, all passed
(again on 2026-12-15, with each control a press the server hears).
`tests/roblox/run.py saving` checks the saving itself with two servers in one task: 26 checks, all
passed.
