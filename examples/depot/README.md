# Depot: hundreds of units that do as they are told

The grey boxes of a war game: two sides of 600 units, the orders a player gives them, the fog between them,
and the machines that feed each side's four big guns. Built in parts, each played before the next (plan
step 7).

One player commands a side, two play each other, and a side without a player sends waves by itself.

| | |
|---|---|
| Pick | drag a box, click one, G for all; Shift adds |
| Send | right click: walk there, and fire on the way |
| Fight on the way | F, then click: they stand while there is somebody to fire at |
| Attack | right click on one of the others |
| Hold, stop | H, X |
| Nothing | whoever has nothing to do goes at the foes their side sees within 120 studs, unless told to hold |
| One after another | hold Shift while sending |
| Look | W A S D or the screen's edge, and the wheel |

The ring at the mouse is red, with "Can't get there", where a click would do nothing.

## How it works

**One way for all.** An order finds the way once, for everybody it is for. Near its end each takes a place
of their own, the first to come the farthest, so that nobody stands in the way of the next. On a walk nobody
waits: whoever is too near is pushed apart, a little softly, so a crowd flows through a gap like sand.

**Room in a fight.** Whoever fires stands still and is hard to push, and whoever comes up behind waits there, so both
sides keep a front. By a wall they walk on a while before they stand, so that others get through behind them. After a
chase each finds a free place near where they are, out of narrow ways.

**Cars in front.** Sent off together, the cars lead, a little faster than the men, and the guns come last.
Where two crowds meet, men slip past each other, cars never drive into each other, and nobody is pressed into a car.

**At once.** A client starts the units it sends at the click, by its own map, and slides them over to where
the server says a third of a second later. The server starts them in its next step.

**Few bytes.** A client moves each unit straight on at the pace it was last told, and the server does the
same sum: it speaks only of those who are no longer there. A side is never told of a unit it doesn't see.

**Machines that sleep.** Mines dig ore, smelters make plates, presses make shells, and a store and a splitter
hand them to the guns, all on belts. A machine sleeps until the step in which it has something to do, and a
belt is only a list of when each thing was put on it: where it lies follows from that, on the server and on
the clients. So what stands still costs nothing, and a client hears only what goes on a belt or comes off. A
machine that stands still says why.

| File | What it holds |
|---|---|
| [ground.rivet](ground.rivet) | The squares of the map, open and closed. The ways over them are [rivet.ways](../../framework/ways.rivet)' |
| [map.rivet](map.rivet), [scene.rivet](scene.rivet) | The one map as a table, and its parts |
| [sides.rivet](sides.rivet) | The two sides, and what each has one of |
| [units.rivet](units.rivet) | A unit, its kinds, what it can be told, and a march |
| [crowd.rivet](crowd.rivet) | Where each goes in a step, who takes which place, and who stands. [rivet.crowd](../../framework/crowd.rivet) pushes them apart |
| [orders.rivet](orders.rivet) | What an order does, and what comes after it |
| [sight.rivet](sight.rivet), [fight.rivet](fight.rivet), [guard.rivet](guard.rivet) | What a side sees, who fires at whom, and who goes at them without being told |
| [factory.rivet](factory.rivet), [plant.rivet](plant.rivet) | Machines and belts, and where each side's stand |
| [guns.rivet](guns.rivet) | The big guns, and what a shell does |
| [battle.rivet](battle.rivet) | A step of all of it, with the tests of orders |
| [play.rivet](play.rivet), [foe.rivet](foe.rivet) | The game on the server, and the side nobody commands |
| [wire.rivet](wire.rivet) | What a client is told |
| [shown.rivet](shown.rivet), [fog.rivet](fog.rivet), [view.rivet](view.rivet), [look.rivet](look.rivet) | What a player sees of the units and the ground |
| [plant_shown.rivet](plant_shown.rivet) | What a player sees of the belts, and the shells in the air |
| [controls.rivet](controls.rivet) | Picking and sending |
| [taught.rivet](taught.rivet) | What the depot teaches, a key and a few words once: to pick, to send, to fight on the way |
| [courses.rivet](courses.rivet), [played.rivet](played.rivet), [measure.rivet](measure.rivet), [meter.rivet](meter.rivet) | The tests of the crowd, of the game, and what it costs |

## How well they walk

`rivet test` runs 12 random maps with a gap four men wide; `MAPS` in courses.rivet makes it more. On 800
maps (24 December 2026, off Roblox) nobody of the 200 was left behind. The last one stood after 0.95 times
the ideal time on average and 1.46 times at worst, where the ideal is four abreast, straight there, at full
pace. All stood within 1 second of the last one's coming.

They squeeze in a gap, and so beat the ideal: there, two men may come within a third of a man's width.

## What it costs

On a real Roblox server (24 December 2026, `rivet test --roblox`), with 600 a side in one battle, nobody
falling: a step takes 4.1 ms, and under 6.5 ms in 95 of 100; 6.8 ms on the slowest of six servers. It is
spread over three frames, ten times a second. An order to 600 takes about 8 ms.
In a whole battle for the middle the slowest of 600 steps takes 15 ms, and a step's two long parts lie in two frames. In a step about 310 of the 1,200 units need a
word, 6 bytes each: 19 KB a second to a player who sees them all. A side's belts are about 90 bytes a second.

The 40 machines take 0.01 ms of a step, and 20,000 more that stand still 0.02 ms.
