# A test plays players

Stand-in players and remotes were built by hand for each check. [Tests that play players](../tour/14-tests.md#tests-that-play-players)

```luau,before
local player = { Name = "Ana", UserId = 1 } -- a made-up player
```

```rivet,new
player struct Visitor {
    greeted: bool = false
}

on Visitor.added |_, visitor| {
    visitor.greeted = true
}

test("a visitor is greeted") {
    let ana = await join("Ana")
    expect(Visitor.of(ana)!.greeted)
}
```
