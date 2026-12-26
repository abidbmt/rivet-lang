# Saving

<!-- guide 40
job: coins and progress kept between visits; Robux purchases
luau: ProfileStore, DataStore retries, `ProcessReceipt`
-->

A player's coins, level and items, kept between visits. In Luau, that is a data store with retries, budgets, a session lock so two servers don't both write a save, autosaves, a save when the player leaves and when the server shuts down, and migrations when the shape changes. Most games use ProfileStore for it, about 2,200 lines. In Rivet it is a `saved struct`.

```rivet
struct Plant {
    seed: string
    spot: Vector3
}

saved struct Garden {
    coins: int = 40
    best_wave: int = 0
    plants: [Plant] = []
    seeds: [string: int] = ["carrot": 3]
}
```

```luau,beside
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ProfileStore = require(ServerScriptService.ProfileStore)

-- A data store holds JSON: a Vector3 is saved as three numbers, by hand.
local TEMPLATE = {
	coins = 40,
	bestWave = 0,
	plants = {} :: { { seed: string, spot: { number } } },
	seeds = { carrot = 3 } :: { [string]: number },
}

local store = ProfileStore.New("Garden", TEMPLATE)
local profiles: { [Player]: any } = {}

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

	if player.Parent == Players then
		profiles[player] = profile
	else
		profile:EndSession()
	end
end

for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end

Players.PlayerAdded:Connect(onPlayerAdded)

Players.PlayerRemoving:Connect(function(player)
	local profile = profiles[player]

	if profile ~= nil then
		profile:EndSession()
	end
end)
```

Each field has a default, which a new player starts with.

Most changes need nothing more: set the field, and Rivet writes it. Four moments ask for more:

| When | Write |
|---|---|
| It must be in the store before you go on: a death for good, a prize | [`await Garden.save(player)`](#saving-at-once) |
| Their body stays in the game after they leave | [`await Garden.hold(player, until: body)`](#a-body-that-stays-when-its-player-leaves) |
| The player may be on another server, or not playing | [`saved remote fn gift(garden: Garden, coins: int)`](#somebody-on-another-server-or-on-none) |
| Two players' saves change together, both or neither | [`await Garden.trade(a, b, \|x, y\| { ... })`](#trades-between-players) |

## When it loads and saves

A `saved struct` loads when the player joins, and is saved:

- when they leave
- every minute
- at once when Roblox says the server will restart, usually minutes ahead
- when the server shuts down

A game that has to know a save is written asks for it: [Saving at once](#saving-at-once).

While one server holds a player's save, no other loads it. A second server waits for the first to let go, and takes it over after 30 seconds. A server that lost a save this way lets its player go, with a message that asks them to join again, since nothing they did there could be kept. A failed call is tried again, backing off.

In Studio, saves are kept apart from players': every saved struct and trade lives in the data stores' scope `"studio"`. A playtest loads and writes its own saves, as a live server does, and never touches a live player's. Studio needs access to data stores, which Roblox leaves off; without it a playtest's saves are kept in memory, where everything on this page works until the playtest ends, and the Output says, once:

```text
Studio has no access to data stores (File, Experience Settings, Security), so this playtest's saves go when it ends
```

`rivet data … --studio` reads and changes the saves Studio keeps.

## Using it

`Garden.of(player)` gives the player's save once it has loaded, so it is a `Garden?`:

```rivet
fn pay(player: Player, amount: int) {
    let garden = Garden.of(player) ?? return
    garden.coins += amount
}
```

```luau,beside
local function pay(player: Player, amount: number)
	local profile = profiles[player]

	if profile == nil then
		return
	end

	profile.Data.coins += amount
end
```

Change it as any struct; the next save writes it. `on Garden.added` runs once a player's save has loaded, with the save, as `on X.added` runs for each player struct and each tagged Instance as it comes:

```rivet
on Garden.added |player, garden| {
    print("{player.Name} has {garden.coins} coins")
}
```

```luau,beside
-- At the end of onPlayerAdded, once the session has started
local function onLoaded(player: Player)
	print(`{player.Name} has {profiles[player].Data.coins} coins`)
end
```

On a client, `Garden.mine` is the client's own player's save, as the server last sent it. It is never `nil` there, read-only, and a screen that reads it follows it:

```rivet
client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Purse", Parent: gui) {
        TextLabel(Text: "{Garden.mine.coins} coins")
    }
}
```

```luau,beside
-- On the server: called after every change to the coins
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local coinsRemote = Instance.new("RemoteEvent")
coinsRemote.Name = "Coins"
coinsRemote.Parent = ReplicatedStorage

local function sendCoins(player: Player)
	coinsRemote:FireClient(player, profiles[player].Data.coins)
end

-- In a LocalScript
local screen = Instance.new("ScreenGui")
screen.Name = "Purse"

local label = Instance.new("TextLabel")
label.Parent = screen
screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local coinsSent = ReplicatedStorage:WaitForChild("Coins") :: RemoteEvent

coinsSent.OnClientEvent:Connect(function(coins: number)
	label.Text = `{coins} coins`
end)
```

A field marked `@leaderboard` is shown on Roblox's leaderboard as well: [Players](players.md#the-leaderboard).

The save may not have loaded, and Rivet doesn't let code forget it. In Luau, the same line stops with "attempt to index nil" for the first player who is quick enough:

```rivet,fails
saved struct Garden {
    coins: int = 40
}

fn pay(player: Player, amount: int) {
    Garden.of(player).coins += amount
}
```

```text
main.rivet:6:5: error[maybe-nil]: `Garden.of(player)` may be nil (Garden?), so it has no `coins` to set
  6 |     Garden.of(player).coins += amount
    |     ^^^^^^^^^^^^^^^^^
   help: handle the nil first: `let garden = Garden.of(player) ?? return`
```

## Saving at once

A save is written every minute, so for up to a minute what a player just did is only in this server. For most things that is fine: a server that is lost costs them that minute. Some moments can't be taken back, though: a death that is for good, a prize that says "it is yours". `await Soldier.save(player)` writes the save now and gives `true` once the data store has it, so what follows is only said when it is true:

```rivet,new
saved struct Soldier {
    kills: int = 0
    dead: bool = false
}

fn fall(player: Player) {
    let soldier = Soldier.of(player) ?? return
    soldier.dead = true

    if await Soldier.save(player) {
        print("{player.Name} is dead, for good")
    }
}
```

```luau,beside
-- With ProfileStore: Save starts a save, and LastSavedData is what the
-- store was last seen to hold.
local function fall(player: Player)
	local profile = profiles[player]

	if profile == nil then
		return
	end

	profile.Data.dead = true
	profile:Save()

	while profile:IsActive() and not profile.LastSavedData.dead do
		task.wait()
	end

	if profile.LastSavedData.dead then
		print(`{player.Name} is dead, for good`)
	end
end
```

The answer is about the save as it was when you asked: everything in it by then is written.

- **It waits as long as it takes.** While the store is down it keeps trying, for minutes if it must, and answers when it is written. So nothing has to be put back: the death stands, and is told late.
- **As a player leaves,** `on Players.PlayerRemoving` still has the save. What it changes there is in the last save, and asking there is answered too.
- **A server that shuts down, as for an update, makes everybody leave first.** `PlayerRemoving` runs for each player, and `game.BindToClose` says why only after it ([told by makers](https://devforum.roblox.com/t/maintaining-win-streak-on-bindtoclose/3134592); Roblox's pages don't say). So what a game takes from whoever leaves a fight, an update takes from all. The crypt [waits three seconds](../../examples/crypt/visit.rivet) with the save held, and takes nothing if the server stops.
- **`false` means this server doesn't have the save:** it hasn't loaded yet, the player has left and the server couldn't write their last save before it closed, or another server took it over. Nothing more can be kept here, so say nothing.
- **A server that stops before the answer** never reaches the next line. The save then holds the change or doesn't, and nobody was told.

Ask as often as you like. A save is written up to five times in a row, then once every 6 seconds, which keeps a full server inside Roblox's limits; everyone who asks meanwhile shares the next write, and each hears its own answer.

An answer nobody reads is an error, since the game would go on as if it were always yes:

```rivet,fails
saved struct Soldier {
    dead: bool = false
}

fn fall(player: Player, soldier: Soldier) {
    soldier.dead = true
    await Soldier.save(player)
    print("{player.Name} is dead, for good")
}
```

```text
main.rivet:7:11: error[flow]: this value is not used
  7 |     await Soldier.save(player)
    |           ^^^^^^^^^^^^^^^^^^^^
   help: it gives whether the store has it: `if await ... { ... }`, or `let _ = await ...` when nothing waits for it
```

## When a save doesn't load

Data stores fail now and then, sometimes for minutes. A player who joins then has a save, and the game can't read it. Rivet never gives them a new player's save in its place: `Soldier.of(player)` stays `nil`, `on Soldier.added` waits, and Rivet keeps asking the store. After a minute and a half without an answer the player is let go, with this message in [their language](#what-a-player-reads-when-they-are-sent-away):

```text
Your progress is safe, but it can't be loaded right now. Please join again in a few minutes.
```

That is all a game needs. One that can do better hears `on Soldier.not_loaded`, which runs once, about 10 seconds in, with what the data store said. A game with this handler keeps the player for as long as they stay, and `on Soldier.added` still runs when the save loads:

```rivet
client remote fn say(text: string) {
    print(text)
}

on Soldier.not_loaded |player, why| {
    say(player, "Your soldier is still on his way. You can look around until he is here.")
}
```

```luau,beside
-- ProfileStore asks for two minutes and then gives nil; the game in the
-- first sample lets the player go. To tell them earlier, a timer by hand:
local function tellIfSlow(player: Player)
	task.wait(10)

	if player.Parent == Players and profiles[player] == nil then
		say:FireClient(player, "Your soldier is still on his way. You can look around until he is here.")
	end
end
```

A player who is already in the game when the store fails plays on. What they do is written when the store is back, and if they leave first, this server keeps trying to write their last save.

## What a player reads when they are sent away

Three things send a player away over their save, each with a line of its own: another server has the save, this server runs an older version of the game than the save, or Roblox can't load it. Rivet writes them in 18 languages: Arabic, both kinds of Chinese, English, Filipino, French, German, Indonesian, Italian, Japanese, Korean, Polish, Portuguese, Russian, Spanish, Thai, Turkish and Vietnamese. A player reads theirs, by the language of their Roblox account, and English if Rivet has none.

A game says it in its own words with a [`text` block](text.md#translations) of these lines, `SentAway`:

```rivet
text SentAway in English {
    Elsewhere => "Your soldier is still in the field on another server. Come back in a few minutes!"
    OldServer => "We've just updated, and this server hasn't. Join again!"
    Unreachable => "Your soldier is safe, but Roblox can't reach him now. Come back in a few minutes!"
}
```

```luau,beside
local AWAY = {
	en = "Your soldier is still in the field on another server. Come back in a few minutes!",
	es = "Tu soldado sigue en el campo en otro servidor. ¡Vuelve en unos minutos!",
}

player:Kick(AWAY[string.sub(player.LocaleId, 1, 2)] or AWAY.en)
```

A block takes the place of Rivet's words in its language, in any file, and the other languages keep Rivet's. So a game in English and Spanish writes two blocks, and a player from Japan still reads Japanese. Each block has all three lines, as text alone: Roblox shows it in its own window, and no more than 500 bytes of it, which Rivet checks.

## A body that stays when its player leaves

A save goes when its player does. In some games part of them stays behind: a wounded soldier lies where he fell, a sleeping survivor can be robbed, a ship floats on for a minute after a fight. `await Soldier.hold(player, until: body)` keeps the save on this server until `body` is destroyed, with the player here or not:

```rivet,new
saved struct Soldier {
    wounds: int = 0
}

-- By user id, since a body may be there without its player.
let bodies: [int: Part] = [:]

on Soldier.added |player, soldier| {
    if bodies[player.UserId] == nil {
        let body = Part(Name: player.Name, Parent: workspace)
        bodies[player.UserId] = body
        let _ = await Soldier.hold(player, until: body)
    }
}

fn hit(user: int) {
    let soldier = Soldier.of(user) ?? return
    soldier.wounds += 1
}

-- Half a minute after they left, unless they are back.
on Players.PlayerRemoving |player| {
    await task.wait(30)
    let back = Players.playing().find(|other| other.UserId == player.UserId)

    if back == nil {
        bodies[player.UserId]?.Destroy()
        bodies.remove(player.UserId)
    }
}
```

```luau,beside
-- With ProfileStore: `profiles` by user id, and a session that ends with
-- the body. It ends early when the player joins another server, which asks
-- this one for it: the body here then has no save.
Players.PlayerRemoving:Connect(function(player)
	local user = player.UserId
	task.wait(30)

	if Players:GetPlayerByUserId(user) ~= nil then
		return
	end

	if bodies[user] ~= nil then
		bodies[user]:Destroy()
		bodies[user] = nil
	end

	local profile = profiles[user]

	if profile ~= nil then
		profiles[user] = nil
		profile:EndSession()
	end
end)
```

`until` is an Instance or a [`Lifetime`](lifetimes.md), as it is for a handler. `Soldier.of` and `Soldier.save` take the player or their user id, and a held save is still there by both once the player has left.

- **They come back to this server:** `Soldier.of(player)` is the same soldier, with what happened to him meanwhile, and `on Soldier.added` runs again.
- **They join another server:** it waits as long as the body stands, and has the save seconds after. `on Soldier.not_loaded` runs there at once, so the game can say why. A game that doesn't hear it lets them go after two minutes, with this message:

```text
Your progress is safe, but it is in use on another server. Please join again in a few minutes.
```

- **This server stops:** others wait until it has written nothing for 90 seconds, then the one they are on takes the save as it was last written.
- **Everybody leaves this server:** Roblox closes it, and every held save is written and let go.

So hold a save for as long as the body matters, and no longer: until then its player can play only here.

## Somebody on another server, or on none

A game master strikes a life from a player who fights on the second half of the map, a friend sends a gift to somebody who is asleep. Write the change as a `saved remote fn`: its first value is the save, and it is called with the player or their user id.

```rivet,new
saved struct Soldier {
    lives: int = 3
    rulings: [string] = []
}

let JUDGES: Set[int] = Set([1001, 1002])

saved remote fn strike(soldier: Soldier, why: string) -> int {
    soldier.lives -= 1
    soldier.rulings.push(why)
    soldier.lives
}

server remote fn rule(judge: Player, user: int, why: string) -> string {
    if not JUDGES.has(judge.UserId) {
        return "You are no judge."
    }

    if let left = await strike(user, why) {
        "Done. {left} lives left."
    } else {
        "No server did it, and nothing is changed. Try again."
    }
}

-- On the server that did it, with the player when they are there.
on strike |player, soldier, _| {
    let humanoid = player?.Character?.Humanoid ?? return

    if soldier.lives == 0 {
        humanoid.Health = 0
    }
}
```

```luau,beside
-- With ProfileStore: a message that waits in the player's profile, which
-- the server that has it reads. Nothing comes back, and nobody hears when
-- it was never read.
local function strike(user: number, why: string): boolean
	return PlayerStore:MessageAsync(`Player_{user}`, {
		strike = true,
		why = why,
	})
end

local function hear(player: Player, profile: Profile)
	profile:MessageHandler(function(message, processed)
		if message.strike then
			profile.Data.lives -= 1
			table.insert(profile.Data.rulings, message.why)
			processed()

			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")

			if profile.Data.lives == 0 and humanoid ~= nil then
				humanoid.Health = 0
			end
		end
	end)
end
```

`strike` runs on the server that has the save, wherever that is:

- **This server has it:** it runs here.
- **Another server has it:** it runs there, and the answer comes back in about half a second.
- **No server has it:** this one loads the save, runs it and lets the save go. Somebody who never played has the defaults, as when they first join.

**The answer is there once the save is.** What the function did and what it gave back are written in one go, in the player's own save. So when `strike` answers, the life is struck for good, and it is struck once. When it gives `nil`, no server did it: nothing is changed, and nothing will be later. That comes after 30 seconds without an answer, or when the function stopped with an error, and this server's log says which.

A `saved remote fn` that gives nothing back answers with a `bool`, done or not. What the one who asks pays for it is taken and saved first, and comes back when nobody did it. A server that stops in between then loses a life and never makes one:

```rivet
saved remote fn gain(soldier: Soldier, lives: int) {
    soldier.lives += lives
}

fn gift(player: Player, friend: int) -> bool {
    let soldier = Soldier.of(player) ?? return false

    if soldier.lives < 2 {
        return false
    }

    soldier.lives -= 1

    if not await Soldier.save(player) {
        return false
    }

    if await gain(friend, 1) {
        return true
    }

    let _ = await gain(player, 1)
    false
}
```

Its lines can't wait, and what it is given and gives back is what a save can hold: numbers, strings, structs and so on, but no Player and no Part. Send a user id, not a player.

**While it is being written,** for a moment or as long as the data store is down, the server that has the save sees what `strike` took as gone, and what it gave as not there yet, so nobody spends a gift that may have to go back. Something set in the place of what was there, a field or an item, has its new value at once.

**Many at once are cheap, one after another are not.** Everything that is asked of one save at the same time goes in one write. A save is written five times in a row, then once every 6 seconds, so a sixth ask in the same breath waits for its turn.

A change to two saves that must happen together is a [trade](#trades-between-players), on one server.

## What a field can hold

Ints, numbers, strings, bools, enums, with whatever their cases hold, `Vector3`, `CFrame`, `Color3`, optional values, lists, maps keyed by ints, strings or an enum's cases, sets of what such a map's keys are, and structs of these. Anything else, such as an Instance, is a compile error, rather than a save that quietly loses it:

```rivet,fails
saved struct Garden {
    coins: int = 0
    shed: Part? = nil
}
```

```text
main.rivet:3:5: error[save]: a data store can't keep `shed`: it holds Part
  3 |     shed: Part? = nil
    |     ^^^^
   help: an Instance can't be saved: save what makes it, such as its position
```

What a thing is right now is often one of a few cases, each with its own values. The save holds it as it is:

```rivet,new
enum Hold {
    Fit
    Down(left: number)
    Carried(by: string)
}

saved struct Soldier {
    hold: Hold = .Fit
}

fn hit(player: Player) {
    let soldier = Soldier.of(player) ?? return
    soldier.hold = .Down(left: 60)
}

on Soldier.added |player, soldier| {
    match soldier.hold {
        Fit => print("{player.Name} stands")
        Down(left) => print("{player.Name} lies here, with {left} s left")
        Carried(by) => print("{player.Name} is on {by}'s back")
    }
}
```

```luau,beside
-- A tag and every case's values side by side, each to be set and cleared by hand.
local TEMPLATE = {
	hold = "Fit",
	left = nil :: number?,
	by = nil :: string?,
}

local function hit(player: Player)
	local data = profiles[player].Data
	data.hold = "Down"
	data.left = 60
	data.by = nil
end

local function onSoldierLoaded(player: Player)
	local data = profiles[player].Data

	if data.hold == "Fit" then
		print(`{player.Name} stands`)
	elseif data.hold == "Down" then
		print(`{player.Name} lies here, with {data.left} s left`)
	elseif data.hold == "Carried" then
		print(`{player.Name} is on {data.by}'s back`)
	end
end
```

Whole coins stay whole. In Luau, coins become 7.5, and the half coin is saved and shown with no word:

```rivet,fails
saved struct Garden {
    coins: int = 0
}

fn sell(garden: Garden, price: int) {
    garden.coins += price * 1.5
}
```

```text
main.rivet:6:5: error[numbers]: `garden.coins` is an int, and this change makes it a number
  6 |     garden.coins += price * 1.5
    |     ^^^^^^^^^^^^^^^^^^^^^^^^^^^
   help: make the change whole: `garden.coins += math.round(price * 1.5)`
```

A `Moment` can be saved too: a time on the clock every server and client shares, so a gift that is due tomorrow is due at the same moment on whichever server the player joins:

```rivet
saved struct Keeper {
    coins: int = 0
    gift: Moment? = nil
}

@limit(per_second: 2)
server remote fn open_gift(player: Player) {
    let keeper = Keeper.of(player) ?? return

    if let due = keeper.gift {
        if Moment.now() < due {
            return
        }
    }

    keeper.coins += 50
    keeper.gift = Moment.now() + 72000
}
```

```luau,beside
local GIFT_EVERY = 72000 -- seconds

local openGift = Instance.new("RemoteEvent")
openGift.Name = "OpenGift"
openGift.Parent = ReplicatedStorage

openGift.OnServerEvent:Connect(function(player)
	-- ...and at most 2 a second from each player, as in the remotes guide
	local profile = profiles[player]

	if profile == nil then
		return
	end

	local data = profile.Data

	if data.gift and os.time() < data.gift then -- os.time, since os.clock is each server's own
		return
	end

	data.coins += 50
	data.gift = os.time() + GIFT_EVERY
end)
```

## Changing a save's shape

Games change, and old saves must still load.

- **A new field** loads as its default for a save that doesn't have it.
- **A value that no longer fits** its field, after the type changed, loads as the default, and stays in the data store as it was until the game sets the field. An item of a list, a map or a set that no longer fits is left out of what the game reads, and stays in the data store too. So a mistake in an update can be taken back: publish the game as it was, and players have what they had.
- **A map to `bool` that became a set** loads as a set of the keys that were `true`, and **a list that became a set** as a set of its items. A set is saved as the map it is in Luau, each value a key to `true`.
- **An enum's case** is kept by its name, and its values by theirs, so cases can be added and put in another order. A value a case gains is `nil` for an older save when it may be, `by: string?`; else that case no longer fits, and neither does one that is gone or renamed.
- **A field the struct no longer has** is kept in the save, so taking it out and putting it back loses nothing. The same goes for a struct inside the save, and for a value a case no longer has.
- **A renamed field** loads from its old name with `@was(old)`, and **a renamed struct** keeps its saves with `@was(old)` above it:

```rivet,new
@was(Plot)
saved struct Garden {
    @was(gold)
    coins: int = 40
}
```

```luau,beside
-- The store keeps its old name for good: a new name starts every player fresh.
local renamed = ProfileStore.New("Plot", { coins = 40 })

local function onRenamedLoaded(profile)
	local data = profile.Data

	if data.gold ~= nil then -- before Reconcile, which would fill coins with 40
		data.coins = data.gold
		data.gold = nil
	end

	profile:Reconcile()
end
```

A saved struct's saves are in the data store of its name, and a renamed one's stay in the store of its old name, `Plot`. Nothing is moved, so servers still on the game before the rename and those after it share one store, and a player who comes back a year later still has their save.

Each build writes the game's saves.lock, which names every saved struct's data store. A store an earlier build had that no saved struct keeps now is an error, so a rename without `@was` is caught before the game runs, not after every player starts fresh. To let a store's saves go, take its line out of saves.lock ([the file](../reference/project.md#saveslock)).

The editor's rename adds `@was` for you when you rename a saved field or a saved struct.

### While an update goes round

After an update, servers of the version before run on until their players leave. A player can earn something on a new server and then join an old one, which has never heard of it. Say the update adds `Legend`:

```rivet
enum Rank {
    Rookie
    Veteran
    Legend
}

saved struct Hero {
    rank: Rank = .Rookie
}
```

An old server can't read `Legend`. If it let the player in as a `Rookie`, the game there could make them a `Veteran`, and save it. So a server takes a save from a newer version only when it can read all of it. Otherwise it leaves the save alone, and lets the player go with this message:

```text
Your progress is safe, but this server runs an older version of the game. Please join again.
```

What an update only adds, such as a new field, keeps nobody out: the old server doesn't see it, and keeps it. A game that hears `on Hero.not_loaded` lets nobody go by itself, here too. It is told once, and can send the player to another server.

Rivet knows a newer save by the place's version, which each save holds. Versions of two places say nothing about each other, so in a game of several places, publish them together. A place that meets a value only another place knows does as it does with one that no longer fits: the game has the default, and the value stays saved until the game sets the field.

## Robux purchases

`@product` before a `server remote fn` makes it a developer product, with the name players see in the purchase prompt and its price in Robux. On a client, `seed_pack.buy()` opens Roblox's purchase prompt. Once the player pays, the server runs it with their saved struct, exactly once for each purchase:

```rivet
@product("250 seeds", robux: 25)
server remote fn seed_pack(player: Player, garden: Garden) {
    garden.coins += 250
}

client {
    seed_pack.buy()
}
```

```luau,beside
local MarketplaceService = game:GetService("MarketplaceService")
local SEED_PACK = 3746135600 -- copied from Creator Hub

-- By hand beside ProfileStore: waitFor waits for a player's session, and
-- saveNow saves and waits for the answer.
MarketplaceService.ProcessReceipt = function(receipt)
	if receipt.ProductId ~= SEED_PACK then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local profile = player and Profiles.waitFor(player, 60)

	if profile == nil then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local data = profile.Data

	if table.find(data.receipts, receipt.PurchaseId) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	data.coins += 250
	table.insert(data.receipts, receipt.PurchaseId)

	if #data.receipts > 100 then
		table.remove(data.receipts, 1)
	end

	-- Granted only once the save went through, or the player could lose it.
	if not Profiles.saveNow(profile) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	return Enum.ProductPurchaseDecision.PurchaseGranted
end

-- In a LocalScript
MarketplaceService:PromptProductPurchase(Players.LocalPlayer, SEED_PACK)
```

The purchase is recorded in the save, and the save is written before Roblox hears that it was given. So a purchase that Roblox asks about again, on this server or another after a crash, is never given twice: the hardest part of `ProcessReceipt`, done. Its lines can't wait.

Nobody copies an id from Creator Hub. `rivet products` makes the product in your game through Open Cloud, or changes it there to match the code, and writes its id into products.lock, where every build reads it; `rivet publish` does it first:

```sh
rivet products . 91749230632284
```

```text
made "250 seeds" for 25 Robux: product 3746135600
```

A product of that name made by hand is taken up, not made again. One the code no longer declares is taken off sale. Until a product is made, its button warns that it isn't on Roblox yet. The key needs Developer Products read and write.

A product whose lines get no save has nowhere to record the purchase, so it is an error. In Luau, a grant that isn't saved with its purchase's id is given again when Roblox retries, or lost when the server stops:

```rivet,fails
saved struct Garden {
    coins: int = 40
}

@product("250 seeds", robux: 25)
server remote fn seed_pack(player: Player) {
    print("{player.Name} bought seeds")
}
```

```text
main.rivet:6:18: error[product]: a product's values are the player who paid, and their saved struct, which records the purchase
  6 | server remote fn seed_pack(player: Player) {
    |                  ^^^^^^^^^
   help: `server remote fn seed_pack(player: Player, garden: Garden)`
```

And so is a wait between the grant and the save, when the player could leave:

```rivet,fails
saved struct Garden {
    coins: int = 40
}

@product("250 seeds", robux: 25)
server remote fn seed_pack(player: Player, garden: Garden) {
    await task.wait(1)
    garden.coins += 250
}
```

```text
main.rivet:7:5: error[await]: `seed_pack` is a product, which can't wait: its save is written as soon as its lines end, so the purchase is given exactly once
  7 |     await task.wait(1)
    |     ^^^^^^^^^^^^^^^^^^
   help: wait in a `spawn { }`, which runs on after the save
```

## Trades between players

Two players' saves are two keys, and a data store can't write two keys together. Change both and let each save on its own, and a server that stops between the two writes keeps the trade in one save and not the other: a gem copied, or a gem gone. `Coffer.trade(a, b, |x, y| { ... })` changes both saves together and waits until both are written:

```rivet,new
saved struct Coffer {
    coins: int = 0
    gems: int = 0
}

fn sell(seller: Player, buyer: Player, gems: int, price: int) -> bool {
    await Coffer.trade(seller, buyer, |from, to| {
        if from.gems < gems or to.coins < price {
            return
        }

        from.gems -= gems
        to.gems += gems
        from.coins += price
        to.coins -= price
    })
}
```

```luau,beside
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")

local Trades = DataStoreService:GetDataStore("Trades")

-- What the trade came to: the first of "done" and "undone" to be written.
local function settle(id: string, status: string): string?
	local final

	while true do
		local ok = pcall(function()
			Trades:UpdateAsync(id, function(old)
				final = if old == "pending" then status else old
				return if old == "pending" then status else nil
			end)
		end)

		if ok then
			return final
		end

		task.wait(1) -- neither save may be used until this is known
	end
end

local function sell(seller: Player, buyer: Player, gems: number, price: number): boolean
	local from, to = Profiles.of(seller), Profiles.of(buyer)

	if from == nil or to == nil then
		return false
	end

	local id = HttpService:GenerateGUID(false)

	-- Only where nothing is: a write that lands late must not undo a trade that is done.
	local begun = pcall(function()
		Trades:UpdateAsync(id, function(old)
			return if old == nil then "pending" else nil
		end)
	end)

	if not begun then
		return false
	end

	-- Checked after the wait, since either save may have changed in it.
	if from.Data.trade or to.Data.trade or from.Data.gems < gems or to.Data.coins < price then
		return false
	end

	-- Each save keeps what it held before, for a server that stops halfway.
	from.Data.trade = { id = id, coins = from.Data.coins, gems = from.Data.gems }
	to.Data.trade = { id = id, coins = to.Data.coins, gems = to.Data.gems }
	from.Data.gems -= gems
	to.Data.gems += gems
	from.Data.coins += price
	to.Data.coins -= price

	local saved = Profiles.saveNow(from) and Profiles.saveNow(to)
	local done = settle(id, if saved then "done" else "undone") == "done"

	for _, profile in { from, to } do
		if not done then
			profile.Data.coins = profile.Data.trade.coins
			profile.Data.gems = profile.Data.trade.gems
		end

		profile.Data.trade = nil
	end

	return done
end

-- On every load, before the game reads the save
local function onTradeLoaded(profile)
	local trade = profile.Data.trade

	if trade and settle(trade.id, "undone") ~= "done" then
		profile.Data.coins, profile.Data.gems = trade.coins, trade.gems
	end

	profile.Data.trade = nil
end
```

Wherever the server stops, both saves hold the trade or neither does. The trade is marked "pending" in a data store of its own, `RivetTrades`, first; then each save is written holding it, with what it changed as it was before; then the mark says "done", and is removed. A save that holds a trade loads as it was before the trade unless the trade is done, and a server that loads one while its trade is still pending marks it "undone", so the server that began it can't finish it after. Five writes in all, and one more read when a save that holds a trade loads.

The function runs once neither save is in another trade, with both as they are then, so the checks belong inside it: a trade whose lines change nothing was refused. It can't wait. The trade gives `true` once both saves are written, and `false` when it was refused, when either player left, or when it couldn't be written.

Until then, for half a second as a rule, a trade is under way. What it takes is gone at once, so nobody spends the same gem twice. What it gives comes once the trade is done: more of a number, an item in a list, an entry of a map, a value where there was `nil`. So nobody spends coins that may have to go back. A trade that couldn't be written gives back what it took, and nothing else changes: a coin earned meanwhile stays earned. Tell the players after the trade, not inside it:

```rivet
fn swap(seller: Player, buyer: Player) {
    if await sell(seller, buyer, 2, 10) {
        print("{buyer.Name} bought 2 gems from {seller.Name}")
    } else {
        print("the sale didn't happen")
    }
}
```

In a test, `crash()` stops the server at once, as if Roblox lost it, and `crash(after_writes: 2)` just after its next two writes to a data store: nothing more is written, its locks stay, and its players' saves are gone from it. A player who joins again waits for the lock, as on a new server, and loads what the store holds:

```rivet
test("a sale stopped halfway is in neither save") {
    let ana = await join("Ana")
    let bo = await join("Bo")
    Coffer.of(ana)!.gems = 3
    Coffer.of(bo)!.coins = 20
    await leave(ana)
    await leave(bo)
    let seller = await join("Ana")
    let buyer = await join("Bo")
    crash(after_writes: 2)

    spawn {
        await sell(seller, buyer, 2, 10)
    }

    await task.wait(5)
    let back = Coffer.of(await join("Ana"))!
    expect(back.gems == 3)
    expect(back.coins == 0)
}
```

A trade whose answer nobody reads is an error, since the players would never hear that it didn't happen:

```rivet,fails
saved struct Coffer {
    gems: int = 0
}

fn give(from: Player, to: Player) {
    await Coffer.trade(from, to, |a, b| {
        a.gems -= 1
        b.gems += 1
    })
}
```

```text
main.rivet:6:11: error[flow]: this value is not used
  6 |     await Coffer.trade(from, to, |a, b| {
    |           ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
   help: a trade gives whether it was kept: `if not await ... { tell(player, "...") }`
```

## Data stores by hand

For data that isn't one player's, such as a global board, Roblox's data stores are there, typed as Roblox's docs say. `GetAsync`, `UpdateAsync`, `RemoveAsync` and `IncrementAsync` give the key's value and its `DataStoreKeyInfo?`. The value is `any`, so a `let` names its type, or `as?` asks:

```rivet,new
let store = DataStoreService.GetDataStore("Board")!

fn add_win(key: string) -> int {
    let (wins, _) = await store.UpdateAsync(key, |old, info| {
        let had: int = old ?? 0
        (had + 1, info?.GetUserIds() ?? [], info?.GetMetadata() ?? [:])
    })

    wins ?? 0
}

fn wins_of(key: string) -> int {
    let (saved, _) = await store.GetAsync(key)
    saved as? int ?? 0
}
```

```luau,beside
local board = DataStoreService:GetDataStore("Board")

local function addWin(key: string): number
	local ok, wins = pcall(function()
		return board:UpdateAsync(key, function(old: number?, info: DataStoreKeyInfo?)
			local ids = if info then info:GetUserIds() else {}
			local metadata = if info then info:GetMetadata() else {}
			return (old or 0) + 1, ids, metadata
		end)
	end)

	return if ok then wins else 0
end

local function winsOf(key: string): number
	local ok, saved = pcall(function()
		return board:GetAsync(key)
	end)

	return if ok and type(saved) == "number" then saved else 0
end
```

A data store call can fail; wrap it in `catch` to handle the failure where it happens ([chapter 9](../tour/09-results.md)).

## A player's save from the command line

`rivet data` reads a player's save as the game keeps it, from any place of the game, and shows it as Rivet writes the struct. Give it the game's folder, the place's id, the saved struct and the player's user id:

```text
$ rivet data my-game 126266032320624 Garden 9101
-- player 9101's Garden, saved 2026-12-15 03:49:27 UTC
Garden(
    coins: 7
    seeds: [.Pumpkin: 0, .Carrot: 5]
    plants: [Plant(seed: .Pumpkin, spot: Vector3(-8, 0, 0), planted: 1797306545)]
)
```

A field and its new value, written in Rivet, changes the save. The value is checked against the field's type before anything is sent, and a save that a server holds, because the player is in the game, is left alone, since that server would save over the change:

```text
$ rivet data my-game 126266032320624 Garden 9101 coins = 12
$ rivet data my-game 126266032320624 Garden 9101 coins = 2.5
`coins: int`, but this is not a whole number
```

With `--studio`, it reads and changes the save Studio's playtests keep instead:

```text
$ rivet data my-game 126266032320624 Garden 9101 --studio
player 9101 has no saved Garden in Studio: the game gives them a fresh one when they join
```

It runs a Luau execution task on a server of the place, so the Open Cloud key needs that place's `universe.place.luau-execution-session` permission, as `rivet test --roblox` does.

## Testing saves

In a test, `await join("Ana")` loads Ana's save, `await leave(ana)` waits until it is written, and joining again as `"Ana"` loads it back. A test's saves are removed after it:

```rivet,new
saved struct Garden {
    coins: int = 40
}

fn pay(player: Player, amount: int) {
    let garden = Garden.of(player) ?? return
    garden.coins += amount
}

test("coins stay after leaving") {
    let ana = await join("Ana")
    pay(ana, 10)
    await leave(ana)
    let back = await join("Ana")
    expect(Garden.of(back)!.coins == 50)
}
```

```luau,beside
-- With TestEZ in Studio: a test can't make a Player or a real save, so both
-- are stand-ins, and the real thing is leaving and joining by hand.
return function()
	it("coins stay after leaving", function()
		local saved = { coins = 40 }
		local ana = { Name = "Ana", UserId = -1 }
		Profiles.fake(ana, saved)
		Garden.pay(ana, 10)
		expect(saved.coins).to.equal(50)
	end)
end
```

```text
$ rivet test my-game
ok    coins stay after leaving
1 test: 1 passed, 0 failed
```

A test can stop the server at any write with `crash`: [Trades between players](#trades-between-players). `outage(seconds: 90)` makes the data stores fail every request of a saved struct for that long, so a test can see what the game does then:

```rivet
test("a player who joins while the store is down still has their coins") {
    let ana = await join("Ana")
    pay(ana, 10)
    await leave(ana)
    outage(seconds: 30)
    let back = await join("Ana")
    expect(Garden.of(back) == nil)
    await task.wait(45)
    expect(Garden.of(back)!.coins == 50)
}
```

Rivet's own saves are tested the hard way as well: `cargo test --test saving` plays four players through hundreds of random storms of crashes, closing servers and failing stores, and pulls the plug at each step of nine short scenes. Every save that answered `true` has to be there at the end.

## Where it is in the reference

[language.md, Saved data](../../language.md#saved-data).
