# Game 2: Wave defense

Enemies walk a path toward the base, in five waves. Players spend coins on turrets, which shoot the
first enemy in range and stun it, and on walls, which enemies stop to hit. A kill pays 2 coins and a
wave held pays 10. Coins and the best wave are saved between visits. About 390 lines of Rivet, in
[main.rivet](main.rivet).

```sh
cd compiler
cargo run -- place ../examples/wave-defense     # build/place.rbxl: open it in Studio and press Play
python3 ../tools/roblox-run.py ../examples/wave-defense 95   # 95 s on real Roblox, no players
```

Click the ground to place a turret (20 coins); press R for a wall (5 coins). On a gamepad, R2 and
L2 place them where the camera points; on a phone, the Turret and Wall buttons do. The first wave comes 15
seconds after the server starts. Saving needs a published place with Studio access to API services
on; in an unpublished place the game says so in the output and plays without saving.

The pains it removes ([pains.md](../../pains.md)):

4. **No real enums.** `Goal` and `Stage` are enums whose cases hold their own values, and a `match`
   that misses a case does not compile.
6. **One table type for everything.** `enemies` is a `[Enemy]`: it cannot hold `nil`, so it never
   has holes, and a read past its end stops with an error naming the line.
11. **A client can send a remote anything.** The server hears each press of `Placing.turret` and
   `Placing.wall` itself, with where the player aimed, and drops a press whose point is not a finite
   `Vector3` before a handler runs.
12. **Remote names are strings.** Rivet makes the RemoteEvent each press comes through, and
   `tell(player, text)`, from Rivet's framework, is a client remote called as a function. A typo is
   a compile error.
14. **Calling the wrong side fails at run time.** `HINT` lives on the client; using it in the
   server's code is a compile error.
15. **Shared code is duplicated.** One file. `PATH`, `Kind` and `price` are written once and used on
   both sides.
21. **Data stores, by hand.** `saved struct Progress` loads on join with retries, checks
   every field, saves on leave, every minute and at shutdown, never saves over a record that
   failed to load, and holds a session lock so two servers never hold one save (game 5).
36. **Fast code means rewrites (in part).** The compiler writes `local function`, the vector
   library, one list per field for `enemies` and each read once, so the step runs as fast as the
   hand-written bar ([bench/wave-step](../../bench/wave-step/README.md)). Closures in hot loops
   are next.
40. **Screens kept in step by hand.** The sign on the base reads `stage` and `base_health`, and
   is set again whenever either changes. The round is a loop that waits: the lobby's count down,
   each wave, the rest between them.

Checked on real Roblox, 2026-12-15: 95 seconds in the test place ran the lobby, wave 1, the rest
and the start of wave 2, its 8 enemies on the path, with no error.
