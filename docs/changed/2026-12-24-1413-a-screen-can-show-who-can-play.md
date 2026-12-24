# A screen can show who can play

`Players.playing()` in a screen was an error about a name of Rivet's own framework, and on a client `player.life()` was `nil` for ever unless an `on Players.spawned` had started there. Now both sides hear joins and lives from the start, and both only read, so a screen follows them. [Properties that follow](../guides/screens.md#properties-that-follow)

```rivet,before
client var here = 0

client {
    on Players.entered |_, stay| {
        here += 1

        on stay.ended {
            here -= 1
        }
    }
}

client fn count_label() -> TextLabel {
    TextLabel(Text: "{here} here")
}
```

```rivet,new
client fn count_label() -> TextLabel {
    TextLabel(Text: "{Players.playing().len()} here")
}
```
