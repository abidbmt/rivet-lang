# The farm

The first slice of the plan (step 4): a rifle fight around a farmhouse, everything in grey boxes until the fight feels right. Slow and deadly: no crosshair, no hit mark, no count of rounds.

You are not a Roblox character. A soldier is a thing of [rivet.act](../../framework/act.md): one step moves it, 60 times a second, on the server and at once on your own machine. The same step moves a bot.

| File | What it holds |
|---|---|
| [numbers.rivet](numbers.rivet) | Every number that tunes the feel, under its name. They change while the game runs |
| [field.rivet](field.rivet) | The farm, 120 by 120 metres, as one list of boxes: the parts you see and the walls you walk into come from it |
| [soldier.rivet](soldier.rivet) | What a soldier is, and who knows what of them |
| [walk.rivet](walk.rivet) | Walking, running, crouching, leaning, stairs and climbing |
| [arena.rivet](arena.rivet) | The soldiers on the server and on each screen |
| [keys.rivet](keys.rivet) | The controls |
| [view.rivet](view.rivet) | The camera at the soldier's eye, and what the hands ask for |
| [played.rivet](played.rivet) | The farm played by a script, for its tests |

W, A, S and D walk, Shift runs, C crouches, Q and E lean, Space climbs what is up to your chest.
