# The tests of how others are drawn

What `rivet.act` does with a thing that its step moves, on the screens of other players: [framework/act.md](../../framework/act.md#drawing) says it, [motion.rivet](../../framework/motion.rivet) holds the curves. `cargo test --test act_at_once` runs this folder.

| | |
|---|---|
| `main.rivet` | How close and how even a strafing player is drawn at 100 ms, 20 ms of jitter and 2% lost, over 12 seeds at 30, 60 and 144 frames a second; that nothing pops; that the server judges by where the shooter's screen drew them |
| `kinds.rivet` | A car at the server's present, in and out of its seat, a silence, being put elsewhere, fair hits on the car and on who sits in it; the player's own thing at any frame rate; people drawn nearer to now |
| `judge.rivet` | Pixels off the true way, and hitches |
| `ways.rivet` | The strafe, the motion test's own, stepped 60 times a second |
| `mistakes.py` | Plants 25 mistakes in the library, one at a time; the tests find each |
| `rig.rivet`, `wire.rivet` | One server and one screen, and the network between them |

The bars: at most 1.5 pixels off, one hitch every two seconds, and no more than 208 ms behind the server, which is what the motion test took on this network.
