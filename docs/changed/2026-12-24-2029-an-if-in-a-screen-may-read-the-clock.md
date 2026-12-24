# An `if` in a screen may read the clock

It was an error, as the block would have been made again every frame. Now the `if` asks every frame, and its block is made again only when the answer changes. So does a `match`, and one that reads a Part's `Position`. [A countdown everyone sees](../guides/screens.md#a-countdown-everyone-sees)

```rivet,before
let ends = Moment.now() + 60

ScreenGui() {
    Frame(Visible: Moment.now() < ends) {
        TextLabel(Text: "Get ready")
    }
}
```

```rivet
let ends = Moment.now() + 60

ScreenGui() {
    if Moment.now() < ends {
        Frame() {
            TextLabel(Text: "Get ready")
        }
    }
}
```
