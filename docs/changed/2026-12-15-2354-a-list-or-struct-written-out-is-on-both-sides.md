# A list or struct written out is on both sides

A table of plain numbers that no code changes was the server's alone. Each side now makes its own.

```rivet,before
struct Move {
    damage: int
}

let SLASH = Move(damage: 20)
client let SLASH_SHOWN = Move(damage: 20)
```

```rivet,new
struct Move {
    damage: int
}

let SLASH = Move(damage: 20)

client {
    print(SLASH.damage)
}
```
