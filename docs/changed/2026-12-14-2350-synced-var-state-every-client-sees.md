# `synced var`: state every client sees

A remote for each change, another for whoever joins, and a copy on each client. Now the server changes a `var`. [State every client sees](../guides/synced.md)

```rivet,before
client var bid = 0

client remote fn show_bid(newest: int) {
    bid = newest
}

on Players.PlayerAdded |player| {
    show_bid(player, 120)
}
```

```rivet,new
synced var bid = 0

on Players.entered |player| {
    print("{player.Name} bids")
    bid += 10
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Parent: gui) {
        TextLabel(Text: "{bid} coins")
    }
}
```
