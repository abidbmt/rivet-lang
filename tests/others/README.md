# The tests of how others are drawn

What `rivet.act` does with a thing that its step moves, on the screens of other players: [framework/act.md](../../framework/act.md#drawing) says it, [motion.rivet](../../framework/motion.rivet) holds the curves. `cargo test --test act_at_once` runs this folder.

| | |
|---|---|
| `main.rivet` | How close and how even a strafing player is drawn at 100 ms, 20 ms of jitter and 2% lost, over 12 seeds at 30, 60 and 144 frames a second; that nothing pops; that the server judges by where the shooter's screen drew them |
| `kinds.rivet` | A car at the server's present, in and out of its seat, a silence, being put elsewhere, fair hits on the car and on who sits in it; the player's own thing at any frame rate; people drawn nearer to now |
| `touch.rivet` | Two cars that lean on each other at 700 km/h, each on its own player's screen: at each first touch the other car is where the server has it, corrections are small, a crash is heard once; and somebody who only watches |
| `edges.rivet` | What is rare: a kind that changes, a carrier that leaves, no place at all, a machine or a server that stood still, a silence and a jump in one, sixty things at once, how a body is between two steps, a state that changes in the middle of a run |
| `lead.rivet` | `arena.lead`: a car at full speed goes from hand to hand, over 100 and 200 ms and with 2% lost, and jumps on nobody's screen; the driver jumps out, another drives on, and the others stay in their seats; two who take the wheel at once; whose keys and whose `own` it is |
| `own.rivet` | The player's own thing in each frame, `screen.now`, at 30, 60 and 164 frames a second, with corrections and without: its way is even, and a press shows in its own frame |
| `small.rivet` | A car too small to tell: how even it goes, that no step of its own runs, that a sight shows it where it is from the first frame, that nobody sees it change over, being put elsewhere, its rider, a step that asks for it |
| `judge.rivet` | Pixels off the true way, and hitches |
| `ways.rivet` | The strafe, the motion test's own, stepped 60 times a second |
| `mistakes.py` | Plants 79 mistakes in the library, one at a time; the tests find each |
| `rig.rivet`, `wire.rivet` | One server and one screen, and the network between them |

The bars: at most 1.5 pixels off, one hitch every two seconds, and no more than 208 ms behind the server, which is what the motion test took on this network. They hold for the mean of the 12 seeds; the worst seed is printed beside it, about 2 pixels. The motion test sent 20 times a second, and `rivet.act` sends 30 times, which is part of why it does better.
