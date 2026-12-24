# A client buys a product with `.buy()`

`coin_pack()` read as if it ran the function, and opened Roblox's purchase prompt. `rivet fix` writes the new call. [Robux purchases](../guides/saving.md#robux-purchases)

```rivet,before
on pack.Activated {
    coin_pack()
}
```

```rivet,new
saved struct Fighter {
    coins: int = 0
}

@product("250 coins", robux: 25)
server remote fn coin_pack(player: Player, fighter: Fighter) {
    fighter.coins += 250
    print("{player.Name} has {fighter.coins}")
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Parent: gui) {
        let pack = TextButton(Text: "250 coins")

        on pack.Activated {
            coin_pack.buy()
        }
    }
}
```
