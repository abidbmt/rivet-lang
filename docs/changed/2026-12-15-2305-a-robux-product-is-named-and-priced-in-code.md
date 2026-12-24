# A Robux product is named and priced in code

It was made by hand on Roblox's site, and its number copied in. `rivet products` makes it, and keeps the number. [Robux purchases](../guides/saving.md#robux-purchases)

```rivet,before
@product(3485522871)
server remote fn coin_pack(player: Player, fighter: Fighter) {
    fighter.coins += 250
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
```
