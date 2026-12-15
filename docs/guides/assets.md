# Animations and sounds

In Luau, an animation or a sound is a number in a string, `"rbxassetid://522635514"`, copied wherever it is used, then loaded onto each character's Animator by hand. In Rivet, an `asset struct` names each once, by its id, and the game plays it by name.

```rivet
asset struct Axe {
    @id(522635514, priority: .Action)
    chop: Animation

    @id(9120972444, volume: 0.6, range: 60)
    swish: Sound

    @id("rbxasset://sounds/swordslash.wav")
    slash: Sound
}
```

An id is a number, or a `"rbxasset://..."` path for one of Roblox's own files. Options go after it:

| Asset | Options |
|---|---|
| `Animation` | `priority:` (`.Core`, `.Idle`, `.Movement`, `.Action` to `.Action4`), `looped:` |
| `Sound` | `volume:` (0 to 10), `looped:`, `speed:` (0.01 to 20), `range:` (how far away it is heard, in studs) |

A field without `@id`, an id written `"rbxassetid://..."`, or an option out of range is a compile error.

## Playing them

`Axe.of(body).chop` is the animation loaded on a character or rig, an `AnimationTrack`: loaded the first time it is read, and the same track after. It finds the rig's `Animator`, and on the server makes one if there is none.

A sound is put inside an Instance, once, so it plays from there and goes when it goes: `Axe.of(tree).swish` is a `Sound` in `tree`.

```rivet
fn swing(body: Character) {
    Axe.of(body).chop.Play()
    Axe.of(body).swish.Play()
}

client {
    Axe.of(SoundService).slash.Play()
}
```

`Axe.chop` is the `Animation` or `Sound` itself, made once and never loaded, for where Roblox wants the asset, not a track.

## A character's walk, run and idle

A character moves with Roblox's own `Animate` script, which plays the animations it holds. An asset struct whose fields are named after moves (`idle`, `walk`, `run`, `jump`, `fall`, `climb`, `swim`, `swim_idle`, `sit`) gives them to a character:

```rivet
asset struct Heavy {
    @id(616168032)
    walk: Animation

    @id(616163682)
    run: Animation

    @id(616158929)
    idle: Animation
}

fn carry(body: Character, log: Part) {
    Heavy.animate(body) until log
    body.Humanoid.WalkSpeed = 9
}
```

`Heavy.animate(body) until log` swaps them into the character's `Animate`, and puts its own back when `log` is destroyed, or when a [`Lifetime`](lifetimes.md) given to `until` ends. Without `until`, they last as long as the character. Several at once take turns: the newest wins each move, and the next shows when it ends. `Heavy.animates(body)` asks whether they are given now. Both run on the server, since every player sees a character's moves.

## Where it is in the reference

[language.md, Assets](../../language.md#assets).
