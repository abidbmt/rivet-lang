# What only Studio has warns

Roblox gives a new class to Studio months before players get it, and lists both alike. Twelve of our games drew their keys with `InputActionLabel`, which nobody who plays would have seen. No form changes. Rivet now warns of what only Studio has, and `keycap`, which draws a key for every player, takes a size, `high: 24`. [What the player sees](../guides/input.md#what-the-player-sees)

```rivet,before
client input struct Keys {
    @keys(.E, .ButtonX, touch: "Open")
    open: bool
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Name: "Hints", Parent: gui) {
        InputActionLabel(InputAction: Keys.open, Size: UDim2.fromOffset(24, 24))
    }
}
```

```rivet,new
use rivet.keycap.{keycap}

client input struct Keys {
    @keys(.E, .ButtonX, touch: "Open")
    open: bool
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Name: "Hints", Parent: gui) {
        keycap(Keys.open, high: 24)
    }
}
```
