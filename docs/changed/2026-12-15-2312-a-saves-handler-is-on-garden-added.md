# A save's handler is `on Garden.added`

A player struct and a tag struct already said `added`; a saved struct said `loaded`. One word for one thing. `rivet fix` writes it. [Using it](../guides/saving.md#using-it)

```rivet,before
on Garden.loaded |player, garden| {
    print("{player.Name} has {garden.coins}")
}
```

```rivet,new
saved struct Garden {
    coins: int = 40
}

on Garden.added |player, garden| {
    print("{player.Name} has {garden.coins}")
}
```
