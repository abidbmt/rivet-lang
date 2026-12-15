2026-12-15  A test that needs physics is skipped on Roblox too, and says so
  before:  $ rivet test research/bench/studio-fall
           skip  a loose part falls onto the floor and touches it
                 runs on Roblox, with --roblox: the stand-in server never fires `Part.Touched`: Roblox fires it on its own, at main.rivet:17
           1 test: 0 passed, 0 failed, 1 on Roblox not run

           $ rivet test research/bench/studio-fall --roblox
           FAIL  a loose part falls onto the floor and touches it, on Roblox
                 main.rivet:22: expect(ball.Position.Y < 1010)
                   left:  1020
                   right: 1010
           1 test: 0 passed, 1 failed
  after:   $ rivet test research/bench/studio-fall
           skip  a loose part falls onto the floor and touches it
                 needs physics, at main.rivet:17: neither the stand-in nor a Luau execution task can fire `Part.Touched`; a playtest or a live server can
           1 test: 0 passed, 0 failed, 1 needs physics

           $ rivet test research/bench/studio-fall --roblox
           (the same: the test is not sent to Roblox)
  why:     research/studio-and-live.md, ask 1 (pain 56). A Luau execution task, where `--roblox` runs a test, has
           `RunState` `Stopped`: no physics. Each event the stand-in never fires was asked of one, once, on Roblox
           0.751 (research/bench/studio-skips.luau): parts moved into each other touch nothing; a Humanoid at 0
           health, by `Health = 0` or `TakeDamage`, with its root loose or anchored, neither dies nor changes state;
           `MoveTo` moves nothing and never finishes; an Explosion hits nothing; a seat sets `Occupant` but the
           Humanoid's `Seated` never fires; a looped track never loops and a stopped one fires `Stopped` but not
           `Ended`. `HealthChanged`, a tween's `Completed` and a sound's `Played` do fire. So touches, loose parts,
           a Humanoid's state events (deaths among them), `Explosion.Hit`, a track's `Ended`, `DidLoop` and
           `KeyframeReached`, and RunService's `Stepped`, `PreSimulation` and `PostSimulation` are physics: the
           stand-in skips a test that reaches one as `needs physics`, and `--roblox` doesn't send it. The rest
           stay `runs on Roblox`. The stand-in used to fire `Stepped`, `PreSimulation` and `PostSimulation`
           each frame, which a task never does, so a test on them passed off Roblox and could only fail on it; no
           game's server uses them. A sound's `Ended` stays as it was: it fires on neither, and Rivet's own
           runtime listens to it for a sound played over itself, so making it physics would skip every test
           that plays one.
  undo:    easy: `physics_events` and `needs_physics` in the stand-in, `Outcome::physics`
