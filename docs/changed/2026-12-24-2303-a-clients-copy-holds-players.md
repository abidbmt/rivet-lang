# A client's copy of its player struct holds players

What one player's client reads as `.mine` could hold no `Player`, so a game kept a name and a user id beside each for the screen, and looked the player up again by id. Every client has every player, so now it holds the `Player`. [What a player has while they are here](../guides/players.md)

```rivet,before
player struct Partying {
    names: [string] = []
    ids: [int] = []
}

fn show(partying: Partying, members: [Player]) {
    partying.names = members.map(|one| one.Name)
    partying.ids = members.map(|one| one.UserId)
}

client fn kick_row(id: int) {
    kick(Players.playing().find(|one| one.UserId == id) ?? return)
}
```

```rivet,new
player struct Partying {
    members: [Player] = []
}

server remote fn kick(player: Player, who: Player) {
    let theirs = Partying.of(player) ?? return
    theirs.members.retain(|one| one != who)
}

fn show(partying: Partying, members: [Player]) {
    partying.members = members.copy()
}

client fn kick_row(member: Player) {
    kick(member)
}

client {
    for member in Partying.mine.members {
        print(member.Name)
    }
}
```

A player may have left by the time the copy arrives, so the type says what is there then: `Player?` is `nil`, and a list, a set or a map is without them.
