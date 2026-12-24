# A save held with its player gone

A save went the moment its player left. So a body that stays after a lost connection had none, and nobody could change the save of a player who wasn't there. The permadeath trial put every body away at once, and kept a game master's rulings in a store made by hand until the player joined. Now a server holds the save for as long as the body stands, or a ruling takes, and every other server waits. `Person.of` and `Person.save` take a user id too. [A body that stays](../guides/saving.md#a-body-that-stays-when-its-player-leaves)

```rivet,before
struct Ruling {
    life: string
    why: string
}

saved struct Person {
    lives: [string] = []
}

-- For a player who isn't here: kept until they join, on whatever server.
fn rule(user: int, ruling: Ruling) -> bool {
    let store = DataStoreService.GetDataStore("Rulings")

    if let text = await HttpService.JSONEncode(["life": ruling.life, "why": ruling.why]) else error {
        warn(error)
        return false
    } else {
        await store.SetAsync("player_{user}", text)
        true
    }
}
```

```rivet,new
saved struct Person {
    lives: [string] = []
}

fn rule(user: int, life: string) -> bool {
    let ruling = Lifetime()

    defer {
        ruling.end()
    }

    let person = await Person.hold(user, until: ruling) ?? return false
    person.lives.push(life)
    await Person.save(user)
}

-- A body keeps its player's save here after they left.
fn stay(player: Player, body: Model) {
    let person = await Person.hold(player, until: body) ?? return
    print("{player.Name} has {person.lives.len()} lives, and one lies here")
}
```
