# `Fighter.mine`: a client reads its own player struct

A cooldown was sent to its player by a remote after each change. The server's change now reaches them by itself. [What their screen shows of it](../guides/players.md#what-their-screen-shows-of-it-mine)

```rivet,before
client let ready_at: [string: number] = [:]

client remote fn cooled(ability: string, seconds: number) {
    ready_at[ability] = os.clock() + seconds
}
```

```rivet,new
player struct Fighter {
    ready: Moment = Moment.now()
}

on Players.entered |player| {
    let fighter = Fighter.of(player) ?? return
    fighter.ready = Moment.now() + 5
}

client fn waiting() -> bool {
    Fighter.mine.ready > Moment.now()
}

client {
    print(waiting())
}
```
