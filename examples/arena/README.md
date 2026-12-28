# Game 3: Arena

Fight with three tools from the backpack: a sword, a fireball and a heal. Four training dummies walk
to the nearest player and hit them; a defeated dummy comes back after six seconds. Every defeat by a
player counts on the leaderboard and shows on everyone's screen. About 510 lines of Rivet, in
[main.rivet](main.rivet).

```sh
cd compiler
cargo run -- place ../examples/arena     # build/place.rbxl: open it in Studio and press Play
python3 ../tools/roblox-run.py ../examples/arena 30   # 30 s on real Roblox, no players
```

Press 1, 2 or 3 to take a tool, then click: the sword hits what is in front of you, the fireball
flies to where you click, and the heal gives back 35 health. The bar at the bottom shows when each
is ready again. Two players can fight each other too.

The server hears the click: `on Casting.cast.Pressed |player, aim|` reads the tool in the player's
hand on the server and calls `cast`, which checks the cooldown before anything happens.

The pains it removes ([pains.md](../../pains.md)):

4. **No real enums.** `Ability` is an enum: `cast` takes it, and a `match` that misses one does
   not compile.
11. **A client can send a remote anything.** A click's point must be a Vector3 with no NaN or
   infinity, and its part a part, or the press is dropped before the handler runs. The ability is
   the tool the server sees in the player's hand, never one the client names.
12. **Remote names are strings.** `Casting.cast.Pressed` and `tell.all(...)`, from Rivet's
   framework, on the server: a typo is a compile error.
14. **Calling the wrong side fails at run time.** The screen lives on the client; each player's
   `Fighter` and the `dummies` on the server.
40. **Keeping the screen in step with the game's state by hand.** The screen's cooldown bar reads
   `Fighter.mine.ready`: the server sends each player's own `Fighter` to their client when it
   changes, with no remote written for it.
18. **Leaks.** A `player struct Fighter` is made as each player joins and gone once they leave: no
   map keyed by players to empty by hand.
15. **Shared code is duplicated.** `Ability`, `label` and `ability_named` are written once and used
   on both sides.
16. **Rate limits written again in every game.** `@limit(per_second: 6)` on the click drops a
   player's presses past six a second, before anything else runs. Cooldowns are still game code.
36. **Fast code means rewrites (in part).** `dummies` and `fireballs` are kept one list per field
   and their loops read each list once, without a line of it in the game.

Checked on real Roblox, 2026-12-14: 30 seconds in the test place built the arena, its 24 walls and
four dummies with no error; a copy that hurt every dummy saw them go and come back six seconds
later. The tools, aiming and the screen need a player, so they are untested until the owner plays.
Again on 2026-12-15, with the cooldowns sent as `Fighter.mine`: 30 seconds with no error, and its
test passed on a real server (`rivet test examples/arena --roblox`).
