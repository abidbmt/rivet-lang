# A name made in an Instance's block is seen after it

A model whose parts the game keeps had to be built flat, each part with its `Parent`. [Children in a block](../tour/10-instances.md#children-in-a-block)

```rivet,before
let model = Model(Name: "Dummy")
let root = Part(Name: "HumanoidRootPart", Anchored: true, Parent: model)
model.PrimaryPart = root
model.Parent = workspace
```

```rivet,new
let model = Model(Name: "Dummy", Parent: workspace) {
    let root = Part(Name: "HumanoidRootPart", Anchored: true)
}

model.PrimaryPart = root
```
