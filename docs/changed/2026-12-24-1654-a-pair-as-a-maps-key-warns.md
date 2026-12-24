# A pair as a map's key warns

A tuple is a new one each time it is made, so a map never found one again: this counted 1 twice, in two entries, and said nothing. A `value struct` is found by its values. The warning names it, for a set's values and for a Vector2, a Color3 and a CFrame too. [Maps](../tour/08-collections.md#maps)

```rivet,before
let steps: [(int, int): int] = [:]
steps[(1, 2)] += 1
steps[(1, 2)] += 1
```

```rivet,new
value struct Cell {
    x: int
    y: int
}

let steps: [Cell: int] = [:]
steps[Cell(x: 1, y: 2)] += 1
steps[Cell(x: 1, y: 2)] += 1
```
