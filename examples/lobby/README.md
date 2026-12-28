# Game 4: Match lobby

A lobby that runs matches, one after another. Everyone waits in the lobby; every 15 seconds a match
starts and takes them to an arena of tiles high in the sky. A tile someone steps on turns red and
falls half a second later, and a sweeper arm turns ever faster and knocks players off. Whoever falls
goes back to the lobby; the last one standing wins. Alone, you win by lasting the whole 90 seconds.
Wins are saved and shown on the leaderboard. A tile cracking, the sweeper's knock and a win are each heard. About 360 lines of Rivet, in [main.rivet](main.rivet).

```sh
cd compiler
cargo run -- place ../examples/lobby     # build/place.rbxl: open it in Studio and press Play
python3 ../tools/roblox-run.py ../examples/lobby 20   # 20 s on real Roblox, no players
```

The lobby's clock is lines that wait, one after the other, in a `spawn` block at the end of the
file: a break, then `await play(Players.playing())`. Everything a match adds goes when it ends:
its tiles are in the arena's folder, and its handlers and timers say `until arena`.

The pains it removes ([pains.md](../../pains.md)):

17. **Any call may wait without saying so.** Every call that can wait is written `await`, from
    `await task.wait(0.25)` to `await play(...)`, and missing one is a compile error. After each, the
    match reads the world again: who is still standing, who left.
18. **Connections, threads and parts leak.** `on RunService.Heartbeat until arena`,
    `on Players.PlayerRemoving until arena` and `after(FALL_AFTER) until arena` end when the arena is
    destroyed, with no Maid, Janitor or Trove. Forgetting `until` on a service's event inside `play`
    does not compile.
12, 14. **Remote names are strings; the wrong side fails at run time.** `tell.all(...)`, from
    Rivet's framework, and `knocked(player, push)` are the server calling the client.
21 (in part). **Saving data.** `Record` holds wins and matches played, saved between visits.
40. **Screens kept in step by hand.** The lobby's clock is a `synced var` every screen shows, and
    `@leaderboard` keeps the wins column in step with `wins`.

Checked on real Roblox, 2026-12-14: 20 seconds in the test place built the lobby and waited for
players with no error. A copy that runs matches with no one in them built the 81 tiles and the
sweeper three times, and after each `arena.Destroy()` the sweeper's handler ran 0 more steps. The
tiles, the sweeper's push and the screen need a player, so they are untested until the owner plays.
