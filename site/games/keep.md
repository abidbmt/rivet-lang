# Game 7: Keep

Hold the keep's heart against waves of monsters, with powers bought from coins kept between visits. The first game in several files: seven of them, each saying what it uses.

## beside: A purchase, in a file of its own
rivet: hero.rivet "@limit(per_second: 6)"

hero.rivet says `use look.{short}`, and other files `use hero.{...}`: Rivet orders the files and writes one module, so no `require` path or load order is written by hand. `Hero.mine`, the client's copy of its hero, follows each change with no line that sends it.

```luau
-- ServerScriptService/Keep/Hero.server.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = require(ReplicatedStorage.Keep.Shared) -- prices and names, for both sides
local Look = require(ReplicatedStorage.Keep.Look)
local Profiles = require(script.Parent.Profiles) -- the ProfileStore sessions, as in game 4
local Remotes = ReplicatedStorage.Keep.Remotes

local POWERS = { Bolt = true, Nova = true, Haste = true }
local calls: { [Player]: { at: number, count: number } } = {}

Remotes.Buy.OnServerEvent:Connect(function(player, power)
	local clock = os.clock()
	local window = calls[player]

	if window == nil or clock - window.at >= 1 then
		window = { at = clock, count = 0 }
		calls[player] = window
	end

	window.count += 1

	if window.count > 6 then
		return
	end

	if type(power) ~= "string" or not POWERS[power] then
		return
	end

	local hero = Profiles.dataOf(player)

	if hero == nil then
		return
	end

	local now = hero.levels[power] or 1
	local cost = Shared.price(power, now + 1)

	if hero.coins < cost then
		Remotes.Tell:FireClient(player, `{Shared.powerName(power)} {now + 1}: {Look.short(cost)} coins, and you have {Look.short(hero.coins)}`)
		return
	end

	hero.coins -= cost
	hero.levels[power] = now + 1
	Remotes.Hero:FireClient(player, { coins = hero.coins, levels = hero.levels }) -- the client's copy, by hand
	Remotes.Tell:FireClient(player, `{Shared.powerName(power)} {now + 1}: {Shared.powerSays(power, now + 1)}`)
end)

Players.PlayerRemoving:Connect(function(player)
	calls[player] = nil
end)
```

## slip: A name another file doesn't have
main.rivet: `use monsters.{GATES, HEART_MAX, heart}` → `use monsters.{GATES, HEART_MAX, hearts}`

In Luau, `Monsters.hearts` is `nil`, and the heart's colour stops the script when it is first drawn.

## slip: A function another file uses, made private
hero.rivet: `pub fn power_name(power: Power)` → `fn power_name(power: Power)`

In Luau, a local function left out of the module's table reads `nil` in the screen's script, and the shop stops when it opens.

## slip: A file that uses main.rivet
look.rivet: `pub let GOLD = Color3.fromRGB(240, 196, 80)` → `use main.{heart_color}`

In Luau, two modules that require each other stop with "Requested module was required recursively", once Studio gets that far.
