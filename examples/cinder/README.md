# Game 18: Cinder

A stone courtyard at dusk: flagstones in a ring of standing stones, an iron brazier glowing in the
middle, lamps on posts and benches outside. Press Play; once two players are ready, a round starts
and a cinder lights over one player's head. Nobody knows how long its fuse is (8 to 14 seconds).
Press E, or the Pass button, to hand it to the nearest player within 12 studs, but never straight
back to whoever just handed it to you. In its last seconds it flares on every screen. Whoever holds
it when it goes off is singed and out; everyone still standing gets 5 coins, and after a breath a
new cinder lights. The last one standing wins 30 coins. Wins, coins, rounds and flares are saved,
and wins name your title, from Spark to Phoenix. About 800 lines of Rivet, in seven files:

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | Reach, fuses, rewards, where a pass goes, titles, and six tests off Roblox |
| [look.rivet](look.rivet) | Colours |
| [keeper.rivet](keeper.rivet) | The saved `Keeper`, its wins and coins on the leaderboard |
| [courtyard.rivet](courtyard.rivet) | The courtyard, the stones, the brazier, and the cinder |
| [round.rivet](round.rivet) | The round, a `synced var`; `ready`, `pass`, the fuse, flares, wins, leaving; six tests that play two and three players |
| [screen.rivet](screen.rivet) | Each player's screen |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/cinder            # all twelve, the six with players on the stand-in server, in 0.2 s
cargo run -- test ../examples/cinder --roblox   # and those six on a real server each too, where both must agree
cargo run -- place ../examples/cinder           # build/place.rbxl: open it in Studio and press Play
```

Saving needs a published place with Studio access to API services on. A round needs two players:
in Studio, Test > Clients and Servers with 2 or 3 players.

The pains it removes ([pains.md](../../pains.md)):

31. **No good runtime off Roblox.** A test that reaches Roblox runs off Roblox, on a Roblox server
    Rivet writes in Luau: Instances, deferred events, tags, attributes, data stores, CFrames and a
    clock that jumps. It gives Roblox's answer or none: what it can't give as Roblox would (a touch,
    a death, a loose part's place) sets the test aside for `--roblox`, naming the line. Before, all
    six of these were set aside:

```text
$ rivet test examples/cinder                        (game 17's compiler)
ok    a pass goes to the nearest player in reach
...
skip  a pass goes to the nearest player in reach, and never straight back
      runs on Roblox, with --roblox: it reaches `join` at round.rivet:316
...
12 tests: 6 passed, 0 failed, 6 on Roblox not run

$ rivet test examples/cinder
ok    a pass goes to the nearest player in reach
...
ok    a pass goes to the nearest player in reach, and never straight back
...
12 tests: 12 passed, 0 failed                       (0.2 s; on Roblox the six take 45 s)
```

35. **No official build, test or CI command,** the part still open: `cargo test` and CI ran only the
    tests that never reach Roblox. Now every test of every game runs there, at both levels, so
    Orchard, Gavel, Cove and Regatta's 19 tests with players run on every push too.

29. **Multiplayer bugs are hard to reproduce.** On the stand-in a round runs the same every time:
    the clock moves by whole frames and random numbers start from the same seed. Its first run
    found a bug here that two test players on Roblox would have hit by chance: `begin(ready_players)`
    kept the list it was given, then emptied `ready_players`, the same list, so the round started
    with nobody. The stop named it, with the calls that led there (lines as they were then):

```text
FAIL  a round waits for two players, then lights the cinder in one's hands
      stopped with an error: round.rivet:87: invalid argument #2 to 'random' (interval is empty)
        at round.rivet:87, in begin
        at round.rivet:111
        in the `spawn` at round.rivet:99
        the last calls the server heard, oldest first:
          Ana (4960259406): ready(), 15.0 s before
          Bo (4061285880): ready(), 5.0 s before
```

The test that plays three players and a flare, which runs on either:

```rivet
test("when the fuse burns out the holder is singed, and the rest play on") {
    let ana = await join("Ana", at: Vector3(0, 3, 0))
    let bo = await join("Bo", at: Vector3(5, 3, 0))
    let cy = await join("Cy", at: Vector3(0, 3, 5))
    begin([ana, bo, cy])
    light(ana, 5)
    await task.wait(3)
    expect(round.flaring)
    await task.wait(2.5)
    expect(headline() == "Ana is singed!")
    expect(Keeper.of(bo)!.coins == SURVIVED)
    await task.wait(BREATHER + 0.5)
    expect(round.holder == "Bo" or round.holder == "Cy")
}
```

It uses what earlier games built: the round as a `synced var` (40), saved structs (21), `@limit` (16),
Roblox's own children typed (19), and tests that play players (28).
