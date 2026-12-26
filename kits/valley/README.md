# The valley's shapes

Trees, hedges, walls, houses, the camp and the grass of a hill country, with the materials they wear. The [road](../../examples/road) and the [first evening](../../examples/evening) stand in it.

```rivet,piece
use valley_kit.shapes.{copies}

for part in copies("Hedge1", CFrame(12, 0, 40)) {
    part.Parent = workspace
}
```

| File | What it holds |
|---|---|
| [lib.rivet](lib.rivet) | The hills round a valley, with their fields and woods |
| [shapes.rivet](shapes.rivet) | Every shape by its name, copies of it, and its picture from far off |
| [mesh.rivet](mesh.rivet) | A surface that a player's machine makes for itself, in pieces that Roblox takes |
| [shade.rivet](shade.rivet) | The shade that trees, hedges and houses lay on the ground, where Roblox draws no shadow any more |
| [squares.rivet](squares.rivet) | Trees that are whole near the eye and pictures from far off |
| [sward.rivet](sward.rivet) | Rows of grass for whole fields, that stand near and far alike |
| [art/src/](art/src) | The scripts that made the shapes and the pictures. Each says at its top how it runs; they need `pip install bpy` |
| [credits.toml](credits.toml) | Whose pictures they are made from |

After a change to a shape: `rivet assets examples/road <place id>` sends it to Roblox, and `python3 kits/valley/art/src/materials.py` writes the materials.

After a change to the kit's code: `rivet check examples/road` and `rivet check examples/evening`. Each game keeps its own copy in `packages/`, that brings it up to date, and it is committed too. Without it GitHub's checks run the old code.
