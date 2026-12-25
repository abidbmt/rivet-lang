# 11. Events and waiting

## on

`on` runs its block each time an event fires, with the event's values named between bars:

```rivet
let pad = Part(
    Name: "Pad",
    Size: Vector3(8, 1, 8),
    Anchored: true,
    Parent: workspace,
)

on pad.Touched |hit| {
    print("{hit.Name} touched the pad")
}

on pad.entered |player| {
    print("{player.Name} stepped on the pad")
}

on Players.PlayerAdded |player| {
    print("{player.Name} is joining")
}

on Players.entered |player| {
    print("{player.Name} can play")
}
```

```luau,beside
local Players = game:GetService("Players")

local pad = Instance.new("Part")
pad.Name = "Pad"
pad.Size = Vector3.new(8, 1, 8)
pad.Anchored = true
pad.Parent = workspace

pad.Touched:Connect(function(hit)
	print(`{hit.Name} touched the pad`)
end)

-- Who is on the pad: Touched fires for each part of a body, many times.
local touching: { [Player]: number } = {}

local function playerOf(hit: BasePart): Player?
	local model = hit:FindFirstAncestorOfClass("Model")
	return if model then Players:GetPlayerFromCharacter(model) else nil
end

pad.Touched:Connect(function(hit)
	local player = playerOf(hit)

	if player == nil then
		return
	end

	touching[player] = (touching[player] or 0) + 1

	if touching[player] == 1 then
		print(`{player.Name} stepped on the pad`)
	end
end)

pad.TouchEnded:Connect(function(hit)
	local player = playerOf(hit)

	if player and touching[player] then
		touching[player] -= 1

		if touching[player] == 0 then
			touching[player] = nil
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	touching[player] = nil
end)

Players.PlayerAdded:Connect(function(player)
	print(`{player.Name} is joining`)
end)
```

`Touched` is Roblox's: it fires for every part that bumps the pad, many times a step. `entered` is Rivet's: it runs once when a player's body comes into the pad, and not again until they step off. It runs the same off Roblox, so a test can play it.

`PlayerAdded` is Roblox's too: it fires as a player starts joining, while their device may still be loading, or showing a pre-roll ad. `Players.entered` runs once they can play, so that is where play starts. `Players.playing()` is who can play now. For when they leave, `entered` gives a second name: `on Players.entered |player, stay|`, with `on stay.ended` inside ([joining and leaving](../guides/players.md#joining-and-leaving)).

A handler can leave out values it doesn't use, or all of them. An event a method gives works the same:

```rivet
on pad.GetPropertyChangedSignal("Color") {
    print("the pad is a new colour")
}
```

```luau,beside
pad:GetPropertyChangedSignal("Color"):Connect(function()
	print("the pad is a new colour")
end)
```

## Timers

`after(n)` runs its block once, `n` seconds later. The code after it goes on at once.

```rivet
on Players.entered |player| {
    after(5) {
        print("{player.Name} has been here 5 seconds")
    }
}
```

```luau,beside
Players.PlayerAdded:Connect(function(player)
	task.delay(5, function()
		print(`{player.Name} has been here 5 seconds`)
	end)
end)
```

`every(n)` runs its block every `n` seconds, the first `n` seconds on:

```rivet
every(1) {
    pad.Transparency = if pad.Transparency == 0 { 0.5 } else { 0 }
}
```

```luau,beside
task.spawn(function()
	local due = os.clock()

	while true do
		due += 1 -- from the last due time, so it doesn't fall behind
		task.wait(due - os.clock())
		pad.Transparency = if pad.Transparency == 0 then 0.5 else 0
	end
end)
```

It keeps its schedule from where it started: each turn runs in the first frame after it is due, so after a minute it has run 60 times, and the 60th is as close to the minute as the first was to a second. A loop that waits a second after each turn falls behind by up to a frame each time, half a second over 40 turns. A turn that stops ends that turn alone; the next still runs. `every` is written in Rivet, in Rivet's framework, and a function of yours can take lines after its call the same way ([lifetimes](../guides/lifetimes.md#a-function-that-lasts)).

## Waiting

Some calls wait: a data store's answer, `task.wait`, a model streaming in. While one waits, other code runs, so when it comes back the world may have changed: the player may have left, the part may be gone. In Luau nothing marks such a call. In Rivet each one is written with `await`, so you can see every place the world can change under you:

```rivet
fn count_down(seconds: int) {
    var left = seconds

    while left > 0 {
        print(left)
        await task.wait(1)
        left -= 1
    }
}
```

```luau,beside
local function countDown(seconds: number)
	for left = seconds, 1, -1 do
		print(left)
		task.wait(1)
	end
end
```

A function whose lines wait can wait itself, so its calls are written with `await` too. Leaving out an `await` is a compile error:

```rivet,fails
fn rest() {
    await task.wait(2)
}

fn round() {
    rest()
}
```

```text
main.rivet:6:5: error[await]: `rest` can wait, and other code runs meanwhile: write `await` before the call
  6 |     rest()
    |     ^^^^^^
```

### A change that waits loses nothing

A shop asks what a thing costs, and the answer takes a second. Meanwhile the player digs up a chest of 500 coins. `+=`, `-=` and the rest wait first, and then read and set the coins in one go, so the 500 stay:

```rivet
struct Wallet {
    coins: int = 100
}

fn price_of(item: int) -> int {
    await task.wait(1)
    item * 10
}

fn buy(wallet: Wallet, item: int) {
    wallet.coins -= await price_of(item)
}
```

```luau,beside
type Wallet = { coins: number }

local function priceOf(item: number): number
	task.wait(1)
	return item * 10
end

local function buy(wallet: Wallet, item: number)
	-- `wallet.coins -= priceOf(item)` reads the coins, waits, and sets them
	-- from what they were: the 500 are lost, and nothing says so.
	local price = priceOf(item)
	wallet.coins -= price
end
```

Written out, `wallet.coins = wallet.coins - await price_of(item)` reads the coins before it waits. That is an error, and `rivet fix` writes the line above.

## spawn

`spawn` runs its block on a thread of its own, at once, so the lines after it go on while it waits:

```rivet
spawn {
    await count_down(3)
    print("go")
}
```

```luau,beside
task.spawn(function()
	countDown(3)
	print("go")
end)
```

## Waiting for what isn't there yet

A character's parts, a model streaming in to a client, a player's `Backpack`: some things arrive a moment after you'd like. `await x as? T` waits until `x` holds every child that `T` names:

```rivet
on Players.PlayerAdded |player| {
    on player.CharacterAdded |body| {
        let character = await body as? Character ?? return
        character.Humanoid.WalkSpeed = 20
    }
}
```

```luau,beside
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(body)
		local humanoid = body:WaitForChild("Humanoid", 5)

		if humanoid and humanoid:IsA("Humanoid") then
			humanoid.WalkSpeed = 20
		end
	end)
end)
```

It gives `nil` if `body` is destroyed first, so a wait never outlives what it waits on, and one that waits more than 5 seconds warns once, naming its line and what is missing. Compare Luau's `WaitForChild`, which can wait forever.

It works for a model of your own too ([chapter 10](10-instances.md#types-for-your-own-models)), which on a client may arrive before its parts:

```rivet
type Chest = Model {
    Lid: BasePart {
        Hinge: HingeConstraint
    }
}

client {
    on workspace.ChildAdded |child| {
        let chest = await child as? Chest ?? return
        chest.Lid.Hinge.TargetAngle = 90
    }
}
```

```luau,beside
workspace.ChildAdded:Connect(function(child)
	if not child:IsA("Model") then
		return
	end

	local lid = child:WaitForChild("Lid", 5)
	local hinge = lid and lid:WaitForChild("Hinge", 5)

	if hinge and hinge:IsA("HingeConstraint") then
		hinge.TargetAngle = 90
	end
end)
```

## Handlers that end

A handler lives as long as its event, so a handler made inside a round, a life or a match must end with it. `until x` ends a handler, timer or `spawn` block when the Instance `x` is destroyed:

```rivet
fn start_match(seconds: int) {
    let arena = Folder(Name: "Arena", Parent: workspace)

    on RunService.Heartbeat until arena |dt| {
        print(dt)
    }

    after(seconds) until arena {
        print("time is up")
    }

    every(10) until arena {
        print("ten seconds more")
    }

    spawn until arena {
        await task.wait(seconds)
        arena.Destroy()
    }
}
```

```luau,beside
local RunService = game:GetService("RunService")

local function startMatch(seconds: number)
	local arena = Instance.new("Folder")
	arena.Name = "Arena"
	arena.Parent = workspace

	local beat = RunService.Heartbeat:Connect(function(dt)
		print(dt)
	end)

	local over = task.delay(seconds, function()
		print("time is up")
	end)

	local turns = task.spawn(function()
		while true do
			task.wait(10)
			print("ten seconds more")
		end
	end)

	-- Each thing started above, stopped by hand when the arena goes.
	arena.Destroying:Once(function()
		beat:Disconnect()
		task.cancel(turns)

		if coroutine.status(over) == "suspended" then
			task.cancel(over)
		end
	end)

	task.spawn(function()
		task.wait(seconds)
		arena:Destroy()
	end)
end
```

Rivet makes you say it: a handler inside a function, on an event that never ends, is a compile error without `until`, and so is an `every`, since each call would add one more and none would ever go.

```rivet,fails
fn start_match() {
    on RunService.Heartbeat |dt| {
        print(dt)
    }
}
```

```text
main.rivet:2:8: error[event]: this event never ends, and these lines can run more than once: each run adds a handler, and none is ever removed
  2 |     on RunService.Heartbeat |dt| {
    |        ^^^^^^^^^^^^^^^^^^^^
   help: say when it ends, as in `on RunService.Heartbeat until arena |dt| { }`, or move it to the top level
```

This is the work Maid, Janitor and Trove do in Luau, as part of the language. [Lifetimes and cleanup](../guides/lifetimes.md) has the rest: a `Lifetime` that code ends, `on life.ended`, an Instance made `until` one, and `defer`.

## Events of your own

A game's parts tell each other what happened. `event fn` names an event, with the values it carries and no body. Calling it fires it, `on` hears it, and `await` waits for the next:

```rivet
event fn honey_made(jars: int, by: string)

var stock = 0

on honey_made |jars, by| {
    stock += jars
    print("{by} made {jars}, {stock} in stock")
}

fn fill_hive(player: Player) {
    honey_made(2, player.Name)
}

fn first_jar() {
    let (jars, _) = await honey_made
    print("the first {jars} are in")
}
```

```luau,beside
-- With a signal library: what each signal carries is in a comment
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Packages.Signal)

local honeyMade = Signal.new() -- (jars: number, by: string)
local stock = 0

honeyMade:Connect(function(jars, by)
	stock += jars
	print(`{by} made {jars}, {stock} in stock`)
end)

local function fillHive(player: Player)
	honeyMade:Fire(2, player.Name)
end

local function firstJar()
	local jars = honeyMade:Wait()
	print(`the first {jars} are in`)
end
```

`pub event fn` lets the game's other files fire and hear it, so a shop and a quest need not know each other. The handlers run inside the call, oldest first, before it returns. (Roblox runs its own events' handlers newest first.) A handler inside a function says `until` what it lasts, as for any event that never ends.

A call with the wrong values is an error, where a signal library passes them on, and the handler stops somewhere else:

```rivet,fails
event fn honey_made(jars: int, by: string)

on honey_made |jars, by| {
    print("{by} made {jars}")
}

honey_made("Ana", 2)
```

```text
main.rivet:7:12: error[wrong-type]: expected int, and this is string
  7 | honey_made("Ana", 2)
    |            ^^^^^
main.rivet:7:19: error[wrong-type]: expected string, and this is int
  7 | honey_made("Ana", 2)
    |                   ^
   help: a string shows it in its `{ }`: `"{2}"`
```

So is a handler that names a value the event doesn't have, which in Luau is `nil`:

```rivet,fails
event fn honey_made(jars: int, by: string)

on honey_made |jars, by, flower| {
    print("{by} made {jars} from {flower}")
}
```

```text
main.rivet:3:26: error[event]: this event gives 2 values
  3 | on honey_made |jars, by, flower| {
    |                          ^^^^^^
main.rivet:4:35: error[no-name]: no name `flower` here
  4 |     print("{by} made {jars} from {flower}")
    |                                   ^^^^^^
   help: did you mean `Folder`?
```

## When something stops

A stop in a handler, timer, `spawn` or remote is shown with the Rivet lines it passed through and where its thread started, not the Luau's:

```text
rules.rivet:129: an int // by 0
  at rules.rivet:129, in share
  at market.rivet:27, in share_chest
  in the `spawn` at market.rivet:73
```

On the server, it also lists the last remote calls the server heard, with who sent them, so a bug that needs two players can be played again.

Next: [server and client](12-server-client.md).
