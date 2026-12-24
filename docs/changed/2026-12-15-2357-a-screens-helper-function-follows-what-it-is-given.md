# A screen's helper function follows what it is given

A label a helper made was set once, so it stayed at "Round 1". Nothing you write changes; the helper now does what it looked like it did.

```rivet,before
client var round = 1

client fn title() -> TextLabel {
    TextLabel(Text: "Round {round}")
}

client {
    title()
}
```

```rivet,new
client var round = 1

client fn label(text: string) -> TextLabel {
    TextLabel(Text: text, TextScaled: true)
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Parent: gui) {
        label("Round {round}")
    }

    every(60) {
        round += 1
    }
}
```
