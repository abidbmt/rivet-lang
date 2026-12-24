# A screen follows what any name holds

A screen followed what a `var` holds, and read what a `let`, a loop's name or a parameter holds once, without a word: a window kept in `let bag = Window(...)` opened and was never shown, and a tag over a foe showed its first health for good. Now it follows all of them. [Properties that follow](../guides/screens.md#properties-that-follow)

```rivet,before
struct Foe {
    name: string
    health: int = 100
}

var foes: [Foe] = []
var shown: [string: TextLabel] = [:]

fn tag(foe: Foe) {
    shown[foe.name] = TextLabel(Text: "{foe.health}", Parent: workspace)
}

fn hit(foe: Foe, damage: int) {
    foe.health -= damage

    if let label = shown[foe.name] {
        label.Text = "{foe.health}"
    }
}

let rat = Foe(name: "Rat")
foes.push(rat)
tag(rat)
hit(foes[1], 5)
```

```rivet
struct Foe {
    name: string
    health: int = 100
}

let foes: [Foe] = []

fn tag(foe: Foe) {
    TextLabel(Text: "{foe.health}", Parent: workspace)
}

fn hit(foe: Foe, damage: int) {
    foe.health -= damage
}

let rat = Foe(name: "Rat")
foes.push(rat)
tag(rat)
hit(foes[1], 5)
```

What the game's code of each frame changes is read once a frame, and set only where it differs, so a foe hit a hundred times in a frame has its label set once. A row of a `for` stays when a number in it changes: only its text is set.
