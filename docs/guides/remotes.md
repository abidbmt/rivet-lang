# Remotes

<!-- guide 20
job: the client asks, the server checks and answers
luau: RemoteEvents named by strings, every value checked by hand
-->

A client asks the server to do something; the server checks the ask and does it. The server tells a client something happened. That is what remotes are for.

In Luau, each is a RemoteEvent named by a string, and every server handler checks each value by hand, since a client can send anything. In Rivet, a remote is a function marked `server remote` or `client remote`. Rivet makes the RemoteEvent, checks every value, and packs the values into as few bytes as it can.

## A client asks the server

```rivet
enum Kind {
    Wall
    Tower
}

let PRICES = [Kind.Wall: 5, .Tower: 20]

@limit(per_second: 4)
server remote fn build(player: Player, kind: Kind, at: Vector3) {
    let price = PRICES[kind] ?? return

    Part(
        Name: "Building",
        Size: Vector3(4, if kind == .Tower { 10 } else { 4 }, 4),
        Position: at,
        Anchored: true,
        Parent: workspace,
    )

    print("{player.Name} built for {price}")
}
```

```luau,beside
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PRICES: { [string]: number } = { Wall = 5, Tower = 20 }

local buildRemote = Instance.new("RemoteEvent")
buildRemote.Name = "Build"
buildRemote.Parent = ReplicatedStorage

local calls: { [Player]: { at: number, count: number } } = {}

buildRemote.OnServerEvent:Connect(function(player, kind, at)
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

	-- A client can send anything: check every value by hand.
	if type(kind) ~= "string" or PRICES[kind] == nil then
		return
	end

	if typeof(at) ~= "Vector3" or at ~= at or at.Magnitude == math.huge then
		return
	end

	local part = Instance.new("Part")
	part.Name = "Building"
	part.Size = Vector3.new(4, if kind == "Tower" then 10 else 4, 4)
	part.Position = at
	part.Anchored = true
	part.Parent = workspace
	print(`{player.Name} built for {PRICES[kind]}`)
end)

Players.PlayerRemoving:Connect(function(player)
	calls[player] = nil
end)
```

A client calls it as a function, without the player, which Roblox gives the server:

```rivet
client {
    build(.Tower, Vector3(0, 0, 20))
}
```

```luau,beside
-- In a LocalScript
local build = ReplicatedStorage:WaitForChild("Build") :: RemoteEvent
build:FireServer("Tower", Vector3.new(0, 0, 20))
```

Before the function runs, the server checks that `kind` is one of the two cases and `at` is a `Vector3` of real numbers. A call that doesn't fit is dropped before any line runs, so the function's lines can trust their values. In Studio and in a test the server says so, the first time for each remote:

```text
the server dropped Ana's call of the remote "say": it holds a text of more than 200 characters
```

On a live server it says nothing, since anybody could fill the log with such calls.

What the checks cover, all the way in, through each field of a struct, each item of a list or map, and each case and its values:

- every value has its type, or is `nil` only where the type has `?`
- a number is a real one, not NaN or an infinity, and so is each number of a `Vector3`, `Vector2`, `CFrame` or `Color3`
- a vector has a length: Roblox's vectors are 32 bits, so that of `Vector3(1e30, 0, 0)` is infinite, and it is dropped
- a string is valid UTF-8 of at most 200 characters
- a list or map holds at most 200 items

`@limit` changes the caps and sets a rate:

| | |
|---|---|
| `@limit(per_second: 4)` | each player may call it 4 times a second; a call past that is dropped before anything else |
| `@limit(text: 500)` | the string value `text` may hold up to 500 characters |
| `@limit(pieces: 50)` | the list or map value `pieces` may hold up to 50 items |

```rivet
@limit(per_second: 1, text: 500)
server remote fn shout(player: Player, text: string) {
    print("{player.Name}: {text}")
}
```

```luau,beside
local shoutRemote = Instance.new("RemoteEvent")
shoutRemote.Name = "Shout"
shoutRemote.Parent = ReplicatedStorage

local lastShout: { [Player]: number } = {}

shoutRemote.OnServerEvent:Connect(function(player, text)
	local now = os.clock()

	if now - (lastShout[player] or -1) < 1 then
		return
	end

	lastShout[player] = now

	if type(text) ~= "string" or (utf8.len(text) or math.huge) > 500 then
		return
	end

	print(`{player.Name}: {text}`)
end)

Players.PlayerRemoving:Connect(function(player)
	lastShout[player] = nil
end)
```

The call is checked where it is written too. In Luau, `FireServer(player, kind, at)` sends the player as the kind, and the server drops every build with no word:

```rivet,fails
enum Kind {
    Wall
    Tower
}

server remote fn build(player: Player, kind: Kind) {
    print("{player.Name} builds a {kind}")
}

client {
    build(Players.LocalPlayer!, .Tower)
}
```

```text
main.rivet:11:11: error[remote]: a client calls `build` without the player: Roblox tells the server who called
  11 |     build(Players.LocalPlayer!, .Tower)
     |           ^^^^^^^^^^^^^^^^^^^^
    help: `build(.Tower)`
```

## The server tells clients

A `client remote fn` runs on a client. The server calls it with the player first, or with `.all` for every player:

```rivet
client var news = ""

client remote fn built(text: string) {
    news = text
}

on Players.entered |player| {
    built(player, "Welcome! Press B to build.")
}
```

```luau,beside
-- On the server
local builtRemote = Instance.new("RemoteEvent")
builtRemote.Name = "Built"
builtRemote.Parent = ReplicatedStorage

Players.PlayerAdded:Connect(function(player)
	builtRemote:FireClient(player, "Welcome! Press B to build.")
end)

-- In a LocalScript
local news = ""
local built = ReplicatedStorage:WaitForChild("Built") :: RemoteEvent

built.OnClientEvent:Connect(function(text: string)
	news = text
end)
```

Forgetting the player is a compile error; in Luau it stops the first time it runs:

```rivet,fails
client remote fn cooled(seconds: number) {
    print(seconds)
}

on Players.PlayerAdded |player| {
    cooled(3)
}
```

```text
main.rivet:6:5: error[side]: `cooled` runs on one player's client: name the player first
  6 |     cooled(3)
    |     ^^^^^^^^^
   help: `cooled(player, 3)`, or `cooled.all(3)` for every player
```

A client remote is for a moment: something happened to this player, or everyone sees a flash. State that every screen shows, such as a round's time, is a [`synced var`](synced.md) instead.

## An ask that gets an answer

A server remote can give back a value. The client waits for it with `await`:

```rivet
enum Opening {
    Rewarded(coins: int)
    Wait(seconds: int)
}

player struct Chest {
    opened_at: number = -60
}

@limit(per_second: 2)
server remote fn open_chest(player: Player) -> Opening {
    let chest = Chest.of(player) ?? return .Wait(60)
    let last = chest.opened_at

    if os.clock() - last < 60 {
        return .Wait(math.ceil(60 - (os.clock() - last)))
    }

    chest.opened_at = os.clock()
    Opening.Rewarded(coins: 25)
}

client fn open() {
    news = match await open_chest() {
        Rewarded(coins) => "+{coins} coins"
        Wait(seconds) => "the chest opens again in {seconds} s"
    }
}
```

```luau,beside
-- On the server
local openChest = Instance.new("RemoteFunction")
openChest.Name = "OpenChest"
openChest.Parent = ReplicatedStorage

local openedAt: { [Player]: number } = {}

openChest.OnServerInvoke = function(player)
	local now = os.clock()
	local last = openedAt[player] or -60

	if now - last < 60 then
		return "Wait", math.ceil(60 - (now - last))
	end

	openedAt[player] = now
	return "Rewarded", 25
end

Players.PlayerRemoving:Connect(function(player)
	openedAt[player] = nil
end)

-- In a LocalScript
local askChest = ReplicatedStorage:WaitForChild("OpenChest") :: RemoteFunction

local function open()
	local kind, value = askChest:InvokeServer()

	if kind == "Rewarded" then
		news = `+{value} coins`
	elseif kind == "Wait" then
		news = `the chest opens again in {value} s`
	end
end
```

The last line names `Opening.Rewarded` in full: a line that starts with `.` goes on from the line before it, as a method call.

Several values come back as a tuple, as a RemoteFunction's do in Luau:

```rivet
@limit(per_second: 2)
server remote fn buy(player: Player, item: string) -> (bool, string) {
    if item != "Speed" {
        return (false, "Item not found!")
    }

    (true, "Speed bought")
}

client fn shop() {
    let (ok, message) = await buy("Speed")
    news = if ok { message } else { "no: {message}" }
}
```

```luau,beside
-- On the server
local buyRemote = Instance.new("RemoteFunction")
buyRemote.Name = "Buy"
buyRemote.Parent = ReplicatedStorage

buyRemote.OnServerInvoke = function(_player, item)
	if item ~= "Speed" then
		return false, "Item not found!"
	end

	return true, "Speed bought"
end

-- In a LocalScript
local askBuy = ReplicatedStorage:WaitForChild("Buy") :: RemoteFunction

local function shop()
	local ok, message = askBuy:InvokeServer("Speed")
	news = if ok then message else `no: {message}`
end
```

None of them may be optional, since they travel as a list, which a `nil` would cut short: give back a struct, whose fields may be.

What the server sent that player before the answer arrives first. If the server drops the call, at a check or a limit, or stops inside it, the client's `await` stops, naming the line. The server never waits on a client, so a `client remote fn` gives back a value only to [a test](testing.md#players).

## State that only needs its newest value

`@latest` before a client remote sends it unreliably: a call may be lost, and the client runs only a call newer than the last it ran. Use it for a value the server changes every frame where only the latest matters, such as a gust it makes up as it goes. A time every side counts to, such as a round's end, is a `Moment` in a `synced var` instead, sent once ([a countdown everyone sees](screens.md#a-countdown-everyone-sees)):

```rivet
@latest
client remote fn show_wind(wind: Vector3) {
    news = "the wind blows {wind.Magnitude}"
}
```

```luau,beside
-- On the server
local windRemote = Instance.new("UnreliableRemoteEvent")
windRemote.Name = "Wind"
windRemote.Parent = ReplicatedStorage

local sent = 0

local function sendWind(wind: Vector3)
	sent += 1
	windRemote:FireAllClients(sent, wind)
end

-- In a LocalScript: one may be lost, and an older one may come later.
local windSent = ReplicatedStorage:WaitForChild("Wind") :: UnreliableRemoteEvent
local newest = 0

windSent.OnClientEvent:Connect(function(number: number, wind: Vector3)
	if number > newest then
		newest = number
		news = `the wind blows {wind.Magnitude}`
	end
end)
```

The newest still arrives: it is sent again reliably within 2 seconds, a player's first call goes reliably, and a player who joins gets the last `.all` call.

## What a remote can carry

Ints, numbers, strings, bools, Roblox's values (`Vector3`, `CFrame`, `Color3`, ...), Instances, enums, and lists, structs and maps of these, keyed by strings or enums. A client can't send a saved struct or an entity: send what they hold.

```rivet
enum Piece {
    Wall(height: int)
    Door(color: Color3)
    Torch
}

struct Plan {
    name: string?
    pieces: [Piece]
}

@limit(per_second: 1, pieces: 50)
server remote fn build_plan(player: Player, plan: Plan, pieces: [Piece]) {
    built(player, "{plan.pieces.len() + pieces.len()} pieces")
}
```

```luau,beside
local buildPlan = Instance.new("RemoteEvent")
buildPlan.Name = "BuildPlan"
buildPlan.Parent = ReplicatedStorage

local function isPiece(piece): boolean
	if type(piece) ~= "table" then
		return false
	end

	if piece.kind == "Wall" then
		return type(piece.height) == "number" and piece.height % 1 == 0
	elseif piece.kind == "Door" then
		return typeof(piece.color) == "Color3"
	end

	return piece.kind == "Torch"
end

local function arePieces(pieces, most: number): boolean
	if type(pieces) ~= "table" then
		return false
	end

	local count = 0

	for i, piece in pieces do
		count += 1

		if type(i) ~= "number" or count > most or not isPiece(piece) then
			return false
		end
	end

	return count == #pieces -- no holes
end

local function isPlan(plan): boolean
	if type(plan) ~= "table" then
		return false
	end

	if plan.name ~= nil and (type(plan.name) ~= "string" or (utf8.len(plan.name) or 201) > 200) then
		return false
	end

	return arePieces(plan.pieces, 200)
end

local lastPlan: { [Player]: number } = {}

buildPlan.OnServerEvent:Connect(function(player, plan, pieces)
	local now = os.clock()

	if now - (lastPlan[player] or -1) < 1 then
		return
	end

	lastPlan[player] = now

	if isPlan(plan) and arePieces(pieces, 50) then
		builtRemote:FireClient(player, `{#plan.pieces + #pieces} pieces`)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	lastPlan[player] = nil
end)
```

A generic struct or enum goes when what it holds there does. It is packed, and checked on arrival, as if it were written out for that type:

```rivet
struct Offer[T] {
    item: T
    price: int
}

client remote fn show_plans(offers: [Offer[Plan]]) {
    for offer in offers {
        print("{offer.item.name ?? "a plan"}: {offer.price}")
    }
}
```

You don't pack anything by hand. Where it sends fewer bytes, Rivet packs a remote's values into one buffer: ints as varints, enum cases as a byte, vectors as three 32-bit floats, an int field whose values the program bounds in the fewest bytes that hold them, and such fields, bools and cases next to each other in a struct as one number when that takes fewer bytes, so `face` (0 to 15) and `act` (0 to 7) share a byte. The server drops a client's call whose field is out of the bounds the program gives it. The code doesn't change.

A case sent without its value doesn't compile. In Luau, `{ kind = "Wall" }` goes out with no height, and the server's sums read `nil`:

```rivet,fails
enum Piece {
    Wall(height: int)
    Torch
}

server remote fn build_plan(player: Player, pieces: [Piece]) {
    print("{player.Name} sent {pieces.len()} pieces")
}

client {
    build_plan([.Wall, .Torch])
}
```

```text
main.rivet:11:17: error[values]: `Wall` holds values: `Piece.Wall(height)`
  11 |     build_plan([.Wall, .Torch])
     |                 ^^^^^
```

### How fine a number goes

A `number` takes eight bytes, and a `Vector3` twelve. A place that nobody can see move by a 256th of a stud can go in fewer: say so where the field is.

```rivet
let FINE = 1 / 256

struct Cart {
    @sent(nearest: FINE, turn: 1 / 1000)
    frame: CFrame

    @sent(nearest: FINE)
    speed: Vector3

    @sent(nearest: 0.01)
    fuel: number = 1

    -- For the server's own sums.
    @sent(never)
    pushed: Vector3 = Vector3(0, 0, 0)
}

@latest
client remote fn show_cart(cart: Cart) {
    news = "the cart is at {cart.frame.Position}, with {cart.fuel} left"
}
```

```luau,beside
local PLACE = 256
local TURN = 4000

local function pack(cart): buffer
	local b = buffer.create(12 + 1 + 6 + 6 + 1)
	local at, speed = cart.frame.Position, cart.speed

	buffer.writei32(b, 0, math.round(at.X * PLACE))
	buffer.writei32(b, 4, math.round(at.Y * PLACE))
	buffer.writei32(b, 8, math.round(at.Z * PLACE))

	-- The turn: the largest of the quaternion's four numbers is left out.
	local axis, angle = cart.frame:ToAxisAngle()
	local s = math.sin(angle / 2)
	local q = { axis.X * s, axis.Y * s, axis.Z * s, math.cos(angle / 2) }
	local most = 1

	for i = 2, 4 do
		if math.abs(q[i]) > math.abs(q[most]) then
			most = i
		end
	end

	buffer.writeu8(b, 12, most)
	local sign, place = if q[most] < 0 then -1 else 1, 13

	for i = 1, 4 do
		if i ~= most then
			buffer.writei16(b, place, math.round(q[i] * sign * TURN))
			place += 2
		end
	end

	-- One faster than 127 studs a second comes out wrong.
	buffer.writei16(b, 19, math.round(speed.X * PLACE))
	buffer.writei16(b, 21, math.round(speed.Y * PLACE))
	buffer.writei16(b, 23, math.round(speed.Z * PLACE))
	buffer.writeu8(b, 25, math.round(cart.fuel * 100))
	return b
end

-- And `unpack` on the other side, which has to be changed with it each time.
```

The server's own cart keeps its numbers whole: only what the client gets is rounded, so nothing the server adds up drifts. A small number takes fewer bytes than a large one, and none is ever too large. `turn` is how far a CFrame's turn may be off, in radians; without it the turn goes whole. `@sent(never)` leaves a field out, and the client has its default. Words like these hold in every remote and `synced var` that carries a `Cart`; what a server remote gives back goes whole.

An int needs no word. It is sent whole, in the fewest bytes that hold it.

### An Instance the player may not have yet

An Instance reaches a player a moment after the server makes it, and one far away only once they come near (`StreamingEnabled`). In Luau, a client that is sent a part made in the same moment gets `nil`. In Rivet, a client remote's function runs once every Instance it takes is there, so `chest: Part` is always a part:

```rivet
client remote fn unearthed(chest: Part) {
    chest.Color = Color3.fromRGB(255, 200, 60)
}

fn dig_up(player: Player, spot: Vector3) {
    let chest = Part(Position: spot, Parent: workspace)
    unearthed(player, chest)
}
```

```luau,beside
local unearthed = Instance.new("RemoteEvent")
unearthed.Name = "Unearthed"
unearthed.Parent = ReplicatedStorage

local function digUp(player: Player, spot: Vector3)
	local chest = Instance.new("Part")
	chest.Position = spot
	chest.Parent = workspace

	-- Sent as it is, it arrives as nil: the client doesn't have it yet.
	unearthed:FireClient(player, InstanceHandle.new(chest))
end

-- In a LocalScript
local dugUp = ReplicatedStorage:WaitForChild("Unearthed") :: RemoteEvent

dugUp.OnClientEvent:Connect(function(handle: InstanceHandle)
	local chest = handle:Wait(10)

	if chest ~= nil and chest:IsA("Part") then
		chest.Color = Color3.fromRGB(255, 200, 60)
	end
end)
```

The call waits 10 seconds. Then it is left out, and the first one left out of each remote is a warning in that player's console. Calls after it don't wait for it.

To run at once, with or without the Instance, take it as one that may be `nil`:

```rivet
client remote fn hurt(by: Model?) {
    print("hurt by {by?.Name ?? "something far away"}")
}
```

An Instance a server remote gives back is waited for too, by the same `await`. What a `synced var` holds may be `nil`, as `Model?`: a value everyone reads can't wait.

## Testing a remote

In a test, a server remote is called with the player first, and goes through the same checks and `@limit` as a client's call; `built.last(ana)` is the last value the client remote sent Ana. A `client remote fn` that gives back a value, `await her_bag(ana)`, tells the test what Ana's side holds. See [testing](testing.md).

## Where it is in the reference

[language.md, Server and client](../../language.md#server-and-client).
