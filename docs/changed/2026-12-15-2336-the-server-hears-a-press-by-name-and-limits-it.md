# The server hears a press by name, and limits it

A press went to the server through a remote written beside it. Now the server hears the press itself, with its limit. [How often](../guides/input.md#how-often)

```rivet,before
@limit(per_second: 4)
server remote fn cast(player: Player, at: Vector3) {
    print("{player.Name} casts at {at}")
}

client {
    on Fishing.cast.Pressed |aim| {
        cast(aim.at)
    }
}
```

```rivet,new
input struct Fishing {
    @keys(.MouseLeftButton, .ButtonR2)
    @limit(per_second: 4)
    cast: Aim
}

on Fishing.cast.Pressed |player, aim| {
    print("{player.Name} casts at {aim.at}")
}
```
