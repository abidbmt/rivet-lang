# A screen follows what Roblox changes

`Text: "{humanoid.Health}"` showed the health of the first moment for good, and nothing said so: a screen followed your own names, and Roblox changes this one. Now a property follows any Instance's property it reads, through functions, and through the next character when the player comes back. A Part's `Position`, a sound's `TimePosition` and the few others that Roblox changes without a signal are read again every frame. [A health bar](../guides/screens.md#a-health-bar)

```rivet,before
client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return
    client var health = 100.0

    ScreenGui(ResetOnSpawn: false, Parent: gui) {
        TextLabel(Text: "{health}")
    }

    on Players.spawned |player, character, life| {
        if player != me {
            return
        }

        health = character.Humanoid.Health

        on character.Humanoid.HealthChanged until life |now| {
            health = now
        }
    }
}
```

```rivet,new
client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(ResetOnSpawn: false, Parent: gui) {
        TextLabel(Text: "{me.Character?.Humanoid.Health ?? 0}")
    }
}
```
