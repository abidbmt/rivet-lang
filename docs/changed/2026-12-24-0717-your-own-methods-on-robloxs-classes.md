# Your own methods on Roblox's classes

Only the compiler could add to a Roblox class. Now `impl` does, for the class and every class that is one, in every file of the game.

```rivet,before
fn top_of(part: BasePart) -> Vector3 {
    part.Position + Vector3(0, part.Size.Y / 2, 0)
}
```

```rivet,new
impl BasePart {
    fn top(self) -> Vector3 {
        self.Position + Vector3(0, self.Size.Y / 2, 0)
    }
}

let stand = Part(Parent: workspace, Anchored: true)
print(stand.top())
```
