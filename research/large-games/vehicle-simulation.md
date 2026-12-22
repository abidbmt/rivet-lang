# Vehicle simulation: what its makers struggled with, and the flight simulator's features

Plan step 22, the vehicle-simulation kind: DCS, VTOL VR, Flyout, Gunner HEAT PC, Sea Power, iRacing, Assetto Corsa, Le Mans Ultimate, Forza Horizon, Farming Simulator, Kerbal Space Program and Galaxy (Roblox). Written 15 December 2026, before any Anvil of the game, by the thread that builds it. The game is a flight simulator first, [examples/tailwind](../../examples/tailwind/README.md); a car, a boat or a tank comes later on the same parts. The combined-arms game takes its flight model and its server checks from here.

## What was hard

Roblox first, since its games met the same engine. Each line: what was hard, its source and date; whether it holds on Roblox; what Anvil could do.

### On Roblox

1. **Other players' planes move in jerks.** A full server of Navy Simulator showed other players' planes at "about 10 FPS", sometimes frozen in the air for seconds; staff turned off a test that caused the freezes, but the low rate stayed, and a reply traced it to the owning client's frame rate falling under about 15 ([DevForum, 2025-07-27](https://devforum.roblox.com/t/3845255)). Ships of hundreds of welded parts suffered less than planes of under 100. *Holds:* it is Roblox's replication of a client-owned assembly. *Anvil:* nothing in the language yet. The game keeps each aircraft one assembly of few parts, and measures what each player gets (stage 2). Sending each aircraft's state itself, packed, at a fixed rate, is the next step if Roblox's replication isn't smooth enough: `@latest` already sends only the newest value.
2. **Who simulates a vehicle is set by hand, on each part, and moves on its own.** A plane flown through `AlignPosition` misbehaved until ownership was set on every part, since server-made parts are "not always client-owned" ([DevForum, 2024](https://devforum.roblox.com/t/2933004/4)); ownership handing over freezes a part for a moment ([DevForum, 2024-07-02](https://devforum.roblox.com/t/3050174/45)). *Holds.* *Anvil:* nothing new: pain 46. The game gives the pilot the whole assembly once, as it is made, and never lets Roblox move it.
3. **The owning client has "complete authority" over what it owns:** it can teleport it and give it any speed, and simple distance-over-time checks "fail in physics-intensive games involving vehicles, flight" ([Creator Hub, network ownership and movement validation](https://create.roblox.com/docs/scripting/security/network-ownership), read 2026-12-15). The page advises a leaky bucket, room for latency, and the server's own judgement of what counts. *Holds.* *Anvil:* pain 46 and pain 16. Anvil's answer is the shared function: the flight model is one Anvil file both sides call, so the server checks each aircraft against what that aircraft can do (its top speed, its climb, how fast it can turn), not against a number written twice. The game's feature list has it.
4. **Server Authority moves the game into a fixed step.** Since its full release (2026-07-09) the server runs everything and clients predict; custom gameplay must read input through `InputAction` and run in `RunService:BindToSimulation`, at most 60 Hz, and "Server authority doesn't allow client network ownership" ([Creator Hub, server authority](https://create.roblox.com/docs/projects/server-authority), read 2026-12-15; [platform/roblox.md](../../platform/roblox.md)). VectorForce movers misbehaved under it in May 2026 ([DevForum, 2026-05-04](https://devforum.roblox.com/t/4618365)). *Holds.* *Anvil:* an `input struct` is `InputAction`s already. A step bound to the simulation, the same on server and client and rolled back, has no form in Anvil: a candidate pain (below) and a planned form (`every_frame` is the nearest sample line). The flight simulator stays client-owned for now: its model runs at the frame rate and above, and a full server of aircraft stepped on the server is a cost to measure first.
5. **Roblox's own aerodynamics is hard to tune.** Live since the October 2024 client beta ([DevForum, 2024-10-01](https://devforum.roblox.com/t/3179108)), `Workspace.FluidForces` "Enabled" since release 746 (2026-11-05). Its own post says "Designing stable flight vehicles and understanding what aerodynamic forces are doing can be challenging"; small parts are "extremely unstable"; lift can be "unrealistically low"; wind "is not occluded" ([DevForum, 2023-08-29](https://devforum.roblox.com/t/2569269)). Staff tuned it for flight below about 400 km/h. *Holds.* *Anvil:* nothing; it is the engine's. The game writes its own flight model in Anvil instead, so it is tuned against each aircraft's numbers and tested off Roblox, and turns `EnableFluidForces` off on its aircraft.
6. **Flight sticks, HOTAS, wheels and RC transmitters don't reach a game.** `UserInputService` sees only gamepads that present as XInput; players remap with outside software ([DevForum, 2026-02-14](https://devforum.roblox.com/t/4374462), no staff reply; [DevForum, 2020](https://devforum.roblox.com/t/698767)). *Holds, and only Roblox can fix it:* for the platform watch. *Anvil:* an `input struct` binds a gamepad's sticks and triggers as numbers, so a stick remapped to XInput works with no code.
7. **A key is all or nothing.** A keyboard gives a flight control -1, 0 or 1, which jerks an aircraft about; every flight game ramps it by hand (Roblox's plane kits and the games above). *Holds.* *Anvil:* part of pain 41. The game ramps keys toward their value and leaves a stick's as it is; a form that says "ramp this action" is a candidate once a second vehicle game needs it.
8. **Many vehicles cost the client frames.** 25 client-simulated vehicles took a game from 240 FPS to 40 or 50 ([DevForum, 2025](https://devforum.roblox.com/t/3419566)); a ship of many parts or unions lags where one mesh doesn't ([DevForum, 2022](https://devforum.roblox.com/t/1780476)). *Holds.* *Anvil:* the speed of the step is Anvil's (limit 2): each client steps only its own aircraft, a few parts welded to one root, and the model's step is a bench.
9. **Galaxy** (Roblox): no developer post about its making was found (searched 2026-12-15). Nothing to write.

### Elsewhere

10. **A flight model is tuned against numbers, for years.** DCS's F-15C model was tuned "based on feedback from our Eagle driver SME and a large number of performance benchmarks" ([DCS forum, 2013-12-07](https://forum.dcs.world/topic/97766)); its MiG-17F, in August 2026, against "data gathered from" a real one ([DCS newsletter, 2026-08-14](https://www.digitalcombatsimulator.com/en/news/newsletters/)). *Holds* for any game with its own model. *Anvil:* tests. Each aircraft's numbers (stall speed, take-off run, climb rate, top speed) are tests of the model, off Roblox, that run in a second; a change that breaks one fails `cargo test`. This is the game's strongest use of Anvil's tests.
11. **The wheels on the ground are the hardest part.** DCS published a white paper on its "advanced tire and suspension physics" in January 2025 ([DCS newsletters](https://www.digitalcombatsimulator.com/en/news/newsletters/)); Assetto Corsa's tyre model left Pacejka for one "tweaked with very few parameters that cannot create anything destructive" ([RavSim, 2012-05-09](https://ravsim.com/2012/05/09/assetto-corsa/)). *Holds.* *Anvil:* tests again: an aircraft left on the runway settles and stays, braking stops it, and a hard landing is judged, all off Roblox.
12. **A frame is too coarse for contact.** Forza Motorsport went from one tyre contact point at 60 Hz to eight at 360 Hz, "48x" ([GamingBolt, 2023](https://gamingbolt.com/forza-motorsports-48x-improved-tire-physics-showcased-in-new-comparison-clip)). On Roblox a client's frame runs at 30 to 240 Hz, as the player caps it ([platform/roblox.md](../../platform/roblox.md)). *Holds.* *Anvil:* the game steps its model in fixed steps of 1/240 s, as many as the frame took, so it flies the same at any frame rate. Fixed steps are what a planned fixed-step form would give.
13. **Far from the origin, floats lose precision.** Kerbal Space Program keeps a floating origin, and KSP 2 added "hierarchical positioning" on top, because 32-bit floats lose precision as distance grows ([KSP 2 dev diary](https://kerbalspaceprogram.com/news/dev-diaries-developer-insights-10-collisions)). *Holds:* Roblox's positions are 32-bit. *Anvil:* nothing. The map stays within 16,000 studs of the origin, where a stud's thousandth is still exact enough.
14. **Far vessels go "on rails".** KSP simulates vessels within about 2.5 km of the active one and moves the rest along their orbits only (community docs: [kOS](https://ksp-kos.readthedocs.io/en/latest/structures/misc/loaddistance.html), [forum](https://forum.kerbalspaceprogram.com/topic/99170)). *Holds* for the combined-arms game: a server can't step a thousand vehicles. *Anvil:* nothing yet; the combined-arms thread takes it.
15. **Multiplayer desync, for years.** DCS players reported warping of others' aircraft from 2014 on, lag bursts after a release, and trouble past about 30 players on a server ([DCS forum](https://forum.dcs.world/topic/103424), [and](https://forum.dcs.world/topic/229616)); racing sims extrapolate other cars and tune it against collisions ([RaceSimCentral, on iRacing](https://racesimcentral.net/?p=22797)). *Holds.* *Anvil:* tests with two test players catch some of it off Roblox; what a real client sees needs a playtest.
16. **Large, long scenarios run slowly.** Sea Power's 0.7.0 update optimized "especially during larger and longer scenarios" ([Simulation Daily](https://simulationdaily.com/news/sea-power-update-070-new-campaign/)). *Anvil:* the speed search (limit 3, a full server).
17. **An open editor breeds bugs.** Flyout, whose aircraft are drawn by the player and whose drag comes "from shape", warns of bugs "due to the highly unrestricted editor" ([Steam page, via](https://weloveeverygame.com/games/777390-flyout.html)). *Anvil:* nothing for stage 1, which has fixed aircraft; a player-drawn aircraft sent to the server is exactly what Anvil's checked remotes are for (game 15 does a boat).

Not found: a post-mortem from VTOL VR, Gunner HEAT PC, Le Mans Ultimate or Farming Simulator about how they were made (searched 2026-12-15).

### What joins the pain list

Two candidates, written into plan.md's list as 71 and 72 (pain 69, code that forgets the frame's length, from the tactical shooter's study, is near 71: there a frame's length is forgotten, here a fixed step is counted by hand):

- **71. A step that must run at a fixed rate is counted by hand:** frame events run at 30 to 240 Hz, a model's step is accumulated and divided by hand, and Server Authority's fixed step, `BindToSimulation`, is only reached through Luau. (4, 12)
- **72. A control read from keys is all or nothing, and ramped by hand** for flight, driving and anything steered. (7)

For the platform watch: flight sticks and wheels (6), and the replication rate of client-owned assemblies (1).

## The flight simulator's features

Written before any Anvil, from what the games above do: DCS, VTOL VR and Flyout in the air, Roblox's own flight games on Roblox (pilot training, jobs between airports, landing scores), Forza and iRacing for the ground and for others' vehicles. Stage 1 is this thread; stage 2 grows it.

### Stage 1

**The world**
- A sea, and three islands, each with an airport: a runway with its number at each end, its centre line, threshold bars and touchdown marks, a taxiway, an apron with parking spots, a tower and lights along the runway's edges. Hills and a lighthouse to fly around. The map within 16,000 studs of the origin.
- Wind that changes every few minutes, the same for everyone, with gusts; each airport's runway in use is the end facing into the wind.
- A day that passes.

**The aircraft**
- Three, each flying as its kind does: a trainer (one propeller, slow, forgiving), an airliner (two engines, heavy, needs its flaps, slow to answer) and a jet (fast, an afterburner, nimble, burns fuel fast). Each has its numbers written once: mass, wing, lift and stall, drag, thrust, control power, gear, fuel, limits.
- One aircraft per player, spawned at a parking spot of the airport they pick; bought with money earned, the trainer free.

**The flight model**, the game's own, on the pilot's client, in fixed steps of 1/240 s:
- Six degrees of freedom: forces and moments in the aircraft's own frame, gravity in the world's.
- Lift from the angle of attack, up to a stall and past it; flaps add lift and drag; induced drag from lift; drag from the body, the gear and the flaps.
- Thrust that spools up and down, falls with speed for a propeller and with height for all, an afterburner; fuel burnt by thrust, and an engine that stops when it runs out.
- Air thinner with height (the standard atmosphere), wind and gusts.
- Elevator, ailerons and rudder, each weaker at low speed; pitch and yaw stability that points the nose into the wind; damping; pitch trim.
- Ground effect near the runway.
- Wheels: a spring and damper under each gear leg, rolling friction, brakes, nose-wheel steering, the gear up or down.
- Limits: a stall warning, overspeed, too many g; a hard landing breaks the gear, hitting anything else is a crash.

**Controls**, for keyboard and mouse, gamepad and touch: pitch and roll, yaw, throttle, flaps, gear, brakes, trim, the engine, the camera. Keys ramp; sticks and triggers are taken as they are.

**Cameras:** behind the aircraft, in the cockpit, and free to look around.

**Instruments**, on the screen: airspeed in knots, altitude in feet, vertical speed in feet a minute, heading, an artificial horizon, throttle, flaps, gear, fuel, g, the angle of attack, warnings (stall, overspeed, gear, fuel), and the way to the destination: its bearing, distance and the runway's glide path.

**The server, which trusts nothing it can check:**
- It makes every aircraft, seats its pilot and gives the pilot the assembly.
- It watches each aircraft against that aircraft's own limits, from the same flight-model file: speed, climb, acceleration, a jump with no speed to make it. A leaky bucket allows for lag; an aircraft past it is reset, and the pilot told.
- It follows each flight's phase from what it sees, a state machine: parked, taxiing, taking off, flying, landing, landed, crashed.
- It judges each landing itself: the sink rate at touchdown, how far from the centre line, where on the runway, bounces. A grade from A to F.

**What a pilot does:**
- Jobs between airports: passengers or cargo to another island, paid by the distance, the time and the landing grade, less damage.
- A ring course over the islands, timed, with each ring passed checked by the server.
- Free flight.
- Crashing costs the aircraft's repair; a new one is waiting at the airport.

**Saved:** money, hours flown, landings and the best grade, jobs done, the aircraft owned, the best ring time. Money, hours and landings on the leaderboard.

**Tests**, off Roblox: each aircraft's numbers (stall speed, take-off run, climb, top speed), resting on the runway, braking, landing grades, pay, the server's checks (a normal flight passes, a fast one, a jump and a climb past the aircraft's are caught), the phase machine. On a server: joining, spawning, ownership, a job flown and paid, a crash and its repair.

### Stage 2

A helicopter (a second flight model: rotor, collective, hover), a seaplane landing on the sea, mouse-aimed flying, aircraft others own seen through the game's own packed state when Roblox's replication isn't smooth enough, other traffic flown by the server, runway lights and night, an instrument landing system, two pilots in one aircraft, damage per part, and a full server measured: its step and the bytes each player gets (limit 3).
