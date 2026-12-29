# What nobody sees

A game of 14 tests that print numbers: how a ball falls, bounces and rolls, how boxes stack and slide, a rope, a spring, a motor, a cart, a wall that something fast flies at, how somebody walks and jumps, in which order a frame's events come and who hears of a change when, how fast the server is.

`rivet test tests/unseen --roblox --switches` asks them of a real server in eight places, with each of a place's settings on and off, and says which setting changes which number. It takes about ten minutes.

On 2026-12-29 (Roblox 0.751) two of 25 settings changed one: `Workspace.PhysicsSteppingMethod` (a ball after half a second at 35.27 studs where it is Fixed, 34.03 where it is Adaptive) and `Workspace.SignalBehavior` (in which order events come). Without `--roblox` most are skipped: the stand-in server runs no physics.
