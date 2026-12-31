# State every client sees

<!-- guide 30
job: a round, a scoreboard, a lot on sale, on every screen
luau: a remote per change, or ReplicaService, Replion
-->

The round's time left, the scoreboard, the lot on sale at an auction: state that lives on the server and that every player's screen shows. In Luau, you send it through a remote at each change, send it again to each player who joins, and keep the client's copy by hand, or use a library such as ReplicaService or Replion.

In Rivet, it is a `synced var`.

```rivet
struct Lot {
    name: string = "nothing yet"
    bid: int = 0
    leader: string? = nil
}

synced var lot = Lot()
synced var sales: [string] = []
```

```luau,beside
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

type Lot = { name: string, bid: number, leader: string? }

local lot: Lot = { name = "nothing yet", bid = 0 }
local sales: { string } = {}

local lotRemote = Instance.new("RemoteEvent")
lotRemote.Name = "Lot"
lotRemote.Parent = ReplicatedStorage

local salesRemote = Instance.new("RemoteEvent")
salesRemote.Name = "Sales"
salesRemote.Parent = ReplicatedStorage

Players.PlayerAdded:Connect(function(player) -- who joins late
	lotRemote:FireClient(player, lot)
	salesRemote:FireClient(player, sales)
end)
```

The server changes it as any `var`: set it, or change what it holds, through its name or any other name for the same struct or list.

```rivet
@limit(per_second: 4)
server remote fn raise(player: Player, by: int) {
    if by <= 0 {
        return
    }

    lot.bid += by
    lot.leader = player.Name
}

fn sell() {
    sales.push("{lot.name} for {lot.bid}")
    lot = Lot(name: "a brass key")
}
```

```luau,beside
local lotChanged = false

local function sendLot() -- once, however often the lot changes in this frame
	if lotChanged then
		return
	end

	lotChanged = true

	task.defer(function()
		lotChanged = false
		lotRemote:FireAllClients(lot)
	end)
end

local raiseRemote = Instance.new("RemoteEvent")
raiseRemote.Name = "Raise"
raiseRemote.Parent = ReplicatedStorage

raiseRemote.OnServerEvent:Connect(function(player, by)
	-- ...and at most 4 a second from each player, as in the remotes guide
	if type(by) ~= "number" or by % 1 ~= 0 or by <= 0 then
		return
	end

	lot.bid += by
	lot.leader = player.Name
	sendLot() -- forgotten here, every screen shows the old bid
end)

local function sell()
	table.insert(sales, `{lot.name} for {lot.bid}`)
	salesRemote:FireAllClients(sales)
	lot = { name = "a brass key", bid = 0 }
	sendLot()
end
```

Every client reads it as the server last sent it. A screen that reads it follows it, so it is set again when it changes ([screens](screens.md)):

```rivet
client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Lot", Parent: gui) {
        TextLabel(Text: "{lot.name}: {lot.bid} by {lot.leader ?? "nobody"}")

        for sale in sales {
            TextLabel(Text: sale)
        }
    }
}
```

```luau,beside
-- In a LocalScript
local screen = Instance.new("ScreenGui")
screen.Name = "Lot"

local lotLabel = Instance.new("TextLabel")
lotLabel.Text = "nothing yet: 0 by nobody"
lotLabel.Parent = screen
screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local lotSent = ReplicatedStorage:WaitForChild("Lot") :: RemoteEvent

lotSent.OnClientEvent:Connect(function(now: Lot)
	lotLabel.Text = `{now.name}: {now.bid} by {now.leader or "nobody"}`
end)

local saleLabels: { TextLabel } = {}
local salesSent = ReplicatedStorage:WaitForChild("Sales") :: RemoteEvent

salesSent.OnClientEvent:Connect(function(now: { string })
	for _, label in saleLabels do
		label:Destroy()
	end

	table.clear(saleLabels)

	for _, sale in now do
		local label = Instance.new("TextLabel")
		label.Text = sale
		label.Parent = screen
		table.insert(saleLabels, label)
	end
end)
```

## When it is sent

Once the code running now is done, each `synced var` that changed goes to every client, packed as a remote's values are, and only if it differs from what was sent last. So five changes in one handler send once, and a change back to the same value sends nothing. Several that changed are sent one after another, in the order in which they first changed. A player who joins gets each one at once.

## What a client can't do

A client can't change a `synced var`: the server's next send would undo it, so it is a compile error.

```rivet,fails
synced var round_left = 60

client {
    round_left = 0
}
```

```text
main.rivet:4:5: error[synced]: `round_left` is synced from the server to every client: a change here would be lost at its next send
  4 |     round_left = 0
    |     ^^^^^^^^^^^^^^
   help: change it on the server, from a server remote
```

A client starts with the value as declared, until the server first sends it. So the declared value can use only what both sides have: written values, not a function of the server's.

## What it can hold

What a client remote sends: ints, numbers, strings, bools, Roblox's values, Instances, enums (with values too), and lists, structs and maps of these keyed by strings or enums. An enum is a good fit for a round:

```rivet
enum Stage {
    Waiting
    Playing(left: int)
    Over(winner: string?)
}

synced var stage = Stage.Waiting

fn finish(winner: Player?) {
    stage = .Over(winner?.Name)
}
```

```luau,beside
type Stage =
	{ kind: "Waiting" }
	| { kind: "Playing", left: number }
	| { kind: "Over", winner: string? }

local stage: Stage = { kind = "Waiting" }

local stageRemote = Instance.new("RemoteEvent")
stageRemote.Name = "Stage"
stageRemote.Parent = ReplicatedStorage

Players.PlayerAdded:Connect(function(player)
	stageRemote:FireClient(player, stage)
end)

local function finish(winner: Player?)
	stage = { kind = "Over" :: "Over", winner = if winner then winner.Name else nil }
	stageRemote:FireAllClients(stage)
end
```

## Synced, or a client remote?

- **`synced var`** for state: what is true now, which a player who joins must see too.
- **[A client remote](remotes.md)** for a moment: a hit, a message for one player, a sound to play.
- **`Runner.mine`** for a player's own state while here, a field of their `player struct`, which only that player's client gets ([players](players.md#what-their-screen-shows-of-it-mine)).
- **`Purse.mine`** for a player's own saved struct, which only that player's client gets ([saving](saving.md)).

Every client gets the same value of a `synced var`. State for one player alone is their player struct's `.mine`, or their save's.

## Where it is in the reference

[language.md, Server and client](../../language.md#server-and-client).
