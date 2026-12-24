# `await` before every call that can wait

While a call waits, other code runs, and the player may have left. Now you see where. [Waiting](../tour/11-events.md#waiting)

```luau,before
task.wait(3)
play(Players:GetPlayers())
```

```rivet,new
fn rest() {
    await task.wait(3)
    print("rested")
}

await rest()
```
