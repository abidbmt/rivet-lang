# A model's children have types

Each child was found by its name, its class checked, its `nil` handled. The model's type now says what it holds. [Types for your own models](../tour/10-instances.md#types-for-your-own-models)

```rivet,before
let lid = model.FindFirstChild("Lid") as? BasePart ?? return
let glow = lid.FindFirstChild("Glow") as? PointLight ?? return
```

```rivet,new
type Chest = Model {
    Lid: BasePart { Glow: PointLight }
}

on workspace.ChildAdded |child| {
    let chest = child as? Chest ?? return
    chest.Lid.Glow.Brightness = 3
}
```
