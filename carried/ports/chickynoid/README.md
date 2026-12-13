# Port: Chickynoid's movement step

A port of real code ([../../../research/real-code/README.md](../../../research/real-code/README.md), "How a port runs"; the queue's row port-chickynoid-step). [Chickynoid](https://github.com/easy-games/chickynoid) is a server-authoritative character with client prediction: one fixed step that the server and the client both run, and that the client runs again from a saved state when the server disagrees. MIT, Copyright (c) 2021 MrChickenRocket.

**Result, 2026-12-13.** The step ports to 443 lines of Rivet (lines that are not blank or a comment; the original's two files are 569, with the parts left out below), runs the same as the original at every level, and is as fast: level interpreted, ahead natively. Twelve kinds of line had to be written another way; the ones that matter are a stop where Luau goes on, a velocity typed as studs, a Luau module reached with no type, and one owner (pool-key, which landed on main while the port was written), which moved nine lines and refuses one right one. Each is in the queue.

| | |
|---|---|
| Original | [original/](original/): `Shared/Simulation/Simulation.lua` and `MathUtils.lua`, unchanged, from commit `8c3b643526` (2024-01-03), with its LICENSE |
| Rivet | [simulation.rivet](simulation.rivet), written on main of 2026-12-13 (`ca9a688`), moved to the opener pick's spellings with main's `opener/defaults/move.py` (the same Luau), then into pool-key's meaning when it landed (`[own]`); each line written another way carries a mark, listed at its top |
| Stand-in | [roblox.luau](roblox.luau): Vector3 as Luau's vector; RunService a server; a small CollisionModule (a point swept against boxes, with what Sweep gives and in its shape; the real one is 914 lines with terrain, outside the piece); a CharacterData that keeps what the step writes |
| Drive | [play.luau](play.luau): one character through a floor, a step it climbs, a wall it slides along, a platform it jumps onto and walks off, a strafe facing a point, a push from the server, then 200 steps of seeded random input; at step 460 the client's replay, 30 steps run again from the state saved at 430 |
| Run | [run.py](run.py), from tools/test.py: the original, the Rivet at each of Rivet's six levels, each at Luau's -O0, -O1, -O2 and natively, must all print [expected.out](expected.out). It runs on the measuring host with `--vector-members` (tools/measure/host.cpp), since the command-line `luau` gives a vector no `Magnitude`, `Unit` or `Dot`, and both sides call them |
| Time | [bench/](bench/): `bench.py` and [bench.out](bench/bench.out) |

**Left out, as not part of the step:** the move-state registry's other entry points (`RegisterMoveState`, `SetMoveState`, `GetMoveState`), `SetAngle` and `SetPosition` (teleports), `Destroy` and the debug model, `DoPlatformMove` (commented out of the step in the original), `GetStandingPart`, and MathUtils' `SmoothLerp` (the step never calls it).

## Speed

Five full runs, three processes a form a run, 200 characters for 600 steps each, every process ending its characters at the same place ([bench/bench.out](bench/bench.out)):

| | Original | Rivet | Original over Rivet | |
|---|---|---|---|---|
| Interpreted, -O2 | 5.23 µs a character a step | 4.99 | 104.8% [98.4, 112.8] | level |
| Native | 3.95 | 3.41 | 115.6% [107.9, 120.4] | the Rivet ahead |

About half of each is the stand-in's sweep, the same Luau in both (2.66 µs interpreted, 1.92 natively, 2.3 sweeps a character a step). Read on the Rivet in pool-key's meaning; before it, the same 600 steps read 102.7% [97.6, 107.1] and 110.7% [96.6, 119.5]. The Rivet carries checks the original does not (a NaN made or compared stops, D29 B and D31 B) and still reads level or ahead, mostly because the compiler writes `Magnitude` and `Unit` as `vector.magnitude` and `vector.normalize`, which Luau calls fast, where the original reads them as members. On the host those members are a C function each; on Roblox they are Roblox's own, which this run can't time. Since the Rivet is not slower than the original, no hand Luau was written (step 4 of "How a port runs").

## Where Rivet hurt

Each with the two lines side by side, how often it came, and where it went in the queue.

**1. A stop where Luau goes on with a NaN** (2 lines, `[nan]`). On flat ground a landing's normal has no flat part, so `Unit` is NaN, `Dot` is NaN and `NaN < 0` is false: the original returns a zero velocity. Rivet stops on the comparison (D31 B). Written as the original, the Rivet port stops at the character's first landing, before step 20: `compared with NaN: forward.Dot(flat) is NaN (simulation.rivet:235)`.

```
Luau                                                        Rivet
local flat = Vector3.new(ground.normal.x, 0, ...).Unit     let level = Vector3.new(ground.normal.X, 0, ground.normal.Z)
                                                           if level.Magnitude == 0 => return Vector3.new(0, 0, 0) end
local forward = MathUtils:PlayerAngleToVec(self.state.angle) let flat = level.Unit
if (forward:Dot(flat) < 0) then return vel end             let forward = playerAngleToVec(sim.state.angle)
return Vector3.new(0,0,0)                                  if forward.Dot(flat) < 0 => return vel end
```

Also: `Unit` on a zero vector makes a NaN with no stop, since a vector's parts are not checked, so the stop names the `Dot` line, not the line that made the NaN. Goes to row 26, which rebuilds D29 B and D31 B against their rivals, as evidence from real code.

**2. A velocity typed as studs** (13 lines, `[units]`). A Vector3's parts count studs, so every speed that meets one is typed studs: `maxSpeed`, `jumpPunch`, `gravity`, the input's axes, and `maxGroundSlope`, which is compared with a normal's `Y`. `Dot` counts nothing, so its result needs a written step to meet a speed; `math.atan2` takes no unit, so two studs need two.

```
Luau                                              Rivet
self.constants.maxSpeed = 16 --Units per second   maxSpeed: number<studs>     -- a speed, typed studs
local currentSpeed = velocity:Dot(wishDir)        let currentSpeed = number<studs>(velocity.Dot(wishDir))
math.atan2(-vec.z, vec.x)                         math.atan2(number(-vec.Z), number(vec.X))
```

Goes to "Worth going back?", the mark on `Vector3.new` taking studs, as evidence.

**3. A Luau module reached with no type** (9 lines, `[luau]`). `require` gives a value of no type, so its methods are called by key with the value passed by hand, and what `Sweep` gives is taken as a `Hit` with no check.

```
Luau                                               Rivet
local hit = CollisionModule:Sweep(a, b)            fn sweep(from: Vector3, to: Vector3): Hit => collision["Sweep"](collision, from, to)
self.characterData:PlayAnimation("Walk", 0, false) cd["PlayAnimation"](cd, "Walk", 0, false)
```

Goes to "Worth going back?", the mark on a value from `require` having no type, and to stage 4 (area 18), which meets modules and existing Luau: a value of no type taken as a struct with no check.

**4. A function known from its own line down** (3 functions moved). `DoStepUp` calls `ProjectVelocity` and `DoGroundCheck`, written below it; the port moves them above. Methods on a table, as Chickynoid writes them, are found when called. Goes to "Worth going back?" as a mark on the owner's answer of 2026-12-06.

**5. `while` is not built** (2 loops, `[while]`). `AngleAbs` turns an angle into 0 to 2π with two `while` loops; the port counts to a million and breaks, which differs from the original only for an angle a million turns out. Agreed (control flow, 3.6, sure), not built. Goes to "No stage needs it yet", where `while` already waits, with this port as the first code that needs it.

```
Luau                                  Rivet
while angle < 0 do                    for _ in 1..=WHILE
    angle = angle + THETA                 if a >= 0 => break end
end                                       a = a + THETA
                                      end
```

**6. `==` on a fraction** (2 lines, `[eq]`). The sweep gives exactly 1 when it went the whole way, and the original tests `result.fraction == 1`. Refused (D26 C); `>= 1` is the same only because a fraction is never above 1. Goes to "Worth going back?", the mark on D26 C, as evidence.

**7. A function's several values have no type** (1 line, `[several]`). `projectVelocity` gives a position, a velocity and whether it hit; its result type is left out, as the compiler's message says. Goes to stage 4, which finishes area 6.

**8. A move state is a function in a table** (1 line, `[states]`). Chickynoid keeps each move state as a record of callbacks and runs them in order; with one state, Walking, the port calls it. Goes to stage 5, abilities that share one behaviour.

**9. A struct copied by hand** (2 functions, 14 lines, `[copy]`). The replay saves the state with `DeltaTable:DeepCopy`; the port writes `copyState` and `copyConstants` field by field. Goes to stage 5 (area 11, how values are shared: the cases).

**10. A kind read into a struct's field** (1 line, `[kind]`). `Constants { crashLandBehavior = c.crashLandBehavior, … }` is refused, not built; named first, `let crash = c.crashLandBehavior`, it compiles to `local crash = { c.crashLandBehavior }`, a table made on each copy where careful Luau holds the string. Goes to "No stage needs it yet".

**11. One owner** (9 lines, 4 functions' parameters, `[own]`). pool-key landed on main while the port was written; the step moved into its meaning as follows.

- `return results` in an `if` is read as handing `results` on for the lines after the `if`, which the `return` never reaches, so the next test is refused: `results was moved`. Right code refused; written as an `elseif`. Goes to pool-key-finish, which finishes its check.
- `onGround = nil` is refused while `if let mut ground = onGround` holds it, so the slope test sets a flag and clears it after.
- A second name for a value moves it: `local startedOnGround = onGround` is written as a `bool`, which is all the step reads of it, and `self.lastGround = onGround` moves to the function's end.
- With `let mut s = sim.state` held, a helper that takes `sim` reads a place that is lent, so `crashLand`, `doStepUp`, `doStepDown` and `playAnimation` take the constants, the angle or the character's data instead of `sim`.

```
Luau                                         Rivet
local startedOnGround = onGround             let startedOnGround = onGround != nil
self.lastGround = onGround                   (at the function's end) sim.lastGround = onGround
walkNewVel = self:CrashLand(walkNewVel, g)   walkNewVel = crashLand(k, s.angle, walkNewVel, g)
self:DoStepDown(self.state.pos)              doStepDown(k, s.pos)
```

Goes to "Worth going back?", the mark on pool-key, as evidence beside the jecs port's: here it cost no key and no pool, but nine lines and four signatures.

**12. `Dot` is written as a method call.** The compiler writes `.Magnitude` and `.Unit` as `vector.magnitude` and `vector.normalize`, but `.Dot` as `a:Dot(b)`, where careful Luau writes `vector.dot(a, b)`, which Luau calls fast. Whether Roblox's `Dot` gives the same bits as `vector.dot`, which works in 32-bit floats, is not documented, so the faster form is not built. Goes to "No stage needs it yet", with what would bring it in.

## What it shows about the starting sheet

Nothing new. Item 1 is limit 1 and criterion 4 as they stand: the Rivet stops where real code relies on a NaN going on, which row 26 weighs.
