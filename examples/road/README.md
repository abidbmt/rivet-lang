# The road

The third slice of the plan (step 6): an armoured car on a rutted road, in grey boxes until it is good to crew. Built in parts, each played before the next. Built so far: one drives.

The car is a thing of [rivet.act](../../framework/act.md). One step moves it, 60 times a second, on the server and at once on the driver's own machine. It isn't on Roblox's physics: the step works out the engine, the springs, the tyres and what the hull runs into.

The valley is 1,500 by 400 metres. From the camp in the west the road goes over a kerb, ruts, a ford, a hill of 14 degrees, mud, a sharp bend and the roughest stretch, to the farm in the east.

| File | What it holds |
|---|---|
| [ground.rivet](ground.rivet) | The valley: how high the ground is anywhere, what covers it, and the boxes that stand on it |
| [vehicle.rivet](vehicle.rivet), [heron.rivet](heron.rivet) | What makes a vehicle, and the armoured car as one table |
| [engine.rivet](engine.rivet) | The engine, the fluid flywheel and the gearbox |
| [wheels.rivet](wheels.rivet) | The springs and the tyres |
| [touch.rivet](touch.rivet) | What the hull runs into |
| [drive.rivet](drive.rivet) | One step of a car, from all of those |
| [things.rivet](things.rivet), [arena.rivet](arena.rivet) | What is told of a car, and the cars on the server and on each screen |
| [outline.rivet](outline.rivet), [shape.rivet](shape.rivet) | The corners of the armour, and the grey body cut from them |
| [world.rivet](world.rivet), [drawn.rivet](drawn.rivet) | The valley and the cars as grey boxes |
| [keys.rivet](keys.rivet), [view.rivet](view.rivet), [told.rivet](told.rivet) | The controls, what the driver sees, and the instruments |
| [pilot.rivet](pilot.rivet) | A program that drives along the road |
| [proof.rivet](proof.rivet) | The car against its figures |
| [rough.rivet](rough.rivet), [played.rivet](played.rivet), [measure.rivet](measure.rivet) | The car over a bad connection, at other frame rates, and at a player's own keys |

W and S are the pedal: against the way it rolls, it brakes. A and D steer, Space is the brake, the mouse looks round, V goes behind the car, and R puts it back on the road.

## Whose numbers

| What | Number | From |
|---|---|---|
| Weight, crew, length | 7.6 t, 3, 4 m | Daimler Armoured Car, [tank data](https://www.wwiitanks.co.uk/FORM-Tank_Data.php?I=376) |
| Engine, gears | 95 hp, 5 gears with a fluid flywheel | [Wikipedia](https://en.wikipedia.org/wiki/Daimler_armoured_car) |
| Fastest, steepest | 80 km/h, 1 in 2 | the same |
| A wheel's way up and down | 41 cm | Commercial Motor, 4 February 1944 |
| Grip and rolling | gravel 0.6 and 0.55, dry earth 0.68 and 0.65, wet earth 0.55 and 0.4 to 0.5 | [a table of the 1970s and 1980s](https://hpwizard.com/tire-friction-coefficient.html) |

Worked out from those: the gears' ratios, so that first climbs 1 in 2 and fifth reaches 80 km/h. Guessed: how hard the engine pulls below its best, how far the springs give, the brakes, and the grip of grass and mud. No test of the real car's braking was found, so the braking is held against its grip.

What the tests say: 82 km/h at most, 50 km/h after 23 seconds, 11.6 metres from side to side in its tightest circle, up 1 in 2 at 5 km/h, and less than a millimetre in a minute on 20 degrees. On a Roblox server a step of the car takes 28 microseconds of its 16,667.
