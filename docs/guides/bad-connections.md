# Bad connections

<!-- guide 100
job: what breaks for a player far from the server, seen in a test, and what to write instead
luau: playing with a friend abroad, `WaitForChild`, `pcall` around `InvokeServer`
-->

On your own computer, a message is there at once. For a player it takes time, each one a little different, and now and then one is lost and sent again. Players call it lag. Code that works in Studio then breaks, for them alone.

This guide shows how to see that before they do, and what to write for the five jobs it breaks.

| The job | Write |
|---|---|
| A client uses a part the server just made | [`on Crate.added`](#something-isnt-there-yet), not a remote that names it |
| A countdown | [a `Moment`](#say-when-not-how-long), sent once |
| A button that buys | [one ask at a time](#a-press-that-comes-twice), decided on the server |
| A value that changes every frame | [`@latest`](#what-changes-every-frame) |
| A dash, a shot, a blow | [`rivet.act`](#what-must-show-at-once) |

## See it first

`rivet test` can put every player far from the server:

```text
rivet test my-game --ping 150 --loss 2
```

Each message then takes 75 to 105 ms each way, and two in a hundred are lost. The run is the same every time, so a failure can be found again, and it takes no longer: the clock is the test's own.

A home's Wi-Fi also stops now and then: for a moment nothing arrives, and then all of it at once. `--pause 300` does that to every player, for 300 ms: the first time within five seconds, and then 5 to 15 seconds from one stop to the next:

```text
rivet test my-game --ping 40 --pause 300
```

`--verbose` says how often each player's line stopped. A test that counts exact steps can fail there with nothing wrong with the game: say in it how late a thing may be.

Run your tests this way as well as next to the server. Rivet runs its own [sword fight](../../tests/act-at-once) both ways on each change.

## Something isn't there yet

A part the server makes and a remote it sends don't always arrive in that order. This works next to the server, and stops for a player whose crate comes late:

```rivet
fn drop_crate(player: Player, name: string) {
    Part(Name: name, Anchored: true, Parent: workspace)
    dropped(player, name)
}

client remote fn dropped(name: string) {
    let crate = workspace.FindFirstChild(name)!
    print("{crate.Name} lands")
}

test("every crate is seen to land") {
    let ana = await join("Ana")

    for i in 1..20 {
        drop_crate(ana, "Crate {i}")
        await task.wait(0.1)
    }
}
```

```text
$ rivet test my-game --ping 150 --loss 2
FAIL  every crate is seen to land
      stopped with an error: on Ana's side: main.rivet:7: `workspace.FindFirstChild(name)` is nil
      it printed:
      Ana: Crate 1 lands
      Ana: Crate 2 lands
      Ana: Crate 3 lands
      Ana: Crate 4 lands
      Ana: Crate 5 lands
      [warning] Ana: main.rivet:7: `workspace.FindFirstChild(name)` is nil
        at main.rivet:7, in dropped
        in the remote `dropped`
      [warning] Ana: main.rivet:7: `workspace.FindFirstChild(name)` is nil
        at main.rivet:7, in dropped
        in the remote `dropped`
1 test: 0 passed, 1 failed
```

Don't send word of it. Tag the crate, and let each client hear when it is there. What the client needs to know goes in the tag's fields, which come with it:

```rivet,new
tag struct Crate: Part {
    coins: int = 10
}

fn drop_crate(name: string, coins: int) {
    Crate.add(Part(Name: name, Anchored: true, Parent: workspace), coins: coins)
}

client {
    on Crate.added |crate| {
        print("{crate.Name} lands with {crate.coins} coins")
    }
}

test("every crate is seen to land") {
    await join("Ana")

    for i in 1..20 {
        drop_crate("Crate {i}", coins: i)
        await task.wait(0.1)
    }

    await task.wait(1)
}
```

```luau,beside
-- On the server
local CollectionService = game:GetService("CollectionService")

local function dropCrate(name: string, coins: number)
	local crate = Instance.new("Part")
	crate.Name = name
	crate.Anchored = true
	crate:SetAttribute("Coins", coins)
	crate:AddTag("Crate")
	crate.Parent = workspace
end

-- In a LocalScript
local function onCrate(crate: Instance)
	print(`{crate.Name} lands with {crate:GetAttribute("Coins")} coins`)
end

CollectionService:GetInstanceAddedSignal("Crate"):Connect(onCrate)

for _, crate in CollectionService:GetTagged("Crate") do
	task.spawn(onCrate, crate)
end
```

```text
$ rivet test my-game --ping 150 --loss 2
ok    every crate is seen to land
1 test: 1 passed, 0 failed
1 test printed something: --verbose shows it
```

It holds for a player who joins later too, and for a part that streams in as they walk. For a model whose children you need, `await model as? Chest` waits for them: [Waiting for what isn't there yet](../tour/11-events.md#waiting-for-what-isnt-there-yet).

A remote can send the part itself, `crate: Part`, but where it hasn't come yet the client gets `nil` for it. Write `crate: Part?`, and Rivet has you say what happens then.

## Say when, not how long

A countdown sent each second is late by a different time each second. Here the client prints what it was told, beside the time that is really left:

```rivet,new
use rivet.time.{clock_to}

synced var ends = Moment.now()

client remote fn tick(left: int) {
    print("told {left}, and {clock_to(ends, places: 2)} is left")
}

test("a countdown") {
    let ana = await join("Ana")
    ends = Moment.now() + 5
    await task.wait(1)

    for i in 1..4 {
        tick(ana, 5 - i)
        await task.wait(1)
    }

    await task.wait(1)
}
```

```text
$ rivet test my-game --ping 150 --loss 2 --verbose
ok    a countdown
      it printed:
      Ana: told 4, and 0:03.90 is left
      Ana: told 3, and 0:02.90 is left
      Ana: told 2, and 0:01.72 is left
      Ana: told 1, and 0:00.90 is left
      sent: 10 bytes a second to each of 1 players, most 10, in 0.8 calls a second, over 6.3 s
      sent most: tick 7, synced_ends 2
      Ana's side: 17 Instances, 5 calls heard, 0 sent, 0 lost
1 test: 1 passed, 0 failed
```

The message that was lost and sent again is the one that is furthest off. So send the end, once, as a `Moment`: a time on the clock the server and every client share. Each screen counts down to it by itself, evenly, and a player who joins halfway sees the right time: [A countdown everyone sees](screens.md#a-countdown-everyone-sees).

`os.clock()` is not that clock. Each side counts its own, so a time from the server's means nothing on a client. Rivet doesn't mix the two up:

```rivet,fails
synced var ends = Moment.now()

fn start() {
    ends = os.clock() + 120
}
```

```text
main.rivet:4:12: error[wrong-type]: expected Moment, and this is number
  4 |     ends = os.clock() + 120
    |            ^^^^^^^^^^^^^^^^
```

## A press that comes twice

A player taps Buy, sees nothing for a while, and taps again. Two things keep them from paying twice. The server decides, from what it holds, in one go. And the client asks once at a time, and says that it is asking:

```rivet,new
player struct Purse {
    coins: int = 150
    torches: int = 0
}

@limit(per_second: 5)
server remote fn buy_torch(player: Player) -> bool {
    let purse = Purse.of(player) ?? return false

    if purse.coins < 60 {
        return false
    }

    purse.coins -= 60
    purse.torches += 1
    true
}

client var asking = false
client var news = ""

client fn buy() {
    if asking {
        return
    }

    asking = true

    defer {
        asking = false
    }

    news = if await buy_torch() { "A torch!" } else { "60 coins, and you have fewer" }
}

client fn buy_button() -> TextButton {
    let button = TextButton(Text: if asking { "..." } else { "Buy a torch" })

    on button.Activated {
        await buy()
    }

    button
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Name: "Shop", Parent: gui) {
        UIListLayout()
        buy_button()
        TextLabel(Text: news)
    }
}
```

```luau,beside
-- On the server
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

type Purse = { coins: number, torches: number, asked: number }
local purses: { [Player]: Purse } = {}

local function onPlayerAdded(player: Player)
	purses[player] = { coins = 150, torches = 0, asked = 0 }
end

Players.PlayerAdded:Connect(onPlayerAdded)

for _, player in Players:GetPlayers() do
	onPlayerAdded(player)
end

Players.PlayerRemoving:Connect(function(player)
	purses[player] = nil
end)

local buyTorch = Instance.new("RemoteFunction")
buyTorch.Name = "BuyTorch"
buyTorch.Parent = ReplicatedStorage

buyTorch.OnServerInvoke = function(player)
	local purse = purses[player]
	local now = os.clock()

	if purse == nil or now - purse.asked < 0.2 then
		return false
	end

	purse.asked = now

	if purse.coins < 60 then
		return false
	end

	purse.coins -= 60
	purse.torches += 1
	return true
end

-- In a LocalScript
local askTorch = ReplicatedStorage:WaitForChild("BuyTorch") :: RemoteFunction

local function buyButton(news: TextLabel): TextButton
	local button = Instance.new("TextButton")
	local asking = false
	button.Text = "Buy a torch"

	button.Activated:Connect(function()
		if asking then
			return
		end

		asking = true
		button.Text = "..."

		-- pcall, or an error on the way leaves the button off for good
		local ok, bought = pcall(askTorch.InvokeServer, askTorch)
		asking = false
		button.Text = "Buy a torch"
		news.Text = if ok and bought then "A torch!" else "60 coins, and you have fewer"
	end)

	return button
end
```

`defer` runs however the function ends. When the server drops an ask, at a check or a limit, the client's `await` stops there, and without the `defer` the button would stay off for good.

A test can tap twice. Ana has coins for two torches, and gets one:

```rivet
-- A test can't press a screen's button: this stands for the tap.
client remote fn tap() {
    await buy()
}

test("two quick taps buy one torch") {
    let ana = await join("Ana")
    tap(ana)
    await task.wait(0.05)
    tap(ana)
    await task.wait(1)
    expect(Purse.of(ana)!.torches == 1)
}
```

```text
$ rivet test my-game --ping 150 --loss 2
ok    two quick taps buy one torch
1 test: 1 passed, 0 failed
```

Leave out `await`, and Rivet says that other code runs meanwhile, which is the whole trap:

```rivet,fails
server remote fn buy_torch(player: Player) -> bool {
    player.HasVerifiedBadge
}

client fn buy() {
    let bought = buy_torch()
    print(if bought { "A torch!" } else { "No" })
}
```

```text
main.rivet:6:18: error[await]: `buy_torch` can wait, and other code runs meanwhile: write `await` before the call
  6 |     let bought = buy_torch()
    |                  ^^^^^^^^^^^
```

## What changes every frame

Remotes arrive in the order they were sent. So when one is lost, all after it wait until it has been sent again, and then come at once. `@latest` waits for nothing: a lost one is gone, and the next is newer anyway.

Here the server sends a wind twelve times, both ways. The client notes how long after the start each came, in milliseconds:

```rivet,new
synced var began = Moment.now()

client var in_order: [string] = []
client var newest: [string] = []

client fn ms() -> int {
    math.round((Moment.now() - began) * 1000)
}

client remote fn wind(gust: int) {
    in_order.push("{gust}: {ms()}")
}

@latest
client remote fn wind_now(gust: int) {
    newest.push("{gust}: {ms()}")
}

client remote fn say() {
    print("in order  {in_order.join(", ")}")
    print("newest    {newest.join(", ")}")
}

test("a wind") {
    let ana = await join("Ana")
    await task.wait(1)
    began = Moment.now()
    await task.wait(0.2)

    for gust in 1..12 {
        wind(ana, gust)
        wind_now(ana, gust)
        await task.wait(1 / 30)
    }

    await task.wait(2)
    say(ana)
    await task.wait(1)
}
```

```text
$ rivet test my-game --ping 150 --loss 2 --verbose
ok    a wind
      it printed:
      Ana: in order  1: 300, 2: 333, 3: 550, 4: 550, 5: 550, 6: 550, 7: 550, 8: 550, 9: 567, 10: 600, 11: 633, 12: 683
      Ana: newest    1: 300, 2: 317, 3: 350, 4: 417, 5: 417, 6: 467, 7: 500, 8: 550, 9: 550, 10: 600, 11: 633, 12: 667
      sent: 72 bytes a second to each of 1 players, most 72, in 5.5 calls a second, over 4.9 s
      sent most: wind_now 31, wind 29, wind_now! 5, synced_began 3, say 1
      Ana's side: 20 Instances, 27 calls heard, 0 sent, 0 lost
1 test: 1 passed, 0 failed
```

Use `@latest` only for a value where the next one makes the last one old. Something that happened once, such as a hit or a purchase, must arrive: that is a plain remote. How the two look beside Luau's is in [Remotes](remotes.md#state-that-only-needs-its-newest-value).

## What must show at once

An answer from the server takes a trip there and back. For a purchase, "..." is fine. For a dash or a shot it feels broken, so the player's own screen must act first and the server decide after. That is [`rivet.act`](at-once.md), and it does the rest of this page for you: presses that come late or twice, going back when the server disagrees, other players [drawn smoothly](others-move.md) between messages that don't come evenly.

One more thing changes when you are far away: you shoot at where someone was. `rivet.act` knows what the shooter's screen showed, `at.seen(other)` and `at.place(other)`, and judges the hit by that. It has a price, paid by whoever was hit: they can be hit just after they reach cover. So a game says how far back that goes. In [the farm](../../examples/farm/arena.rivet), a fight with rifles, it is three tenths of a second, `Rules(oldest: 18)`: who has reached cover is safe after that, however bad the shooter's line is ([how to choose it](cheating.md#4-how-old-may-a-shot-be)).

And when a player's line stops for a moment, what they did in it isn't lost: their things wait on the server for up to 0.3 seconds, and do it when it arrives ([what that costs](../../framework/act.md#limits)).

## Where to go next

- [Testing](testing.md#each-players-side): each player's side, and what the network between is.
- [Finding a bug](finding-a-bug.md), when a test fails and you don't see why.
- [Acting at once](at-once.md) and [Remotes](remotes.md).
