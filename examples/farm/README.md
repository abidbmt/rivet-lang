# The farm

The first slice of the plan (step 4): a rifle fight around a farmhouse, the farm in grey boxes until the fight feels right. Slow and deadly: no crosshair, no hit mark, no count of rounds.

You are not a Roblox character. A soldier is a thing of [rivet.act](../../framework/act.md): one step moves it, 60 times a second, on the server and at once on your own machine. The same step moves a bot.

Two sides of four, each with a wall to wake at: blue in the south, sand in the north. Players join the smaller side, and bots fill what is left. Whoever dies sees where the shot came from, and wakes at the wall four seconds later.

| File | What it holds |
|---|---|
| [numbers.rivet](numbers.rivet) | Every number that tunes the feel, under its name. They change while the game runs |
| [field.rivet](field.rivet) | The farm, 120 by 120 metres, as one list of boxes: the parts you see and the walls you walk into come from it |
| [soldier.rivet](soldier.rivet) | What a soldier is, and who knows what of them |
| [walk.rivet](walk.rivet) | Walking, running, crouching, leaning, stairs and climbing |
| [hold.rivet](hold.rivet) | How the gun lies in the hands, and so where the barrel points |
| [gun.rivet](gun.rivet) | The carbine: the trigger, the kick, the magazine |
| [spring.rivet](spring.rivet), [bullet.rivet](bullet.rivet) | A damped spring, and a bullet's flight |
| [rounds.rivet](rounds.rivet) | The bullets in the air, and what they meet |
| [body.rivet](body.rivet) | How a soldier stood at one moment, for the picture and for a bullet |
| [shapes.rivet](shapes.rivet) | What a bullet meets of them |
| [harm.rivet](harm.rivet) | What a hit does, and a bullet that passes |
| [bots.rivet](bots.rivet) | The bots: what they see and hear, what they plan, what their hands do |
| [ways.rivet](ways.rivet) | Where a bot can stand, walk, climb and hide, worked out from the field |
| [sides.rivet](sides.rivet) | Who stands on which side |
| [death.rivet](death.rivet), [places.rivet](places.rivet) | What a player sees and is told when they die, and what each part of the farm is called |
| [again.rivet](again.rivet) | A death again: K after it shows its last five seconds with both pairs of eyes, the bullet's line and the reason, and any key goes back. L shows whoever leads the evening any death of the last five minutes, also from above: left and right for another, up for other eyes, down for the speed |
| [loading.rivet](loading.rivet) | Black, until the soldiers and the gun have their pictures |
| [told.rivet](told.rivet) | The one line of words on the screen |
| [taught.rivet](taught.rivet) | What the farm teaches: a key and a few words, once, while nobody could be shot |
| [arena.rivet](arena.rivet) | The soldiers on the server and on each screen |
| [wire.rivet](wire.rivet) | A soldier as the server sends it, in few bytes |
| [keys.rivet](keys.rivet) | The controls |
| [view.rivet](view.rivet) | The camera at the soldier's eye, and what the hands ask for |
| [others.rivet](others.rivet), [far.rivet](far.rivet) | The other soldiers on the screen. Who is near is worked out by themselves, in at most 1.5 ms a frame. Whoever is far away waits until a move could be seen |
| [steps.rivet](steps.rivet) | Who is far away takes a step from a row that all share: each way of going is walked once, by the same rules as a near soldier, and kept as 32 poses |
| [pose.rivet](pose.rivet), [skeleton.rivet](skeleton.rivet) | How a soldier's body stands, from what everybody is told of them |
| [feet.rivet](feet.rivet), [arms.rivet](arms.rivet), [fall.rivet](fall.rivet) | Where the feet step, what the left hand does in a reload, and how a body falls. No recorded movement plays |
| [worn.rivet](worn.rivet) | The body that wears the pose, in its side's uniform |
| [shown.rivet](shown.rivet), [sounds.rivet](sounds.rivet) | The gun in your hands, the flash, the marks, the sounds |
| [clip.rivet](clip.rivet), [clips.rivet](clips.rivet) | The hands' clips |
| [measure.rivet](measure.rivet) | What a playtest in Studio logs |
| [played.rivet](played.rivet) | The farm played by a script, for its tests. In Studio the 2 key plays a tour, the 3 key fights, and the 4 key brings a death within seconds |
| [battle.rivet](battle.rivet) | The bots fight each other, and the numbers say what kind of fight it is |

W, A, S and D walk, Shift runs, C crouches, Q and E lean, Space climbs what is up to your chest. The left button fires, the right one brings the sight up, and Shift then holds your breath. R changes the magazine; hold it to take the magazine out and see how much is in it. V switches between single shots, which is how you begin, and automatic.

## Whose work is in it

| What | Maker | License | Taken |
|---|---|---|---|
| The soldier's body and pictures, from Military_Male_04 of [Microsoft Rocketbox](https://github.com/microsoft/Microsoft-Rocketbox), changed; and the heights of a foot in one step of its walk and its run | Microsoft | [MIT](ROCKETBOX-LICENSE.txt) | 24 December 2026 |
| The carbine, the hands and their clips, from ["fps animated carbine"](https://sketchfab.com/3d-models/fps-animated-carbine-62977bb4c53047a185b9f3a0cdf56b87), changed | DJMaesen, who must be named wherever the gun is shown | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) | 24 December 2026 |
| The sounds, each cut and layered from recordings in the Sonniss GameAudioGDC bundles of 2015 to 2020: Coll Anderson, 3maze, Audiobeast, Levan Nadashvili, Pole Position Production, Double Trouble Audio, Gamemaster Audio, Soundrangers, BlueZone, Olivier Girardot, SculpTunes | as named | Sonniss GameAudioGDC, free in games | 24 December 2026 |
