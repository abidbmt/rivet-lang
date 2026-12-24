# A game's lists: `find`, `contains`, `filter`, `map`, `pop`

Nineteen loops in our games looked for one item by hand. [Lists](../tour/08-collections.md#lists)

```rivet,before
var found: Row? = nil

for row in board {
    if row.name == name {
        found = row
        break
    }
}
```

```rivet,new
struct Row {
    name: string
    score: int
}

let board = [Row(name: "Ana", score: 3), Row(name: "Bo", score: 9)]
let bo = board.find(|row| row.name == "Bo")
let names = board.map(|row| row.name)

print("{bo?.score ?? 0} {names}")
```
