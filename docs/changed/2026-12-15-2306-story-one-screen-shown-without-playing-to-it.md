# `story`: one screen, shown without playing to it

A screen in some state was seen only by playing until it came. [Seeing a screen without playing](../guides/screens.md#seeing-a-screen-without-playing)

```luau,before
-- Play the game, wait for a lot, and bid from a second client.
```

```rivet,new
client fn panel(leader: string) -> Frame {
    Frame(Size: UDim2(0, 300, 0, 80)) {
        TextLabel(Text: "{leader} leads")
    }
}

story("Ana leads") {
    panel("Ana")
}
```
