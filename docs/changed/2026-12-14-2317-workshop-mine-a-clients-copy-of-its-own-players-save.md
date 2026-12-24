# `Workshop.mine`: a client's copy of its own player's save

Every change was sent by a remote, in every place that made one. [What their screen shows of it](../guides/players.md#what-their-screen-shows-of-it-mine)

```rivet,before
client remote fn show_gears(gears: int) {
    label.Text = "{gears} gears"
}
```

```rivet,new
saved struct Workshop {
    gears: int = 0
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Parent: gui) {
        TextLabel(Text: "{Workshop.mine.gears} gears")
    }
}
```
