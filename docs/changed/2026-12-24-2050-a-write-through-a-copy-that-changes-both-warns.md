# A write through a copy that changes both warns

`copy()` copies one level, so a struct, list or map in a field is still the one both hold. In a game, a drawing that changed its copy of a soldier changed the soldier. Such a write now warns, with the line that gives the copy its own. `copy()` itself stays as it is, the same for a list as for a struct, since a field often holds what both must share. [Structs](../tour/05-structs.md)

```rivet,before
struct Body {
    lean: number = 0
}

struct Soldier {
    body: Body
}

fn drawn(near: Soldier) -> Soldier {
    let next = near.copy()
    next.body.lean = 0.4
    next
}
```

```rivet,new
struct Body {
    lean: number = 0
}

struct Soldier {
    body: Body
}

fn drawn(near: Soldier) -> Soldier {
    let next = near.copy()
    next.body = next.body.copy()
    next.body.lean = 0.4
    next
}
```
