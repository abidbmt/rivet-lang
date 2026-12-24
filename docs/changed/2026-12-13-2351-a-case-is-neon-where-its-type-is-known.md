# A case is `.Neon` where its type is known

```luau,before
part.Material = Enum.Material.Neon
```

```rivet,new
let part = Part(Material: .Neon, Parent: workspace)
part.Shape = .Ball
```
