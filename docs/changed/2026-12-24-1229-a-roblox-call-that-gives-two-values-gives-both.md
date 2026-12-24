# A Roblox call that gives two values gives both

`camera.WorldToViewportPoint` gives a place and whether it is on the screen, and it was `any`, so the second was lost, and taking both apart stopped in the game. It and nineteen more, such as `Players.GetUserThumbnailAsync` and `part.CanSetNetworkOwnership`, give a tuple now. [Types](../../language.md#types)

```rivet,before
client {
    let camera = workspace.CurrentCamera!
    let point: Vector3 = camera.WorldToViewportPoint(Vector3(0, 5, 0))
    print("{point.X}")
}
```

```rivet,new
client {
    let camera = workspace.CurrentCamera!
    let (point, on_screen) = camera.WorldToViewportPoint(Vector3(0, 5, 0))
    print("{point.X} {on_screen}")
}
```
