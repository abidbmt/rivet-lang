# `defer` cleans up, however a block ends

What a thread made stayed when the thread was ended from outside. [defer](../guides/lifetimes.md#defer)

```rivet,before
spawn until round {
    let shield = ForceField(Parent: body)
    await task.wait(10)
    shield.Destroy()   -- never runs when the round ends first
}
```

```rivet,new
fn protect(body: Model, round: Lifetime) {
    spawn until round {
        let shield = ForceField(Parent: body)

        defer {
            shield.Destroy()
        }

        await task.wait(10)
    }
}
```
