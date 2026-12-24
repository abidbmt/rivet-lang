# `rivet fix` rewrites an old form

From here on, when a form changes, the old one is an error whose fix writes the new one: `rivet fix my-game` changes the whole game.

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
