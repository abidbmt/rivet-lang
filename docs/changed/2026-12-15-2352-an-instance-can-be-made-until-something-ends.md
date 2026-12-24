# An Instance can be made `until` something ends

A highlight for one round was destroyed three lines away from where it was made, or forgotten. [An Instance made until](../guides/lifetimes.md#an-instance-made-until)

```rivet,before
let glow = Highlight(Parent: body, FillColor: RED)

on round.ended {
    glow.Destroy()
}
```

```rivet,new
fn mark(body: Model, round: Lifetime) {
    let glow = Highlight(Parent: body) until round
    glow.FillColor = Color3.fromRGB(255, 60, 60)
}
```
