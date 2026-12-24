# `every(n)` keeps its schedule

A loop that waits loses up to a frame each turn, and one stop ended it for good. `every` waits to the next turn's time, and a stop ends that turn alone. [Timers](../tour/11-events.md#timers)

```rivet,before
spawn {
    loop {
        await task.wait(0.25)
        drop_coin()
    }
}
```

```rivet,new
every(0.25) {
    print("a coin drops")
}
```
