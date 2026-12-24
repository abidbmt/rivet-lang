# What a trade gives comes once it is done

A trade changed both saves at once, and one that couldn't be written put each field back as it was before. In the half second between, a player could spend the coins they were given, and coins they earned were lost with the trade. Now a trade takes at once and gives once it is done, and one that couldn't be written gives back only what it took. No game's code changes. [Trades between players](../guides/saving.md#trades-between-players)

```rivet,before
saved struct Chest {
    coins: int = 0
    gems: int = 0
}

fn sell(seller: Player, buyer: Player) {
    spawn {
        -- `false` after ten seconds of a failing data store
        let _ = await Chest.trade(seller, buyer, |from, to| {
            from.gems -= 1
            to.gems += 1
            from.coins += 10
            to.coins -= 10
        })
    }

    -- The seller had these 10 coins at once, to spend. And this one was gone when the trade was.
    Chest.of(seller)!.coins += 1
}
```

```rivet,new
saved struct Chest {
    coins: int = 0
    gems: int = 0
}

fn sell(seller: Player, buyer: Player) {
    spawn {
        let _ = await Chest.trade(seller, buyer, |from, to| {
            from.gems -= 1
            to.gems += 1
            from.coins += 10
            to.coins -= 10
        })
    }

    -- The gem is gone, the 10 coins are still to come, and this one stays whatever becomes of the trade.
    Chest.of(seller)!.coins += 1
}
```
