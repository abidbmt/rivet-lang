# `?.` skips the rest of its chain

Each step after the first needed its own `?.`, though only the first can be `nil`. [Nil and optional values](../tour/07-nil.md)

```rivet,before
let position = player.Character?.HumanoidRootPart?.Position
```

```rivet,new
on Players.entered |player| {
    let position = player.Character?.HumanoidRootPart.Position
    print(position ?? Vector3.zero)
}
```
