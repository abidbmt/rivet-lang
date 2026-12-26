# The road

The third slice of the plan (step 6): an armoured car on a rutted road, its vehicles in grey boxes until it is good to crew. Built in parts, each played before the next. Built so far: one drives, a gunner and a commander ride along, men stand in the bed of a truck, the gun fires two kinds of shell, and a car that programs crew fires back. After each hit both crews see it: through which plate, at what angle, and into what. Programs take the seats that no player has.

The farm in the east is cut off. The other side holds eight places along the road, each with one to three vehicles that come out when a car of ours is near. The players clear one after another, and a truck with supplies comes behind them. When it reaches the farm, the other side closes the road again with one more at each place, and the truck has to get back to the camp. Whoever loses a car gets the next one 60 metres before the last place that was taken.

The car is a thing of [rivet.act](../../framework/act.md), and so is each man. One step moves it, 60 times a second, on the server and at once on the driver's own machine. It isn't on Roblox's physics: the step is [rivet.car](../../docs/guides/cars.md)'s, which works out the engine, the springs, the tyres and what the hull runs into. The valley answers it what is under a wheel and what a hull is in. The turret points where its gunner looks, so it answers him at once whoever drives.

The valley is 1,500 by 400 metres. From the camp in the west the road goes over ruts, a ford, a hill of 14 degrees, mud, a sharp bend and the roughest stretch, to the farm in the east.

| File | What it holds |
|---|---|
| [ground.rivet](ground.rivet) | The valley: how high the ground is anywhere, what covers it, the boxes that stand on it, and what a car asks of it |
| [vehicle.rivet](vehicle.rivet), [heron.rivet](heron.rivet), [truck.rivet](truck.rivet) | What makes a vehicle; the armoured car and the truck, a table each |
| [fleet.rivet](fleet.rivet) | The list of them: a new vehicle is a table and a line here |
| [drive.rivet](drive.rivet) | One step of a car, by `rivet.car`, with what its shells have left it |
| [crew.rivet](crew.rivet) | One step of a man: on foot, standing in a vehicle, or at the turret's cranks and the trigger |
| [chance.rivet](chance.rivet) | A number spread as mistakes are |
| [shells.rivet](shells.rivet), [drag.rivet](drag.rivet), [rounds.rivet](rounds.rivet) | What makes a shell and how it flies; the two shells of the 2-pounder, a table each |
| [plate.rivet](plate.rivet), [hit.rivet](hit.rivet) | What happens at a plate, and on a shell's whole way through a vehicle |
| [story.rivet](story.rivet) | What the vehicle can still do, and the sentence that says what happened |
| [battle.rivet](battle.rivet), [rays.rivet](rays.rivet) | The shells in the air on the server, and what lies on a straight way |
| [picture.rivet](picture.rivet) | The picture of a hit: the vehicle in glass, the shell's way through it, and what it broke |
| [wear.rivet](wear.rivet), [wounds.rivet](wounds.rivet) | What goes on after a hit, second by second, in the machine and in a man |
| [harm.rivet](harm.rivet), [fumes.rivet](fumes.rivet), [ailing.rivet](ailing.rivet) | What every screen is told of it, the flames, steam and drops, and what the crew reads. The films of fire and smoke come from [art/fire/fire.py](art/fire/fire.py) |
| [deeds.rivet](deeds.rivet), [aid.rivet](aid.rivet), [mates.rivet](mates.rivet), [beside.rivet](beside.rivet) | What a crew can do about it with their hands, what programs do, and where one stands at the vehicle to do it |
| [umpire.rivet](umpire.rivet) | When a vehicle is lost, the wreck it leaves, and a new one for its crew |
| [miss.rivet](miss.rivet) | Why a shell missed |
| [pointing.rivet](pointing.rivet) | One of the crew shows the others a place |
| [things.rivet](things.rivet), [arena.rivet](arena.rivet) | What a car and a man are, and all of them on the server and on each screen |
| [seats.rivet](seats.rivet) | Who sits where: in, out, and from seat to seat |
| [outline.rivet](outline.rivet), [shape.rivet](shape.rivet) | The corners of the armour, and the plain body cut from them for the picture of a hit |
| [aboard.rivet](aboard.rivet) | A vehicle and its crew as this screen draws them |
| [country.rivet](country.rivet) | What makes this valley another than the next: its land, its road's line, its ford, where people settled. `home()` is the game's, `found(7)` another whole one |
| [fields.rivet](fields.rivet), [stands.rivet](stands.rivet) | Whose land is what, and what stands on it: the box that stops something, and the shape that shows it |
| [surface.rivet](surface.rivet) | The ground as one surface of triangles, from the numbers the wheels use |
| [beyond.rivet](beyond.rivet) | What goes on beyond the valley: its hills, and the power line over them |
| [kits/valley/](../../kits/valley) | The shapes, pictures and materials the valley is put together from, the hills round it, and a surface that a player's machine makes for itself. The first evening wears them too: `use valley_kit.shapes.{copies}` |
| [holds.rivet](holds.rivet) | What always holds on the road, asked while it is tested and played |
| [laid.rivet](laid.rivet) | The test that measures every piece of the ground before Roblox does |
| [sighted.rivet](sighted.rivet) | The test that no grass stands right before a gunner's sight |
| [world.rivet](world.rivet), [meadows.rivet](meadows.rivet), [grass.rivet](grass.rivet), [dust.rivet](dust.rivet) | The valley on a player's screen, the grass of all its fields, what grows close to the eye besides, and the dust behind a car |
| [drawn.rivet](drawn.rivet) | The vehicles and men where they are |
| [skin.rivet](skin.rivet), [inside.rivet](inside.rivet) | The finished models, made from the same armour, with a test that holds them against it; and what a driver has round him: the flap, the wheel in his hands, five dials |
| [wreck.rivet](wreck.rivet) | Where the turret flies when the shells in a vehicle blow up, and how it lies across the hull |
| [look_out.rivet](look_out.rivet) | A test on real Roblox that looks out of every seat, and fails when a model stands before the eyes |
| [men.rivet](men.rivet), [crewman.rivet](crewman.rivet), [skeleton.rivet](skeleton.rivet) | The men on the screen: the farm's soldier in his side's uniform, and how he stands, looks out of a hatch, drives, works on a vehicle, and hangs when he was hit |
| [keys.rivet](keys.rivet), [view.rivet](view.rivet), [told.rivet](told.rivet) | The controls, what is seen from each seat, and the instruments |
| [settings.rivet](settings.rivet) | What each player sets for themselves, with O: looking, keys, sound, picture. Alone, the road waits meanwhile |
| [dashboard.rivet](dashboard.rivet), [lever.rivet](lever.rivet) | The driver's dials, with their lamp and what it means, and his hand on the gear lever |
| [taught.rivet](taught.rivet) | What the road teaches, a key and a few words once: to drive, to show the crew an enemy, the gun, its sight and its other shell |
| [shots.rivet](shots.rivet) | What is seen of a shot |
| [sounds.rivet](sounds.rivet), [voice.rivet](voice.rivet), [hear.rivet](hear.rivet) | Every sound and its place in the file; how loud each is at a moment, in numbers; and what plays them |
| [said.rivet](said.rivet) | What the crew says, and when |
| [pilot.rivet](pilot.rivet), [detour.rivet](detour.rivet), [fighter.rivet](fighter.rivet), [programs.rivet](programs.rivet) | A program that drives along the road, its way round what stands there, one that sees, aims and misses as a man does, and the vehicles they crew |
| [proof.rivet](proof.rivet), [shot.rivet](shot.rivet) | The car and the gun against their figures |
| [here.rivet](here.rivet) | In Studio, U keeps the last 15 seconds and the next 2: `python3 tools/here.py <Studio's log>` films them here and says what the rules knew |
| [rough.rivet](rough.rivet), [played.rivet](played.rivet), [walked.rivet](walked.rivet), [measure.rivet](measure.rivet) | The crew over a bad connection, at other frame rates, at their own keys, and getting in and out |
| [wrecked.rivet](wrecked.rivet) | Wrecks that shut the road, in a dozen places, and a program that has to get past them |
| [mended.rivet](mended.rivet), [tally.rivet](tally.rivet), [forty.rivet](forty.rivet) | A car that is hit, comes home and is mended; a thousand hits on each vehicle; what forty that leak and burn cost the server |
| [front.rivet](front.rivet) | What the game is about: the places on the road, who holds them, how far it is cleared, and the truck |
| [cleared.rivet](cleared.rivet) | The whole road cleared, and the way back |
| [friends.rivet](friends.rivet) | Programs in the seats that no player has |
| [seen.rivet](seen.rivet), [cover.rivet](cover.rivet), [others.rivet](others.rivet) | The ground one sees against the ground one drives on; what hides a car and what stops a shell; other valleys than the game's |
| [thumbs.rivet](thumbs.rivet), [thumbed.rivet](thumbed.rivet) | What a stick asks for by how far it is pushed, and a controller held halfway |
| [steady.rivet](steady.rivet) | The gun and the picture, while the car drives over the ruts |

A new player begins at the gun, with a truck of the other side 200 to 400 metres before them and a program at the wheel; whoever comes second gets the wheel. From the camp the road is straight for 110 metres. The line at the top says which place is next and how many hold it, and a mark in the picture where it is. E gets in and out, by the side of the seat, by the other, or behind where both are blocked; off a car that drives it hurts, and at 50 km/h it is a grave wound. 1, 2 and 3 are the seats: driver, gunner, commander. The mouse looks round, or turns the turret. The right mouse button looks through the sight, or the commander's glasses: held, or a tap for each of their two steps, and the wheel goes between them. V goes behind the car, and the gunner aims from there too, at the middle of the picture; the ring is where the gun points.

The driver: W and S are the pedal, and against the way it rolls, it brakes. A and D steer: half a second from the middle all the way, so that a tap is a small correction. Space is the brake, and R puts a car that stands still back on the road, after 3 seconds, so that it is no way to dodge a shell. On foot, the same keys walk.

On a controller the left stick steers and the triggers are the pedals, the right stick turns the turret, and each goes by how far it is pushed: half a push turns the wheels a quarter of the way ([thumbs.rivet](thumbs.rivet)). RB fires, LB puts the other shell in, and the right stick pressed looks through the sight.

The gears change by themselves. X and Z take the lever, up and down, and C lets go of it. By hand a low gear holds the car on the way down, and too high a one at a stand stalls the engine; W starts it again. Five dials say how fast, how many turns, how hot, and what oil and fuel are left. When the lamp is lit, a line says why. Three minutes at full power up 30 in 100 bring its water to 103 degrees, just under boiling, and the wind on the flat cools it again. With a hole in the radiator the lamp comes after 40 seconds at full power, and it seizes after two and a half minutes to six, as the hole is.

The gunner: what he aims at is a way in the valley, not in the car, so it stays when the driver turns. A gyroscope takes 95% of the car's rocking off the gun (`steadied` in the turret's table), and his picture stays level: at 38 km/h over the ruts the gun stays within a tenth of a degree. The faster the car, the more is left, so the best shot is still fired from a halt. A turret that was hit isn't steadied, and neither is one without a battery. The left button fires, and F puts the other shell in. The sight's lines say where a shell comes down at 400, 600, 800 and 1,000 metres. The solid shell goes through armour. The explosive one bursts on it, and is for trucks, wheels and men: with it in the gun and an armoured car in the sight, a line says so. The commander loads, so without him it takes 6 seconds instead of 2.7. Q shows the crew what is in the middle of the picture, and how far it is.

A program among them does what Q says: at an enemy's car, the driver stops and the gunner fires at it; at a place, the driver goes there along the road and waits there for half a minute. Left alone, they drive to the next place, and fight whom they meet. A program changes places with whoever wants its seat. When no player is in the car, it stays where it is. When a player gets out, it stops and waits for them, until somebody in it says with Q where to go.

A hit begins something. A holed radiator loses its water: the needle climbs, it boils, and minutes later the engine seizes, sooner with the pedal down. An engine that was hit has lost a cylinder or more, and shakes. Oil and fuel run out through a hole as large as what made it, and fuel may catch fire. A fire grows, takes the engine's power, burns the men and reaches the ammunition. Powder that burns can't be put out: a few seconds are left to jump. A tyre is flat before the wheel is gone, the turret's ring is stiff before it jams, and the sight's glass cracks before it is blind: cracked, it has only its first step. Without the battery nothing steadies the gun. The vehicle's table says where each part is, and one rule for each kind of part does the rest.

A man is hurt where he was hit: the head, the chest, the arms or the legs. Bad arms load and aim slowly, bad legs brake badly, and whoever bleeds has so many seconds. No clock heals him. A player whose man is down goes on as another of the crew, with 1, 2 or 3.

The crew's list at the left edge says what is wrong, the worst first, and one held key does something about it: H for what is most urgent, and G for something else. In a seat: the extinguisher, a bandage, a new glass for the sight. Beside the car: a hole plugged, water filled up, the spare wheel. At home, within 45 metres of where a new car of theirs would begin, which moves up with the front, everything can be mended and everybody seen to. Whoever does it does nothing else meanwhile. Programs do the same, the loader first, then the gunner, and the driver last. At home the driver helps the loader outside. They take the seat of one who is down, but from a truck's bed nobody walks round to the cab under fire: it stands until the shooting ends. They drive home with a car that leaks, and jump out of one that is about to blow.

A car is lost when its powder blows, when all of it burns, or when nobody in it can do anything more. It stays where it stopped, as a wreck, up to six of them. Its crew has a new one 8 seconds later, also those who jumped out. R leaves a car that doesn't drive, which is for its driver to say when that is a player.

Each player's machine makes the ground when the game starts, with Roblox's `EditableMesh`. Studio needs nothing for it. Before the game is published, turn on "Allow Mesh / Image APIs" for it, in the Creator Hub under Experience Settings, Security: without it there is no ground to see.

The valley lies in the country of the farm and the evening, late in a summer of today. One knows where one is by what stands there, from the camp to the farm: a barn full of bales at the first bend, a ruin at the second, the mill and the broken bridge at the ford, the white house, the chapel on the hill, the power line over the mud, the poplars along the ruts. What each thing stops:

| | A car | A shell | A look |
|---|---|---|---|
| A wall, a house, a trunk, the bank of a high hedge | yes | yes | yes |
| A hedge | slows it | no | yes, a hull; a gunner looks over a low one |
| A tent, a pole, crates, a round bale | yes | no | yes |

A ditch runs along the road, 30 to 45 centimetres deep.

To change a shape or a picture: `kits/valley/art/src/` holds the scripts, each says at its top how it runs, and they need `pip install bpy`. `rivet assets` uploads the files, and then `python3 ../../kits/valley/art/src/materials.py` writes the materials. The ground is our own surface and not Roblox's terrain: that has a corner each 1.12 metres, so it fills in the ruts (measured on Roblox: 7 centimetres too high in a rut against the road's middle).

## What has to hold

| What | Asked by |
|---|---|
| Every car is in the valley and over its ground, and nobody stands in a wall, in a car, on air or under the ground | [holds.rivet](holds.rivet), all the time |
| Everybody who sits has a seat of his own | holds.rivet, all the time |
| A little of the stick or a trigger does a little, and more of it more | [thumbed.rivet](thumbed.rivet), [thumbs.rivet](thumbs.rivet) |
| The car speeds up, climbs, stops and turns as its figures say, and the gun flies as its table says | [proof.rivet](proof.rivet), [shot.rivet](shot.rivet) |
| What is seen is what is hit, and the drawn ground is where the wheels roll | [skin.rivet](skin.rivet), [seen.rivet](seen.rivet) |
| What hides a car, and what stops a shell | [cover.rivet](cover.rivet) |
| What stops a car and a shell is where it is drawn, and what is drawn solid stops one | [tools/drawn.py](../../tools/drawn.py) on every triangle |
| The same way at every frame rate and any ping, and a shell hits what the gunner saw | [rough.rivet](rough.rivet), [shot.rivet](shot.rivet) |
| A man in the bed of a truck stands still, and one beside a car works at its part | [walked.rivet](walked.rivet), [beside.rivet](beside.rivet) |
| Whoever is down goes on as another | [mended.rivet](mended.rivet) |

## Whose work is in it

The valley's pictures are Poly Haven's, all CC0: [credits.toml](credits.toml) names each and its maker.

The sounds are cut and layered from free recordings, most of the engine from an armoured car of 1943, a petrol six on the road and out of gear. The crew's words are made by a program with voices of its own, and copy no real person. [credits.toml](credits.toml) names the makers.

## What is heard

Inside, the car: its engine under load and off the gas, the gear changes, the wheels' blows through the hull and all that is loose. With the head out of the commander's hatch, or from behind the car, the country: wind, birds, the engine in the open, gravel, mud or water under the wheels. What comes from outside is dull inside, as behind two walls of stone.

A gunner knows by ear when he can fire: the shell slides in, the breech shuts, and the commander says "Loaded." A shell that glances off whines away, one that sticks is a single deep blow, and one that comes in tears, rings in the ears and lets pieces fall. The crew says the same words for the same thing, one at a time. Who climbs out to help still says what he saw, and whoever is down says nothing.

What a hit left goes on in the ears. Water hisses while it runs out, and more when it boils. A flat tyre slaps, and a hub without its wheel grinds. A fire is as loud as it is large, and burning powder is a jet. The driver says once that the car loses water or fuel, or that the engine runs hot; the gunner, that his turret is jammed; the commander, "Get out!" when the powder burns.

The engine is heard as it is: how hard it pulls, a cylinder that fails, a knock when it is worn, too hot or without oil. Of all engines, the player's own is heard and the three nearest of the others.

The Heron and the Marten are Rivet's own models, built by [art/vehicles/src](art/vehicles/src/heron.py) with Blender's Python (`pip install bpy numpy pillow`) from the plates in their tables. After a change to a table, make its model again and send it:

```sh
python3 art/vehicles/src/heron.py art/vehicles/heron.glb    # five minutes; --draft makes the shape alone, in ten seconds
python3 art/vehicles/src/truck.py art/vehicles/truck.glb
python3 art/vehicles/src/cabin.py art/vehicles/cabin.glb    # what the Heron's driver sees round him
python3 art/vehicles/src/flat.py art/vehicles/heron.glb art/vehicles/truck.glb art/vehicles/flat.glb    # their wheels without air, bent from the finished ones
python3 art/vehicles/src/wet.py art/vehicles/wet.glb        # what runs out, on the ground
python3 art/vehicles/src/look.py /tmp/heron heron out.png front back    # pictures of it, without Roblox
rivet assets . <place id>
```

What hangs on the armour, such as mudguards, bins and the spare wheel, stops no shell: it is thin sheet, and the table doesn't know it. The shield round the gun stands up to 10 cm before the turret's front plate.

## Whose numbers

| What | Number | From |
|---|---|---|
| Weight, crew, length | 7.6 t, 3, 4 m | Daimler Armoured Car, [tank data](https://www.wwiitanks.co.uk/FORM-Tank_Data.php?I=376) |
| Engine, gears | 95 hp at 3,600 turns, 5 gears with a fluid flywheel | [Wikipedia](https://en.wikipedia.org/wiki/Daimler_armoured_car) |
| Fastest, steepest | 80 km/h, 1 in 2 | the same |
| The gun's sight | 21 degrees wide | [2-pounder](https://en.wikipedia.org/wiki/Ordnance_QF_2-pounder) |
| The solid shell | 1.08 kg, 792 m/s; through 64, 58, 46 and 37 mm at 200, 400, 800 and 1,200 m, there in 0.26, 0.54, 1.16 and 1.85 s | [the 2-pounder](https://www.wwiitanks.co.uk/FORM-Tank_Data.php?I=376) |
| The explosive shell | 0.86 kg, 85 g of explosive, 792 m/s | the same |
| Shots a minute | 22 | the same |
| The gun up and down | 25 and 15 degrees | [War Thunder's wiki](https://wiki.warthunder.com/Daimler_Mk_II), a game: no better was found |
| The truck: loaded weight, engine, fastest | 4.0 to 7.4 t (ours 5.5), 91 hp at 2,750 turns, 72 km/h | GMC CCKW, [Wikipedia](https://en.wikipedia.org/wiki/GMC_CCKW_2%C2%BD-ton_6%C3%976_truck) |
| A wheel's way up and down | 41 cm | Commercial Motor, 4 February 1944 |
| Holes, and what runs out of them | what the shell or splinter cut, and water 30 cm deep over it | Torricelli's law; 60% of it gets through |
| How hard an explosive shell's pieces fly | 790 m/s: seven tenths of what the explosive has | [Gurney's law](https://en.wikipedia.org/wiki/Gurney_equations), for 85 g of TNT in 775 g of steel |
| How often it burns | a major fire in 30.5% of the tanks that solid shot went through | [the British survey of 1945](https://tanks-encyclopedia.com/british-tank-losses-march-to-may-1945-the-war-in-north-west-europe/) |
| Fuel tanks | 150 litres (the truck) | GMC CCKW: 40 US gallons |
| How long a man bleeds | 1 to 2 minutes from the worst wounds, 3 to 5 from an arm or a leg | training texts of the US forces |
| Grip and rolling | gravel 0.6 and 0.55, dry earth 0.68 and 0.65, wet earth 0.55 and 0.4 to 0.5 | [a table of the 1970s and 1980s](https://hpwizard.com/tire-friction-coefficient.html) |

Worked out from those: the gears' ratios, so that first climbs 1 in 2 and fifth reaches 80 km/h. Guessed: how hard the engine pulls below its best, how heavy it spins, how much water, oil and fuel it holds and how fast they heat, how far the springs give, the brakes, the grip of grass and mud, how fast the turret's cranks turn it, 18 degrees a second, how long the gunner takes to load alone, and that the explosive shell breaks 8 mm. The sight shows 11 degrees instead of the real 21: on a screen, a car 500 metres away would otherwise be 30 dots wide. Its second step, 4.5 degrees, is for the game. The real Daimler's gun wasn't steadied; that of another armoured car of its time, the [T17E1 Staghound](https://en.wikipedia.org/wiki/T17E1_Staghound), was. Guessed too: how much energy ends each part, how a fire grows. How long each work of the crew's hands takes is for the game: a bandage 8 seconds, a wheel 25. No test of the real car's braking was found, so the braking is held against its grip.

What the tests say: 82 km/h at most, 50 km/h after 23 seconds, 11.6 metres from side to side in its tightest circle, up 1 in 2 at 5 km/h, and less than a millimetre in a minute on 20 degrees. On a Roblox server a step of the car takes 30 microseconds of its 16,667.

At 100 ms with 2 of 100 messages lost, driver, gunner and commander go over the ruts and through the ford: the car is never drawn more than 3 cm from where its speed takes it, for any of the three, and men in the truck's bed stay within 0.004 studs of where they stand. Pushing another car along, it is 0.1 studs. When another takes the wheel at speed, no screen shows the car more than 0.11 studs off its way.

What a hill hides from a player, their machine isn't told: in the camp it knows 2 of the 5 vehicles in a test, and a cheat can't draw the rest. A vehicle within 80 metres is told anyway, since it is heard. Three players in one car are sent 4 KB a second each.

A shell meets the others where the gunner's screen had them. At 100 ms, a gun laid without a mistake on a car that drives past at up to 36 km/h, 170 to 550 metres away, lands within a metre of where it was aimed. The program guesses: of 100 first shots at the side of a car that stands, 92 hit at 200 metres, 74 at 400, 46 at 600 and 37 at 800. The other side's programs guess two and a half times as badly and take that much longer to see. What a plate stops is a formula fitted to 275 of the US Army's trials; at 1,200 metres it lets the solid shell through 12% more easily than its published figure.

A thousand hits on each vehicle, from 100 to 800 metres and from all sides, with a crew that does nothing about them (`rivet test . --only tally.rivet --verbose` prints it):

| Of 100 hits | ended within 10 seconds | a second minute | goes on, worse for it | nothing |
|---|---|---|---|---|
| Heron, solid shell | 25 | 25 | 40 | 11 |
| Heron, explosive shell | 0 | 5 | 77 | 19 |
| Truck, solid shell | 36 | 20 | 37 | 7 |
| Truck, explosive shell | 5 | 51 | 44 | 1 |

Of the solid shells that went into the Heron, 28 of 100 set it on fire or its powder off; the survey of 1945 has 30.5 for tanks. Of 200 trucks that take explosive shells into the cab or the bonnet, 135 stand after the first and 184 after the second.

Forty vehicles that all leak, half of them on fire and a man bleeding in each seat, with their crews at work, take a Roblox server 0.18 ms a step in the slowest of three runs, and 0.47 ms in the slowest of their 3,600 steps.
