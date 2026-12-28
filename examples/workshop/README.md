# Game 6: Workshop

Strike the anvil to make gears: the Strike button, F, or a click on the anvil itself. Spend gears on
helpers (an apprentice, a waterwheel, a furnace, a steam engine) that make gears every second, and
on sharpening your hammer so each strike makes more. The shop shows what you have and what the next
one costs, its buttons turn green when you can pay, and the board shows the five who made the most in
the server. Helpers keep working at half speed while you're away, for up to eight hours. About 490
lines of Rivet, most of them the screen, in [main.rivet](main.rivet).

```sh
cd compiler
cargo run -- place ../examples/workshop     # build/place.rbxl: open it in Studio and press Play
python3 ../tests/roblox/run.py workshop     # a test player plays it on real Roblox
```

Saving needs a published place with Studio access to API services on; in an unpublished place the
game says so in the output and plays without saving.

The screen is written as a tree, and follows the game by itself:

```rivet
ScreenGui(Name: "Workshop", ResetOnSpawn: false, Parent: gui) {
    TextLabel(Text: "{short(Workshop.mine.gears)} gears")
    Frame(Visible: tab == .Board) {
        for i in 1..board.len() {
            TextLabel(Text: "{i}.  {board[i].name}    {short(board[i].made)}")
        }
    }
}
```

The pains it removes ([pains.md](../../pains.md)):

40. **Interface code is long chains of `Instance.new`, and keeping the screen in step is done by
    hand.** Every Instance's children are in a block after it. The gear count, the rate, the hammer,
    each shop row's count, price and color, the sharpening bar, the note and the tabs follow what
    they read, and the board's rows are made again when the board changes. No line in the game sets
    a property after a change. The sign over the anvil does the same on the server, and
    `@leaderboard` keeps the Made column in step with what each player made.
14, 15. **Server and client code mix; shared code is split awkwardly.** The client reads its own
    workshop as `Workshop.mine`, sent by the server after each change with no remote written for it,
    and the board is a `synced var`.
    `price`, `rate` and `short` are plain functions, used on both sides. Changing `Workshop.mine` on
    the client is a compile error.
18. **Things leak unless cleaned up by hand.** A board row made again takes the old one with it, and
    a property stops following when its Instance is destroyed.
11, 16. **Remotes are checked by hand.** `hire(player, helper: Helper)` refuses a helper that doesn't
    exist before it runs; `@limit(per_second: 15)` on `strike` drops the rest.
21, 22. **Saving.** `saved struct Workshop` keeps gears, helpers, the hammer and when you were last
    seen.

Checked on real Roblox, 2026-12-14, through `tests/roblox/run.py workshop`: a test player strikes,
is refused a helper it can't pay for, hires one, has a made-up helper refused, has strikes past 15 a
second dropped, earns a gear a second, sharpens the hammer and strikes for two; the leaderboard and the
sign over the anvil follow, its client is sent the workshop, and the board goes out. Then its client's
screen is made, and shows the defaults, then what the server sends: the gear count, the shop rows, a
buy button green and then grey, the board's rows made again with none twice, and a note that goes
after four seconds. It leaves two hours in the past and comes back to 3,600 gears its apprentice made:
33 checks, all passed. The place itself ran 15 s on real Roblox with no errors.
