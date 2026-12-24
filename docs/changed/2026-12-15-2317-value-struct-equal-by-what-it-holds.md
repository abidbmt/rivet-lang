# `value struct`: equal by what it holds

Two structs with the same fields were not equal, so a grid's key was a string made of its numbers. [Value structs](../tour/05-structs.md#value-structs)

```rivet,before
let owners: [string: string] = [:]
owners["{x},{y}"] = "Ana"
```

```rivet,new
value struct Tile {
    x: int
    y: int
}

let owners: [Tile: string] = [:]
owners[Tile(x: 1, y: 2)] = "Ana"
print(owners[Tile(x: 1, y: 2)] ?? "nobody")
```
