# A struct taken apart into names

Each field was read on a line of its own. A field goes by its name, never its place. [Taking a struct apart](../tour/05-structs.md#taking-a-struct-apart)

```rivet,before
let from = shot.from
let to = shot.to
```

```rivet,new
struct Shot {
    from: Vector3
    to: Vector3
}

fn length(shot: Shot) -> number {
    let Shot(from, to) = shot
    (to - from).Magnitude
}

print(length(Shot(from: Vector3(0, 0, 0), to: Vector3(0, 3, 4))))
```
