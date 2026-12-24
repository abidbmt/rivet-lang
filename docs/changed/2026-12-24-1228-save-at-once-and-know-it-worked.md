# Save at once, and know it worked

A save is written once a minute, and a game couldn't ask for one or hear that it was written. So a death that is for good, or a prize, was told up to a minute before it was kept, and a server that stopped in that minute took it back. `await Soldier.save(player)` gives `true` once the store has it. [Saving at once](../guides/saving.md#saving-at-once)

```rivet,before
saved struct Soldier {
    dead: bool = false
}

fn fall(player: Player) {
    let soldier = Soldier.of(player) ?? return
    soldier.dead = true
    print("{player.Name} is dead, for good")
}
```

```rivet,new
saved struct Soldier {
    dead: bool = false
}

fn fall(player: Player) {
    let soldier = Soldier.of(player) ?? return
    soldier.dead = true

    if await Soldier.save(player) {
        print("{player.Name} is dead, for good")
    }
}
```
