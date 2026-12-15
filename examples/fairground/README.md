# Game 27: Fairground

A fairground where the money is all kinds of its own. Sweep up the boxes of litter that keep
landing on the grass, two coins a box. Swing the striker's hammer for three coins while its dial's
needle sweeps: straight up sends the puck the whole tower high and rings the bell for twelve
tickets, anything else wins a ticket for each three studs it flies. The window changes coins for
tickets, five coins for two; the booth gives the dearest prize your tickets buy, from a balloon to
the paper crown, which is told to everyone. A big wheel turns behind it all, the same on every
screen. The board shows who has won the most tickets, and your purse is kept between visits.

| What | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Swing at the striker, buy tickets at the window, choose a prize at the booth | E | X | The Use button |

About 760 lines of Rivet with its tests, in six files. Coins, tickets and studs are types of their
own, and the dial and the wheel turn in Rivet's `Degrees`: try to pay a prize in coins, or turn the
wheel by studs, and Rivet says no.

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | Coins, tickets and studs; the prizes, the striker's dial, the window's rate; five tests |
| [look.rivet](look.rivet) | Colours |
| [purse.rivet](purse.rivet) | What a player keeps, the fair's clock, the board |
| [fair.rivet](fair.rivet) | The grounds, litter, the striker, the window and the booth; five tests with players |
| [screen.rivet](screen.rivet) | The wheel and the dial's needle, your purse, prizes and the board |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/fairground            # all ten, five with players on the stand-in server
cargo run -- test ../examples/fairground --roblox   # and on a real server, where both must agree
cargo run -- place ../examples/fairground           # build/place.rbxl: open it in Studio and press Play
```

The pains it removes (plan.md):

66. **Ids, units and amounts are bare numbers and strings, so one passes for another.**
    `type Coins: int` is a type of its own. It goes wherever an int goes, so it is kept, sent, saved
    and shown as one, and in Luau it is a plain number. But no other int, and no other kind, passes
    for it: `purse.tickets += SWING` is an error, and so is a plain `int` from somewhere else. Coins
    add to coins and are scaled by a plain number; two of a kind divide into a plain number; `as`
    says where one kind becomes another. A number written out takes the kind it meets. `type
    PlayerId = int`, a second name any int passes for, now warns. Clocktower's `Moment` answered
    times; ids that Roblox's own API hands out (place and universe ids, angles in radians) are not
    typed yet.

```rivet
pub type Coins: int
pub type Tickets: int

pub fn exchange(coins: Coins) -> (Tickets, Coins) {
    let lots = coins // FARE
    (LOT * lots, FARE * lots)
}
```
