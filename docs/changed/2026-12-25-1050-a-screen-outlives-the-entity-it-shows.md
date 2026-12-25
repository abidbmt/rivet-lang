# A screen outlives the entity it shows

A label that shows a foe stopped the next line that changed any foe's health, once its own foe was removed: `this Foe was removed`. So `target = nil` had to come before every `Foe.remove`. Now the label keeps its last words until `target` is set, and the game's line runs. A row of a list of foes shows its foe's new health too, which it never did. [Lists and choices](../guides/screens.md#lists-and-choices-for-if-and-match-in-the-tree)

```rivet,before
client entity struct Foe {
    name: string
    health: int = 100
}

client var target: Foe? = nil

client fn foe_label() -> Frame {
    Frame() {
        if let foe = target {
            TextLabel(Text: "{foe.name}: {foe.health}")
        }
    }
}

client fn fall(foe: Foe, other: Foe) {
    if target == foe {
        target = nil
    }

    Foe.remove(foe)
    other.health -= 5
}
```

```rivet,new
client entity struct Foe {
    name: string
    health: int = 100
}

client var target: Foe? = nil

client fn foe_label() -> Frame {
    Frame() {
        if let foe = target {
            TextLabel(Text: "{foe.name}: {foe.health}")
        }
    }
}

client fn fall(foe: Foe, other: Foe) {
    Foe.remove(foe)
    other.health -= 5
}
```
