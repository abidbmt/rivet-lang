# A loop's Instances that all follow one `var` warn

A property follows a `var`, so when a loop sets it again before anything waits, every Instance the loop made moves to the last value. A map's walls, a sea and a river's water were each drawn in one place, and nothing said so. The warning shows the line that keeps the value. [Screens](../guides/screens.md#properties-that-follow)

```rivet,before
fn sea() {
    var x = 0

    while x < 1024 {
        Part(Name: "Sea", Position: Vector3(x, 0, 0), Anchored: true, Parent: workspace)
        x += 64
    }
}
```

```rivet,new
fn sea() {
    var x = 0

    while x < 1024 {
        let position = Vector3(x, 0, 0)
        Part(Name: "Sea", Position: position, Anchored: true, Parent: workspace)
        x += 64
    }
}

sea()
```
