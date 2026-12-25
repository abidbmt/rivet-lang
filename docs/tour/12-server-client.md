# 12. Server and client

A Roblox game runs on the server and on each player's client. In Luau they are separate scripts that talk through RemoteEvents named by strings. In Rivet they are one program, and the compiler splits it.

## Which side

The top level runs on the server. `client { }` runs on each player's client:

```rivet
print("the server starts")

client {
    let me = Players.LocalPlayer!
    print("{me.Name}'s client starts")
}
```

```luau,beside
-- ServerScriptService/Main.server.luau
print("the server starts")

-- StarterPlayerScripts/Main.client.luau
local Players = game:GetService("Players")
print(`{Players.LocalPlayer.Name}'s client starts`)
```

`client let`, `client var` and `client fn` live on the client; `server fn` stays on the server. A `let` of a plain value, such as a number, a string or an enum case, is on both sides, and so is a list or struct written out of them, such as a weapon's moves, or made by a function, `let field = farm()`, while no code changes it. One that the server's code changes is the server's. A function with neither mark runs on whichever side calls it.

```rivet
let MAX_SPEED = 24

client var boosted = false

client fn boost() {
    boosted = true
    let me = Players.LocalPlayer!
    let humanoid = me.Character?.Humanoid ?? return
    humanoid.WalkSpeed = MAX_SPEED
}
```

```luau,beside
-- ReplicatedStorage/Shared.luau, which both sides require
local Shared = { MAX_SPEED = 24 }

-- StarterPlayerScripts/Boost.client.luau
local boosted = false

local function boost()
	boosted = true
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		humanoid.WalkSpeed = Shared.MAX_SPEED
	end
end
```

Using a name on the wrong side is a compile error, where Luau would give `nil` at run time:

```rivet,fails
var round = 1

client {
    print(round)
}
```

```text
main.rivet:4:11: error[side]: `round` lives on the server, and this runs on the client
  4 |     print(round)
    |           ^^^^^
   help: a `synced var` is sent to every client each time it changes: `synced var round = 1`
```

## Remotes

A remote is a function one side calls and the other runs. Rivet makes the RemoteEvent, and both ends are names the compiler checks, not strings.

A `client remote fn` runs on a client. The server calls it with the player first, or with `.all` for every player. Here it sets a `client var` that a label on the player's screen shows:

```rivet
client var news = ""

client remote fn say(text: string) {
    news = text
}

on Players.entered |player| {
    say(player, "Welcome, {player.Name}")
}
```

```luau,beside
-- On the server
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local sayRemote = Instance.new("RemoteEvent")
sayRemote.Name = "Say"
sayRemote.Parent = ReplicatedStorage

Players.PlayerAdded:Connect(function(player)
	sayRemote:FireClient(player, `Welcome, {player.Name}`)
end)

-- In a LocalScript
local news = ""
local heard = ReplicatedStorage:WaitForChild("Say") :: RemoteEvent

heard.OnClientEvent:Connect(function(text: string)
	news = text
end)
```

A `server remote fn` runs on the server; a client calls it without its first value, the player who called:

```rivet
@limit(per_second: 4)
server remote fn place_wall(player: Player, at: Vector3) {
    Part(
        Name: "Wall",
        Size: Vector3(4, 6, 1),
        Position: at,
        Anchored: true,
        Parent: workspace,
    )

    say.all("{player.Name} built a wall")
}
```

```luau,beside
local placeWallRemote = Instance.new("RemoteEvent")
placeWallRemote.Name = "PlaceWall"
placeWallRemote.Parent = ReplicatedStorage

local calls: { [Player]: { at: number, count: number } } = {}

placeWallRemote.OnServerEvent:Connect(function(player, at)
	-- At most 4 calls a second from each player.
	local now = os.clock()
	local window = calls[player]

	if window == nil or now - window.at >= 1 then
		window = { at = now, count = 0 }
		calls[player] = window
	end

	window.count += 1

	if window.count > 4 then
		return
	end

	-- A client can send anything, NaN too.
	if typeof(at) ~= "Vector3" or at ~= at then
		return
	end

	local wall = Instance.new("Part")
	wall.Name = "Wall"
	wall.Size = Vector3.new(4, 6, 1)
	wall.Position = at
	wall.Anchored = true
	wall.Parent = workspace
	sayRemote:FireAllClients(`{player.Name} built a wall`)
end)

Players.PlayerRemoving:Connect(function(player)
	calls[player] = nil
end)
```

Before a line of the function runs, the server checks every value a client sent against its type, all the way into structs and lists, and drops a call that doesn't fit. A client can send anything, so in Luau every handler checks by hand; here none does. `@limit(per_second: 4)` drops a player's fifth call in a second.

And the client calls the server's remote as a function, its values checked by the compiler too:

```rivet
client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Feed", Parent: gui) {
        TextLabel(Text: news, Size: UDim2(1, 0, 0, 40))
    }

    place_wall(Vector3(0, 3, 10))
}
```

```luau,beside
-- In a LocalScript
local screen = Instance.new("ScreenGui")
screen.Name = "Feed"

local label = Instance.new("TextLabel")
label.Text = news
label.Size = UDim2.new(1, 0, 0, 40)
label.Parent = screen
screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

heard.OnClientEvent:Connect(function(text: string)
	label.Text = text -- set again by hand, wherever news changes
end)

local placeWall = ReplicatedStorage:WaitForChild("PlaceWall") :: RemoteEvent
placeWall:FireServer(Vector3.new(0, 3, 10))
```

The label's `Text` reads `news`, so it is set again each time `news` changes. `Players.LocalPlayer!` is the client's own player, which is always there on a client; `PlayerGui` arrives a moment after the player does, so it is awaited ([chapter 11](11-events.md)).

Renaming a remote renames every call, since they are names, not strings. Calling one with the wrong values is a compile error on the side that calls.

## A remote that answers

A server remote can give back a value. The client waits for it with `await`:

```rivet
let PRICES = ["wall": 5, "tower": 20]

server remote fn price_of(player: Player, item: string) -> int? {
    PRICES[item]
}

client fn show_price(item: string) {
    let price = await price_of(item) ?? return
    news = "a {item} costs {price}"
}
```

```luau,beside
-- On the server
local PRICES: { [string]: number } = { wall = 5, tower = 20 }

local priceOf = Instance.new("RemoteFunction")
priceOf.Name = "PriceOf"
priceOf.Parent = ReplicatedStorage

priceOf.OnServerInvoke = function(_player, item)
	return if type(item) == "string" then PRICES[item] else nil
end

-- In a LocalScript
local askPrice = ReplicatedStorage:WaitForChild("PriceOf") :: RemoteFunction

local function showPrice(item: string)
	local price = askPrice:InvokeServer(item)

	if price ~= nil then
		news = `a {item} costs {price}`
	end
end
```

A `client remote fn` gives back nothing to the game: the server never waits on a client. Only [a test](../guides/testing.md#players) asks one for a value.

## State every client sees

A `synced var` is the server's, and every client reads it as the server last sent it. The server changes it like any `var`, and Rivet sends each change once the code running now is done, only if it differs:

```rivet
synced var round_left = 60

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Round", Parent: gui) {
        TextLabel(Text: "{round_left} s left", Size: UDim2(0, 200, 0, 40))
    }
}
```

```luau,beside
-- On the server
local roundLeftRemote = Instance.new("RemoteEvent")
roundLeftRemote.Name = "RoundLeft"
roundLeftRemote.Parent = ReplicatedStorage

local roundLeft = 60

local function setRoundLeft(left: number)
	roundLeft = left
	roundLeftRemote:FireAllClients(left)
end

Players.PlayerAdded:Connect(function(player)
	roundLeftRemote:FireClient(player, roundLeft) -- who joins late
end)

-- In a LocalScript
local roundLabel = Instance.new("TextLabel")
roundLabel.Size = UDim2.new(0, 200, 0, 40)
roundLabel.Text = "60 s left"

local roundScreen = Instance.new("ScreenGui")
roundScreen.Name = "Round"
roundLabel.Parent = roundScreen
roundScreen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local roundChanged = ReplicatedStorage:WaitForChild("RoundLeft") :: RemoteEvent

roundChanged.OnClientEvent:Connect(function(left: number)
	roundLabel.Text = `{left} s left`
end)
```

The label follows `round_left`: when it changes, the text is set again, with no code to write. [Screens](../guides/screens.md) are built on this.

The guides go further: [remotes](../guides/remotes.md) and [state every client sees](../guides/synced.md).

Next: [files and packages](13-files.md).
