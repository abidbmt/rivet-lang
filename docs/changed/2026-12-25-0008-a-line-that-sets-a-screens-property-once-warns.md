# A line that sets a screen's property once warns

A property given as the Instance is made follows what it reads. A line after it runs once, as any line does, and a screen written so kept an old colour with nothing said. Now that line warns, and names what it won't follow. No form changes. [Properties that follow](../guides/screens.md#properties-that-follow)

```rivet,before
client var chosen = "Oak"

client fn sword_label(sword: string) -> TextLabel {
    let label = TextLabel(Text: sword)
    label.TextTransparency = if sword == chosen { 0 } else { 0.5 }
    label
}
```

```rivet,new
client var chosen = "Oak"

client fn sword_label(sword: string) -> TextLabel {
    TextLabel(Text: sword, TextTransparency: if sword == chosen { 0 } else { 0.5 })
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Name: "Swords", Parent: gui) {
        sword_label("Oak")
        sword_label("Iron")
    }

    chosen = "Iron"
}
```
