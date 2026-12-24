# What Rivet is

Rivet is a language for Roblox games. You write `.rivet` files; Rivet checks the whole game, finds the mistakes before anyone plays, and writes the Luau that Roblox runs. You keep Roblox's own API, Studio, and everything you know about parts, events and services.

Here is a whole script: a coin to pick up, a count that is kept between visits, and a column on the leaderboard. Beside it is the same thing in Luau, written with care:

```rivet
saved struct Purse {
    @leaderboard
    coins: int = 0
}

let coin = Part(
    Size: Vector3(3, 3, 3),
    Position: Vector3(0, 3, 0),
    Color: Color3.fromRGB(255, 200, 40),
    Anchored: true,
    Parent: workspace,
)

on coin.entered |player| {
    let purse = Purse.of(player) ?? return
    purse.coins += 1
}
```

```luau,beside
-- With ProfileStore, which keeps two servers from writing one save.
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ProfileStore = require(ServerScriptService.ProfileStore)

local store = ProfileStore.New("Purse", { coins = 0 })
local profiles: { [Player]: any } = {}
local columns: { [Player]: IntValue } = {}

local coin = Instance.new("Part")
coin.Size = Vector3.new(3, 3, 3)
coin.Position = Vector3.new(0, 3, 0)
coin.Color = Color3.fromRGB(255, 200, 40)
coin.Anchored = true
coin.Parent = workspace

local function onPlayerAdded(player: Player)
	local profile = store:StartSessionAsync(tostring(player.UserId), {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if profile == nil then
		player:Kick("Your data could not be loaded. Please rejoin.")
		return
	end

	profile:AddUserId(player.UserId)
	profile:Reconcile()

	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		player:Kick("Your data was loaded on another server. Please rejoin.")
	end)

	if player.Parent ~= Players then
		profile:EndSession()
		return
	end

	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"

	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = profile.Data.coins
	coins.Parent = stats

	stats.Parent = player
	columns[player] = coins
	profiles[player] = profile
end

for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end

Players.PlayerAdded:Connect(onPlayerAdded)

Players.PlayerRemoving:Connect(function(player)
	local profile = profiles[player]
	columns[player] = nil

	if profile ~= nil then
		profile:EndSession()
	end
end)

-- Every part of a body touches the coin: a player counts once until all of them left.
local touching: { [Player]: number } = {}

local function playerOf(part: BasePart): Player?
	local character = part:FindFirstAncestorOfClass("Model")
	return if character then Players:GetPlayerFromCharacter(character) else nil
end

coin.Touched:Connect(function(part)
	local player = playerOf(part)

	if player == nil then
		return
	end

	touching[player] = (touching[player] or 0) + 1
	local profile = profiles[player]

	if touching[player] > 1 or profile == nil then
		return
	end

	profile.Data.coins += 1
	columns[player].Value = profile.Data.coins
end)

coin.TouchEnded:Connect(function(part)
	local player = playerOf(part)

	if player ~= nil and touching[player] ~= nil then
		touching[player] = if touching[player] > 1 then touching[player] - 1 else nil
	end
end)

Players.PlayerRemoving:Connect(function(player)
	touching[player] = nil
end)
```

**Try it** opens a sample in the playground, where you change the Rivet and see the Luau it becomes. Nothing to install.

A slip is found when you build, with the line and the fix, not by a player:

```rivet,fails
saved struct Purse {
    coins: int = 0
}

let coin = Part(Parent: workspace)

on coin.entered |player| {
    let purse = Purse.of(player) ?? return
    purse.cions += 1
}
```

```text
main.rivet:9:11: error[no-member]: `Purse` has no field `cions`
  9 |     purse.cions += 1
    |           ^^^^^
   help: did you mean `coins`?
```

## What you get

- **The compiler knows the whole game**: your types, Roblox's API, which code runs on the server and which on a player's screen, what may be `nil`, and what waits.
- **What every game needs is in the language**: [saves](guides/saving.md), [remotes](guides/remotes.md) that are checked on arrival, [state every client sees](guides/synced.md), [screens](guides/screens.md) that follow it, [controls](guides/input.md) for every device, and cleanup when [something ends](guides/lifetimes.md).
- **[Tests](guides/testing.md) that play players**, on your computer in seconds or on a real Roblox server.
- **Luau stays in reach**: use [Wally packages and your own modules](guides/packages.md), and read the Luau Rivet writes any time.

Rivet is private, and nothing in it is stable until its owner says it goes public. These pages change with it: every sample is compiled by Rivet's own tests, so a page never shows code that Rivet no longer reads.

## Where to start

- **You have a quarter of an hour.** [Rivet in 15 minutes](in-15-minutes.md) makes a small game, a piece a minute.
- **You want to try it now.** Take [the tour](tour/README.md): fifteen short chapters, each sample open to change in the playground. It puts the Luau you know beside each form.
- **You want it on your computer.** [Get started](start.md): install it, make a game, see it in Studio.
- **You are building something specific.** The [guides](guides/README.md) take one job each: players, remotes, saving, screens, input, tests.
- **You need one answer.** Search, at the top of the list of pages, by Rivet's word, by Luau's (`RemoteEvent`, `task.wait`) or by an error's text. The [reference](reference/README.md) has every form, command and file, and [Errors explained](errors.md) what the common errors mean.
- **You want to see what the language has.** [What Rivet has today](today.md) shows every form in a few lines each, with where it is taught. [What changed](changed.md) has every change to how Rivet looks, before and after, newest first.
- **You add to a game that is there.** `rivet uses <game> <name>` lists every place that uses a name. For an enum it also lists each `_`, `else` and test that would take a new case without a word, which a text search can't tell you. [Its page](reference/commands.md#rivet-uses-project-name).
- **You want it to read well.** [The style guide](style.md) says how good Rivet is written.

## The pages

**[Rivet in 15 minutes](in-15-minutes.md)**: a shooting range, from a first line to a test that plays it.

**[Get started](start.md)**: install, `rivet setup`, `rivet new`, `rivet dev`, your editor, and updating.

**[The tour](tour/README.md)**, from a first script to a whole game:

1. [A first script](tour/01-first-script.md)
2. [Values and types](tour/02-values.md)
3. [Functions](tour/03-functions.md)
4. [Control flow](tour/04-control-flow.md)
5. [Structs](tour/05-structs.md)
6. [Enums and match](tour/06-enums.md)
7. [Nil and optional values](tour/07-nil.md)
8. [Lists, maps, sets and tuples](tour/08-collections.md)
9. [Results and errors](tour/09-results.md)
10. [Instances](tour/10-instances.md)
11. [Events and waiting](tour/11-events.md)
12. [Server and client](tour/12-server-client.md)
13. [Files and packages](tour/13-files.md)
14. [Tests](tour/14-tests.md)
15. [A whole game](tour/15-a-whole-game.md)

**[Guides](guides/README.md)**: [players](guides/players.md), [remotes](guides/remotes.md), [state every client sees](guides/synced.md), [saving](guides/saving.md), [acting at once](guides/at-once.md), [what others move](guides/others-move.md), [a car on a hilly field](guides/cars.md), [a soldier with a rifle](guides/soldier.md), [a sword fight](guides/swords.md), [bad connections](guides/bad-connections.md), [screens](guides/screens.md), [text for players](guides/text.md), [input](guides/input.md), [the first minutes](guides/first-minutes.md), [animations and sounds](guides/assets.md), [tags and attributes](guides/tags.md), [areas and hits](guides/areas.md), [a camera](guides/camera.md), [lifetimes and cleanup](guides/lifetimes.md), [many things at once](guides/entities.md), [a number with several causes](guides/causes.md), [a crowd that finds its way](guides/crowds.md), [what a hill hides](guides/seeing.md), [hour, light and weather](guides/sky.md), [testing](guides/testing.md), [finding a bug](guides/finding-a-bug.md), [speed](guides/speed.md), [a big game's files](guides/big-games.md), [several places](guides/places.md), [working in a team](guides/teams.md), [packages and Luau](guides/packages.md), [shipping](guides/shipping.md).

**[What Rivet has today](today.md)** and **[What changed](changed.md)**.

**[Reference](reference/README.md)**: [every form](../language.md), [every command](reference/commands.md), [a game's files](reference/project.md).

**[Coming from Luau](from-luau.md)** and **[Errors explained](errors.md)**.

**[Rivet for coding agents](agents.md)**: one page an AI agent reads before writing Rivet, with the loop and the commands it uses as tools.
