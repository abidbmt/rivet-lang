# Roblox's chat takes rich text

The chat shows tags, so its text is a `Rich`: tags are checked, and a player's name can't break them.

```luau,before
channel:DisplaySystemMessage(`<b>{escape(name)}</b> has levelled up`)
```

```rivet,new
client fn leveled(chat: TextChannel, name: string) {
    chat.DisplaySystemMessage("<b>{name}</b> has levelled up")
}
```
