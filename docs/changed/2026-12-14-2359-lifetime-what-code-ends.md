# `Lifetime`: what code ends

`until` ended things only with an Instance, so a round made a Folder just to destroy it. [A Lifetime](../guides/lifetimes.md#a-lifetime)

```rivet,before
let round = Folder(Name: "Round")

on RunService.Heartbeat until round |dt| {
    print(dt)
}

round.Destroy()
```

```rivet,new
let round = Lifetime()

on RunService.Heartbeat until round |dt| {
    print(dt)
}

round.end()
```
