# Welcome To Hell's networking, read as a bar

What is left here of the old port of [Welcome To Hell's proof of concept](https://github.com/welcomestohell/wth-poc) (zlib, Team Fireworks, 2025, commit `58ad4779ea`, [original/LICENSE.md](original/LICENSE.md)). Its activation moved to [ports/wth-activation](../../../ports/wth-activation/README.md), written in this Rivet, on 2026-12-14. What stays is the read of `net.luau`, the Luau Blink 0.17.2 wrote for the game's networking, in [original/net/](original/net/) unchanged with `game.blink`, beside a Rivet program in the old Rivet, which this compiler doesn't read. It is evidence, not a decision; the items below are numbered as the old port numbered them.

## The networking file, read as a bar

[net/](net/): `net.luau` is the Luau Blink 0.17.2 wrote from `game.blink`, a second kind of bar beside hand-written Luau. It is not ported, since a compiler wrote it; [net/net.rivet](net/net.rivet) carries the same messages of the `towers` scope as a Rivet game would today: a request to start a run, answered with the tower, and the elapsed time sent to all. [net/run.py](net/run.py) plays both on one stand-in at every level of Luau's ([net/blink.out](net/blink.out), [net/rivet.out](net/rivet.out)).

- **The same answers.** Three requests from two players get the same answers on both sides. Blink sends a frame's answers on Heartbeat; Rivet's remote answers each at once.
- **Bytes: Blink's are fewer.** Counted as `tools/measure` counts them (9 a message, a string its length, a number 8), the three requests take 50 bytes in 2 calls with Blink and 116 in 3 with Rivet. Blink sends the run's type as one byte; Rivet's remote carries a kind as a table with its case's name, `{ "Standard" }`, 16 bytes. Blink packs one player's frame into one call; Rivet sends one call a message. Bytes on the wire, with Roblox's own headers, can only be read in Studio. Queue: evidence on networking's large branch point, row 78.
- **Server time: Rivet's is less, in the stand-in.** 60,000 frames of two players sending four requests each ([net/bench.out](net/bench.out)): Blink takes 132% [124%, 136%] of Rivet's time interpreted and 145% [139%, 151%] natively. Blink spawns a thread a request, `pcall`s the handler, saves and loads its send state and makes a buffer a player a frame. The stand-in does not count what Roblox spends on each remote call, where Blink's one call a frame should win.
- **A hostile client.** A run type that is no case, a length that runs past the buffer, a string where the buffer goes: Blink raises inside its handler, so a bad request drops every later request in the same buffer, and that client's answer never comes. Rivet's door refuses each bad message with why, and handles the good one after it.

```diff
  (Bo: a type that is no case, then a good request)
- error: Unexpected enum: 7
+ warn: Bo: not a TowerRunType: towerType is no case of it (net.rivet:14)
+ startTowerRun Bo Standard Tower1
+ to Bo: run 2 gets Tower1
```

**13. A case's name as text** (`[case-name]`, 3 lines). `if towerType == Standard` is refused with help to write `if let Case = value => … end`, which is refused too inside a value's `if`. Queue: No stage needs it yet, beside the message wording item.

**14. An `UnreliableRemoteEvent` can't say what it carries** (`[unreliable]`, 1 line), even sent from the server, where no door is needed: "an `UnreliableRemoteEvent`'s door is not built". So `FireAllClients(elapsed)` sends a value nothing checks. Queue: evidence on stage 3's `client-unreliable`, row 78.

**15. A request answered by hand** (`[invoke]`, 1 line). Blink's `function` is a request with an answer; Rivet refuses a `RemoteFunction` handler that takes values (stage 2's client pick), so the port answers on a second remote with the request's number. Queue: evidence on row 78.
