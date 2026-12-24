# A server remote gives back several values

An answer of two values needed a struct made only for it. [An ask that gets an answer](../guides/remotes.md#an-ask-that-gets-an-answer)

```rivet,before
struct Bought {
    ok: bool
    message: string
}
```

```rivet,new
server remote fn buy(player: Player, item: string) -> (bool, string) {
    (false, "{player.Name}, there is no {item}")
}

client {
    let (ok, message) = await buy("Speed")
    print("{ok} {message}")
}
```
