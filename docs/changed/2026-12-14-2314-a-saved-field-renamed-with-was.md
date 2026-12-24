# A saved field renamed with `@was`

A renamed field lost every player's value, with no word. [Changing a save's shape](../guides/saving.md#changing-a-saves-shape)

```rivet,before
saved struct Progress {
    gold: int = 0
}
```

```rivet,new
saved struct Progress {
    @was(gold)
    coins: int = 0
}
```
