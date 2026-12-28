# Game 21: Apiary

A meadow of flowers around a hive. Press Play, walk up to a flower and sip its nectar into your
pouch, which holds six; an empty flower wilts and blooms again after twenty seconds. Empty your
pouch at the hive. Every 30 nectar the hive makes a jar of honey, worth 30 coins, shared by what
each bee brought to it, and the whole meadow blooms at once. Quests go round: gather 6 nectar, bring
12 to the hive, help make a jar, gather 18. Each pays when it is done, and the next one starts two
seconds later.

| What | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Sip from a flower, or empty the pouch at the hive | E | X | The Gather button |

About 660 lines of Rivet, in eleven files. The meadow, the hive, the quests and the purse never
call each other: each hears the events in `events.rivet`.

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | The numbers, the quests, a jar's shares, and three tests off Roblox |
| [look.rivet](look.rivet) | Colours |
| [events.rivet](events.rivet) | The game's five events, `event fn`s |
| [world.rivet](world.rivet) | The meadow, the hive, and flowers as a `tag struct` |
| [board.rivet](board.rivet) | Each bee's row: coins, pouch and quest, a `synced var` |
| [bees.rivet](bees.rivet) | The control, sipping and bringing; a test with a player |
| [meadow.rivet](meadow.rivet) | Flowers wilt and bloom again, hearing `gathered` and `honey_made` |
| [hive.rivet](hive.rivet) | The hive fills and makes honey, hearing `brought`; a test with two players |
| [purse.rivet](purse.rivet) | Coins for honey and quests, told to the bee with `rivet.note` |
| [quests.rivet](quests.rivet) | One quest at a time, each hearing what it counts only while it lasts; two tests |
| [screen.rivet](screen.rivet) | Each bee's screen: the hive, the quest, the pouch, the coins and the board |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/apiary            # all seven, the four with players on the stand-in server
cargo run -- test ../examples/apiary --roblox   # and on a real server, where both must agree
cargo run -- place ../examples/apiary           # build/place.rbxl: open it in Studio and press Play
```

The pains it removes ([pains.md](../../pains.md)):

59. **Events between parts of a game need a signal library.** An event is declared once, with its
    values' types, and fired by calling it. `on` hears it, oldest first, inside the call; `until`
    says how long; `await` waits for the next one. A stop in one handler ends that handler alone,
    with its Rivet lines.

```rivet
pub event fn brought(player: Player, nectar: int)

on brought |player, nectar| {
    hive.nectar += nectar
}

brought(player, 12)
let (jars, shares) = await honey_made
```

28. **Testing game logic means opening Studio and playing,** in part: a test fires the events another file would, so the hive is
    tested without the bees, and a quest without the flowers.

45. **What belongs to one life is reset by hand,** in part: a quest's handlers are tied to one
    `Lifetime` within its bee, and end together when it is done or the bee leaves.
