# A CFrame's methods give a Vector3

`PointToObjectSpace` and the five like it take one place or several, and gave `any`, so each call was followed by its type. Now one place gives a Vector3, and two give two. [Rivet's words and Roblox's](../reference/builtins.md)

```rivet,before
fn beside(car: Part, place: Vector3) -> number {
    let there: Vector3 = car.CFrame.PointToObjectSpace(place)
    there.X
}
```

```rivet,new
fn beside(car: Part, place: Vector3) -> number {
    car.CFrame.PointToObjectSpace(place).X
}

fn ends(car: Part) -> number {
    let (front, back) = car.CFrame.PointToWorldSpace(Vector3(0, 0, -6), Vector3(0, 0, 6))
    front.Y - back.Y
}
```
