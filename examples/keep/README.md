# Game 7: The Keep

A crystal heart stands in the middle of a stone yard, and monsters come at it from four gates. Click a
monster to strike it with a bolt; press Q for a nova that hits everything around you. Each monster
you finish gives coins, which you spend in the shop (B) on a stronger bolt, a wider nova, or haste.
A round is ten waves: more grunts each wave, runners from wave 3, brutes from wave 5, a boss every
fifth. Hold the heart through all ten to win; the board then shows who finished the most. Coins,
powers, wins and your best wave are saved. About 910 lines of Rivet, in seven files:

| File | What it holds |
|---|---|
| [look.rivet](look.rivet) | Colors, `short`, and `flash` |
| [hero.rivet](hero.rivet) | The powers, their prices, the saved `Hero`, and the shop's `buy` |
| [monsters.rivet](monsters.rivet) | The monsters, the heart's health, and each step's walk and bite |
| [powers.rivet](powers.rivet) | `bolt` and `nova`, checked on the server |
| [round.rivet](round.rivet) | The round: countdown and wait from Rivet's framework, waves, rest, the end and its board |
| [screen.rivet](screen.rivet) | Each player's screen |
| [main.rivet](main.rivet) | The yard, the heart, the gates, and the start |

```sh
cd compiler
cargo run -- place ../examples/keep     # build/place.rbxl: open it in Studio and press Play
python3 ../tests/roblox/run.py keep      # a test player plays a round on real Roblox
```

Saving needs a published place with Studio access to API services on; in an unpublished place the
game says so in the output and plays without saving.

The pains it removes ([pains.md](../../pains.md)):

24, 25. **`require` paths and load order by hand; circular requires.** Each file says what it uses,
    `use monsters.{Monster, monsters, hurt}`, and the compiler runs the files in that order, `main.rivet`
    last. `hero.rivet` and `monsters.rivet` need no start order written anywhere. A line that would
    run before the file it needs is a compile error.
15. **Shared code split awkwardly.** `price`, `level` and `power_says` in hero.rivet run on both
    sides; the screen reads `Hero.mine` through them.
9. **About 200 locals a function.** The server's module has 158 names at its top; past 180 the
    least-used go into one table, so the game can keep growing.
13. **Sending less by hand.** `Hero.mine` goes to its player as only the fields that changed: a kill
    sends coins and kills, not the powers.
40. **Keeping the screen in step.** The round, the heart's health, the monsters left and the board
    are `synced var`s: every screen hears each change, and a player who joins hears them at once.
    The round, the heart's bar, coins, the shop and the nova button follow what they read; the
    board's rows are kept while their line stays the same.
45. **What belongs to one round is reset by hand.** Each player's `Score` is a `player struct`:
    `Score.reset()` starts every one again at the round's start, and a player who leaves takes
    theirs with them.
11, 16. **Remotes checked by hand.** A bolt and a nova are presses the server hears, a bolt's with
    where the player aimed, each with a `@limit` of its own; `buy(player, power: Power)` checks every
    value first, with `@limit`.
17, 21. **Waits and saving.** The round is one `run_rounds()` with `await` at every wait; the hero
    is saved with a session lock.

Checked on real Roblox, 2026-12-14, through `tests/roblox/run.py keep`: a test player joins, the
round counts down, wave 1's six grunts come from the gates and fall to bolts for 18 coins, only coins
and kills go to the client, the shop refuses Bolt 2 at 18 coins and sells it at 100, wave 2 bites the
heart and its sign follows, the heart falls, the best wave is saved and the board goes out. Then its
client's screen follows the round and the hero, keeps the board's unchanged row and replaces the
changed one, and shows the nova charging: 40 checks, all passed. The place itself ran 30 s on real
Roblox with no errors. Again on 2026-12-15, once the nova's charge reached the client as
`Ready.mine.nova_ready` instead of a remote: 41 checks, all passed.
