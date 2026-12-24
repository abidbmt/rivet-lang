# A save that doesn't load is never a new player's

When the data store failed as a player joined, `Soldier.of(player)` gave them a fresh soldier that was never saved, and the game couldn't tell. Now it stays `nil` while Rivet keeps asking, and after a minute the player is asked to join again. A game that wants to tell them itself hears `not_loaded`, and keeps them. In a test, `outage` makes the store fail. [When a save doesn't load](../guides/saving.md#when-a-save-doesnt-load)

```rivet,new
saved struct Soldier {
    kills: int = 0
}

on Soldier.not_loaded |player, why| {
    print("{player.Name} waits for their soldier: {why}")
}

test("a soldier is there after an outage") {
    let ana = await join("Ana")
    Soldier.of(ana)!.kills = 3
    await leave(ana)
    outage(seconds: 30)
    let back = await join("Ana")
    expect(Soldier.of(back) == nil)
    await task.wait(45)
    expect(Soldier.of(back)!.kills == 3)
}
```
