# A timer knows its moment, wherever it is

A `Since` of `rivet.act` says how long something has been so. Whoever drew somebody at a moment of their own had to copy each one by hand and give it that moment's clock. One that was forgotten stood at 0 for ever, without a word: two did in our farm. Now the thing gives the copy, with every `Since` in it on that moment, and one without a moment stops with an error. [rivet.act](../../framework/act.md#since)

```rivet,before
fn stance(near: Near, tick: int, part: number) -> Stance {
    let near = near.copy()
    let clock = RivetClock(tick: tick, part: part)
    near.since = near.since.copy()
    near.since.clock = clock
    near.arms = near.arms.copy()
    near.arms.since = near.arms.since.copy()
    near.arms.since.clock = clock
    Stance(near: near)
}
```

```rivet,piece
fn stance(man: Soldier, moment: number) -> Stance {
    Stance(near: man.near_at(moment))
}
```

What began earlier says so, in seconds. By hand it went wrong on a server that was younger than that:

```rivet,before
near.since.began -= math.round(near.since.steps() * (longer - 1))
```

```rivet,piece
near.since.start(ago: near.since.age() * longer)
```
