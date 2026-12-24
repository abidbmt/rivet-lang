# The tests of how others are drawn

What `rivet.act` does with a thing that its step moves, on the screens of other players: [framework/act.md](../../framework/act.md#drawing) says it, [motion.rivet](../../framework/motion.rivet) holds the curves. `cargo test --test act_at_once` runs this folder.

| | |
|---|---|
| `main.rivet` | How close and how even a strafing player is drawn at 100 ms, 20 ms of jitter and 2% lost, over 12 seeds at 30, 60 and 144 frames a second; that nothing pops; that the server judges by where the shooter's screen drew them |
| `judge.rivet` | Pixels off the true way, and hitches |
| `ways.rivet` | The strafe, the motion test's own, stepped 60 times a second |
| `rig.rivet`, `wire.rivet` | One server and one screen, and the network between them |

The bars: at most 1.5 pixels off, one hitch every two seconds, and no more than 208 ms behind the server, which is what the motion test took on this network.
