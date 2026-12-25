# Depot: a war of squads

A war game whose ground is still grey boxes: two sides, each with 32 squads, cars and field guns, three places worth holding
between them, and at each base the machines that make its shells and cars. Built in parts, each played before the
next (plan step 7).

One player commands a side, two play each other, and a side without a player has a plan of its own.

| | |
|---|---|
| Pick | drag a box or click a sign, G for all; Shift adds |
| Send | right click: there, and stop to fight whoever they meet. Hold and drag: draw the front they shall stand in |
| Run | R, then click: there without stopping, in a column |
| Attack | right click on one of the others |
| Guns | F, then click: they fire at that place while somebody of ours sees it |
| Hold, stop | H: to the last man. X |
| One after another | hold Shift while sending |
| Where they call | the space bar looks there |
| Look | W A S D or the screen's edge, the wheel, and a press on the small map |

The ring at the mouse is red, with the reason, where a click would do nothing.

## What decides a fight

- **Fire kills, and it keeps heads down.** A squad that is pinned hardly fires back and hardly moves. Once the
  foe is pinned, squads that fight their way forward go in.
- **From where.** From the side it hits 1.7 times as often, from behind 2.2 times, a column 1.6 times. So one squad
  before them and one at their side do more than two in a row.
- **Ground and time.** A wood hides men beyond 65 studs and halves what hits them; cars can't go in. Men who have
  stood for 15 seconds have dug in.
- **Cars** beat men in the open. Within 50 studs riflemen's grenades break them.
- **The field guns** fire only where they are told to, less than half the map far. The first shells fall wide and
  warn. A gun carries 8, and gets more near the stores, at the base or the crossroads. Who fires is seen by all.
- **A squad that is pinned with 4 of 10 men left** runs home, unless it was told to hold.

## What one hears

The ears are halfway between the camera and the ground, so a fight one goes near to gets loud, and from high up it is
far off (`noises.rivet`). Hundreds of shots a second are seen and some ten heard, the nearest first, fewer from high up;
theirs are deeper than ours. Squads in trouble out of sight call over the radio, and it says who holds what
(`radio.rivet`).

## What decides the war

| Place | What it is good for |
|---|---|
| The lookout, in the north | sees far over the middle, so that the guns can fire there |
| The crossroads | squads get new men there, and guns shells |
| The ore field, in the south | its ore makes cars |

Each also brings as many new men as the base does by itself. A side holds a place as long as somebody of it stays
there. To a side that lost all three nobody comes. A base falls once the others outnumber it there three to one for 35
seconds, and in that time nobody new comes out of it.

New squads walk to the crossroads by themselves when it is ours. Men run where nobody fires at them.

`courses.rivet` plays whole wars between programs. On 24 December 2026, 18 wars of up to 12 minutes, both ways
round: the side with a plan won, or was far ahead, in all of them. Against one that sits at home it won 3 and was
ahead in 3, against one that sits at the crossroads it won 5 and was ahead in 1, and against one that sends everybody
at the other base again and again it won 6. The guns did 12 of 100 losses, and 34 in the war where they did most.

## How it works

**The server knows squads, and no men.** A squad has a middle, a front, a shape and the numbers of those who still
stand. Where man 7 stands follows from that (`spot` in squads.rivet), for the shells on the server and for each
screen alike. A screen lets every man walk to his spot at a man's pace, round the rocks.
Men and vehicles are shapes of `art/army.glb`, which `python3 art/make/army.py` writes.

**A column, then a line.** On the way a squad is two files along the way it came. When it gets hot it spreads out
beside each other, 11 studs apart, its front to the foe. Lines that would stand in each other move apart along
their fronts, so a fight gets wide and not thick.

**It says why.** A sign over a squad says when it is flanked, pinned, dug in or on the run, theirs too. When one of
ours gets into trouble out of sight it calls, and the space bar looks there.

**At once.** A client starts the squads it sends at the click, by its own map, and slides them over to where
the server says a third of a second later.

**Few bytes.** A client moves each squad straight on at the pace it was last told, and the server does the
same sum: it speaks only of those who are no longer there, or who changed. A side is never told of a squad it
doesn't see.

**Machines that sleep.** Mines dig ore, smelters make plates, a press makes shells and a garage cars, all on
belts. A machine sleeps until the step in which it has something to do, and a belt is only a list of when each
thing was put on it, on the server and on the clients. So what stands still costs nothing, and says why it does.

**The other side's plan** (foe.rivet). It wants the place where it sees the fewest of ours. It gathers before it, some
keep the heads down there, the rest go round and come from the side, and then all go in. Two squads stay. When
many come at its base it calls everybody home, and once they are beaten it strikes at the crossroads.

| File | What it holds |
|---|---|
| [ground.rivet](ground.rivet) | The squares of the map: open, closed, and wood. The ways over them are [rivet.ways](../../framework/ways.rivet)' |
| [map.rivet](map.rivet), [scene.rivet](scene.rivet) | The one map as a table, and its parts |
| [sides.rivet](sides.rivet) | The two sides, and what each has one of |
| [squads.rivet](squads.rivet) | A squad, its kinds, its two shapes, and what it can be told |
| [march.rivet](march.rivet) | How squads walk, turn and keep clear of each other |
| [orders.rivet](orders.rivet) | What an order does, the front they stand in, and what comes after it |
| [sight.rivet](sight.rivet), [fight.rivet](fight.rivet) | What a side sees, who fires at whom, and what it does |
| [places.rivet](places.rivet), [camp.rivet](camp.rivet) | The three places, new men and cars, and when a base falls |
| [factory.rivet](factory.rivet), [plant.rivet](plant.rivet) | Machines and belts, and where each side's stand |
| [guns.rivet](guns.rivet) | The field guns, and what a shell does |
| [battle.rivet](battle.rivet) | A step of all of it, with the tests of fights |
| [play.rivet](play.rivet), [foe.rivet](foe.rivet) | The game on the server, and the side nobody commands |
| [wire.rivet](wire.rivet), [news.rivet](news.rivet) | What a client is told of squads, and of the war |
| [shown.rivet](shown.rivet), [fog.rivet](fog.rivet), [view.rivet](view.rivet), [look.rivet](look.rivet) | What a player sees of the squads and the ground |
| [panel.rivet](panel.rivet) | A sign over each squad, the small map, and how the war stands |
| [shots.rivet](shots.rivet) | Flashes, streaks and dust |
| [marks.rivet](marks.rivet) | The places and bases on the ground, what each is good for, and how far somebody is with taking it |
| [calls.rivet](calls.rivet) | Squads that call from where the player isn't looking |
| [plant_shown.rivet](plant_shown.rivet) | What a player sees of the belts, and the shells in the air |
| [controls.rivet](controls.rivet) | Picking, sending, and drawing a front |
| [settings.rivet](settings.rivet) | What each player sets for themselves, with O: how the view moves, keys, sound, picture. Alone, the battle waits meanwhile |
| [taught.rivet](taught.rivet) | What the depot teaches, a key and a few words once: to pick, to send, to draw a front, to have the guns fire |
| [here.rivet](here.rivet) | In Studio, U keeps the last 15 seconds of the screen: the eye, the keys, the sounds and the words. `python3 tools/here.py <Studio's log>` writes them down |
| [courses.rivet](courses.rivet), [played.rivet](played.rivet), [measure.rivet](measure.rivet), [meter.rivet](meter.rivet) | The wars between programs, the tests of the game as a player has it, and what it costs |

## What it costs

On a real Roblox server (24 December 2026, `rivet test --roblox`), with all 64 squads in one fight and nobody
falling: a step takes 0.53 ms, and under 0.7 ms in 95 of 100, ten times a second. With each man by himself, 1,200 of
them, it was 8.9 ms. In a war of ten minutes 95 of 100 steps take under 0.3 ms, the slowest 6.3 ms. A player hears
about 2 KB a second.
