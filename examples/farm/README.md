# The farm

The first slice of the plan (step 4): a rifle fight around a farmhouse, everything in grey boxes until the fight feels right. Slow and deadly: no crosshair, no hit mark, no count of rounds.

You are not a Roblox character. A soldier is a thing of [rivet.act](../../framework/act.md): one step moves it, 60 times a second, on the server and at once on your own machine. The same step moves a bot.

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
| [body.rivet](body.rivet) | A soldier as boxes: what others see, and what a bullet can hit |
| [harm.rivet](harm.rivet) | What a hit does |
| [bots.rivet](bots.rivet) | Two to shoot at |
| [arena.rivet](arena.rivet) | The soldiers on the server and on each screen |
| [keys.rivet](keys.rivet) | The controls |
| [view.rivet](view.rivet) | The camera at the soldier's eye, and what the hands ask for |
| [others.rivet](others.rivet) | The other soldiers on the screen |
| [shown.rivet](shown.rivet), [sounds.rivet](sounds.rivet) | The gun in your hands, the flash, the marks, the sounds |
| [clip.rivet](clip.rivet), [clips.rivet](clips.rivet) | The hands' clips |
| [measure.rivet](measure.rivet) | What a playtest in Studio logs |
| [played.rivet](played.rivet) | The farm played by a script, for its tests |

W, A, S and D walk, Shift runs, C crouches, Q and E lean, Space climbs what is up to your chest. The left button fires, the right one brings the sight up, and Shift then holds your breath. R changes the magazine.

## Whose work is in it

| What | Maker | License | Taken |
|---|---|---|---|
| The carbine, the hands and their clips, from ["fps animated carbine"](https://sketchfab.com/3d-models/fps-animated-carbine-62977bb4c53047a185b9f3a0cdf56b87), changed | DJMaesen, who must be named wherever the gun is shown | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) | 24 December 2026 |
| The sounds, each cut and layered from recordings in the Sonniss GameAudioGDC bundles of 2015 to 2020: Coll Anderson, 3maze, Audiobeast, Levan Nadashvili, Pole Position Production, Double Trouble Audio, Gamemaster Audio, Soundrangers, BlueZone, Olivier Girardot, SculpTunes | as named | Sonniss GameAudioGDC, free in games | 24 December 2026 |
