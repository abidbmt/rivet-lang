# `Hoard.trade` changes two players' saves together

Two saves written one after the other lose or copy an item when a server stops between them. A trade changes both, or neither. [Trades between players](../guides/saving.md#trades-between-players)

```rivet,before
giver.gems -= 1
taker.gems += 1
```

```rivet,new
saved struct Hoard {
    gems: int = 3
}

fn give(from: Player, to: Player) {
    let given = await Hoard.trade(from, to, |giver, taker| {
        if giver.gems < 1 {
            return
        }

        giver.gems -= 1
        taker.gems += 1
    })

    print(given)
}

on Players.entered |player| {
    let other = Players.playing().find(|p| p != player) ?? return
    await give(player, other)
}
```
