# The F-16

One F-16 that flies by published figures, and a grey one to hunt. The goal is an aircraft as real as DCS's that one can fly on the first day: a turn costs speed, height is money, and how hard it pulls is in the hand. It flies over a morning sea with nine islands.

The aircraft is a thing of [rivet.act](../../framework/act.md): one step flies it, 60 times a second, on the server and at once on the pilot's own machine. After each step every number is rounded as it is sent, so both go on from the very same ones.

| File | What it holds |
|---|---|
| [flight.rivet](flight.rivet) | One step in the air: the forces, the turning, and the control computer |
| [tunnel.rivet](tunnel.rivet) | What the wind tunnel measured, as tables |
| [engine.rivet](engine.rivet) | The engine: its push by height and speed, and how long it takes to follow the throttle |
| [units.rivet](units.rivet) | Feet, knots and studs, and how thick the air is |
| [plane.rivet](plane.rivet) | An aircraft as a thing of `rivet.act`, and where one starts |
| [pilot.rivet](pilot.rivet) | The helper that flies to where the mouse points, and the pilot of the grey aircraft |
| [air.rivet](air.rivet) | The air, which is never quite still |
| [ground.rivet](ground.rivet) | What pulls the aircraft up before it would hit the sea or a hill |
| [wheels.rivet](wheels.rivet) | The wheels: springs, tyres, brakes, and what breaks the aircraft |
| [legs.rivet](legs.rivet) | The wheels as one sees them, plain until the jet's model has its own |
| [landing.rivet](landing.rivet) | Tests that take off, glide and land |
| [gun.rivet](gun.rivet) | The gun: how a round flies, whom it meets, and where to point for that |
| [missile.rivet](missile.rivet) | The missile that follows heat: its motor, how it turns, its fuse |
| [heat.rivet](heat.rivet) | How hot an aircraft is from each side, and what a missile's eye sees |
| [flares.rivet](flares.rivet) | Flares: how they fall, and how long they burn |
| [arsenal.rivet](arsenal.rivet) | The missiles in the air, which the server flies, and who sees one come |
| [seeker.rivet](seeker.rivet) | The eye of the next missile, while it still hangs at the wing |
| [shoots.rivet](shoots.rivet) | One's own missiles, from the tone in the ear until they leave |
| [plumes.rivet](plumes.rivet) | Missiles and flares as one sees them: fire, light and smoke |
| [blast.rivet](blast.rivet) | What one sees when an aircraft is hit: flash, burning fuel, torn smoke, pieces |
| [smoke.rivet](smoke.rivet) | Smoke behind what flies fast: puffs so close together that they show as one |
| [tracers.rivet](tracers.rivet) | The rounds as one sees them, the flash, and the smoke of who was hit |
| [sense.rivet](sense.rivet) | What the pilot feels: the trembling wing, a long pull, another's wake |
| [hints.rivet](hints.rivet) | What a newcomer is told, one line at a time, when it is of use |
| [chase.rivet](chase.rivet) | Another's aircraft, flown on to this moment |
| [main.rivet](main.rivet) | The camera, and each frame. In Studio, U keeps the last 15 seconds and the next 2 for [here.py](../../tools/here.py) |
| [keys.rivet](keys.rivet), [settings.rivet](settings.rivet) | Every key, and what each player sets for themselves, with O: the mouse, keys, sound, picture. Alone, the flight waits meanwhile |
| [sticks.rivet](sticks.rivet) | A controller's two sticks, by how far they are pushed |
| [dials.rivet](dials.rivet) | The green lines and numbers on the glass, and the frames round the others |
| [jet.rivet](jet.rivet) | How an F-16 looks from outside: its moving parts, its burner, and the mist of a hard turn |
| [mist.rivet](mist.rivet) | How wet the air is, and when a turn makes a cloud of it |
| [art/](art/jet.py) | Shape and paint of the F-16, its cockpit, the islands, the clouds and the sea, made by scripts |
| [cockpit.rivet](cockpit.rivet) | What the pilot has around: panel, seat, stick and throttle |
| [glass.rivet](glass.rivet) | The numbers and lines on the glass in front, which lie on the world |
| [screens.rivet](screens.rivet) | The two screens on the panel, and the lamps over them |
| [pen.rivet](pen.rivet) | Lines and words of light on a flat part, which the glass and the screens draw with |
| [world.rivet](world.rivet) | The sea, nine islands with trees and houses, the light and the haze, kept near the player |
| [clouds.rivet](clouds.rivet) | Clouds one flies round, under and into, and their shadows on the sea |
| [heaps.rivet](heaps.rivet) | The balls that fill each cloud, by which the game knows how deep in it the eye is, written by art/clouds.py |
| [glint.rivet](glint.rivet) | The waves, and the sun's road on them, worked out for each piece of water from the sun and the eye |
| [field.rivet](field.rivet) | The airfield on the island Haven |
| [hills.rivet](hills.rivet) | How high the ground stands at a place, for landing and crashing, read from [heights.rivet](heights.rivet), which art/land.py writes |
| [stands.rivet](stands.rivet) | The trees, houses, sheds and the tower that one can fly into, read from [grows.rivet](grows.rivet), which art/stands.py writes from the drawn shapes. Run it after art/land.py |
| [voice.rivet](voice.rivet) | What the aircraft sounds like at a moment, in the seat and from outside: only numbers |
| [hear.rivet](hear.rivet) | Plays that round the pilot's head, and the others from where they are heard |
| [sounds.rivet](sounds.rivet) | The recordings, and where in their file each is |
| [envelope.rivet](envelope.rivet) | The model against published figures |
| [holds.rivet](holds.rivet) | Each lever moved by nothing, half and full |

Move the mouse, and the aircraft flies to the white circle: the farther it is from the nose, the harder it pulls, and at 6 degrees that is nearly all it has. It lets go as firmly, and stops there. To the side a little only leans it: 4 degrees give some 30 of bank. While the circle stays near the nose the wings roll softly, so a hand that goes to and fro doesn't throw them about; one that stays far off gets all of the roll. The picture goes where the mouse does, from behind the aircraft or, with F, from the seat. The keys are those of a War Thunder player, and go before the mouse, each for its own axis: with W or S held the wings stay, and with A or D the pull still goes to the circle, up to 5 g each time it comes upright. The circle stays where the mouse put it, and once the key is let go the aircraft flies back to it.

| Key | What it does | With a controller |
|---|---|---|
| W, S | Push, pull | left stick |
| A, D | Roll | left stick |
| Q, E | Rudder | right stick sideways |
| Left Shift, Left Ctrl, or the mouse wheel | More power and less; the burner from 77%. In Studio Z is less, where Ctrl with W or S is a command | right stick up, down |
| C, held | Look around; the aircraft flies on to the circle | left stick pressed, then the right one |
| R | Lock who is nearest to the middle of the picture, or let go. Without a lock the nearest is the target | right stick pressed |
| V | The next target | A |
| X | Look at the target: pressed it stays, held it lasts so long | X |
| H | Air brake: pressed it stays out, held it lasts so long | LT |
| B | Wheel brakes | LT |
| G | Wheels in and out | B |
| F | View from the seat or from outside. The flaps, F's job there, move by themselves | Y |
| Left and right mouse button | Shoot, nearer | RT, LB |
| Space | A missile, once its tone sings | RB |
| 1, held | Flares, four a second | Select |

Ours: N makes the mouse the stick itself, where back pulls and stays pulled and sideways rolls and springs back. J starts anew behind the grey one, L before the runway, T beside another player, P switches the ground guard off and on, which is kept, and K shows all keys. Roblox's shift lock is off, since Shift is the throttle.

With a controller the left stick is the aircraft's own: at 450 knots half of it pulls some 3 g within two seconds and all of it over 7, and rolling goes the same way. The right stick is the throttle up and down, faster the farther it is pushed, and the rudder sideways. RT shoots, LT brakes, LB brings nearer, B is the wheels.

The grey one flies wide turns before somebody new until they steer. Then it turns, and comes back when it gets too far from everybody. The first two also wait for who hunts them, some 450 m ahead. Within 1,500 m of it a ring shows where to point the nose, and is red when the gun would hit. Nothing helps to hold the nose on it, for no way of steering. From outside, the picture goes where the mouse does with a level horizon, and the aircraft flies after it: over the top it rolls back gently; with N it turns with the aircraft. Each time the grey one was brought down, the next turns harder and changes its mind sooner.

K shows every key. Until then one line at a time says what is of use just now, and never again once it was done.

## What it tells the pilot

| What | When | From |
|---|---|---|
| The aircraft trembles | from 6° between wing and air, plain at 15°, and more to 36° | NASA TP-1538, figure 67 |
| The sight goes, the rim first | over 5 g: black after 43 s at 7 g, 20 s at 8 g, 10 s at 9 g | NASA TP-1538, appendix C |
| The pilot eases off by themselves, to 5 g | when the rim is a third dark, for who flies to the circle or by the keys; who holds the stick itself, by N or a gamepad, is only warned | ours |
| The aircraft pulls up by itself, wings level and 5 g or more | at the last moment that is enough, so 26 to 63 m over the sea, and it gives back at once; also when the pilot has fainted; never with P | the F-16's Auto GCAS: [DTIC ADA618503](https://apps.dtic.mil/sti/tr/pdf/ADA618503.pdf), and [it may not disturb](https://www.airandspaceforces.com/article/the-science-of-avoidance/): it acts with 0.25 to 0.8 s left. Ours knows the sea and the islands' hills, but no tree or house. Who flies lower than 26 m over land by their own hand may (that number is ours). A circle that stays under the sea or the ground takes the aircraft down evenly to some 8 m, wings up, and it skims there: near the ground the mouse never rolls it over to pull down |
| Wheels 7 ft 9 in and 13 ft 2 in apart, out below 300 knots, the nose wheel turns 32° | the same | [T.O. 1F-16A-1](https://archive.org/details/f-16ab-flight-manual), 1-2, 1-46, 2-14 |
| The last mile: 13° to the air at 125 knots, and 4 more for each 1,000 lb of fuel | 12.0° to 12.7° | T.O. 1F-16A-1, figure 2-3 |
| It comes in 8 knots faster, at 11°, to see the runway over the nose, and touches at 13° | 10.7° to 11.1°, down at 13° | T.O. 1F-16A-1, "Landing configuration" |
| Without its engine: 7 miles for 5,000 ft, and 30% less with the wheels, best at 170 knots, so 6 m for each metre down | 6.1 m | T.O. 1F-16A-1, figure 3-10 |
| The pilot faints | 15% longer than that | [FAA AC 91-61](https://www.faa.gov/documentLibrary/media/Advisory_Circular/AC%2091-61.pdf): 4.7 g for the sight, 5.4 for the mind |
| The air moves | always a little, and on a tenth of the way ten times as much | [NASA TM-4511](https://ntrs.nasa.gov/citations/19940010351), table 2-79b, light and moderate |
| Another's wake shakes | within some 10 m of where it flew in the last 20 s | a pair of rolls as in [NASA 20140003974](https://ntrs.nasa.gov/citations/20140003974) |

Ours, from no source: one wakes after 5 seconds, where the centrifuge took 15, the sight comes back in 8, and how far the picture shakes for each g (a row in the settings makes it more or less, and from outside it is 0.4 of that). The wake shakes the head but doesn't roll the aircraft yet.

## The gun

An M61: 6,000 rounds a minute, 511 of them, by [General Dynamics' sheet for the F-16](https://www.gd-ots.com/wp-content/uploads/2017/11/F-16.pdf), and 1,050 m/s with the [PGU-28](https://en.wikipedia.org/wiki/M61_Vulcan). A round falls, slows in the air and carries the speed of its aircraft. Only the server says whom one met: where both were at that step. An empty gun is full again after 6 seconds, until there is a runway to land on for more.

Above 800 knots the engine breaks, at sea level from Mach 1.21 on. The flight manual allows no more (page 1-108), and this first engine doesn't hold its own pressure back above it. How fast it breaks, ten seconds at 50 knots too many, is ours.

A hit counts for the part it meets: rounds beside the body hurt that wing, rounds from behind the engine, and all others the tank. A wing without its outer half carries 0.15 less of all the lift and rolls the aircraft to that side, the more the harder it pulls; both follow from the wing's shape. A hit engine gives down to a fifth of its push, and a holed tank loses up to 6 kg a second; these two are guesses. The panel names what is hit, and the crew at the runway mends it. With one wing half gone the mouse still flies it, but a turn of 60° takes 5 seconds and not 4.

Ours, from no source: how fast a round slows, how far they scatter, that a round counts within 4 m of the aircraft's middle line, and that 25 bring it down. With the ring red that takes a second at 600 m.

## The missile

Two AIM-9L, one at each wing tip. The missile's eye sees 3.5° at once. It looks along the nose, or at the target that R locked. It growls while something warm is near, and sings once it holds that: then a green diamond lies on it, and Space lets the missile go. It flies by itself from there. Two new ones hang there after 45 seconds, or at once on the runway.

The server flies it, and says whom it hit. Every screen draws it on from the newest word, as it does another's aircraft.

| What | Ours | Published |
|---|---|---|
| Weight, push, for how long | 185 lb, 2,880 lb, 5 s | the same: the US Navy's [Intercept Procedures Textbook](https://navyflightmanuals.tpub.com/P-825/Fuse-105.htm), page 98 |
| How much faster than who shot it | Mach 2.1 low down, 2.9 at 10 km | "Mach 2.0": the same page |
| Its eye: how wide, how fast, how far aside | 3.5°, 24° a second, 40° | the same page |
| Hardest turn; the fuse is ready after | 45 g; 1,000 ft | the same page |
| Its drag, and what a turn costs it | by speed and lift | [NASA TP-1316](https://ntrs.nasa.gov/citations/19780024124), figures 3 and 4, for the same shape with a sharp nose; half as much again for the round glass is ours |
| Hits at who flies straight | 30 of 30 within its reach | 21 of 24 in the Falklands ([Wikipedia](https://en.wikipedia.org/wiki/AIM-9_Sidewinder)) |
| Hits at who throws flares | 0 of 30 when they come three a second in time | 11 of 48 in 1991, by a later one that knows flares ([from RAND's count](https://navy-matters.blogspot.com/2014/01/rand-air-combat-report.html)) |

From behind it reaches some 5 km at 1,500 m high, and 9 km at 9,000. From the side it needs more than 600 m, since nearer the target crosses faster than its eye turns.

**How one gets away.** What it follows is heat: from behind it sees the engine's mouth from 11 km, from before only 3 to 4, and with the burner lit from far more. So: the burner off, turn across its way, and flares, which are as hot as a jet with its burner for 4 seconds ([US patent 5,561,260](https://patents.google.com/patent/US5561260A), its own test). The grey one does so three quarters of a second after it sees one come. It doesn't see what comes from below, and the first one doesn't see what comes from right behind either. Each time it was brought down, the next one looks over its shoulder for longer: one second in eight, at most four. You get no warning either, so look back.

Ours, from no source: how faint a heat it still sees, how fast its fins take hold, that it bursts within 9 m, how much that hurts, the 30 flares, and how soon there are new ones.

## What the pilot hears

- **The engine** goes up and down with its real power, seconds after the throttle. The burner lights with a blow, from power 50 on.
- **An engine that is hit,** or flown too fast, rattles, its pitch sways and it pushes less. From a third broken on it bangs too, the more often the more power one asks of it.
- **The air** by its force on the aircraft: loud when fast and low, nearly gone high up. Bright and near from outside. Under the canopy and the helmet it is a dull rush, an octave deeper and a quarter as loud, below the engine, and it still grows with the speed. How much of it is left there is ours: a real cockpit is louder.
- **The wing:** a rush that grows with the angle, then a tremble, then a tearing when it lets go. Ease the pull when it trembles.
- **The breath** above 4 g: held for three seconds, changed in half a second, and a pant after it.
- **The tyres** squeal and thump when they touch, the harder the faster it came down, and rumble with the speed until it stands.
- **Warnings:** a steady horn for too slow, a rising whoop for too low, a voice that says "pull up" while the aircraft does so by itself, two beeps for little fuel.
- **The gun** buzzes for as long as it fires, 100 rounds a second. One's own hits tick, a round that strikes one's own aircraft knocks, and one that is lost goes off as far away as it is.
- **The missile's eye** growls when something warm is near it, and sings when it holds that. The motor of one that leaves roars for its five seconds, and a flare pops.
- **From outside** the breath is gone, and the air, the wing, the gun, the tyres and a broken engine stay.
- **Another's jet** comes nearly silent and roars once it has gone by. One faster than sound comes with a bang.

## What has to hold

| What | Asked by |
|---|---|
| Each lever does something at every speed, and more of it does more: throttle, air brake, pull, push, roll, rudder, wheels; and more fuel weighs more | [holds.rivet](holds.rivet) |
| It pulls and rolls at once, and neither takes the other away | holds.rivet |
| How much each does is what is published | [envelope.rivet](envelope.rivet) |
| Land one sees is land one can hit | [tools/drawn.py](../../tools/drawn.py), at ten thousand places; art/land.py writes the heights from the drawn shape |
| It never flies into the sea or a hill by itself | [ground.rivet](ground.rivet) |
| Nobody is under the ground, jumps, bears ten g, or has less than nothing in a tank | [main.rivet](main.rivet), all the time |
| Who joins starts level, high and near a friend | [main.rivet](main.rivet) |
| The wheels one sees stand on the runway | main.rivet |
| Two players see one missile in one place, and a hit is the server's word | main.rivet, also with 100 ms and 2% lost |

What one sees is what one hits: trees (their outermost twigs give way), houses, the airfield's sheds and its tower, and another aircraft within 7 m of one's middle, which brings both down.

## On a phone

It can't be flown there yet. Its touch buttons are shown, but the throttle has none, and neither the circle nor the stick follows a finger. `rivet.thumb` for `Keys.stick` isn't enough: the game takes a phone for a mouse (`by_mouse`), so a thumb counts as whole keys, and without a throttle it never leaves the runway. It needs a lever for the throttle, a thumb for the stick by how far it is pushed, and words of its own in the hints.

## Whose numbers

| What | Ours | Published |
|---|---|---|
| Top speed at 40,000 ft | Mach 2.06 | [2.05](https://www.f-16.net/) |
| Top speed at sea level | Mach 1.39 for some seconds, then the engine breaks | 800 knots, Mach 1.2, is the most the manual allows |
| Best climb at sea level | 56,000 ft/min | 50,000 to 62,000 |
| The turn it can keep at 15,000 ft | 14.3 to 14.8°/s | [about 14](https://www.f-16.net/forum/viewtopic.php?p=295883) |
| The hardest turn at 15,000 ft | 17 to 20°/s | 18 to 20 |
| How far it glides without its engine, at 200, 250 and 300 knots from 20,000 and 40,000 ft | 55, 50 and 39 miles from the higher | 56, 52 and 42, figure A6-3 of the flight manual; all six within 7% |
| The same with the engine idle, 24,000 lb at 200 knots from 30,000 ft | 67 miles | 69, figure A6-1 |
| To 30,000 ft without the burner, 20,000 lb | 2.1 min over 18 miles | 2.3 over 23, figure A3-4 |
| The hardest pull at 5,000 ft, 25,000 lb, at 150, 200, 250, 300, 350, 400 and 450 knots | 1.5, 2.6, 4.0, 5.5, 7.2, 8.3 and 8.9 g | 1.4, 2.5, 3.8, 5.1, 6.6, 8.0 and 8.9, figure A1-9 |
| Level at 1,000 ft, no power, 450 to 250 knots | 77 s, and 27 s with the air brake out | no chart; from the drag above and below |
| Full roll at the angle limit, to 90° and 180° | 2.6 and 3.9 s | 2.6 and 3.8, NASA's table V |
| Fuel in level flight, 20,000 lb, at 29 speeds from 210 to 600 knots, at sea level, 16,000, 30,000 and 35,000 ft | 1,680 to 8,950 lb an hour | all within 11%, figure A4-6 |
| The same, heavy and slow, 24,000 to 36,000 lb | 2,256 to 5,323 lb an hour | all 12 within 7%, figure A4-6 |
| Deep stall | 56 to 60° | [about 60°](https://ntrs.nasa.gov/citations/19800005879) |

- **NASA TP-1538**, Nguyen and others, 1979, [ntrs.nasa.gov](https://ntrs.nasa.gov/citations/19800005879), a work of the US government: the forces (table III), the push (table VI), mass and inertia (table I), the control computer (figures 62 to 65) and the engine's lag (figure 66). Typed in from the scan.
- **The flight manual, T.O. 1F-16A-1**, [archive.org](https://archive.org/details/f-16ab-flight-manual), appendix parts 3, 4 and 6: the charts of glide, descent, cruise and climb. The air brake's drag, 0.05, is worked out from them. At 300 knots with the brake open it comes down from 10,000 ft in 18 miles (figure A6-2) on 4,500 lb of fuel an hour. Level flight takes 2,850 at that speed, and each 50 of drag index 260 more (figure A4-6), so the engine pushes some 2,400 lb more than level flight needs, and the brake holds that and the 2,200 lb of going downhill. From 20,000 to 10,000 ft the same sum gives 0.049. We may be off by a tenth.
- **The angle of the wing:** the flight manual's charts (figures A1-8 and A1-9) need some 1.4 degrees more for the same lift than NASA's model, so its tables are read that much lower. The nose stands higher in slow flight, and the hardest pull is less than the tables alone give. It is still up to a tenth more than the real one's at 300 and 350 knots.
- **Drag from the fuel it burns:** level flight pushes as much as it drags, so figure A4-6 says both. NASA's model drags what the real one does up to 12 degrees, within 3%. Steeper it dragged up to 30% too little, and near the speed of sound 20%; both are mended from the same figure. How much fuel each pound of push takes is worked out from it too: 0.59 pounds an hour, and more the faster it flies. With the burner it is still a rounded handbook value.
- **NASA's own columns for the brake** are used only above 15 to 25° between wing and air, where its report opened it to leave a deep stall. Flatter, they give it 0.39 of lift: the aircraft flew nose down and slowed no more than without it.
- **Introduction to Aeronautics**, Brandt, Stiles, Bertin and Whitford, table 4.4: the drag from Mach 0.3 to 2, read through pages that quote it.
- **Ours, from no source:** how far the lift moves back above Mach 1, how the push grows there, the fuel the burner takes, and how much less the tail does above 43.4 kN/m², where NASA's figures stop. So the top speeds are a weak check.
- **Air close to the ground:** NASA measured it in 24 landings of an F-15 ([TM-4604](https://ntrs.nasa.gov/citations/19950005778), equations 10 to 12), whose wing is as slender as this one's. The last nine metres carry 0.05 to 0.14 of lift more, the more the slower it sinks, and push the nose down.
- **Left out of NASA's model:** what the tail does to roll and yaw, what flying sideways does to lift and drag, and most of what the leading flap does sideways. NASA's roll at the limit slips 25° sideways, this one 11°.

The published turns are pilots' readings of their own charts, on f-16.net's forum. No table comes from another simulator.

## Whose work is in it

The sounds are cut and layered from free recordings of the Sonniss GameAudioGDC bundles: [credits.toml](credits.toml) has their makers. The hiss of the air, the horn, the two other warnings and the missile's sounds are made by scripts. The words are said by a free voice of Piper's, which learned from recordings in the public domain.

The mist's picture is Roblox's own `smoke_main`. The aircraft and its cockpit are ours, measured from the three-view in NASA TP-1538 (figure 2); [credits.toml](credits.toml) has its line. It has no maker's emblem and no air force's. The islands are worked out from noise and running water, after no real place. Made again with Python, NumPy, SciPy, Pillow and Blender's `bpy`, then uploaded:

```sh
python3 examples/flight/art/jet.py examples/flight/art/jet.glb 4096
python3 examples/flight/art/missile_sound.py examples/flight/sounds
python3 examples/flight/art/cockpit.py examples/flight/art/cockpit.glb 2048
python3 examples/flight/art/land.py examples/flight/art
python3 examples/flight/art/clouds.py examples/flight/art
python3 examples/flight/art/sea.py examples/flight/art
rivet assets examples/flight 126266032320624
```
