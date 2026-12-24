# A model is a file with names

A model came in by hand, through Studio's importer or a script of the game's own, and where its muzzle is was typed into the code. An `asset struct` now names the file, its parts and points have the file's names, and a wrong one is an error. An animation's moments come from its file too. A build for players stops when a file has no line in `credits.toml`, changed since its upload, or passes the game's own limits. [Models](../guides/assets.md#models-by-the-names-in-their-file)

```rivet,before
type Carbine = Model {
    Body: BasePart
}

let MUZZLE = Vector3(0, 0.5, -3.5)
let MAG_OUT = 0.33

fn fire(gun: Carbine) {
    flash(gun.Body.CFrame * MUZZLE)
}
```

```rivet,piece
asset struct Armory {
    @file("art/carbine.glb")
    gun: Model

    @file("art/carbine.glb")
    reload: Animation
}

fn fire(gun: Armory.gun) {
    flash(gun.Body.Muzzle.WorldPosition)
}

let mag_out = Armory.reload.moments.mag_out
```
