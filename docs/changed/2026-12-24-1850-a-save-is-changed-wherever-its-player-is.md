# A save is changed wherever its player is

A game master rules on a player who may be on another server. Before, `Soldier.hold` could take his save only when no server had it, so the ruling failed while he played elsewhere. A `saved remote fn` runs on the server that has the save, and its answer comes back. `nil` means that no server did it, and that nothing was changed or will be. [Somebody on another server](../guides/saving.md#somebody-on-another-server-or-on-none)

```rivet,before
saved struct Soldier {
    lives: int = 3
    rulings: [string] = []
}

fn strike(user: int, why: string) -> int? {
    let ruling = Lifetime()

    defer {
        ruling.end()
    }

    let soldier = await Soldier.hold(user, until: ruling) ?? return nil
    soldier.lives -= 1
    soldier.rulings.push(why)

    if not await Soldier.save(user) {
        return nil
    }

    soldier.lives
}
```

```rivet,new
saved struct Soldier {
    lives: int = 3
    rulings: [string] = []
}

saved remote fn strike(soldier: Soldier, why: string) -> int {
    soldier.lives -= 1
    soldier.rulings.push(why)
    soldier.lives
}

server remote fn rule(judge: Player, user: int, why: string) -> int? {
    await strike(user, why)
}
```
