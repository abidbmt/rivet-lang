# A server remote can answer

A question to the server took two remotes and a table of waiting threads. [An ask that gets an answer](../guides/remotes.md#an-ask-that-gets-an-answer)

```luau,before
local opened = openChest:InvokeServer(chest)
```

```rivet,new
server remote fn open_chest(player: Player, name: string) -> bool {
    print("{player.Name} opens {name}")
    true
}

client {
    if await open_chest("gold") {
        print("open")
    }
}
```
