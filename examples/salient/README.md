# Salient: combined arms at scale

The combined-arms large game (plan.md step 22). Two armies fight over a line of points across a
map of 2,048 by 2,048 studs, up to 200 players in one server. It grows in stages: each other large
game hands it the part it built (the flight simulator its aircraft, for one).

What its makers struggled with is in
[research/large-games/combined-arms.md](https://github.com/abidbmt/rivet-lang/blob/afc07e2e24/research/large-games/combined-arms.md). This list was
written from what Squad, Arma, Battlefield, Foxhole, Hell Let Loose and Blackhawk Rescue Mission 5
do, before any Rivet.

## What it does

**Stage 1: the front on foot, and the trucks that hold it** (this one)

1. **Two armies**, North and South, as Roblox teams. A player joins the smaller one, and may
   switch while that side has no more players than the other.
2. **A map built from a seed**: open fields, two ridges, a river with three bridges, five towns of
   houses with doors and windows, woods, and each army's main base at its end.
3. **The front is a lane of five points.** Each army holds the point at its end; the middle three
   start neutral. A point can be attacked only when the point before it is held, so the front
   moves one point at a time. Players of one army in a point's circle, more than of the other,
   move its bar toward them, faster the more they outnumber; the bar goes to neutral first, then
   to theirs.
4. **Tickets.** Each army starts with 250. A soldier who is down for good costs one; a point lost
   costs 20. An army at 0, or holding none of the five, loses. After 40 minutes the army with more
   tickets wins.
5. **Squads.** Up to eight players; one creates it, names it, and leads it, and anyone of the
   army may join while there is room. The lead passes to the longest member when the leader
   leaves. Everyone sees their squad's members on the map and in the world.
6. **Roles.** Rifleman, medic, machine gunner, marksman, engineer and squad leader, each with its
   own weapon and gear. A squad holds one leader, two medics, one machine gunner and one marksman.
7. **Spawning.** The main base, always. A squad's rally point, which its leader drops, only for its
   squad, gone when an enemy stands near it with no friend. A forward base, a radio a leader
   builds from supply, for the whole army, while it has supply, and broken by enemies standing at
   it. Spawns come in waves every 15 seconds, so squads land together.
8. **Weapons fire rounds that fly.** Each round has a speed and drops; walls, ground and trees
   stop it. The server judges each hit where the shooter saw the target when they fired, up to
   0.3 seconds back. The head, the chest and the legs each take their own damage. Shooters see
   their own shots at once; everyone near sees the tracers.
9. **Ammunition runs out.** Magazines are reloaded by hand; spare magazines come back at a
   forward base, an ammunition crate an engineer drops, or the main base.
10. **Wounded, not dead.** A soldier at 0 health is down: they bleed out over 60 seconds, a medic
    can bring them back with half their health, and they may give up to respawn. Bandages stop
    bleeding.
11. **Supply trucks.** A truck at the main base loads 1,000 supply, drives with throttle and
    steering on any device, carries a driver and three riders, and unloads at a forward base. Its
    driver sees it move at once; the server judges where it is. Everyone near sees it.
12. **Building.** Around a forward base, a leader or engineer spends supply on sandbags, a wall
    and an ammunition crate; others finish them with a shovel.
13. **The map and the compass.** M shows the whole map: points and who holds them, the army's
    forward bases, the squad's rally and members, and markers the leader places. The compass at
    the top shows where each is.
14. **Each player is sent what is near them.** Tracers, trucks, the bodies of the down and what
    is being built go only to players within range, packed.
15. **Saved:** each player's rank, from experience earned by playing their role (takes,
    revives, supply carried, hits), and their totals.
16. **A full server, measured:** 200 test players fighting on the stand-in and on real Roblox,
    the server's step and the bytes each player gets.

**Stage 2: armour and fire support.** An armoured carrier and a tank, with turrets and armour
that a round's angle can get through or not; mortars and an army's artillery, called on a point
on the map.

**Stage 3: air and water,** from the flight simulator's thread: helicopters for transport,
planes, boats on the river.

**Stage 4: a front across servers.** Sectors of one larger map on servers of their own, players
moving between them, and the war's state shared.

Server Authority (pain 46) waits for a later stage: a run on Roblox with it on saves a version of
the owner's test place, which they allowed once, on 2026-12-14.

## Measured

`rivet test examples/salient --verbose` prints, for the 200-player test, the bytes each player is
sent; with `--roblox`, the server's work a frame on a real server too. Off Roblox, 2026-12-15, the
middle of the fight with 120 shots a second:

| | Bytes a second to each player |
|---|---|
| First draft: squads sent to the whole side on every join, trucks 20 times a second | 11,730 |
| Squads sent once a change, with the team view; a parked truck once a second | 2,639 |
| Small fields next to each other packed as one number (decisions, 2026-12-15) | 2,623 |

Of those 2,623: tracers 1,675, the team view 347, trucks 164, the points 120, squads 117.

On real Roblox the same test can't yet run whole: a Luau execution task's data store budget is
the server's own, which test players don't raise as real ones do, so 200 saves loading at once
are throttled and only 179 of the 200 were in after the task's 4 minutes (2026-12-15, Roblox
0.751). The server's work a frame there waits for test players whose saves can be left out.

## Pains it answers

By number from plan.md's list: 11 and 16 (every remote's values checked, limits), 13 (state
packed), 15 (one function flies a round on the server and the client), 17 and 18 (lifetimes of a
squad, a rally, a life), 26 (tag structs for points and bases), 41 (an `input struct` for every
device), 45 (a life's state reset), 47 (hits judged as data), 60 (a point's
state machine), 61 (a shared clock for shots and waves), 68 (a hit judged where the shooter saw
it) and 73 (what each player is sent).
