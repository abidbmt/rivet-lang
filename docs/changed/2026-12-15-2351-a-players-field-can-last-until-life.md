# A player's field can last `until life`

What belongs to one life stayed after a death. The field says it, and goes back to its default when each life ends. [What lasts one life](../guides/players.md#what-lasts-one-life-until-life)

```rivet,before
player struct Soldier {
    kills: int = 0
    shield: number = 0
}

on Players.spawned |player| {
    let soldier = Soldier.of(player) ?? return
    soldier.shield = 0
}
```

```rivet,new
player struct Soldier {
    kills: int = 0
    shield: number = 0 until life
}

on Players.entered |player| {
    let soldier = Soldier.of(player) ?? return
    soldier.shield = 100
}
```
