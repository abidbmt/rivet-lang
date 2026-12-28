# Game 14: Orchard

A sunny meadow with a dirt path, three rows of fruit trees and a stall with a striped awning. Apple,
pear and plum trees hang with fruit while ripe. Walk up to a ripe tree and click it to pick its crop
into your basket: 4 apples, 3 pears or 2 plums. The tree grows back in 15 seconds. Your basket holds
24. Click the stall to sell: it bakes every pie it can first, each from 3 apples, 2 pears and a plum,
for 40 coins, and buys the fruit left over at 2, 3 and 5 coins. Short of one fruit? Buttons on your
screen offer all you hold of a fruit to the nearest player, at a coin over the stall's price each. They
see the offer and accept or decline; the fruit and the coins change hands once, or not at all. Coins,
pies baked and trades are saved, and the pies name your title. About 710 lines of Rivet, in eight
files:

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | Fruit, prices, crops, pies, baskets, titles, and five tests off Roblox |
| [look.rivet](look.rivet) | Colors |
| [grower.rivet](grower.rivet) | The saved `Grower` with its leaderboard columns |
| [orchard.rivet](orchard.rivet) | The tag structs `Tree` and `Stall`, and the meadow, path, trees and stall |
| [picking.rivet](picking.rivet) | Picking and selling, one click the server hears, and three tests on Roblox |
| [trading.rivet](trading.rivet) | Offers between players, and four tests on Roblox with two players |
| [screen.rivet](screen.rivet) | Each player's screen, the offer panel, and the signs over trees and stall |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/orchard            # all twelve off Roblox, the seven that reach it on the stand-in server
cargo run -- test ../examples/orchard --roblox   # and those seven on a real server each too
cargo run -- place ../examples/orchard           # build/place.rbxl: open it in Studio and press Play
```

Saving needs a published place with Studio access to API services on. Trading needs two players:
in Studio, Test > Clients and Servers with 2 players.

The pains it removes ([pains.md](../../pains.md)):

28. **Testing means opening Studio; stand-ins are hard.** A test that reaches Roblox runs on a real
    Roblox server, from the command line, with test players. No stand-in, no Studio, and the save
    is Roblox's own data store:

```rivet
test("the stall bakes pies and sells the rest, and the coins are there next visit") {
    let stall = the_stall()!
    let cy = await join("Cy", at: stall.Position + Vector3(0, 0, 6))
    let grower = Grower.of(cy)!
    grower.basket = [.Apple: 4, .Pear: 2, .Plum: 2]
    press(cy, .MouseLeftButton, at: stall)
    expect(tell.last(cy) == "Baked 1 pies and sold the rest: +47 coins")
    expect(grower.coins == 47)
    await leave(cy)
    let back = await join("Cy")
    expect(Grower.of(back)!.coins == 47)
}
```

```luau
-- what it replaces: tests/roblox/starfall.luau, written by hand for game 12 (163 lines)
local function walker(id, name, at)
	store:RemoveAsync("player_" .. id)
	local p = A.player(id, name)
	local body = RealInstance.new("Model")
	...
	A.join(p)
	return p, root
end
local ava, ava_root = walker(9951, "Ava", Vector3.new(30, 3.5, 30))
check("two gatherers load", wait_for(function() return K.saves[ava] ~= nil end, 15))
check("with no dust", K.saves[ava].carried == 0)
```

29. **Multiplayer bugs are hard to reproduce.** Two players and a third leaving are three lines,
    and each test gets a fresh server, so a bug between players runs the same way every time:

```rivet
test("a trade moves the fruit and the coins once, however often it is accepted") {
    let ana = await join("Ana")
    let bo = await join("Bo")
    Grower.of(ana)!.basket = [.Plum: 2]
    Grower.of(bo)!.coins = 30
    offer(ana, bo, .Plum, 2, 12)
    accept(bo)
    accept(bo)
    expect(Grower.of(bo)!.coins == 18)
}
```

35. **No official build, test or CI command,** in part: `rivet test --roblox` is one command for
    every test, on and off Roblox, and its report names Rivet lines.

It also uses what earlier games built: saved structs (21), `@limit` on presses and remotes (16), checked
values (11), tag structs (26), and the screens that follow a `var` (40).
