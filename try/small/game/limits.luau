--!optimize 2
-- How many requests to its data stores Roblox takes: from a server, by its players, and from the whole game, by
-- everyone who plays it. Asked of 0.751 on 2026-12-25 with a small run of its own; the game's limits are those of
-- https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits, read the same day, and a test's
-- server is the only one its game has.

-- For each kind: a minute's requests of a server with nobody on it and for each player more, how many a new server has
-- over that for its first second, a minute's requests of the game for each player over 300, and the error's code.
local KINDS = {
	StandardRead = { 60, 40, 520, 40, 50 },
	StandardWrite = { 60, 40, 520, 20, 51 },
	StandardList = { 5, 2, 29, 2, 52 },
	StandardRemove = { 60, 40, 520, 40, 53 },
	OrderedRead = { 60, 40, 520, 40, 50 },
	OrderedWrite = { 30, 5, 80, 20, 51 },
	OrderedList = { 5, 2, 29, 2, 52 },
	OrderedRemove = { 30, 5, 80, 40, 53 },
}
-- The older names, each with the kind that counts now.
local OLDER = {
	GetAsync = "StandardRead", SetIncrementAsync = "StandardWrite", UpdateAsync = "StandardRead", GetVersionAsync = "StandardRead",
	ListAsync = "StandardList", RemoveVersionAsync = "StandardRemove", OnUpdate = "StandardRead",
	GetSortedAsync = "OrderedList", SetIncrementSortedAsync = "OrderedWrite",
}
local WAIT = 30 -- requests that wait for room; those after them fail
local KEEPS = 3 -- minutes' worth that a server saves up at most
local SECOND = 60 -- frames

return function(S, methods, gap, now: () -> number)
	local limits = { players = 0 }
	local kinds = {}
	for name, k in KINDS do
		kinds[name] = { base = k[1], each = k[2], left = k[1] + k[3], ticks = 0, queue = {}, taken = {}, first = 1 }
	end

	local function rate(k): number
		return k.base + k.each * limits.players
	end

	-- Once a second there is room for a sixtieth more.
	local function fill(k)
		local ticks = now() // SECOND
		if ticks > k.ticks then
			local a_minute = rate(k)
			k.left = math.min(k.left + (ticks - k.ticks) * a_minute / 60, KEEPS * a_minute)
			k.ticks = ticks
		end
	end

	-- How many play the game, for its own limits. Roblox doesn't say how soon it counts them again: that those of the
	-- last minute still count is a guess.
	local counts = { { at = 0, n = 0 } }
	local function playing(): number
		while counts[2] ~= nil and counts[2].at <= now() - 60 * SECOND do
			table.remove(counts, 1)
		end
		local most = 0
		for _, c in counts do
			most = math.max(most, c.n)
		end
		return most
	end

	-- One request to a store, which waits while the server has no room for it.
	function limits.take(store, what: string, key: string)
		local name = (if store["\0ordered"] then "Ordered" else "Standard") .. what
		local k = kinds[name]
		fill(k)
		while #k.queue > 0 and coroutine.status(k.queue[1]) == "dead" do
			table.remove(k.queue, 1)
		end
		if k.left < 1 or #k.queue > 0 then
			if #k.queue >= WAIT then
				error(`{name}GameServerThrottled: {name} request was throttled by game server limits or the request queue was full.`, 0)
			end
			S.warn(`DataStore request was added to queue. If request queue fills, further requests will be dropped. Try sending fewer requests.Key = {key}`)
			local me = coroutine.running()
			table.insert(k.queue, me)
			repeat
				S.task.wait()
				fill(k)
				while coroutine.status(k.queue[1]) == "dead" do
					table.remove(k.queue, 1)
				end
			until k.queue[1] == me and k.left >= 1
			table.remove(k.queue, 1)
		end
		k.left -= 1
		-- Those of the last minute, over the whole game.
		local at = now()
		while k.taken[k.first] ~= nil and k.taken[k.first] <= at - 60 * SECOND do
			k.taken[k.first] = nil
			k.first += 1
		end
		local n = k.first
		while k.taken[n] ~= nil do
			n += 1
		end
		if n - k.first >= 300 and n - k.first >= 300 + KINDS[name][4] * playing() then
			S.task.wait()
			local what = string.lower(string.gsub(name, "(%l)(%u)", "%1 %2"))
			error(`502: API Services rejected request with error. Error code: {KINDS[name][5]} Reason: The {what} request rate exceeds the allowed maximum for the experience.`, 0)
		end
		k.taken[n] = at
	end

	-- As many players are on this server, and in the game.
	function limits.crowd(n: number)
		for _, k in kinds do
			fill(k)
		end
		limits.players = n
		table.insert(counts, { at = now(), n = n })
	end

	function methods.GetRequestBudgetForRequestType(_, kind)
		local k = kinds[OLDER[kind.Name] or kind.Name]
		fill(k)
		return math.floor(k.left)
	end

	function methods.SetRateLimitForRequestType(_, kind, base: number, each: number)
		local k = kinds[kind.Name] or gap(`can't set the limit of \`{kind.Name}\``)
		for at, n in { base, each } do
			local what, most = if at == 1 then "base" else "per-player", if at == 1 then 10000 else 200
			if n < 0 or n > most then
				S.fail(`SetRateLimitForRequestType: proposed {what} limit {n} for DataStoreRequestType.{kind.Name} is out of range [0, {most}].`)
			end
		end
		fill(k)
		k.base, k.each = base, each
	end

	return limits
end
