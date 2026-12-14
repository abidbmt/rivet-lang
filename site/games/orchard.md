# Game 14: Orchard

An orchard in late summer. Pick ripe fruit, bake pies and sell at the stall, and trade fruit with other players. Its tests run on real Roblox, with test players who join, pick, trade and leave.

## beside: A test with two players, on a real server
rivet: trading.rivet "a trade moves the fruit and the coins once"

`join("Ana")` brings a test player into a fresh server of the test place, with a saved struct of its own; `tell.last(ana)` reads what a client remote last sent them. `rivet test ../examples/orchard --roblox` runs it through Open Cloud. The game's Luau leaves tests out, so Rivet writes none here. By hand, a test can't make a Player, so the code under test takes stand-in tables, and the real thing is two clients in Studio's Test tab, played by hand.

```luau
-- Trading.spec.luau, with TestEZ. Players and saves are stand-ins: a Player can't be made in a test.
it("a trade moves the fruit and the coins once, however often it is accepted", function()
	local ana = { Name = "Ana", UserId = -1 }
	local bo = { Name = "Bo", UserId = -2 }
	Profiles.fake(ana, { basket = { Plum = 2 }, coins = 0, trades = 0 })
	Profiles.fake(bo, { basket = {}, coins = 30, trades = 0 })
	Sent.record() -- every FireClient, kept for the test to read
	Trading.offer(ana, bo, "Plum", 2, 12)
	expect(Sent.last(bo, "ShowOffer")).to.equal("Ana offers 2 Plums for 12 coins")
	Trading.accept(bo)
	Trading.accept(bo)
	expect(Profiles.dataOf(ana).coins).to.equal(12)
	expect(Profiles.dataOf(bo).coins).to.equal(18)
	expect(Trading.held(Profiles.dataOf(ana).basket, "Plum")).to.equal(0)
	expect(Trading.held(Profiles.dataOf(bo).basket, "Plum")).to.equal(2)
	expect(Profiles.dataOf(ana).trades).to.equal(1)
	expect(Sent.last(ana, "Tell")).to.equal("Bo paid 12 coins for 2 Plums")
end)
```

## slip: A save that may not be loaded
picking.rivet: `    let grower = Grower.of(cy)!` → `    let grower = Grower.of(cy)`

In Luau, a test that reads a save not yet loaded stops with "attempt to index nil", far from the line that forgot to wait for it.

## slip: A join that doesn't wait
picking.rivet: `    let bo = await join("Bo", at: tree.Position + Vector3(0, -8, 5))` → `    let bo = join("Bo", at: tree.Position + Vector3(0, -8, 5))`

In Luau, the test goes on before the player is in, and fails some runs and passes others.

## slip: A coin count compared with a string
picking.rivet: `    expect(grower.coins == 47)` → `    expect(grower.coins == "47")`

In Luau, the test fails, and the report says only that `47` is not `"47"`.
