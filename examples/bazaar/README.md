# Game 24: Bazaar

A market square with three gem veins round it: Ruby, Sapphire and Emerald. Each player digs one
gem, the one fewest players here dig, and keeps it between visits: stand in your own vein and a gem
comes every two seconds. A necklace takes two of every gem, so you swap with the others: walk up to
someone who digs another gem and offer one of yours for one of theirs. Make a necklace at the
jeweller's bench and the jeweller pays 30 coins. Alone, the merchant's stall gives one gem of
another kind for three of yours.

| What | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Offer the nearest player a swap | Q | Y | The Swap button |
| Take a swap you're offered | Y | R1 | The Accept button |
| Turn it down | N | L1 | The Decline button |
| Make a necklace at the bench, barter at the stall | E | X | The Use button |

About 850 lines of Rivet with its tests, in nine files. Every swap is one `Hoard.trade`: both
players' saves change together, and wherever the server stops, both saves hold the swap or neither
does. Try it with two players: Studio's Test tab, Clients and Servers.

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | The gems, the numbers, what a necklace takes and what the merchant gives; three tests |
| [look.rivet](look.rivet) | Colours |
| [hoard.rivet](hoard.rivet) | What a player keeps: their gem, their gems, necklaces and coins; who digs what |
| [market.rivet](market.rivet) | The square, the veins, the bench and the stall, digging and bartering; two tests with players |
| [trading.rivet](trading.rivet) | Offering, taking and turning down a swap; five tests with players, one stopping the server mid-swap |
| [screen.rivet](screen.rivet) | Your gems, necklaces and coins, an offer, and who digs what |
| [sounds.rivet](sounds.rivet) | What is heard and seen: a gem dug, a necklace paid for, an offer, a swap |
| [lessons.rivet](lessons.rivet) | What a newcomer is told, when they first need it |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/bazaar            # all ten, seven with players on the stand-in server
cargo run -- test ../examples/bazaar --roblox   # and on a real server, where both must agree
cargo run -- place ../examples/bazaar           # build/place.rbxl: open it in Studio and press Play
```

The pains it removes ([pains.md](../../pains.md)):

65. **A trade between two players changes two saves that can't be written together, so a crash
    between them loses or copies items.** `Hoard.trade(giver, taker, |a, b| { ... })` changes both
    saves at once and waits until both are written. The trade is marked in a data store of its own
    first; each save is written holding the trade and what it changed, as it was before; then the
    mark says "done". A save that holds a trade not marked done loads as it was before the trade,
    and a server that loads one first marks the trade "undone", so the server that began it can't
    finish it. It gives `false`, and puts back what it changed, when it isn't kept; and when its own
    lines change nothing, which is how they refuse.

```rivet
let swapped = await Hoard.trade(o.from, player, |giver, taker| {
    let give = giver.gem ?? return
    let get = taker.gem ?? return

    if held(giver.gems, give) < 1 or held(taker.gems, get) < 1 {
        return
    }

    add(giver, give, -1)
    add(giver, get, 1)
    add(taker, get, -1)
    add(taker, give, 1)
})
```

29. **Multiplayer bugs are hard to reproduce,** in part: a test can stop the server just after its
    next writes, `crash(after_writes: 2)`, and the players who join again load what the stores hold.
    `tests/cases/trades` stops a sale after each of its five writes.

17. **A call waits and the world changes,** in part: a trade's own lines run once neither save is
    in another trade, with both saves as they are then, so the checks inside it can't be stale.
