# Game 22: Clocktower

A tower with a stair winding round it, and a bell at the top. Press Play and climb: stone steps
stay put, the glowing steps stand only on their beat, two seconds on and two gone, and the iron
pistons rise and fall. Ring the bell at the top and your time counts; you are back at the foot at
once, to climb again. A climb lasts three minutes, counted down at the top of the screen and on
the tower's face, whose hand sweeps once round. Then whoever rang fastest is named, and the next
climb starts ten seconds later. Wind up to jump higher for three seconds, once every twelve. Once
every twenty hours, on any server, a gift of coins waits for you.

| What | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Ring the bell, at the top | E | X | The Ring button |
| Wind up | Q | Y | The Wind button |

A new climber is told the Ring and Wind keys when they first need them, and never again. About 930 lines of Rivet with its tests, in eleven files. Every time in it is a `Moment`, on the clock the
server and every client share: the round's end, each climber's start, a wind's end, a gift's
next. The server sends each once; every screen counts from it each frame, and the steps and
pistons move on every client at the same moment with nothing sent.

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | The numbers, the stair, when a beat step stands and where a piston is; three tests |
| [look.rivet](look.rivet) | Colours |
| [assets.rivet](assets.rivet) | The bell |
| [tower.rivet](tower.rivet) | The tower, its stone steps and its bell; `wound_at`, the moment its clock was wound |
| [clockwork.rivet](clockwork.rivet) | Each client's beat steps, pistons, and the face and hand, moved by the shared clock |
| [board.rivet](board.rivet) | Each climber's row: when their climb began and their fastest; a test |
| [round.rivet](round.rivet) | A climb until a moment, then the fastest; two tests with players |
| [climbers.rivet](climbers.rivet) | Ringing the bell and winding up; three tests with players |
| [keeper.rivet](keeper.rivet) | Coins, the fastest climb ever, and the gift's next moment, saved; two tests |
| [screen.rivet](screen.rivet) | The round, your climb, your wind, your gift and every climber's clock |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/clocktower            # all eleven, six with players on the stand-in server
cargo run -- test ../examples/clocktower --roblox   # and on a real server, where both must agree
cargo run -- place ../examples/clocktower           # build/place.rbxl: open it in Studio and press Play
```

The pains it removes ([pains.md](../../pains.md)):

61. **Clocks differ between server and client, and timers are synced and formatted by hand.** A
    `Moment` is a point on the clock every side shares, Roblox's server time, so a moment the
    server sets means the same on every client and in a save read by another server. A moment and
    seconds make a moment, two moments the seconds between them, and a moment never mixes with
    `os.clock()`. A screen that reads the clock is set again every frame, and only when what it
    shows changed. `rivet.time`'s `clock`, `clock_to` and `clock_since` show seconds as `2:41`,
    `1:02:03` or `0:42.17`.

```rivet
round = .Climbing(ends: Moment.now() + ROUND)

TextLabel(Text: "{clock_to(ends)} left")
TextLabel(Text: "{row.name}   {clock_since(started, places: 1)}")

keeper.gift = Moment.now() + GIFT_EVERY
```

66. **Ids, units and amounts are bare numbers,** in part: a moment is not a number, so seconds
    since start, Unix time and `os.clock()` can't pass for each other.

45. **What belongs to one life or one round is reset by hand,** in part: a wind ends with its
    climber's life, `after(WOUND) until life`, from `player.life()`, so it ends at a death too.
