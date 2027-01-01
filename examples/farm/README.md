# The farm

The game that leads: a rifle fight around a farmhouse, an old farm between dry-stone walls, late on an autumn afternoon. Slow and deadly: no crosshair, no hit mark, no count of rounds.

You are not a Roblox character. A soldier is a thing of [rivet.act](../../framework/act.md): one step moves it, 60 times a second, on the server and at once on your own machine. The same step moves a bot.

Two sides of eight, each with a wall to wake at: field grey in the south, dark brown in the north. Players join the smaller side, and bots fill what is left. Whoever dies sees where the shot came from, and wakes at the wall four seconds later. The side with more men in the farm holds it, and three minutes of that win.

What the bots do, each with its test in battle.rivet:

- **They go together.** They leave the wall in teams of four, over the field all at a run and in the farm two by two while the others look. The fallen come back three at a time, or with a player. Nobody leaves the wall while a player still stands there and reads. Players wake farther from the gap in the wall than the others, so that nobody runs past their eyes to it, and their first look has the farm, the gap and the two who go with them in the picture.
- **They go for the farm,** and in it to cover that looks out to where the other side comes from. Who has it stays in it. Who lost it comes back five at a time and doesn't stop at a sound. Who sees somebody on the way stops for about a second, fires, and goes on. Once most of them are there, half of them run into the half that the others hold while the rest fire, and then those.
- **They aim and fire only at whom their own eyes saw,** and for two and a half seconds after at the edge he went behind, while the air to it is clear. A sound tells them where to go and to look, not where to aim. With a wall before the barrel nobody fires. Past the very edge of a hedge nobody fires either, since the other sees only leaves there. Who runs behind boards before their eyes, within 25 metres, is fired at through them for a second and a half.
- **They know what boards are worth.** A bullet goes through the walls of the barn, the shed and the rooms, and through floors, so who is fired at there gets behind a stone wall, a bale or the cart.
- **They decide 30 times a second,** half of them in each step, and walk, aim and fire 60 times. Each looks beside himself only at those near him. So 200 of them fit in a server's step on most servers.
- **They are seen.** From where a side's bots are, somebody of the other side is in sight four fifths of the time.
- **Whoever is shot at in the open runs to cover,** and looks where he runs. Only from somebody within twelve metres nobody runs.
- **They go round a wall rather than over it:** a climb counts as much as 16 metres of way, and nobody goes back to the place they just left.
- **A near miss, or a mate who falls beside them, puts them down** behind what is there. In the open they lie down for about five seconds.
- **Two go with each player,** a little ahead to the left and right and never right before the rifle, and fight beside them. Nobody stands within two metres of a player, and a player who comes to a soldier's place has it. Who stands and looks out has nobody walk through the picture close ahead, as long as there is another way.
- **They share out whom they fire at,** so nobody stands in plain sight and is left alone. But whoever is within ten metres comes first, and for a shot or steps behind them they turn round.
- **Who is hit is out of the fight** for four and a half seconds, gets behind something, and never runs again in that life.

| File | What it holds |
|---|---|
| [numbers.rivet](numbers.rivet) | Every number that tunes the feel, under its name. They change while the game runs |
| [field.rivet](field.rivet) | The farm, 120 by 120 metres, as one list of boxes. They are what stops a body and a bullet, and nobody sees them |
| [kits/war/](../../kits/war) | What the farm shares with the [evening](../evening/README.md): the farmhouse and the barn as boxes, the shapes that are seen instead, which of them stands on which box, which boxes a bullet goes through, where the ground is mud or track, the uniforms, the hands' clips, and where each sound lies in the uploaded files, one for guns and one for bodies |
| [dressed.rivet](dressed.rivet) | Each player's machine putting the shapes up. A box that moves takes its shape along |
| [stood.rivet](stood.rivet) | Tests that what is drawn stands where its box is |
| [soldier.rivet](soldier.rivet) | What a soldier is here, and who knows what of them |
| [harm.rivet](harm.rivet) | What a hit does, and a bullet that passes |
| [known.rivet](known.rivet) | Whom a player's machine is told of: enemies they see, hear, or may see in a moment |
| [bots.rivet](bots.rivet) | The bots: what they see and hear, what they plan, what their hands do |
| [noticed.rivet](noticed.rivet) | Tests of what a bot notices: a shot that takes its time, a man who keeps still, who falls behind a wall |
| [why.rivet](why.rivet), [asked.rivet](asked.rivet), [fights.rivet](fights.rivet) | Why a bot fell, in words, from what each saw, heard, meant and hit, written down where somebody asks; and fights of bots alone, for [tools/fights.py](../../tools/fights.py) |
| [ways.rivet](ways.rivet) | Where a bot can stand, walk, climb and hide, worked out from the field |
| [sides.rivet](sides.rivet) | Who stands on which side |
| [holding.rivet](holding.rivet) | What the fight is for: the side with more men in the farm holds it, and three minutes of that win |
| [death.rivet](death.rivet), [places.rivet](places.rivet) | What a player sees and is told when they die, and what each part of the farm is called |
| [again.rivet](again.rivet) | A death again: K after it shows its last seconds with both pairs of eyes, the bullet's line and the reason, and any key goes back. L shows whoever leads the evening any death of the last five minutes but not of the last half minute, also from above: left and right for another, up for other eyes, down for the speed |
| [remember.rivet](remember.rivet), [aimed.rivet](aimed.rivet) | What a death is shown from: each frame your own screen drew, and each step of how whoever shot looked and held the gun |
| [loading.rivet](loading.rivet) | Black, until the soldiers and the gun have their pictures |
| [told.rivet](told.rivet) | The one line of words on the screen |
| [taught.rivet](taught.rivet) | What the farm teaches: a key and a few words, once, while nobody could be shot |
| [arena.rivet](arena.rivet) | One step of a soldier, from the library's parts: [rivet.walk](../../framework/walk.rivet) walks, [rivet.rifle](../../framework/rifle.rivet) holds and fires, [rivet.bullet](../../framework/bullet.rivet) flies. [The guide](../../docs/guides/soldier.md) makes one from nothing |
| [keys.rivet](keys.rivet) | The controls |
| [settings.rivet](settings.rivet) | What each player sets for themselves, with O: looking, keys, sound, picture. Alone, the farm waits meanwhile |
| [view.rivet](view.rivet) | The camera at the soldier's eye, and what the hands ask for |
| [others.rivet](others.rivet) | The other soldiers on the screen. The library draws them: [rivet.others](../../framework/others.rivet) says who is worked out by themselves and who takes a shared step, [rivet.figure](../../framework/figure.rivet) how a body stands, [rivet.feet](../../framework/feet.rivet) where the feet go, and [rivet.shapes](../../framework/shapes.rivet) what a bullet meets of it |
| [shown.rivet](shown.rivet) | The gun in your hands, the flash, the marks |
| [sounds.rivet](sounds.rivet) | How loud the shots are here. Every other sound is the kit's |
| [music.rivet](music.rivet), [music/](music/README.md) | The music before the fight, after it, at a death and at the end; whose it is and how it was made |
| [bodies.rivet](bodies.rivet) | What you hear of the soldiers, each from where they are |
| [country.rivet](country.rivet) | The farm when nobody shoots: a gate that creaks, flies, and the kit's wind and birds |
| [here.rivet](here.rivet) | In Studio, U keeps the last 15 seconds and the next 2: `python3 tools/here.py <Studio's log>` films them here and says what the rules knew |
| [morning.rivet](morning.rivet) | A foggy morning that the sun clears in a quarter of an hour, for players and programs alike. The farm starts at noon; in Studio the 5 key makes it morning |
| [wishes.rivet](wishes.rivet) | What should happen, typed: Enter opens a line in Studio, and for whoever leads the evening. "wall" puts you behind one, "enemy 20 kneels" puts one there, "back" undoes it |
| [repeats.rivet](repeats.rivet) | Typed "again", your last eight seconds play again and again, by the numbers of now, while you pull a slider |
| [played.rivet](played.rivet) | The farm played by a script, for its tests. In Studio the 2 key plays a tour, the 3 key fights, and the 4 key brings a death within seconds |
| [compared.rivet](compared.rivet) | Holds each frame of a death shown again against what the two screens drew when it happened |
| [battle.rivet](battle.rivet) | The bots fight each other, and the numbers say what kind of fight it is |

W, A, S and D walk, Shift runs, C crouches, X lies down and gets up, Q and E lean, Space climbs what is up to your chest. The left button fires, the right one brings the sight up, and Shift then holds your breath. Crouched behind a wall, you come up over it with the sight, only as far as the shot needs. R changes the magazine; hold it to take the magazine out and see how much is in it. V switches between single shots, which is how you begin, and automatic.

## What has to hold

Each line names what asks it. The first four are asked in every frame of every test, and while the farm plays itself (`rivet test --random 10m examples/farm`), which gives the shortest way to a fault.

| What | Asked by |
|---|---|
| Everybody's place is a number, and on the field | [holds.rivet](holds.rivet) |
| Nobody stands in a wall for longer than a quarter of a second | holds.rivet |
| Nobody stands on air | holds.rivet |
| A step gives the same whoever takes it, the server or the player's own machine | [rivet.act](../../framework/act.md) |
| A bullet goes through boards, marks both sides and hurts less behind them | played.rivet, and [the library's own](../../tests/boxes/main.rivet) |
| What stops a bullet is where it is drawn, and what is drawn solid stops one | [stood.rivet](stood.rivet), and [tools/drawn.py](../../tools/drawn.py) on every triangle |
| Nobody gets over the fence around the farm | [played.rivet](played.rivet) |
| A bot knows nothing that he hasn't seen or heard: the same fight twice, with something changed that he can't know of | `python3 tools/fights.py examples/farm --cheats`, and [noticed.rivet](noticed.rivet), one thing at a time |
| Nobody aims or fires at somebody behind a wall, and through a window they do | [battle.rivet](battle.rivet) |
| A hedge hides nobody from you whom a bullet reaches | battle.rivet |
| A new life, and a round that begins again, keep nothing of a wound | [hurt.rivet](hurt.rivet) |
| Nobody vanishes before a player's eyes because another player joins | [sides.rivet](sides.rivet) |
| A change of magazine that a climb breaks off goes on after it | [played.rivet](played.rivet) |
| Behind the black of a game that still loads nobody walks or fires, and nobody fires at them | [bots.rivet](bots.rivet) |
| The same start gives the same fight of bots, down to the last bullet | [plays.rs](../../compiler/tests/plays.rs), with [fights.rivet](fights.rivet) |

And what is measured, with numbers of December 2026 that a measurement may correct, never a wish to pass:

- 99 of 100 shots answer on the very next frame, at 100 ms delay and 2% loss.
- 99 of 100 shots that were dead on for the shooter count; a test off Roblox lets one of 50 go. When the line pauses for 0.3 seconds every ten, it was 133 of 200 on the morning of 28 December 2026 and is 194 now, off Roblox too: 97 of 100. Both tests are in [played.rivet](played.rivet). Those 200 are spread evenly: of the ones fired in a pause, at somebody who keeps changing direction, about one in three counts ([why](../../framework/act.md#limits)).
- Others move within 1.5 pixels of their true path.
- No sound, flash or hit plays twice.
- With eyes shut, one can point at who shoots, 9 times in 10.
- The goal on the owner's PC: the usual frame takes 6.1 ms in the real app, and 99 of 100 stay under 8. Nobody has measured it there yet; stage 2 of the plan does. A weak device draws less, but what hides somebody stays.
- From joining to the first shot takes under 30 seconds.

On a phone these are missing (read in the code on 28 December 2026): leaning, looking closely without the sight, and holding the breath on the sight while one stands still, since Run works there only while the thumb walks ([keys.rivet](keys.rivet), [view.rivet](view.rivet)). The game still says "Lean out", with nothing to press. The leader's key L has no button either. Nobody decided that it stays so.

**Who falls stays lying** for 90 seconds, ten at most, and goes while nobody looks ([worn.rivet](../../framework/worn.rivet)). Whoever falls out of a player's sight leaves no body on that player's screen.

The guns are measured against the real rifle: weight, rate of fire, bullet speed and drop.

## A new thing in the field

Add its box to field.rivet. If it is a wall, a hedge, a tree, a bale or boards of a size the farm already has, it is dressed by itself. Anything else needs a shape in `art/place/kit.glb` of [the kit](../../kits/war), as large as its box, and its size in `FITS` in the kit's built.rivet; until then a test says that the box is grey. After a change to `art/place/` there, `rivet assets examples/farm <place>` sends the files, and `python3 kits/war/art/place/src/materials.py` writes the materials, and the farm's light into its `place/`.

## Whose work is in it

[credits.toml](credits.toml) and [the kit's](../../kits/war/credits.toml) say who made each file in `art/` and what lets the game use it; a build stops at one without its line. The heights of a foot in one step of the walk and the run, in [rivet.feet](../../framework/feet.rivet), are from Microsoft Rocketbox too, [MIT](ROCKETBOX-LICENSE.txt), and the shape of the hands from DJMaesen's carbine. The rifle and the hands' clips are our own. The recorded steps in [rivet.swings](../../framework/swings.rivet) are from Ohio State's and Carnegie Mellon's recordings, both named in credits.toml.
