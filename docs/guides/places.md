# Several places

<!-- guide 300
job: a lobby and its matches, one folder with shared files
luau: a project for each place, and code copied between them
-->

A lobby where people meet, and a match somewhere else. On Roblox those are two places of one game, each with its own servers. In Luau you keep two projects and copy the shared code between them, or publish it as a package. In Rivet they are one folder: each place has its `main.rivet`, and everything beside them is shared.

```text
hill/
  rivet.toml          places = ["lobby", "match"]
  places.rivet        shared
  record.rivet        shared
  screen.rivet        shared
  lobby/main.rivet
  match/main.rivet
```

`rivet new hill lobby` makes this one, with players going to a match and back. This guide goes through what is in it.

## What both places have

A file next to `rivet.toml` is part of every place. A saved struct written there once is the same save in each, so a win in the match shows on the lobby's leaderboard:

```rivet
-- record.rivet
pub saved struct Record {
    @leaderboard
    wins: int = 0

    @leaderboard
    played: int = 0
}
```

```luau,beside
-- Record.luau, in both places: a package, or a copy to keep the same by hand
local Record = {}

-- The store's name and its shape have to match in every place, or a player's wins are lost.
Record.STORE = "Record"
Record.TEMPLATE = { wins = 0, played = 0 }

return Record
```

Each place reads it with the same line, `use record.{Record}`. A place's own file can't have the name of a shared one, so there is never a question which one you get.

## Going there

Roblox moves players with `TeleportAsync`. It can fail, and then the players are still here, so say so:

```rivet
-- places.rivet
use rivet.note.{tell}

-- Each place's id, from its page on Creator Hub once it is published; 0 until then.
let LOBBY_ID = 0
let MATCH_ID = 0

pub enum Place {
    Lobby
    Match
}

fn id_of(place: Place) -> int {
    match place {
        Lobby => LOBBY_ID
        Match => MATCH_ID
    }
}

-- Sends players to another place of the game, all to one server.
pub fn send(players: [Player], to: Place) {
    let id = id_of(to)

    if id == 0 {
        for player in players {
            tell(player, "Publish both places and put their ids in places.rivet to travel")
        }

        return
    }

    match catch await TeleportService.TeleportAsync(id, players) {
        Ok(_) => {}

        Err(message) => {
            for player in players {
                tell(player, "Couldn't travel: {message}")
            }
        }
    }
}

test("a place not published yet says how to travel") {
    let ana = await join("Ana")
    await send([ana], .Match)
    expect(tell.last(ana) == "Publish both places and put their ids in places.rivet to travel")
}
```

```luau,beside
-- Places.luau, in both places
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local tell = require(ReplicatedStorage.Tell)

local IDS = { Lobby = 0, Match = 0 }
local Places = {}

function Places.send(players: { Player }, to: "Lobby" | "Match")
	local id = IDS[to]

	if id == 0 then
		for _, player in players do
			tell(player, "Publish both places and put their ids in Places to travel")
		end

		return
	end

	local ok, message = pcall(function()
		return TeleportService:TeleportAsync(id, players)
	end)

	if not ok then
		for _, player in players do
			tell(player, `Couldn't travel: {message}`)
		end
	end
end

return Places
```

The lobby then sends everyone off:

```rivet
use places.{send}
use rivet.round.{count_down, wait_for_players}

synced var status = ""

spawn {
    loop {
        status = "Waiting for players"
        await wait_for_players(2)
        await count_down(15, |left| { status = "Match in {left}" })
        status = "Off to the match"
        await send(Players.playing(), .Match)
        await task.wait(5)
    }
}

client {
    let player = Players.LocalPlayer ?? return
    let gui = await player.PlayerGui ?? return

    ScreenGui(ResetOnSpawn: false, Parent: gui) {
        TextLabel(
            Size: UDim2(1, 0, 0, 40),
            Text: status,
        )
    }
}
```

```luau,beside
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Places = require(ReplicatedStorage.Places)

local status = Instance.new("StringValue")
status.Name = "Status"
status.Parent = ReplicatedStorage

while true do
	status.Value = "Waiting for players"

	while #Players:GetPlayers() < 2 do
		task.wait(0.25)
	end

	for left = 15, 1, -1 do
		status.Value = `Match in {left}`
		task.wait(1)
	end

	status.Value = "Off to the match"
	Places.send(Players:GetPlayers(), "Match")
	task.wait(5)
end

-- StarterPlayerScripts/Status.client.luau
local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, 0, 0, 40)
label.Parent = gui

local shown = ReplicatedStorage:WaitForChild("Status") :: StringValue
label.Text = shown.Value

shown.Changed:Connect(function(text)
	label.Text = text
end)

gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
```

```text
$ rivet test hill
ok    a place not published yet says how to travel
1 test: 1 passed, 0 failed
```

A teleport can also fail after the call, and Roblox then says so with `TeleportService.TeleportInitFailed`. A lobby that asks again, as this loop does, needs nothing more: whoever is still there goes with the next group.

## The usual slip

A place is an `enum`, not a number. So a place added later is an error where nobody gave it an id, and not a teleport to nowhere:

```rivet,fails
enum Place {
    Lobby
    Match
    Shop
}

fn id_of(place: Place) -> int {
    match place {
        Lobby => 1
        Match => 2
    }
}
```

```text
main.rivet:8:5: error[match]: this `match` misses `Shop`
  8 |     match place {
    |     ^^^^^^^^^^^^^
   help: add `Shop => ...`, or `_ => ...` for the rest
```

## What comes along

Nothing does by itself: the other place is another server, and starts from nothing.

| What | How |
|---|---|
| What a player owns: wins, coins, their gun | a `saved struct` in a shared file. [Saving](saving.md) has the new server wait until the old one has let go of the save |
| A wish: which map, which side | with the teleport, in `TeleportOptions.SetTeleportData` |
| Who plays with whom | send them in one call: `TeleportAsync` takes them all to one server |

A wish goes out with the players, and the other place asks for it when they come in:

```rivet
let MAPS = ["Hill", "Harbour", "Mill"]

-- In the lobby.
pub fn send_to_map(players: [Player], id: int, map: string) {
    let options = TeleportOptions()
    options.SetTeleportData(["map": map])

    match catch await TeleportService.TeleportAsync(id, players, options) {
        Ok(_) => {}
        Err(message) => { warn(message) }
    }
}

-- In the match: the map a player came for, and the first one when they came some other way.
fn map_for(player: Player) -> string {
    let joined = player.GetJoinData() as? [string: any] ?? return MAPS[1]
    map_in(joined["TeleportData"])
}

fn map_in(sent: any) -> string {
    let data = sent as? [string: any] ?? return MAPS[1]
    let map = data["map"] as? string ?? return MAPS[1]
    if MAPS.contains(map) { map } else { MAPS[1] }
}

test("a map nobody made is the first one") {
    expect(map_in(["map": "Mill"]) == "Mill")
    expect(map_in(["map": "Moon"]) == "Hill")
    expect(map_in(nil) == "Hill")
}
```

```luau,beside
local TeleportService = game:GetService("TeleportService")
local MAPS = { "Hill", "Harbour", "Mill" }

-- In the lobby.
local function sendToMap(players: { Player }, id: number, map: string)
	local options = Instance.new("TeleportOptions")
	options:SetTeleportData({ map = map })

	local ok, message = pcall(function()
		return TeleportService:TeleportAsync(id, players, options)
	end)

	if not ok then
		warn(message)
	end
end

-- In the match: the map a player came for, and the first one when they came some other way.
local function mapFor(player: Player): string
	local sent = player:GetJoinData().TeleportData

	if typeof(sent) == "table" and table.find(MAPS, sent.map) then
		return sent.map
	end

	return MAPS[1]
end
```

What comes in is `any`, and `as?` asks what it is before you use it.

Never send what matters this way. Roblox shows it to the player's client and doesn't lock it ([Roblox's page on teleports](https://create.roblox.com/docs/projects/teleport), read on 24 December 2026).

## Working on it

```text
rivet check hill          every place
rivet test hill           every place's tests, and the shared files'
rivet dev hill/match      one place, in Studio
rivet publish hill/match <the match's place id>
```

A change to a shared file is checked in every place that has it, so the match can't break the lobby unseen. When you publish one, publish the other too if a shared file changed: a player goes from one to the other, and both read the same saves.

Each place keeps its own map in its own `place/` folder, `match/place/`. [A game's files](../reference/project.md#several-places) has the exact rules.

## Where to go next

- [Saving](saving.md) and [Players](players.md).
- [A big game's files](big-games.md).
- [Shipping](shipping.md), for publishing.
