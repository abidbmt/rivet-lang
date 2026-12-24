# Roblox's own children are typed

A character's parts were found by name and checked in every game. [Roblox's own children are typed](../tour/10-instances.md#robloxs-own-children-are-typed)

```rivet,before
let root = player.Character?.FindFirstChild("HumanoidRootPart") as? BasePart ?? return
```

```rivet,new
on Players.entered |player| {
    let root = player.Character?.HumanoidRootPart ?? return
    print(root.Position)
}
```
