# Game 17: Gavel

An auction hall in the evening: a wooden floor, velvet chairs facing a plinth, and the auctioneer's
stand with its gavel. Every 20 seconds or so a curio comes up on the plinth, turning slowly: a
teacup, a ship's compass, a telescope, rarely a jewelled crown or a dragon egg. Each screen shows
the same lot, the same bid and the same clock. Bid with the buttons (+10, +50, +100 over the last
bid). A bid in the last seconds puts the clock back to 5. Old Marrow bids too, up to what the
curio is worth to him, which nobody sees. When the clock runs out the gavel comes down: the leader
pays and takes it. Your collection's worth puts you on the board, and names your title. Everyone
in the hall gets 10 coins every 10 seconds. Coins and the collection are saved. About 1,140 lines of
Rivet, in eight files:

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | The curios, their worth and rarity, how often each comes up, the next bid, when Old Marrow bids, titles, and four tests |
| [look.rivet](look.rivet) | Colours, and each curio's part |
| [collector.rivet](collector.rivet) | The saved `Collector` with its leaderboard columns, `pay`, and the allowance |
| [auction.rivet](auction.rivet) | The lot, the sales and the board, all `synced var`; `bid`, the clock, the hammer, and six tests |
| [hall.rivet](hall.rivet) | The hall, the chairs, the plinth and the gavel |
| [screen.rivet](screen.rivet) | Each player's screen, and what a new collector is told |
| [sounds.rivet](sounds.rivet) | The gavel, a bid, the last three seconds, and what only you hear |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/gavel            # all ten off Roblox, the two that reach it on the stand-in server
cargo run -- test ../examples/gavel --roblox   # and those two on real Roblox too
python3 ../tests/roblox/run.py gavel           # two test players at the auction, with Ava's screen
cargo run -- place ../examples/gavel           # build/place.rbxl: open it in Studio and press Play
```

Saving needs a published place with Studio access to API services on.

The pains it removes ([pains.md](../../pains.md)):

40. **Keeping the screen in step with the game's state is done by hand.** Screens followed what a
    client had since game 6, but what the server holds (the round, the board) still went by a
    remote written for it, a loop or a send after every change, and a send to each player who
    joins. Here the lot, the sales and the board are `synced var`s: the server changes them as any
    `var`, and every screen follows.

```rivet
pub synced var lot = Lot()
pub synced var sales: [Sale] = []
pub synced var board: [Row] = []

fn place(name: string, price: int) {
    lot.bid = price
    lot.leader = name
    if lot.seconds < LAST_CALL {
        lot.seconds = LAST_CALL
    }
}
```

```rivet
TextLabel(Text: headline(), ...)      -- "Lot 3: Telescope", then "Sold to Ava for 240!"
for i in 1..sales.len() {
    TextLabel(Text: sale_text(i), ...)
}
```

12. **Remote names are strings, so renaming one breaks the game quietly.** No remote is written
    for the lot: the compiler makes one for each synced name, so renaming `lot` renames its send.
14. **Server and client code mix, and calling the wrong side fails only at run time.** A synced name
    is the server's: a screen that sets `lot.bid` is a compile error ("a change here would be lost
    at its next send"), not a bid that shows on one screen and vanishes.

The lot goes packed by its type, once the code that changed it is done, and only when it differs
from what was sent: a second of the clock is one send of a few bytes, and Old Marrow's bid in the
same second is still one.
