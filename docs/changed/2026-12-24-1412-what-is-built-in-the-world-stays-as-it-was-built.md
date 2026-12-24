# What is built in the world stays as it was built

Salient's supply crate walked after the engineer who dropped it: its `CFrame` read `soldier.at`, and a property follows what it reads. That is right on a screen and was never meant in the world, in any of 1,042 programs. Now a Part, a light or a sound follows only what is there to change it later: a `var` at the top of a file or one a handler sets, a tag's field, a service's property and the clock. A loop's `var`, a `let` and what a function was given stay as they were, with nothing to write. [What is built in the world stays](../guides/screens.md#what-is-built-in-the-world-stays)

```rivet,before
fn block(at: Vector3) {
    Part(Position: at, Size: Vector3(4, 8, 4), Anchored: true, Parent: workspace)
}

fn walls() {
    var from = 0

    while from < 5 {
        let at = Vector3(from * 4, 4, 0)
        block(at)
        from += 1
    }
}
```

```rivet,new
fn block(at: Vector3) {
    Part(Position: at, Size: Vector3(4, 8, 4), Anchored: true, Parent: workspace)
}

fn walls() {
    var from = 0

    while from < 5 {
        block(Vector3(from * 4, 4, 0))
        from += 1
    }
}
```
