# Game 10: Harbor

A fishing pier at dusk. Walk out along the pier and click the sea (or press E) to cast: a float lands
on the water and, after a few seconds, dips red. Click then to land a fish; too soon or too late and
it gets away. Seven kinds, from Sardine to the rare Moonfish, each with its own weight. Sell your
bucket at the market stall on the beach: the board shows each fish's price and the one the market
wants, and it moves every 30 seconds. A tenth of every sale goes to the harbor chest, shared out every
90 seconds among everyone who cast. Coins buy better rods (60, 150, 375, 937), which find rarer fish
and hold a bigger bucket. Your coins, rod, bucket, journal and best catch are saved, and the fish you
land name your title, from Deckhand to Harbor master. About 800 lines of Rivet, in seven files:

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | The fish, prices, the tax and the share, rods, titles, the generic `best`, `total` and `count`, and the ten tests |
| [look.rivet](look.rivet) | Colors |
| [angler.rivet](angler.rivet) | The saved `Angler`, buying a rod, and the leaderboard |
| [harbor.rivet](harbor.rivet) | Dusk, the sea, the beach, the pier and its lamps, the stall's board and the chest |
| [market.rivet](market.rivet) | The market's wants, selling, and the chest's share, on two threads |
| [fishing.rivet](fishing.rivet) | Casting, the float, the bite, and reeling in |
| [screen.rivet](screen.rivet) | Each player's screen: coins, bucket, journal, the Sell and rod buttons |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/harbor     # the ten tests, off Roblox
cargo run -- place ../examples/harbor    # build/place.rbxl: open it in Studio and press Play
cargo run -- fmt --check ../examples/harbor
python3 ../tests/roblox/run.py harbor    # two test players fish on real Roblox
```

Saving needs a published place with Studio access to API services on.

The pains it removes ([pains.md](../../pains.md)):

7. **One number type.** An `int` is always whole. `//` and `%` on ints by 0 stop at the line, and
   `7 // 0` is a compile error. `math.round`, and `math.max`, `min`, `abs`, `clamp` and `sign` on ints,
   give an int, so no `math.floor` is written only to get the type back.

```rivet
pub fn worth(c: Catch, want: int) -> int {
    math.max(1, math.round(c.weight * per_kg(c.fish) * want / 100))
}
Share(each: chest // people, left: chest % people)   -- people 0: "rules.rivet:131: an int // by 0"
```

10. **Generic code is awkward.** One `best` for any list, its types learned at each call, so
    `|c| c.weight` needs no type written.

```rivet
pub fn best[T](items: [T], score: fn(T) -> number) -> T? { ... }
let top = best(Angler.mine.bucket, |c| c.weight) ?? return "nothing yet"
let fish = pick(fishes(), |f| chance(f, angler.rod), math.random()) ?? .Sardine
```

20. **An error in a spawned thread is lost.** A stop in a handler, a timer, a `spawn` or a remote names
    its Rivet lines and where the thread started, in Studio's output and the game's error report:

```
rules.rivet:118: an int // by 0
  at rules.rivet:118, in share
  at market.rivet:33, in share_chest
  in the `every` at market.rivet:79
```

It also uses: 21 (the angler is saved), 40 (the screen and the stall's board follow), 11 and 16
(`sell` and `buy_rod` check every value, with `@limit`; the cast is a press of an `Aim` the server
hears, with a `@limit` of its own), 28, 31 and 35 (the rules' tests run off Roblox).

Checked on real Roblox, 2026-12-14, through `tests/roblox/run.py harbor`: the harbor is built at dusk,
the board lists seven fish with one wanted, two test players load with nothing, casts onto the beach
or too far are turned away, a cast puts a float on the sea, clicking too soon loses the fish, the
float dips within seconds and a click then lands a fish that is counted in the bucket, the journal,
the record and the leaderboard, a fish not reeled in gets away, selling away from the stall is turned
away, at the stall the bucket sells with a tenth to the chest, a rod costs 60 and is bought with 100
coins, a full bucket casts no more, a stop in the cast's handler names its Rivet lines, Ava and her
press with where she aimed (2026-12-15, since the cast is an `Aim` the server hears), the client's
screen follows the angler, the market moves, and leaving saves: 35 checks, all passed.
`tests/roblox/run.py threads` checks the stops of a `spawn`, an `after` and a remote on real Roblox.
