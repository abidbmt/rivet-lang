# `player struct`: what a player has while they are here

A map from player to a table, a function that makes one, and a handler that forgets it. [What a player has while here](../guides/players.md#what-a-player-has-while-here-player-struct)

```rivet,before
let ready: [Player: Ready] = [:]

on Players.PlayerRemoving |player| {
    ready.remove(player)
}
```

```rivet,new
player struct Soldier {
    kills: int = 0
}

on Players.entered |player| {
    let soldier = Soldier.of(player) ?? return
    soldier.kills += 1
}
```
