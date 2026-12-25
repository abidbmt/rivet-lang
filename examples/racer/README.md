# The racer

A racing simulator with jet cars that slide. The steering turns the body, and four wheels hold the slide, so a bend is taken nose in. Nothing guides the car: whoever steers wrong falls off the road.

One player drives against the clock on a lap of 6 km round a bay in the evening. C puts computer drivers on the road, up to seven.

A car isn't on Roblox's physics. One step moves it, 60 times a second, on the server and at once on the driver's own machine. The gears, the clutch and the motor are [rivet.driveline](../../docs/guides/cars.md)'s.

**The keys:** W and S drive and brake, A and D turn the nose in, SPACE with them turns it in further, SHIFT is the jet. On a controller the left stick steers and R2 and L2 drive and brake, as far as they are pressed. H shows them all.

**The screen** leads somebody new round the bends: which keys, whether to hold or tap them, when to let go of them again, and when to brake. It stops once they have gone round fourteen, and starts again when they fall. N hides it. A test drives a whole lap by it, up to a quarter of a second late.

**A key** turns the wheel all the way round at any speed: the owner drove that and one that turns it less far the faster the car goes, and wants the first. M goes on to the second, 38% at 400 studs a second, where SPACE still turns it all the way, and then to the mouse as the wheel.

| File | What it holds |
|---|---|
| [sim.rivet](sim.rivet) | One step of a car: the steering's computer, the springs, the tyres, the jet and the air |
| [numbers.rivet](numbers.rivet), [tune.rivet](tune.rivet) | Every number that tunes the car, and what makes one car another than the next |
| [car.rivet](car.rivet), [engine.rivet](engine.rivet) | What a car is, what a driver holds, and its motor and gears |
| [finger.rivet](finger.rivet), [keys.rivet](keys.rivet) | How far a key turns the wheel, and every key and button |
| [settings.rivet](settings.rivet) | What each player sets for themselves, with O: steering, keys, sound, picture. Alone, the race waits meanwhile |
| [track.rivet](track.rivet), [course.rivet](course.rivet) | What a road is and what a wheel asks of it; the lap, which a program wrote from its line |
| [rules.rivet](rules.rivet), [race.rivet](race.rivet) | When a car is lost and put back; the start, the laps and the places |
| [world.rivet](world.rivet), [touch.rivet](touch.rivet) | One step of all cars, and of two that touch |
| [net.rivet](net.rivet), [bytes.rivet](bytes.rivet), [ease.rivet](ease.rivet) | The server and each player's machine, what they send, and how a car that was drawn wrong comes over |
| [driver.rivet](driver.rivet), [fighter.rivet](fighter.rivet), [rival.rivet](rival.rivet) | A program that reads the road and drives, one that leans on the others, and how good it is |
| [main.rivet](main.rivet), [screen.rivet](screen.rivet), [hints.rivet](hints.rivet), [eye.rivet](eye.rivet) | The game itself, what the screen says, what it tells a newcomer, and the camera |
| [look.rivet](look.rivet), [arrows.rivet](arrows.rivet), [strips.rivet](strips.rivet) | A car on the screen, the forces on it as arrows, and the strips that push |
| [stretch.rivet](stretch.rivet), [road.rivet](road.rivet), [coast.rivet](coast.rivet), [build.rivet](build.rivet) | The road cut into faces, the road, its bay, and all of it put into the world |
| [shape.rivet](shape.rivet), [draw.rivet](draw.rivet) | Shapes made of numbers, and those put on Roblox |
| [hear.rivet](hear.rivet), [voice.rivet](voice.rivet), [sounds.rivet](sounds.rivet) | What the driver hears, how the motor and the jet sound, and the recordings |
| [music.rivet](music.rivet), [music/](music/README.md) | The music, fuller with speed, and higher and faster when a lap counts; whose it is and how it was put together |
| [here.rivet](here.rivet) | In Studio, U keeps the last 15 seconds of the screen: the eye, the keys, the sounds and the words. `python3 tools/here.py <Studio's log>` writes them down |
| [log.rivet](log.rivet), [meter.rivet](meter.rivet), [rig.rivet](rig.rivet), [record.rivet](record.rivet) | The measured version: what each screen drew against what was true |
| [drawn.rivet](drawn.rivet) | The test that the drawn road is the driven one |
| [proof.rivet](proof.rivet) | The tests: a program drives the lap, the gas and one key hold a fast bend, the server hears the hands, seven computer drivers stay on the road |
| [art/](art/car2.py) | The car's shape and the evening sky, and the scripts that make them, [car2.py](art/car2.py) and [dusk.py](art/dusk.py) |

## What has to hold

| What | Asked by |
|---|---|
| Every car is somewhere a car can be: on the road or falling, no faster than a car goes, never in another one, never under the road | [holds.rivet](holds.rivet), all the time |
| A little of the gas or the wheel does a little, and more of it more | holds.rivet |
| The road one sees is the one the wheels roll on, from edge to edge, and nothing one sees stands in a car's way | [drawn.rivet](drawn.rivet), every face |
| The tyres one sees roll on that road, not in it or over it | [main.rivet](main.rivet), its last test |
| A newcomer who does what the screen says gets round, and the computer drivers too | [proof.rivet](proof.rivet) |
| Whoever joins gets a car or the next free one, and nobody gets ahead by being put back | main.rivet, proof.rivet |

Broken on purpose, each is found: a gas pedal that is all or nothing, the drawn road 0.3 studs lower, the wheels 0.2 higher.

**To publish it,** its game needs "Allow Mesh / Image APIs" on (Experience Settings, Security), since each player's machine makes the road itself. Studio needs nothing.
