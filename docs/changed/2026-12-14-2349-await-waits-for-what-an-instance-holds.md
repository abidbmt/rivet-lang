# `await` waits for what an Instance holds

On a client, a model's parts may not be there yet. `await` waits for every child its type names, and gives up when the model goes. [Waiting for what isn't there yet](../tour/11-events.md#waiting-for-what-isnt-there-yet)

```rivet,before
let humanoid = await body.WaitForChild("Humanoid", 10) as? Humanoid ?? return
```

```rivet,new
type Chest = Model {
    Lid: BasePart
}

fn open(model: Instance) {
    let chest = await model as? Chest ?? return
    chest.Lid.Transparency = 1
}

on workspace.ChildAdded |child| {
    await open(child)
}
```
