# A save holds an enum's cases with their values

A saved field could hold an enum only when its cases held nothing, so what a man is doing was kept as a name and every case's values beside it, by hand. Now it is one field. [What a field can hold](../guides/saving.md#what-a-field-can-hold)

```rivet,before
enum Hold {
    Fit
    Down
    Carried
}

saved struct Soldier {
    hold: Hold = .Fit
    left: number? = nil
    by: string? = nil
}

fn hit(soldier: Soldier) {
    soldier.hold = .Down
    soldier.left = 60
    soldier.by = nil
}
```

```rivet,new
enum Hold {
    Fit
    Down(left: number)
    Carried(by: string)
}

saved struct Soldier {
    hold: Hold = .Fit
}

fn hit(soldier: Soldier) {
    soldier.hold = .Down(left: 60)
}
```
