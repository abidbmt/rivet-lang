# Rich text is a type, `Rich`

Roblox says nothing of a tag left open, and a player's name could break the text. Rivet reads the tags as it compiles, and escapes what goes in. [Rich text](../guides/text.md#rich-text)

```luau,before
label.RichText = true
label.Text = `<b>{escape(player.DisplayName)}</b> won <font color="#{GOLD:ToHex()}">gold</font>`
```

```rivet,new
let GOLD = Color3.fromRGB(255, 206, 84)

fn won(player: Player) -> Rich {
    "<b>{player.DisplayName}</b> won <font color={GOLD}>gold</font>"
}

on Players.entered |player| {
    TextLabel(Text: won(player), Parent: workspace)
}
```
