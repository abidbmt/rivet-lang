# A character's own moves say so: `: Moves`

A field named `walk` replaced a character's walk only if some line far away said so. Now the struct says it. `rivet fix` adds it. [A character's walk, run and idle](../guides/assets.md#a-characters-walk-run-and-idle)

```rivet,before
asset struct Heavy {
    @id(616168032)
    walk: Animation
}
```

```rivet,new
asset struct Heavy: Moves {
    @id(616168032)
    walk: Animation
}

on Players.spawned |_, character, life| {
    Heavy.animate(character) until life
}
```
