# Players

<!-- guide 10
job: what each player has, keeps and sees: their own state, the leaderboard, messages
luau: tables keyed by player, `leaderstats` folders, a remote per message
-->

What a player has while they are here, what they keep between visits, what the leaderboard shows, and a line on their screen. In Luau, that is a table keyed by player, cleared by hand in `PlayerRemoving`, a `leaderstats` folder of `IntValue`s kept in step by hand, and a remote and a label for messages.

## What a player has while here: player struct

A `player struct` is each player's own while they are in the game: made with its defaults as they join, and gone when they leave.

```rivet
player struct Runner {
    laps: int = 0
    boost_ready: Moment = Moment.now()
}

@limit(per_second: 4)
server remote fn boost(player: Player) {
    let runner = Runner.of(player) ?? return
    let now = Moment.now()

    if now < runner.boost_ready {
        return
    }

    runner.boost_ready = now + 5
    let humanoid = player.Character?.Humanoid ?? return
    humanoid.WalkSpeed += 8
}
```

```luau,beside
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

type Runner = { laps: number, boostReady: number }

local runners: { [Player]: Runner } = {}

local function onPlayerAdded(player: Player)
	runners[player] = { laps = 0, boostReady = workspace:GetServerTimeNow() }
end

for _, player in Players:GetPlayers() do -- those who joined first
	onPlayerAdded(player)
end

Players.PlayerAdded:Connect(onPlayerAdded)

Players.PlayerRemoving:Connect(function(player)
	runners[player] = nil -- forgotten, each player who left stays in memory
end)

local boostRemote = Instance.new("RemoteEvent")
boostRemote.Name = "Boost"
boostRemote.Parent = ReplicatedStorage

boostRemote.OnServerEvent:Connect(function(player)
	local runner = runners[player]
	local now = workspace:GetServerTimeNow()

	if runner == nil or now < runner.boostReady then
		return
	end

	runner.boostReady = now + 5
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		humanoid.WalkSpeed += 8
	end
end)
```

`Runner.of(player)` gives it, or `nil` for a player who isn't here. `on Runner.added` runs for each player as theirs is made. `Runner.reset()` puts every player's back to its defaults, for a new round:

```rivet
on Runner.added |player, runner| {
    print("{player.Name} starts with {runner.laps} laps")
}

fn new_round() {
    Runner.reset()
}
```

```luau,beside
local function newRound()
	for _, runner in runners do
		runner.laps = 0
		runner.boostReady = workspace:GetServerTimeNow() -- and each field added later
	end
end
```

It is the server's, and it can't be made with `Runner()`, copied or sent. No map keyed by player to clear when they leave, so none that leaks.

## What lasts one life: `until life`

A field that ends `until life` goes back to its default each time the player's character dies, is removed or goes as they leave. A disguise, a combo or a cooldown is set back with no `Died` handler to write:

```rivet
player struct Thief {
    coins: int = 0
    disguised: bool = false until life
    combo: int = 0 until life
}

server remote fn disguise(player: Player) {
    let thief = Thief.of(player) ?? return
    thief.disguised = true
}
```

```luau,beside
type Thief = { coins: number, disguised: boolean, combo: number }

local thieves: { [Player]: Thief } = {}

local function endLife(player: Player)
	local thief = thieves[player]

	if thief then
		thief.disguised = false
		thief.combo = 0
	end
end

Players.PlayerAdded:Connect(function(player)
	thieves[player] = { coins = 0, disguised = false, combo = 0 }

	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid") :: Humanoid

		humanoid.Died:Once(function()
			endLife(player)
		end)
	end)

	player.CharacterRemoving:Connect(function()
		endLife(player)
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	thieves[player] = nil
end)
```

It goes back once each life, after the game's own handlers of the death have run, so they still read the life's values. A client's `.mine` and the leaderboard follow it back. `Thief.reset()` still sets every field back, `until life` ones too, for a new round.

## What their screen shows of it: `.mine`

On a client, `Runner.mine` is its own player's `Runner`, as the server last sent it. The server sends the fields client code reads, once the code that changed them is done, and all of them as the player joins, so no remote is written to keep the client's copy, and a screen that reads it follows it ([screens](screens.md)):

```rivet
client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Boost", ResetOnSpawn: false, Parent: gui) {
        TextLabel(Text: "{Runner.mine.laps} laps")
        TextLabel(Text: if Moment.now() < Runner.mine.boost_ready { "Boost charging" } else { "Boost ready" })
    }
}
```

```luau,beside
-- On the server: called after every change to a runner
local runnerRemote = Instance.new("RemoteEvent")
runnerRemote.Name = "Runner"
runnerRemote.Parent = ReplicatedStorage

local function sendRunner(player: Player)
	runnerRemote:FireClient(player, runners[player])
end

-- In a LocalScript
local RunService = game:GetService("RunService")

local mine: Runner = { laps = 0, boostReady = 0 }
local screen = Instance.new("ScreenGui")
screen.Name = "Boost"
screen.ResetOnSpawn = false

local laps = Instance.new("TextLabel")
laps.Text = "0 laps"
laps.Parent = screen

local ready = Instance.new("TextLabel")
ready.Parent = screen
screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local changed = ReplicatedStorage:WaitForChild("Runner") :: RemoteEvent

changed.OnClientEvent:Connect(function(runner: Runner)
	mine = runner
	laps.Text = `{mine.laps} laps`
end)

RunService.PreRender:Connect(function()
	local charging = workspace:GetServerTimeNow() < mine.boostReady
	ready.Text = if charging then "Boost charging" else "Boost ready"
end)
```

A time both sides read is a `Moment`, not `os.clock()`, which each side counts on its own. Only that player's client gets it; what every client sees is a [`synced var`](synced.md). A client can't change its copy, since the next send would undo it, and a field it reads holds what a save can, or a player. Any other Instance stays on the server, since a client may not have it; every client has every player.

A party's members, who asked a player in, who is ready: each is a `Player`, and the screen reads it as one, with no names or user ids kept beside it.

```rivet
player struct Partying {
    members: [Player] = []
    asked_by: Player? = nil
}

@limit(per_second: 2)
server remote fn ask(player: Player, who: Player) {
    let theirs = Partying.of(who) ?? return
    theirs.asked_by = player
}

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Party", Parent: gui) {
        TextLabel(Text: if let by = Partying.mine.asked_by { "{by.DisplayName} asks you in" } else { "" })

        for member in Partying.mine.members {
            TextLabel(Text: member.DisplayName)
        }
    }
}
```

A player goes as their user id and the client finds them again. One who has left by then drops out of a list, a set or a map, and a `Player?` is `nil`.

A field that holds a `Moment` takes no other clock's time. In Luau both are numbers: the server's `os.clock()` reaches the client as a time its own clock never shows, and the bar says the boost is ready while the server still refuses it.

```rivet,fails
player struct Runner {
    boost_ready: Moment = Moment.now()
}

on Runner.added |player, runner| {
    runner.boost_ready = os.clock() + 5
}
```

```text
main.rivet:6:26: error[wrong-type]: expected Moment, and this is number
  6 |     runner.boost_ready = os.clock() + 5
    |                          ^^^^^^^^^^^^^^
```

And `.mine` is the client's, so the server can't read it by mistake:

```rivet,fails
player struct Runner {
    laps: int = 0
}

on Players.entered {
    print(Runner.mine.laps)
}
```

```text
main.rivet:6:11: error[side]: `Runner.mine` is a client's copy of its own player's; this runs on the server
  6 |     print(Runner.mine.laps)
    |           ^^^^^^^^^^^
   help: the server reads a player's with `Runner.of(player)`
```

## What a player keeps: saved struct

A `saved struct` is kept between visits ([saving](saving.md)). The two go together: a race's laps are a `player struct`, a player's coins a `saved struct`. Coins that go from one player to another go with `trade`, which changes both saves or neither ([trades between players](saving.md#trades-between-players)).

## The leaderboard

`@leaderboard` before a field of a saved struct or a player struct puts it on Roblox's leaderboard, the list of players in the top corner, in a column that follows the field:

```rivet
saved struct Racer {
    @leaderboard
    wins: int = 0

    @leaderboard("Best lap")
    best_lap: number = 0

    coins: int = 0

    @leaderboard
    fn rank(self) -> string {
        if self.wins >= 10 { "Pro" } else { "Rookie" }
    }
}

fn finish(player: Player, lap: number) {
    let racer = Racer.of(player) ?? return
    racer.wins += 1

    if racer.best_lap == 0 or lap < racer.best_lap {
        racer.best_lap = lap
    }
}
```

```luau,beside
-- The saves are ProfileStore's, as in the saving guide.
local profiles: { [Player]: any } = {}
local columns: { [Player]: { wins: IntValue, best: NumberValue, rank: StringValue } } = {}

local function rankOf(wins: number): string
	return if wins >= 10 then "Pro" else "Rookie"
end

local function addColumns(player: Player, data)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats" -- this name exactly, or nothing shows

	local wins = Instance.new("IntValue")
	wins.Name = "Wins"
	wins.Value = data.wins
	wins.Parent = stats

	local best = Instance.new("NumberValue")
	best.Name = "Best lap"
	best.Value = data.bestLap
	best.Parent = stats

	local rank = Instance.new("StringValue")
	rank.Name = "Rank"
	rank.Value = rankOf(data.wins)
	rank.Parent = stats

	stats.Parent = player
	columns[player] = { wins = wins, best = best, rank = rank }
end

local function finish(player: Player, lap: number)
	local profile, shown = profiles[player], columns[player]

	if profile == nil or shown == nil then
		return
	end

	local data = profile.Data
	data.wins += 1
	shown.wins.Value = data.wins
	shown.rank.Value = rankOf(data.wins)

	if data.bestLap == 0 or lap < data.bestLap then
		data.bestLap = lap
		shown.best.Value = lap
	end
end
```

The column is named from the field, `best_lap` as "Best lap", or as `@leaderboard("...")` says, and the columns come in the order of the fields. A field on it is an `int`, a `number`, a `string` or a `bool`. A method that takes `self` alone can be a column too, worked out again when a field changes.

## A line on a player's screen

Rivet's framework has it: `tell(player, text)` shows a player a line for 4 seconds, and `tell.all(text)` shows everyone. On a client, `note` is the line now, `""` when there is none:

```rivet
use rivet.note.{tell, note}

on Players.entered |player| {
    tell(player, "Welcome, {player.Name}!")
}

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Note", ResetOnSpawn: false, Parent: gui) {
        TextLabel(Text: note, Size: UDim2(0, 300, 0, 40), Visible: note != "")
    }
}
```

```luau,beside
-- On the server
local tellRemote = Instance.new("RemoteEvent")
tellRemote.Name = "Tell"
tellRemote.Parent = ReplicatedStorage

Players.PlayerAdded:Connect(function(player)
	tellRemote:FireClient(player, `Welcome, {player.Name}!`)
end)

-- In a LocalScript
local noteScreen = Instance.new("ScreenGui")
noteScreen.Name = "Note"
noteScreen.ResetOnSpawn = false

local noteLabel = Instance.new("TextLabel")
noteLabel.Size = UDim2.new(0, 300, 0, 40)
noteLabel.Visible = false
noteLabel.Parent = noteScreen
noteScreen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local told = ReplicatedStorage:WaitForChild("Tell") :: RemoteEvent
local newest = 0

told.OnClientEvent:Connect(function(text: string)
	newest += 1
	local this = newest
	noteLabel.Text = text
	noteLabel.Visible = true

	task.delay(4, function()
		if this == newest then -- a newer line has its own 4 seconds
			noteLabel.Visible = false
		end
	end)
end)
```

## Waiting for players

`wait_for_players(count)` waits until that many players can play, and `count_down(seconds, shown)` waits a second at a time, giving `shown` what is left, 0 last. That suits the few seconds before a start. A round's own clock is a `Moment`, sent once ([a countdown everyone sees](screens.md#a-countdown-everyone-sees)):

```rivet
use rivet.round.{count_down, wait_for_players}

synced var countdown = 0

fn start_race() {
    await wait_for_players(2)
    await count_down(10, |left| { countdown = left })
    tell.all("Go!")
    new_round()
}
```

```luau,beside
local countdownRemote = Instance.new("RemoteEvent")
countdownRemote.Name = "Countdown"
countdownRemote.Parent = ReplicatedStorage

local function startRace()
	while #Players:GetPlayers() < 2 do
		Players.PlayerAdded:Wait()
	end

	for left = 10, 0, -1 do
		countdownRemote:FireAllClients(left)

		if left > 0 then
			task.wait(1)
		end
	end

	tellRemote:FireAllClients("Go!")
	newRound()
end
```

## Joining and leaving

`on Players.entered |player, stay|` runs once a player can play, and first for everyone who can already. `stay` is a `Lifetime` that ends as they leave, so what must happen then goes in `on stay.ended`, the job of Luau's `PlayerRemoving`. `Players.playing()` is who can play now, and `find` gives the other one:

```rivet,new
use rivet.note.{tell}

var duel: Lifetime? = nil

on Players.entered |player, stay| {
    tell.all("{player.Name} is here")

    on stay.ended {
        tell.all("{player.Name} left")
        duel?.end()
    }
}

fn rival_of(player: Player) -> Player? {
    Players.playing().find(|other| other != player)
}

fn start_duel(first: Player, second: Player) {
    let now = Lifetime()
    duel = now
    tell.all("{first.Name} against {second.Name}")

    after(30) until now {
        tell.all("Time!")
        now.end()
    }
}
```

```luau,beside
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local tellRemote = Instance.new("RemoteEvent")
tellRemote.Name = "Tell"
tellRemote.Parent = ReplicatedStorage

local timer: thread? = nil

local function onEntered(player: Player)
	tellRemote:FireAllClients(`{player.Name} is here`)
end

for _, player in Players:GetPlayers() do -- those who joined first
	task.spawn(onEntered, player)
end

Players.PlayerAdded:Connect(onEntered)

Players.PlayerRemoving:Connect(function(player)
	tellRemote:FireAllClients(`{player.Name} left`)

	if timer ~= nil then
		task.cancel(timer)
		timer = nil
	end
end)

local function rivalOf(player: Player): Player?
	for _, other in Players:GetPlayers() do
		if other ~= player then
			return other
		end
	end

	return nil
end

local function startDuel(first: Player, second: Player)
	tellRemote:FireAllClients(`{first.Name} against {second.Name}`)

	timer = task.delay(30, function()
		timer = nil
		tellRemote:FireAllClients("Time!")
	end)
end
```

The timer is tied to the duel, so when somebody leaves, ending the duel ends it too, with whatever else was made `until` it. What a game keeps for each player needs nothing here: a `player struct` and a `saved struct` see to themselves.

## Where it is in the reference

[language.md, Players](../../language.md#players), and [Rivet's framework](../../language.md#rivets-framework).
