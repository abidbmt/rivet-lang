# What the games of this war share

The [farm](../../examples/farm) and the [first evening](../../examples/evening) tell of one war: the same farmhouse, the same two sides, the same rifle. What both need for it lies here once, so what is mended for one game is mended for both. What any game with soldiers needs is in the [framework](../../framework/README.md) instead.

```rivet,piece
use war_kit.{Field, Stuff}
use war_kit.uniforms.{Side, dressed}

let grey = dressed(.South)
```

| File | What it holds |
|---|---|
| [lib.rivet](lib.rivet) | What a place is built of, what each stuff does to a body and a bullet, and `Field`, a place as one list of boxes |
| [farmstead.rivet](farmstead.rivet) | The farmhouse and the barn as boxes |
| [boards.rivet](boards.rivet) | Which boxes a bullet goes through, and how much wood they hold |
| [between.rivet](between.rivet) | What stands between a rifle and somebody, for whoever is played by a program: walls, leaves, boards he ran behind |
| [chipped.rivet](chipped.rivet) | What a bullet does to what it strikes: the hole, and what comes off, splinters, straw, plaster, earth, and leaves out of a hedge. And how much light a place gets, for dust and splinters |
| [stands.rivet](stands.rivet), [built.rivet](built.rivet), [pieces.rivet](pieces.rivet) | What is seen instead of a box: which shape stands on which, and what grows between them |
| [look_over.rivet](look_over.rivet) | A low wall stops a soldier a little before it, so that it stays in the picture |
| [soil.rivet](soil.rivet) | Where the farm's ground is grass, mud or track |
| [shapes.rivet](shapes.rivet) | The shapes themselves, and a copy of one where it stands |
| [uniforms.rivet](uniforms.rivet) | The two sides, and what their soldiers wear |
| [slips.rivet](slips.rivet) | The rifle that slips from the hands of who is shot down |
| [clips.rivet](clips.rivet) | What the hands do with the rifle |
| [takes.rivet](takes.rivet) | Where each sound lies in the one uploaded file |
| [sounds.rivet](sounds.rivet) | Every sound both games play, how loud it is and what gives way to it |
| [noises.rivet](noises.rivet) | What one hears of soldiers: steps by the ground and by walk or run, gear, breath after a run, cries, and a friend who calls that they reload |
| [country.rivet](country.rivet) | A place when nobody shoots: wind, leaves, birds that stop at the first shot |
| [measure.rivet](measure.rivet) | What a playtest in Studio logs |
| [art/](art) | The soldier, the uniforms and the farm's shapes and pictures |
| [credits.toml](credits.toml) | Whose work is in it |

After a change to a shape: `rivet assets examples/farm <place id>` sends it to Roblox, and `python3 kits/war/art/place/src/materials.py` writes the materials.
