# A saved struct holds a set

"Does the player have it" was a map to `true`. Old saves still load. [What a field can hold](../guides/saving.md#what-a-field-can-hold)

```rivet,before
saved struct Fighter {
    powers: [string: bool] = ["Dash": true]
}
```

```rivet,new
saved struct Fighter {
    powers: Set[string] = Set(["Dash"])
}

fn learn(player: Player, power: string) {
    let fighter = Fighter.of(player) ?? return
    fighter.powers.add(power)
}

on Players.entered |player| {
    learn(player, "Shield")
}
```
