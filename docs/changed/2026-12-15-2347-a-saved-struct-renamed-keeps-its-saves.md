# A saved struct renamed keeps its saves

Its name is its data store, so a new name left every player's save behind. `@was` keeps it, and a rename without it is an error. [Changing a save's shape](../guides/saving.md#changing-a-saves-shape)

```rivet,before
saved struct Yard {
    coins: int = 40
}
```

```rivet,new
@was(Garden)
saved struct Yard {
    coins: int = 40
}
```
