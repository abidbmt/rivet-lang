# Game 24: Bazaar

A gem market. Each player digs one gem, and a necklace takes two of every gem, so players swap: one of yours for one of theirs. Every swap is one `Hoard.trade`, which changes both players' saves together: wherever the server stops, both saves hold the swap or neither does.

## beside: A swap between two players
rivet: trading.rivet "on Hands.accept.Pressed" to "on Hands.decline.Pressed"

`Hoard.trade` marks the swap in a data store of its own, writes both saves holding it, then marks it done; a save holding a swap that isn't done loads as it was before. By hand with ProfileStore, the two profiles are changed without yielding and saved apart, so a server that stops after the first save copies or loses a gem. Making it safe means a trade key, both profiles written with it, and a check on every load:

```luau
local HttpService = game:GetService("HttpService")
local DataStoreService = game:GetService("DataStoreService")

local Trades = DataStoreService:GetDataStore("Trades")

local function settle(id: string, status: string): string?
	local final
	local ok = pcall(function()
		Trades:UpdateAsync(id, function(old)
			final = old
			if old == "pending" then
				final = status
				return status
			end
			return nil
		end)
	end)
	return if ok then final else nil
end

local function swap(giver: Player, taker: Player): boolean
	local a, b = Profiles[giver], Profiles[taker]
	if not a or not b or not a:IsActive() or not b:IsActive() then
		return false
	end
	local give, get = a.Data.gem, b.Data.gem
	if (a.Data.gems[give] or 0) < 1 or (b.Data.gems[get] or 0) < 1 then
		return false
	end
	local before = { a = table.clone(a.Data.gems), b = table.clone(b.Data.gems) }
	local id = HttpService:GenerateGUID(false)
	if not pcall(Trades.SetAsync, Trades, id, "pending") then
		return false
	end
	a.Data.gems[give] -= 1
	a.Data.gems[get] = (a.Data.gems[get] or 0) + 1
	b.Data.gems[get] -= 1
	b.Data.gems[give] = (b.Data.gems[give] or 0) + 1
	a.Data.trade = { id = id, gems = before.a }
	b.Data.trade = { id = id, gems = before.b }
	local savedA, savedB = a:Save(), b:Save() -- ProfileStore's Save doesn't wait; this needs its own
	local status = settle(id, if savedA and savedB then "done" else "undone")
	if status ~= "done" then
		a.Data.gems, b.Data.gems = before.a, before.b
	end
	a.Data.trade, b.Data.trade = nil, nil
	return status == "done"
end

-- And on every profile's load: a trade not done is put back.
local function loaded(profile)
	local trade = profile.Data.trade
	if trade and settle(trade.id, "undone") == "undone" then
		profile.Data.gems = trade.gems
	end
	profile.Data.trade = nil
end
```

## beside: Who digs what
rivet: hoard.rivet "on Hoard.loaded" to "pub fn add"

A newcomer is given the gem fewest players dig, saved for later visits, and every screen shows who digs what. By hand, a remote sends the list on each change, and one more to each player who joins:

```luau
local Players = game:GetService("Players")

local diggers = {}

local function send()
	DiggersChanged:FireAllClients(diggers)
end

Loaded.Event:Connect(function(player: Player, profile)
	if not profile.Data.gem then
		profile.Data.gem = leastDug(diggers)
	end
	table.insert(diggers, { name = player.Name, gem = profile.Data.gem })
	send()
end)

Players.PlayerRemoving:Connect(function(player)
	for i, digger in diggers do
		if digger.name == player.Name then
			table.remove(diggers, i)
			break
		end
	end
	send()
end)
```

## slip: A swap whose result is never read
trading.rivet: `let swapped = await Hoard.trade(` → `await Hoard.trade(`

In Luau, a swap that wasn't kept is never told to the players: they think they swapped, and the gems come back.

## slip: A swap that waits inside
trading.rivet: `add(giver, give, -1)` → `await task.wait(1)`

In Luau, the other player could leave or trade again during the wait, and the swap runs on what is no longer true.
