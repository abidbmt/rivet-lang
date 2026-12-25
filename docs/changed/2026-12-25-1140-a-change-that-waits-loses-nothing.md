# A change that waits loses nothing

`purse.coins -= await price_of(id)` read the coins, waited for the price, and set them from what they had been, so 500 coins that came in meanwhile were gone. Now the line waits first, then reads the coins and sets them in one go. The line written out, which can't say that, is an error, and `rivet fix` writes the short one. [A change that waits loses nothing](../tour/11-events.md#a-change-that-waits-loses-nothing)

```rivet,before
saved struct Purse {
    coins: int = 100
}

fn price_of(id: int) -> int {
    await task.wait(1)
    id * 10
}

server remote fn buy(player: Player, id: int) {
    let purse = Purse.of(player) ?? return
    purse.coins = purse.coins - await price_of(id)
}
```

```rivet,new
saved struct Purse {
    coins: int = 100
}

fn price_of(id: int) -> int {
    await task.wait(1)
    id * 10
}

server remote fn buy(player: Player, id: int) {
    let purse = Purse.of(player) ?? return
    purse.coins -= await price_of(id)
}
```
