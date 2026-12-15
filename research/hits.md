# Hits and areas: every library in the collection for pain 47

Read on 2026-12-15, for game 23 (Summit) and Rivet's `on part.entered`, `part.players` and `rivet.hits` (`ray`, `player_of`, `players_near`). Pain 47: "Hits and areas: `Touched` misfires, raycasts need filter lists by hand, and hitboxes and zones come from libraries". The sort of the projects no pain covered ([pains/new/projects.tsv](pains/new/projects.tsv)) files 21 under it. A scan of all 1,058 projects ([scripts/hits.py](scripts/hits.py), [out/hits.tsv](out/hits.tsv)) finds 334 files named for a hit, a zone, a cast or a spatial index, and every call a game makes to find what touches what. Of those, 30 libraries do one of five jobs a game has: an area a player comes into, a melee swing, a ray, a shot that flies, and who is near a point. All 30 are run on Roblox beside the same jobs by hand and in Rivet; the rest are read.

The answer first:

- **Only Rivet's areas are right in every check but one.** `on part.entered` counted a player standing on a pad, kept a rider on a rising lift, let rays pass, and let go of a body the frame it was destroyed or its Health went to 0. Of 9 zone libraries, none lets go of the dead; four never see a player standing on a pad, since they test one point 3 studs up; ZonePlus never sees anyone in an area that rays pass, as docs/style.md makes one; SimplerZone and volume3 drop a rider off a moving lift; region and playerzone keep a destroyed body in. No version, Rivet's included, sees a body that crosses an area within one frame.
- **Rivet's areas cost 54.5 µs a frame for one area and 633 µs for 100 pads with 24 bodies**, against 12.3 and 483 for Roblox's query by hand. 371 µs of the 633 is reading each part's place again for each body; read once, it is 62 µs. QuickZone (37 µs for 100) and ZonePlus (94 µs) are cheaper because they see one point a body and work some frames only. SimplerZone (5.2 ms), region (2.7 ms) and volume3 (408 ms) cost the most, and region and SimplerZone go on costing after they are stopped.
- **A blade swept each frame misses a fast swing and counts twice.** In a 3-frame swing RaycastHitbox hit 1 of 5 bodies in front, ShapecastHitbox and ClientCast 3; ShapecastHitbox and ClientCast told of one body up to 5 times in one swing. One ask at the start, Rivet's `players_near` or Roblox's query by hand, hit all 5 in either swing, once each, for 167 to 173 µs once against 49 to 63 µs every frame of a sweep, and misses only a body that steps in after the swing starts.
- **Every ray meets what Roblox's meets.** All six stop at an area bodies walk into unless the area is `CanQuery` off or the version casts again past it (zycore's `rapidFire`). Rivet's `ray` is the only one that names the player hit: 2.01 µs on a hit against 0.97 by hand, 0.18 of it a new RaycastParams each ray.
- **Five of eight shot libraries fly true, and two of those never say a shot missed.** nextcast never meets anything; Vetra, past its frame budget, lets 600 shots fall behind (46 to 49 of 1,200 told landed when the rest had all); flashcast tells 15% of shots twice; EasyBullet and @rbxts/projectile never say a shot ended without a hit. By hand is cheapest that flies true, 436 µs a frame for 600; Rivet's `entity struct` stepped with `ray` 643 µs; the libraries 891 µs (projectile-cast) to 8.6 ms (Vetra).
- **For who is near, an index costs 5 to 12 times less a frame than Rivet's `players_near`, and 2.6 to 6.4 times less than the loop by hand.** With 50 players each asking every frame, citrate's grid costs 173 µs a frame, HashGrid 204, Nevermore's Octree 271; the loop by hand 1,099 and Rivet's `players_near` 2,131. Only the two loops give the nearest first and leave out the dead. Rivet's ask is twice the loop by hand's (38.5 µs against 19.0): it finds each body's parts twice and finds the root again at each comparison of its sort.
- **The collection's games touch with `Touched` and filter by hand.** `Touched` is in 27 projects; 53 calls in 11 projects find the player as `GetPlayerFromCharacter(hit.Parent)`, which misses a hat or a tool; `:Raycast(` is in 50, and the deprecated `FindPartOnRay` has 111 uses in 10.
- **Rivet takes five asks:** `players_near` reads each body once; `ray` keeps one RaycastParams; an area reads its part once a frame; a body that crosses an area between frames comes in and goes out; and docs/style.md shows a shot that flies as an `entity struct` stepped with `ray`. `on part.entered`, `part.players`, `ray` and `players_near` stay.

How it was measured. The jobs are game 23's: the crown and the lava (areas), the shove (who is near, at once), the sling's pebble (a shot), and a sword's swing and a gun's ray beside them. Each library's version is a file in [bench/hits/](bench/hits/), one folder a job, written as its README writes it, handing the job's bench ([bench/hits-zones.luau](bench/hits-zones.luau), [hits-swings.luau](bench/hits-swings.luau), [hits-rays.luau](bench/hits-rays.luau), [hits-shots.luau](bench/hits-shots.luau), [hits-near.luau](bench/hits-near.luau)) one function. The bodies are Roblox's R15 characters, moved by code, each a test player: a Luau execution task runs no physics, so `Touched` never fires there and no version here uses it. Rivet's is [bench/hits.rivet](bench/hits.rivet), built as a game at -O1, as Summit and [docs/style.md](../docs/style.md) write it; Rivet has no form for a shot, so its shot is an `entity struct` stepped with `ray`:

```rivet
use rivet.hits.{Hit, ray, players_near}

pub fn watch(part: BasePart, came: fn(Player), went: fn(Player)) -> Lifetime {
    let life = Lifetime()

    on part.entered until life |player, stay| {
        came(player)

        on stay.ended {
            went(player)
        }
    }

    life
}

pub fn shoot(from: Vector3, to: Vector3, body: Model) -> Hit? {
    ray(from, to, except: [body])
}

pub fn near(at: Vector3, reach: number, player: Player) -> [Player] {
    players_near(at, reach, except: [player])
}

entity struct Shot {
    at: Vector3
    speed: Vector3
    gravity: number
    left: number
    body: Model
}

on RunService.Heartbeat |dt| {
    for shot in Shot {
        let fall = Vector3(0, -shot.gravity, 0)
        let step = shot.speed * dt + fall * (dt * dt / 2)
        let hit = ray(shot.at, shot.at + step, except: [shot.body])
        shot.at += step
        shot.speed += fall * dt
        shot.left -= step.Magnitude

        if hit != nil or shot.left <= 0 {
            -- landed: told once, then removed
        }
    }
}
```

The jobs, on every version that does the job:

```
areas    a 12 x 12 pad stood on; a 12 x 10 x 12 area walked through at 16 studs a second, and again
         with CanQuery off; 2 studs crossed in one frame (a dash, a fall); the area turned 45 degrees;
         a lift rising 6 studs a second; a body destroyed in it; a body whose Health goes to 0 in it
         the cost: 24 bodies walking about, one area; 100 pads each watched; what is left once stopped
swings   a sword swept through the half circle in front in 12 frames and in 3: five bodies in front,
         one behind, one out of reach; two swings; a body stepping in after the swing starts
         the cost: 24 bodies in a ring around the swinger, a swing of 12 frames
rays     a body 50 out; a wall 20 out; an area at 15 that bodies walk into; the same, CanQuery off;
         nothing ahead. the cost: 2,000 rays meeting a body, 2,000 meeting nothing
shots    100 studs a second at a body; 1,000 a second; a drop over a floor 5 down; a wall; an area;
         nothing ahead; a body walking across. the cost: 10 shots a frame for 2 s, about 600 flying
near     players at 2, 4, 6, 8 and 12 studs, asked within 7; a root 4.2 out with an arm within 3.5;
         a dead body; a destroyed one. the cost: 50 players each asking within 10 every frame; one ask
```

A frame's cost is measured from the first Heartbeat handler to the end of the threads the frame's handlers deferred, less the same frames with the version doing nothing. A server frame runs threads `wait()` woke, then `task.wait()`'s, then `task.delay`'s, then Heartbeat's handlers, newest first (measured on 0.751); the one version whose work runs in a thread `wait()` woke, region, marks where it wakes, and its frame starts there. Checks count frames and run one version a task, twice; costs run four versions a task (three for areas), five tasks, each time the median of the tasks on one server speed ([bench/input-merge.py](bench/input-merge.py)). Every task is in `hits-<job>-runs.out`.

## Each one

### Areas

Each check on a fresh part and one body. "A pad": standing on a 12 x 1 x 12 pad, then walking off. "Walk": through a 12 x 10 x 12 area at 16 studs a second, where the body came in and went out (the area runs from -6 to 6; two numbers where the two runs differ). "CanQuery off": the same walk with the area `CanQuery: false`, as docs/style.md tells a game to make an area that rays pass. "A dash": 2 studs crossed in one frame. "Turned": the area turned 45 degrees, the body inside its bounding box but outside the area. "A lift": a 6 x 1 x 6 part rising 6 studs a second with the body on it.

| Version | A pad | Walk: came, went | CanQuery off | A dash | Turned | A lift | Destroyed | Health 0 |
|---|---|---|---|---|---|---|---|---|
| by hand: the root's point in the part | **never** | -6.00, 6.25 | came | missed | right | **never came** | let go at once | **never let go** |
| by hand: `GetPartBoundsInBox` on the part | came | -6.50, 6.75 | came | missed | right | stays | let go at once | **never let go** |
| **Rivet** `on part.entered`, the body's box | came | -6.50, 6.75 | came | missed | right | stays | let go at once | let go at once |
| ZonePlus | **never** | -6.25 or -5.50, 6.75 or 7.75 | **never came** | missed | right | **never came** | let go at once | **never let go** |
| QuickZone | **never** | -6.00 or -5.75, 6.50 or 6.25 | came | missed | right | **never came** | let go at once | **never let go** |
| SimplerZone (`observe`) | came | -6.50, 6.75 | came | missed | right | **went at frame 11, still on it** | let go at once | **never let go** |
| region | **never** | -4.75 or -5.00, 7.50 or 7.00 | came | missed | right | **never came** | **never let go** | **never let go** |
| volume3 | came | -6.50, 6.75 | came | missed | right | **went at frame 11, still on it** | let go at once | **never let go** |
| playerzone | **never** | -5.50, 5.75 | came | missed | right | **never came** | **never let go** | **never let go** |
| Nevermore PartTouchingCalculator | **never** | -7.50, 7.75 | came | missed | **came** | **never came** | let go at once | **never let go** |
| RotatedRegion3 | came | -6.50, 6.75 | came | missed | right | stays | let go at once | **never let go** |
| fast-rotated-region3 | came | -6.50, 6.75 | came | missed | right | stays | let go at once | **never let go** |

The cost: 24 bodies walking about a 120 x 120 square, 120 frames; one 12 x 10 x 12 area in their midst; then a 10 x 10 grid of 12 x 1 x 12 pads under them, each watched on its own; then the same frames once the 100 are stopped. The mean of the frames, since ZonePlus and region work every sixth frame.

| Version | A frame, one area | A frame, 100 pads | Comings seen on the pads | Setting up the 100 | A frame once they are stopped |
|---|---|---|---|---|---|
| by hand: the root's point | 15.1 µs | 686 µs | 0 | 0.16 ms | 0.5 µs |
| by hand: `GetPartBoundsInBox` | 12.3 µs | 483 µs | 267 | 0.18 ms | 0.9 µs |
| **Rivet** | 54.5 µs | 633 µs | 287 | 0.37 ms | 0.7 µs |
| ZonePlus | 34.0 µs | 93.8 µs | 0 | 23.7 ms | 1.3 µs |
| QuickZone | 20.2 µs | 36.9 µs | 0 | 5.7 ms | 0.2 µs |
| SimplerZone | 330 µs | 5,181 µs | 319 | 75.5 ms | **1,340 µs** |
| region | 302 µs | 2,666 µs | 0 | 175 ms | **2,548 µs** |
| volume3 | 4,467 µs | **407,653 µs** | 287 | 6.8 ms | nothing |
| playerzone | under the noise (-44 to 62 µs) | 500 µs | 0 | 0.56 ms | 20.4 µs |
| Nevermore PartTouchingCalculator | 144 µs | 3,265 µs | 0 | 0.13 ms | nothing |
| RotatedRegion3 | 67.2 µs | 895 µs | 267 | 0.17 ms | 2.4 µs |
| fast-rotated-region3 | 51.0 µs | 759 µs | 267 | 0.10 ms | 0.4 µs |

Only Rivet's is right in every check but the dash, which every version misses: a body moved 2 studs in one frame is before the area in one and past it in the next. Five versions test one point, the root (QuickZone's, the pivot), 3 studs above the feet, so a player standing on a pad is never in it; Nevermore's misses the pad too. On the 100 pads those six saw nothing, and their low costs there are the cost of seeing nothing. Of the rest, none but Rivet's lets go of a body whose Health is 0, so a game's lava keeps burning the dead. ZonePlus finds bodies with Roblox's spatial query against its parts, which skips a part with `CanQuery` off: an area made the way docs/style.md says, so rays pass it, is one ZonePlus never sees anyone in. SimplerZone and volume3 keep the part where it was when watched, so a lift carries its rider out of its own area. region and playerzone keep a destroyed body in. Nevermore's asks Roblox what touches a copy of the part 2 studs bigger, so its area is a stud wider each way: it came at -7.50, and counted a body outside the turned area.

On 100 pads Rivet is the cheapest of the versions that see a pad after the query by hand, 1.3 times it; on one area it is 4.4 times the query, beside fast-rotated-region3's 51 µs. For each watched part it reads the part's `CFrame` and `Size` again for each body: 100 parts and 24 bodies read them 2,400 times a frame, 371 µs, where reading each part once costs 62 µs (one task). Three libraries keep working after they are stopped: region's cancel leaves its polls running (each ends only when its body comes in), SimplerZone's stop leaves 1.3 ms a frame, and playerzone's 20 µs. volume3 spends 4.5 ms a frame on one area, and 0.4 s a frame on 100.

### Swings

A sword swept through the half circle in front, its middle 3 studs out, five bodies in front at -60 to 60 degrees, 3.25 studs out. "Steps in": a body walks into the blade's path after the swing starts. The cost: 24 bodies in a ring 3.25 studs around the swinger, a 12-frame swing, five times; a frame's cost is the median of the swing's frames. by hand and Rivet ask once, when the swing starts; the libraries sweep the blade each frame.

| Version | 12 frames: hit of the 5 | 3 frames: hit of the 5 | The most hits on one body | Two swings: hits on the one ahead | Steps in: hit | A frame of the swing | Start | Stop |
|---|---|---|---|---|---|---|---|---|
| by hand: `GetPartBoundsInBox` once, a box in front | 5 | 5 | 1 | 2 | no | 0.21 µs | 173 µs | 0.98 µs |
| **Rivet** `players_near(root + look * 3, 3.5)` once | 5 | 5 | 1 | 2 | no | 0.02 µs | 167 µs | 1.20 µs |
| RaycastHitbox (rays between the blade's points, frame to frame) | 5 | **1** | 1 | 2 | yes | 62.7 µs | 2.7 µs | 3.3 µs |
| ShapecastHitbox (a blockcast from each point) | 5 | 3 | **5** | **3 or 4** | yes | 58.5 µs | 14.3 µs | 3.0 µs |
| ClientCast (rays between the points, on the server here) | 5 | 3 | **5** | **4** | yes | 49.0 µs | 5.1 µs | 9.7 µs |
| Lunox (a box or a circle, checked every 0.02 s) | 5 | 4 | 1 | 2 | yes | 58.3 µs | 33.1 µs | 8.7 µs |

No version hit the body behind, the one out of reach, or the swinger. The libraries that sweep a blade miss in a fast swing: in 3 frames the blade's points jump 60 degrees a frame, and a straight segment from where a point was to where it is cuts the corner. ShapecastHitbox and ClientCast tell the game of the same body once for each part of it they meet, up to 5 times in one swing, so the game must keep its own list of who was hit. A sweep costs every frame of the swing, 12 frames of 49 to 63 µs, 590 to 750 µs a swing; one query at the start costs 167 to 173 µs once and misses a body that steps in after. Rivet's start, 167 µs with 9 bodies in reach, is 4 times its one ask in Near's bench (38.5 µs, 50 players spread out, few in reach): `players_near` sorts what it found, and its sort reads each body's root again at each comparison (Near, below).

### Rays

From a shooter's root half a stud up, 90 studs ahead. The cost: 2,000 rays of each kind, the median.

| Version | A body 50 out | A wall 20 out | An area at 15, CanQuery true | The same, CanQuery false | Nothing | A ray that meets a body | A ray that meets nothing |
|---|---|---|---|---|---|---|---|
| by hand: `workspace:Raycast`, one RaycastParams a shooter | its UpperTorso, 49.50 | the wall, 19.50 | the area, 13.00 | its UpperTorso | nothing | 0.97 µs | 0.61 µs |
| **Rivet** `ray(from, to, except: [body])`, with the player | its UpperTorso, 49.50 | the wall, 19.50 | the area, 13.00 | its UpperTorso | nothing | 2.01 µs | 0.79 µs |
| tracer (`Tracer.ray(from, to):ignoreObject(body):run()`) | its UpperTorso, 49.50 | the wall, 19.50 | the area, 13.00 | its UpperTorso | nothing | 2.25 µs | 1.75 µs |
| Nevermore Raycaster (`FindPartOnRayWithIgnoreList`) | its UpperTorso, 49.50 | the wall, 19.50 | the area, 13.00 | its UpperTorso | nothing | 1.60 µs | 1.23 µs |
| zycore `Raycasts.fire`, a `RayParams` a shooter | its UpperTorso, 49.50 | the wall, 19.50 | the area, 13.00 | its UpperTorso | nothing | 0.97 µs | 0.62 µs |
| zycore `Raycasts.rapidFire`, past parts that don't collide | its UpperTorso, 49.50 | the wall, 19.50 | **its UpperTorso, 49.50** | its UpperTorso | nothing | 1.84 µs | 1.23 µs |

Every ray is Roblox's, so every version meets the same part. Each stops at an area bodies walk into unless the area is CanQuery false, or the version casts again past it, as zycore's `rapidFire` does. Rivet's ray is the only one that also says whose body it met; that costs it 1.04 µs over by hand on a hit, and its new RaycastParams each call 0.18 µs on every ray. Nevermore's Raycaster calls `FindPartOnRayWithIgnoreList`, which Roblox has deprecated, and tracer builds its result as a table of its own.

### Shots

Each from the shooter's root half a stud up, down its own lane. "Met" is the body at 100 studs a second (39.50 out), at 1,000 (59.50 out), the wall (19.50 out) and a body walking across the lane. The drop is 100 studs a second level, 5 studs over a floor, under `workspace.Gravity`: it should land 100 * sqrt(2 * 5 / g) = 22.58 studs out. The cost: 10 shots a frame for 2 s at 300 studs a second, with drop, into a backstop 300 out, about 600 flying at once; a frame is the median of the second second, and "told landed" counts, 1.5 s after the last shot, the shots the game was told of.

| Version | Met all four | The drop lands at | An area at 15 | Nothing ahead | A frame, about 600 flying | A fire | Of 1,200, told landed |
|---|---|---|---|---|---|---|---|
| by hand: a table a shot, the exact fall, a ray a frame | yes | 22.56 | the area, 13.00 | ends at frame 180, 301.66 studs | 436 µs | 0.66 µs | 1,200 |
| **Rivet**: an `entity struct`, the exact fall, `ray` | yes | 22.56 | the area, 13.00 | ends at frame 180 | 643 µs | 0.53 µs | 1,200 |
| FastCast | yes | 22.56 | the area, 13.00 | ends at frame 181 | 2,129 µs | 3.61 µs | 1,200 |
| FastCast2 | yes | 22.56 | the area, 13.00 | ends at frame 180 | 1,783 µs | 3.71 µs | 1,200 |
| projectile-cast | yes | 22.56 | the area, 13.00 | ends at frame 181 | 891 µs | 5.45 µs | 1,200 |
| Vetra | yes | 22.58 | the area, 13.00 | ends at frame 180 | **8,583 µs** | 12.8 µs | **46 to 49** |
| flashcast | yes | **23.07** | the area, 13.00 | ends at frame 182 | 1,870 µs | 0.82 µs | **1,385 to 1,392** |
| EasyBullet | yes | 22.56 | the area, 13.00 | **never ends** | 569 µs | 6.24 µs | 1,200 |
| projectile | yes | 22.56 | the area, 13.00 | **never says** | 1,876 µs | 7.06 µs | 1,200 |
| nextcast | **never meets anything** | never | never | never says | (1,790 µs) | 2.57 µs | (1,200) |

Seven of the ten versions fly true, by hand and Rivet among them. Each stops at an area bodies walk into, as every ray does. The faults:

- **nextcast never meets anything.** Its speed at a time is `(initialVelocity + acceleration) * time`, so each frame's ray is `|v0| * t * dt` long: a few hundredths of a stud at first. In the cost its rays grow long enough to reach the backstop, so its row there is not the same work.
- **Vetra falls behind under load.** By default it steps a shot in half-stud pieces (`HighFidelitySegmentSize = 0.5`), each a ray, until a frame budget is spent; past it, a shot stops short for that frame. With 600 flying it spent 8.6 ms a frame, and 3.5 s after the first shot had told the game of 46 to 49 of 1,200; every other version had told all.
- **flashcast tells some shots twice**: 185 to 192 of 1,200 in each run. A `stop()` in `beforeStep`, as its usage page stops a shot at its reach, doesn't end the step: the shot moves once more and `afterStep` meets the backstop. And `stop()` takes the shot out of the list `step` is walking, so the shot after it waits a frame. Its fall, as its usage page writes it, turns a shot and keeps its speed, so the drop lands half a stud long.
- **EasyBullet has no reach**: a shot into the sky flies on (it met nothing in 400 frames). **projectile** ends a shot at its range and says nothing, so a game can't tell a miss from a shot still flying.
- **FastCast2** gives back nothing from its `RaycastFire` and shares one `UserData` among every shot of a behavior, so the game sets what a shot carries in `CastFire`. **projectile-cast**'s options in its README don't match its code, and it ends any shot slower than 50 studs a second unless told otherwise. **@rbxts/projectile** steps on `RenderStepped`, which a server never fires (it ran here on frames.luau's stand-in), and casts with the deprecated `FindPartOnRayWithIgnoreList`.

By hand is the cheapest that flies true, 436 µs a frame for 600 shots. Rivet's is 1.5 times that: its `ray` makes a RaycastParams and the `except` list again for every shot every frame. Every library but EasyBullet costs 2 to 20 times by hand.

### Near

Who is within reach of a point: game 23's shove (within 3.5 studs of a point 3 in front), a blast, an enemy's aim. The checks put players in a row 2, 4, 6, 8 and 12 studs from the first, who asks within 7. The cost: 50 players walking about a 100 x 100 square, and each frame every one asks for those within 10 studs of a point 3 in front of them, after the index, where there is one, is moved; and one ask alone. An index holds points, so a game keeps it moving: each frame here, every player's root goes in again.

| Version | Within 7, in the order given | An arm in reach, the root 4.2 out | Health 0 | Destroyed this frame | A frame: index moved, 50 asks | One ask |
|---|---|---|---|---|---|---|
| by hand: a loop over the players, sorted | 2, 4, 6 | no | not found | not found | 1,099 µs | 19.0 µs |
| by hand: `GetPartBoundsInRadius` on the bodies | 4, 2, 6 | **found** | found | not found | 1,437 µs | 7.0 µs |
| **Rivet** `players_near(at, reach, except: [player])` | 2, 4, 6 | no | not found | not found | **2,131 µs** | **38.5 µs** |
| citrate's spatial grid, built again each frame | 4, 2, 6 | no | found | **found** | 173 µs | 0.88 µs |
| HashGrid | 2, 4, 6 | no | found | **found** | 204 µs | 1.09 µs |
| Nevermore's Octree | 4, 6, 2 | no | found | **found** | 271 µs | 2.72 µs |
| octree (an older copy of Nevermore's) | 4, 2, 6 | no | found | **found** | 277 µs | 2.91 µs |
| Bolt's AABB tree, a box a player | 2, 4, 6 | no | found | not found | 327 µs | 1.69 µs |
| OctoTree | 4, 2, 6 | no | found | **found** | 424 µs | 5.41 µs |

Every version found the same players in reach, 8,922 in the cost (the query, which counts any part of a body, 11,407). Only the two loops, Rivet's among them, give the nearest first and leave out the dead; an index gives its own order and holds whoever was put in, so a game sorts and checks Health itself, and an index moved before a body was destroyed still gives it until the next move. An index is 5 to 12 times cheaper than Rivet a frame, and 7 to 44 times an ask: it looks at a few cells, where a loop reads every player's body. Rivet's ask is twice the loop by hand's: for each player it checks the body has its Humanoid and root (`FindFirstChild` and `IsA` each) and then finds each again, and its sort finds the root again at each comparison.

## How the collection does it

[scripts/hits.py](scripts/hits.py) counts the calls in every Luau file of the 1,058 projects that is not a test. 100 projects make one; leaving out roblox-engine-emulator, whose probes call each of Roblox's on purpose:

| Call | Uses | Projects |
|---|---|---|
| `.Touched` | 119 | 27 |
| `.TouchEnded` | 19 | 10 |
| `GetTouchingParts` | 15 | 6 |
| `:Raycast(` | 172 | 50 |
| `:Blockcast(`, `:Spherecast(`, `:Shapecast(` | 22 | 12 |
| `FindPartOnRay`, deprecated | 111 | 10 |
| `GetPartBoundsInBox` | 28 | 12 |
| `GetPartsInPart` | 12 | 6 |
| `GetPartBoundsInRadius` | 11 | 8 |
| `FindPartsInRegion3`, deprecated | 18 | 6 |
| `RaycastParams.new` | 125 | 47 |
| `OverlapParams.new` | 44 | 28 |
| `FilterDescendantsInstances` | 231 | 49 |
| `CollisionGroup` | 363 | 44 |
| `GetPlayerFromCharacter` | 154 | 28 |

Rays are the common way: `:Raycast(` is in 50 projects and `FilterDescendantsInstances` in 49, each filter list built by hand. `Touched` is in 27. 53 of the 154 `GetPlayerFromCharacter` calls, in 11 projects, are `GetPlayerFromCharacter(hit.Parent)`, which gives nothing for a hat or a tool, whose part is a level deeper. Spatial queries are rare: 28 calls of `GetPartBoundsInBox`, in 12 projects. The deprecated `FindPartOnRay` still has 111 uses in 10, Vesteria's 30, Roblox's own player scripts' 24 (the Client Tracker) and Nevermore's Raycaster's 9 among them.

## What Rivet takes

**1. `players_near` reads each body once.** Its ask costs twice the loop by hand (38.5 µs against 19.0, 50 players), and a swing's start with 9 in reach 167 µs. It checks a body has its Humanoid and root, then finds each again, and its sort finds the root again at each comparison. Reading the distance once, before Health, and sorting by it is the loop by hand:

```rivet
pub fn players_near(at: Vector3, reach: number, except: [Player] = []) -> [Player] {
    var near: [Player] = []

    for player in Players.GetPlayers() {
        let body = player.Character ?? continue

        if body.Humanoid.Health > 0 and (body.HumanoidRootPart.Position - at).Magnitude <= reach and not except.contains(player) {
            near.push(player)
        }
    }

    near.sort(|a, b| distance(a, at) < distance(b, at))
    near
}
```

```rivet
pub fn players_near(at: Vector3, reach: number, except: [Player] = []) -> [Player] {
    var near: [Player] = []
    let away: [Player: number] = [:]

    for player in Players.GetPlayers() {
        let body = player.Character ?? continue
        let distance = (body.HumanoidRootPart.Position - at).Magnitude

        if distance <= reach and body.Humanoid.Health > 0 and not except.contains(player) {
            near.push(player)
            away[player] = distance
        }
    }

    near.sort(|a, b| away[a]! < away[b]!)
    near
}
```

The second find of each child is the compiler's: `player.Character ?? continue` checks the Character's shape with `FindFirstChild` and `IsA`, and `body.Humanoid` then finds the Humanoid again. A Character just checked could keep what it found.

**2. `ray` keeps one RaycastParams.** A new one each ray costs 1.04 to 1.07 µs a ray, one kept with its list set each ray 0.87 to 0.89, one set once 0.71 to 0.88 (2,000 rays, 9 rounds, two tasks). In the shots job, where a ray goes out for each of 600 shots each frame, Rivet's frame is 1.5 times by hand's. `ExcludeInstances` is read when the ray is cast, so one kept is safe:

```rivet
pub fn ray(from: Vector3, to: Vector3, except: [Instance] = []) -> Hit? {
    let params = RaycastParams.new()
    params.ExcludeInstances = except
    let found = workspace.Raycast(from, to - from, params) ?? return nil

    Hit(
        part: found.Instance,
        at: found.Position,
        normal: found.Normal,
        player: player_of(found.Instance),
    )
}
```

```rivet
let params = RaycastParams.new()

pub fn ray(from: Vector3, to: Vector3, except: [Instance] = []) -> Hit? {
    params.ExcludeInstances = except
    let found = workspace.Raycast(from, to - from, params) ?? return nil

    Hit(
        part: found.Instance,
        at: found.Position,
        normal: found.Normal,
        player: player_of(found.Instance),
    )
}
```

**3. An area reads its part once a frame.** For each watched part, Rivet's step reads the part's `CFrame` and `Size` again for each body: with 100 pads and 24 bodies, 2,400 reads a frame, 371 µs of its 633, where reading each part once is 62 µs (one task on Roblox). The runtime's step (compiler/src/runtime.rs, `ZONES`), before and after:

```luau
local function rivet_holds(part: BasePart, cf: CFrame, half: vector, reach: number): boolean
	local pcf = part.CFrame
	local phalf: vector = part.Size / 2

	if vector.magnitude(pcf.Position - cf.Position) > reach + vector.magnitude(phalf) then
		return false
	end

	return rivet_overlaps(pcf, phalf, cf, half)
end

for part, zone in rivet_zones do
	local now = {}

	if part:IsDescendantOf(workspace) then
		for _, b in bodies do
			if rivet_holds(part, b[2], b[3], b[4]) then
				now[b[1]] = true
			end
		end
	end
end
```

```luau
for part, zone in rivet_zones do
	local now = {}

	if part:IsDescendantOf(workspace) then
		local pcf = part.CFrame
		local phalf: vector = part.Size / 2
		local preach = vector.magnitude(phalf)

		for _, b in bodies do
			if vector.magnitude(pcf.Position - b[2].Position) <= b[4] + preach and rivet_overlaps(pcf, phalf, b[2], b[3]) then
				now[b[1]] = true
			end
		end
	end
end
```

**4. A body that crosses an area between two frames comes in and goes out.** Every version missed the dash, 2 studs crossed in one frame. A body a stud deep steps over a line a stud thick when it moves more than 2 studs a frame, 120 studs a second: a fall of 0.6 s, a dash, a vehicle, or any body in a lag spike. Testing the path the body's box swept since the last frame, when it moved more than its own size, would catch it; `entered` would run and `stay` end in the same frame. The game's code doesn't change:

```rivet
on finish.entered |player, stay| {
    finished(player)
}
```

language.md's "Rivet works it out each frame from where the bodies and the part are" would say "and where they went between frames".

**5. docs/style.md: a shot that flies is an `entity struct` stepped with `ray`.** Rivet's shot in this bench flew true in every check, at 0.53 µs a fire and 643 µs a frame for 600, where six libraries cost 1.4 to 13 times as much a frame and five have faults a game would meet (Shots, above). It needs no new form; "Areas and hits" in docs/style.md shows a ray that hits at once and should show the shot that flies, beside the library a game reaches for:

```luau
local caster = FastCast.new()
local behavior = FastCast.newBehavior()
behavior.Acceleration = Vector3.new(0, -workspace.Gravity, 0)
behavior.MaxDistance = 300
behavior.RaycastParams = params

caster.RayHit:Connect(function(cast, result)
	landed(result.Instance)
end)

caster:Fire(from, direction, speed, behavior)
```

```rivet
entity struct Pebble {
    at: Vector3
    speed: Vector3
    left: number = 300
    thrower: Model
}

on RunService.Heartbeat |dt| {
    for pebble in Pebble {
        let fall = Vector3(0, -workspace.Gravity, 0)
        let step = pebble.speed * dt + fall * (dt * dt / 2)
        let hit = ray(pebble.at, pebble.at + step, except: [pebble.thrower])
        pebble.at += step
        pebble.speed += fall * dt
        pebble.left -= step.Magnitude

        if let hit = hit {
            landed(hit)
            Pebble.remove(pebble)
        } else if pebble.left <= 0 {
            Pebble.remove(pebble)
        }
    }
}
```

What stays: `on part.entered` and `part.players` (the only version right in every check but the dash: it counts a player standing on a pad, follows a part that moves, lets rays pass, and lets go of the dead and the destroyed at once), `ray` (the same part as Roblox's own ray, and the only one that names the player), and `players_near` (with the loop by hand, the only version that gives the nearest first and leaves out the dead).

## Asks 1 to 4, done

Done on 2026-12-15 by the thread "Make hits and areas faster and exact", and run again on Roblox, by hand and Rivet in the same tasks, three each ([bench/hits-after.out](bench/hits-after.out)):

| The job | Rivet before | Rivet after | By hand, in the same tasks |
|---|---|---|---|
| Near: one ask, 50 players | 38.5 µs | 21.7 µs | 18.9 µs, the loop |
| Near: a frame, 50 players each asking | 2,131 µs | 1,232 µs | 1,088 µs, the loop |
| Swings: a swing's start | 167 µs | 130 µs | 171 µs, the box in front |
| Rays: a ray that meets a body | 2.01 µs | 1.92 µs | 0.94 µs |
| Shots: a frame, about 600 flying | 643 µs | 520 µs | 432 µs |
| Areas: a frame, 100 pads and 24 bodies | 633 µs | 319 µs | 453 µs, the query |
| Areas: a frame, one area and 24 bodies | 54.5 µs | 59.6 µs | 12.3 µs, the query |

`players_near` keeps each body's distance for its sort, and a `let` that checks a type with children now keeps the children it found for the lines after it that read them, while nothing has run that could move them (decisions/2026-12-15-1031), so a body is looked at once; what is left over the loop by hand is Rivet's check of each child's class. `ray` keeps one RaycastParams; the rest over by hand on a hit is naming the player. An area reads its part once a frame: on 100 pads Rivet is now under the query by hand. On one area it costs a little more than before, since a body that moved more than half a stud since the last frame has its speed read, and the bench's walkers, moved by code, go 15 to 75 studs a second.

The dash check now gives the body the speed physics would, 1,200 studs a second for 20 studs in a frame, and a new check, put, makes the same move by code with no speed, as a teleport does. Rivet's area follows a body along the way it went when its speed explains the move (decisions/2026-12-15-1030): the dash comes in and goes out in the frame it crosses, the put never comes in, and every other check is as it was. The bench's test players can play now (`Presence`), as `players_near` and areas count only those since `Players.playing` (PR 167).

## Read, not run

- **For parallel Luau**: synpixel's Lumiere ("a projectile management library for parallel Luau") and 1Axen's Secure-Cast (archived; server-authoritative projectiles run in Actors). A Luau execution task runs one script; the others run in it.
- **Copies**: @rbxts/fast-cast and asmeili's fastcast-redux are the FastCast run here; OphidieDev's ShapecastHitbox is TeamSwordphin's with TypeScript types; rbxts-wind-shake's Octree is Nevermore's; central's `lib/bolt/aabb_tree` is Bolt's.
- **Lag compensation**, pain 46's: central's HistoricalHitboxes and Rewind's Timeline keep where bodies were, to check a hit where the shooter saw them.
- **Part of something else**: prisma's Octree (culls a particle library's particles), Kinemium-Engine's Octree and Quadtree (an engine emulator's datatypes), UpsideEngine's SpatialGrid (2D sprites), heatmap-optimizer-plugin's SpatialGrid, SmartBone-2's colliders (bones), rbxts-weather's zones (weather blended by distance from a region, not who is in it), droblox core's `computeModelAABB` (a model's box, for a query), Nevermore's TouchingPartUtils (`GetTouchingParts`) and `batchRaycast` (the ground under a point), RbxUtil's ServerRegion (where a server is in the world).
- **`Touched` underneath**, which never fires in a Luau execution task: ChainLink's Triggers (tagged parts), wth-poc's `kit/std/touch` (a filter for a `Touched` handler).
- **Builders only**: roblox-aurora's builders (RaycastParams and OverlapParams), zycore's `RayParams` (run here inside zycore's rays).
- **Games' own**: Vesteria's projectile and projectile_predictive, zombie-strike's Projectile and TouchHurt, Traitor's Raycasts and SwimZones, Blackout's bullet service, TreasureIsland's BulletWeapon, anomaly-grove's Zones, price-point's zone triggers.
- **Empty**: hydrogen's `Hitboxes` is a file with a plan for its API and no code.
- **No license**, counted, not run: DTCS (a turn-based combat framework, filed under none) and towerkit's touch.

## Reliability

From [scripts/reliability.py](scripts/reliability.py), each at the commit or npm version read. "CI runs tests" is the census's test: "yes" for a workflow that names a test tool, "no" for workflows that name none, "none" for no workflow. A package with no repository shows its newest version's date and its lines from the carried npm scan. ZonePlus is ForeverHD's ZonePlus 3, as Scyfren's @rbxts/zone-plus carries it; FastCast and RaycastHitbox are EtiTheSpirit's and Swordphin's, as Mixu78's typings carry them; RotatedRegion3 is EgoMoose's, with OverHash's types, and its folder's package.json says ISC.

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [ZonePlus](https://github.com/Scyfren/rbxts-zone-plus) | 2,002 | 0 | ISC (package.json) | 2023-07-10 | 0 | 3 | 1 of 15 | none |  | 1,630 |
| [QuickZone](https://github.com/LDGerrits/QuickZone) | 7,275 | 13,135 | MIT | 2026-12-06 | 280 | 6 | 70 of 280 | yes |  |  |
| [SimplerZone](https://github.com/athar-adv/SimplerZone) | 4,243 | 0 | MIT | 2026-07-07 | 30 | 3 | 5 of 30 | none |  |  |
| [@rbxts/region](https://github.com/jheinem1/region) | 159 | 0 | MIT | 2023-05-15 | 0 | 2 | 4 of 26 | none |  | 47 |
| [@rbxts/volume3](https://github.com/IrishFix/rbxts-volume3) | 2,985 | 0 | MIT | 2026-04-17 | 3 | 1 | 1 of 10 | none |  | 79 |
| [playerzone](https://github.com/gaymeowing/luauberries/tree/056d795d7c/libs/playerzone) (`libs/playerzone`) | 189 | 22 | MIT | 2026-02-02 | 1 | 3 | 5 of 21 | yes |  |  |
| [Nevermore PartTouchingCalculator](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/parttouchingcalculator) (`src/parttouchingcalculator`) | 267 | 0 | MIT | 2026-12-11 | 72 | 3 | 11 of 231 | yes |  |  |
| [RotatedRegion3](https://github.com/OverHash/Roblox-TS-Libraries/tree/8a3ce46001/RotatedRegion3) (`RotatedRegion3`) | 472 | 0 | None; package.json says Apache-2.0, ISC, MIT, mpl-2.0 | 2021-05-16 | 0 | 3 | 2 of 17 | none | archived | 10,753 |
| [fast-rotated-region3](https://github.com/howmanysmall/fast-rotated-region3) | 758 | 0 | MIT | 2022-11-28 | 0 | 2 | 0 of 5 | none |  | 228 |
| [RaycastHitbox](https://github.com/Mixu78/RaycastHitboxTypings) | 578 | 0 | ISC (package.json) | 2024-08-04 | 0 | 3 | 0 of 8 | none |  | 223 |
| [ShapecastHitbox](https://github.com/TeamSwordphin/ShapecastHitbox) | 880 | 0 | MIT | 2025-08-12 | 0 | 1 | 4 of 24 | none |  |  |
| [@rbxts/clientcast](https://www.npmjs.com/package/@rbxts/clientcast) | 836 |  | ISC (package.json) | 2021-11-21 (1.8.5) |  | 1 |  | no repository |  | 84 |
| [Lunox](https://github.com/LunarDevloper/Lunox---Hit-box-system) | 353 | 0 | MIT | 2026-02-15 | 12 | 1 | 3 of 12 | none |  |  |
| [@rbxts/tracer](https://github.com/Deepsn/rbxts-tracer) | 406 | 190 | MIT | 2024-12-10 | 0 | 2 | 7 of 51 | no |  | 72 |
| [Nevermore Raycaster](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/raycaster) (`src/raycaster`) | 227 | 0 | MIT | 2026-11-25 | 15 | 4 | 12 of 65 | yes |  |  |
| [zycore](https://github.com/zyrakia/zycore) | 2,976 | 1,037 | MIT | 2022-06-16 | 0 | 3 | 73 of 324 | none |  | 420 |
| [FastCast](https://github.com/Mixu78/FastCastTypings) | 881 | 0 | ISC (package.json) | 2021-09-01 | 0 | 1 | 4 of 11 | none |  | 215 |
| [@rbxts/nextcast](https://www.npmjs.com/package/@rbxts/nextcast) | 1,043 |  | MIT | 2023-07-07 (0.1.1-debug) |  | 1 |  | repository gone |  | 42 |
| [@rbxts/fast-cast-2](https://www.npmjs.com/package/@rbxts/fast-cast-2) | 3,894 |  | MIT | 2026-07-19 (1.0.0) |  | 1 |  | no repository |  | 22 |
| [flashcast](https://github.com/synpixel/flashcast) | 132 | 0 | MIT | 2024-06-15 | 0 | 2 | 15 of 89 | none |  |  |
| [Vetra](https://github.com/Vel136/Vetra) | 17,135 | 0 | MIT | 2026-08-22 | 10 | 1 | 0 of 10 | none |  |  |
| [EasyBullet](https://github.com/ZachCurtis/EasyBullet) | 705 | 0 | MIT | 2023-09-30 | 0 | 2 | 14 of 60 | yes |  |  |
| [@rbxts/projectile](https://github.com/osyrisrblx/rbxts-projectile) | 382 | 0 | ISC (package.json) | 2021-07-07 | 0 | 2 | 2 of 38 | none |  | 110 |
| [@rbxts/projectile-cast](https://www.npmjs.com/package/@rbxts/projectile-cast) | 244 |  | ISC (package.json) | 2022-03-15 (2.0.1) |  | 1 |  | no repository |  | 146 |
| [OctoTree](https://github.com/Sleitnick/rbxts-octree) | 324 | 0 | MIT (package.json) | 2023-02-27 | 0 | 3 | 6 of 33 | none |  | 717 |
| [Nevermore Octree](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/octree) (`src/octree`) | 799 | 605 | MIT | 2026-12-08 | 38 | 5 | 15 of 134 | yes |  |  |
| [@rbxts/octree](https://www.npmjs.com/package/@rbxts/octree) | 363 |  | MIT | 2021-01-11 (1.0.1) |  | 1 |  | no repository |  | 140 |
| [HashGrid](https://github.com/unityjaeger/HashGrid) | 99 | 0 | MIT | 2025-09-04 | 0 | 2 | 1 of 14 | none |  |  |
| [Bolt](https://github.com/unityjaeger/Bolt) | 8,500 | 3,797 | MIT | 2026-09-18 | 101 | 4 | 18 of 101 | no |  |  |
| [citrate](https://github.com/aidan-epperly/citrate) | 61,659 | 15,329 | MPL-2.0 | 2026-10-29 | 101 | 1 | 4 of 101 | yes |  |  |

RotatedRegion3's npm count is the whole Roblox-TS-Libraries repository's. Tests are rare: seven of the 30 have any, and of the zone, hitbox and shot libraries only QuickZone (13,135 lines of tests) and playerzone (22). QuickZone is also the zone library kept up most, 280 commits in a year by 6 authors, and it tests one point a body by design. ZonePlus, the most downloaded of these on npm (1,630 a month), last changed in 2023. No hitbox or shot library has a test; of the shot libraries only Vetra and FastCast2 changed this year, and FastCast last changed in 2021. The indexes are better kept: Nevermore's Octree, Bolt and citrate each have tests and commits this year. HashGrid, the second cheapest index, is 99 lines with no test.

## So

The pain is three. Areas: `Touched` needs physics, so it never fired here, and the pain names its misfires where it does; a game needs areas that test where bodies are; the libraries that do test one point and miss a player standing still, and none lets go of the dead. Rivet's `entered` is right where they are wrong, at a middling cost that reading each part once halves. Hits: Roblox's own ray and query are right, and a library adds little but its own faults; what a game writes by hand is the filter and the player, and Rivet's `ray` writes both. A blade swept frame by frame misses and counts twice; one ask at the start, as Summit's shove makes it, is right and cheap. Shots: by hand with the exact fall is the cheapest and truest, and Rivet's `entity struct` with `ray` is the same code; most libraries cost several times as much and five have faults a game would meet. Who is near: a loop is right and cheap enough for a shove; an index pays when every player asks every frame.
