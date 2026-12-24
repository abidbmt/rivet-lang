# Who is playing, who is in a part, a player's life: calls now

Each works its answer out when asked, and a call says so. They are Rivet code in the framework now, not the compiler's, so their source can be read. `on pad.entered`, `on Players.entered` and `on Players.spawned` read as they did. [Players](../guides/players.md) and [Areas](../guides/areas.md)

```rivet,before
let here = Players.playing
let inside = crown.players
let life = player.life ?? return
```

```rivet,new
let crown = Part(Parent: workspace, Anchored: true, CanCollide: false)

fn brace(player: Player) {
    let life = player.life() ?? return
    let inside = crown.players()
    print("{inside.len()} of {Players.playing().len()} are on the crown")

    on life.ended {
        print("{player.Name} is down")
    }
}

on Players.spawned |player, character, life| {
    brace(player)
}
```
