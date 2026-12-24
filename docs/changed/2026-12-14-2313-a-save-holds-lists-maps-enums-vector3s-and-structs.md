# A save holds lists, maps, enums, Vector3s and structs

A data store keeps only plain tables, so each was turned into one by hand, and back. [What a field can hold](../guides/saving.md#what-a-field-can-hold)

```luau,before
table.insert(data.plants, { seed = "Carrot", spot = { at.X, at.Y, at.Z } })
```

```rivet,new
enum Seed {
    Carrot
}

struct Plant {
    seed: Seed
    spot: Vector3
}

saved struct Garden {
    plants: [Plant] = []
}
```
