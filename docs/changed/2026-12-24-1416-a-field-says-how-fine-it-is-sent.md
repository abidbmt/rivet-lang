# A field says how fine it is sent

Four games packed what they send by hand: a second struct of whole numbers beside the real one, and two functions that turn one into the other. Now the field says it, and the second struct and both functions go. The server keeps its own value whole; only the copy that is sent is rounded. `@sent(never)` leaves a field out. [How fine a number goes](../guides/remotes.md#how-fine-a-number-goes)

```rivet,before
struct Sled {
    at: Vector3
    heat: number
    pushed: Vector3
}

struct SledSent {
    x: int
    y: int
    z: int
    heat: int
}

fn sled_sent(sled: Sled) -> SledSent {
    SledSent(
        x: math.round(sled.at.X * 256),
        y: math.round(sled.at.Y * 256),
        z: math.round(sled.at.Z * 256),
        heat: math.round(sled.heat * 100),
    )
}

fn sled_heard(sent: SledSent) -> Sled {
    Sled(at: Vector3(sent.x, sent.y, sent.z) / 256, heat: sent.heat / 100, pushed: Vector3(0, 0, 0))
}

client remote fn show_sled(sent: SledSent) {
    let sled = sled_heard(sent)
    print("at {sled.at}")
}
```

```rivet,new
struct Sled {
    @sent(nearest: 1 / 256)
    at: Vector3

    @sent(nearest: 0.01)
    heat: number

    @sent(never)
    pushed: Vector3 = Vector3(0, 0, 0)
}

client remote fn show_sled(sled: Sled) {
    print("at {sled.at}")
}
```
