# A screen follows a Roblox service's properties

What device a player holds can change while they play. A property that reads it now follows it.

```rivet,before
client var display = GuiService.ViewportDisplaySize

client {
    GuiService.GetPropertyChangedSignal("ViewportDisplaySize").Connect(|| {
        display = GuiService.ViewportDisplaySize
    })
}
```

```rivet,new
client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Parent: gui) {
        UIScale(Scale: if GuiService.ViewportDisplaySize == .Large { 1.6 } else { 1 })
    }
}
```
