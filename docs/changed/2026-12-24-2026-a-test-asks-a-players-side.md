# A test asks a player's side

What a player's screen holds took a test two remotes, a `var` for the answer, and a wait long enough for both ways. Now a `client remote fn` gives the value back, and `await` waits for it, as for a server remote on a client. Only a test calls one: the server never waits on a client in the game. The farm's and the road's tests lost 110 lines to it. [Players](../guides/testing.md#players)

```rivet,before
client var shots = 0

client remote fn shoot() {
    shots += 1
}

client remote fn ask_shots() {
    tell_shots(shots)
}

var told: [string: int] = [:]

server remote fn tell_shots(player: Player, count: int) {
    told[player.Name] = count
}

test("her screen counts each shot") {
    let ana = await join("Ana")
    shoot(ana)
    shoot(ana)
    ask_shots(ana)
    await task.wait(0.5)
    expect(told["Ana"]! == 2)
}
```

```rivet,new
client var shots = 0

client remote fn shoot() {
    shots += 1
}

client remote fn shots_here() -> int {
    shots
}

test("her screen counts each shot") {
    let ana = await join("Ana")
    shoot(ana)
    shoot(ana)
    expect(await shots_here(ana) == 2)
}
```
