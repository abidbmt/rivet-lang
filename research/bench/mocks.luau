--!stand-in stand-in-data.luau
-- Pain 28: the stand-ins for Roblox's data stores and memory stores in the collection, on the same
-- checks. Each check says what Roblox's own service does, from its documentation (creator-docs
-- f1ece7c: GlobalDataStore.yaml, error-codes-and-limits.md, MemoryStoreSortedMap.yaml), and
-- prints what the stand-in did. A stand-in that differs lets a test pass that the game fails.
-- The stand-ins are required from their own modules, never through the switch beside them, which
-- on a live server hands back Roblox's own service: nothing here reaches a real data store.
-- Off Roblox, HttpService's JSON comes from stand-in-data.luau; on Roblox, from Roblox.
-- Run by research/bench/run.sh mocks.

local MANY = 200

local stores = {
	{ "MockDataStoreService (buildthomas)", function()
		return require(Packages.MockDataStoreService)
	end },
	{ "lapis-mockdatastore (@rbxts)", function()
		return require(Packages.LapisMock).new()
	end },
}

-- Runs f in a thread of its own, letting waits pass, and says whether it waited.
local function settle(f)
	local done, ok, a, b, n = false, nil, nil, nil, 0
	task.spawn(function()
		local r = table.pack(pcall(f))
		ok, a, b, n = r[1], r[2], r[3], r.n - 1
		done = true
	end)
	local waited = not done
	local frames = 0
	while not done and frames < 3600 do
		frames += 1
		if __standin then __flush(1 / 60) else task.wait() end
	end
	if not done then return false, "did not finish in 3,600 frames", nil, 0, true end
	return ok, a, b, n, waited
end

local function short(err)
	return (string.gsub(string.sub(tostring(err), 1, 120), "%s+", " "))
end

local function refused(call)
	local ok, err = settle(call)
	return if ok then "stored" else "refused: " .. short(err)
end

-- SetAsync, or where a stand-in has none, UpdateAsync, which Roblox checks the same way.
local function put(store, key, value)
	if store.SetAsync then
		return store:SetAsync(key, value)
	end
	return store:UpdateAsync(key, function() return value end)
end

-- Each check: its name, what Roblox does, and what the stand-in did, as a short text that starts
-- with Roblox's answer when it agrees.
local checks = {
	{ "GetAsync gives what SetAsync stored", "yes", function(service)
		local store = service:GetDataStore("bench")
		settle(function() put(store, "a", { coins = 5 }) end)
		local _, value = settle(function() return store:GetAsync("a") end)
		return if type(value) == "table" and value.coins == 5 then "yes" else `no: {short(value)}`
	end },
	{ "GetAsync gives a copy, not the table stored", "yes", function(service)
		local store = service:GetDataStore("bench")
		local saved = { coins = 5 }
		settle(function() put(store, "copy", saved) end)
		saved.coins = 6
		local _, value = settle(function() return store:GetAsync("copy") end)
		value.coins = 7
		local _, again = settle(function() return store:GetAsync("copy") end)
		return if again.coins == 5 then "yes" else `no: {again.coins} after the game changed its tables`
	end },
	{ "GetAsync also gives the key's info", "yes", function(service)
		local store = service:GetDataStore("bench")
		settle(function() put(store, "info", 1) end)
		local _, _, info, n = settle(function() return store:GetAsync("info") end)
		return if n >= 2 and info ~= nil and info.Version ~= nil then "yes" else `no: {n} value{if n == 1 then "" else "s"}`
	end },
	{ "GetAsync of a key not read before waits", "yes", function(service)
		local store = service:GetDataStore("bench")
		local _, _, _, _, waited = settle(function() return store:GetAsync("unread") end)
		return if waited then "yes" else "no: it answers at once"
	end },
	{ "UpdateAsync gives the new value", "yes", function(service)
		local store = service:GetDataStore("bench")
		settle(function() put(store, "u", { coins = 5 }) end)
		local _, value = settle(function()
			return store:UpdateAsync("u", function(old) old.coins += 1; return old end)
		end)
		return if type(value) == "table" and value.coins == 6 then "yes" else `no: {short(value)}`
	end },
	{ "IncrementAsync adds", "yes", function(service)
		local store = service:GetDataStore("bench")
		if not store.IncrementAsync then return "no: it has no IncrementAsync" end
		settle(function() store:IncrementAsync("n", 3) end)
		local _, value = settle(function() return store:IncrementAsync("n", 3) end)
		return if value == 6 then "yes" else `no: {short(value)}`
	end },
	{ "RemoveAsync gives the old value and leaves nil", "yes", function(service)
		local store = service:GetDataStore("bench")
		settle(function() put(store, "r", { coins = 5 }) end)
		local _, old = settle(function() return store:RemoveAsync("r") end)
		local _, now = settle(function() return store:GetAsync("r") end)
		return if type(old) == "table" and old.coins == 5 and now == nil then "yes" else `no: {short(old)}, then {short(now)}`
	end },
	{ "A function is refused (104)", "refused", function(service)
		local store = service:GetDataStore("bench")
		return refused(function() put(store, "f", function() end) end)
	end },
	{ "A Vector3 is refused (104)", "refused", function(service)
		local store = service:GetDataStore("bench")
		return refused(function() put(store, "v", { at = Vector3.new(1, 2, 3) }) end)
	end },
	{ "NaN is refused", "refused", function(service)
		local store = service:GetDataStore("bench")
		return refused(function() put(store, "nan", { x = 0 / 0 }) end)
	end },
	{ "A string that is not UTF-8 is refused", "refused", function(service)
		local store = service:GetDataStore("bench")
		return refused(function() put(store, "utf", "\255") end)
	end },
	{ "A key of 51 characters is refused (102)", "refused", function(service)
		local store = service:GetDataStore("bench")
		return refused(function() put(store, string.rep("k", 51), 1) end)
	end },
	{ "An empty key is refused (101)", "refused", function(service)
		local store = service:GetDataStore("bench")
		return refused(function() put(store, "", 1) end)
	end },
	{ "4,194,304 bytes of JSON are stored", "stored", function(service)
		local store = service:GetDataStore("bench")
		return refused(function() put(store, "big", string.rep("x", 4194304 - 2)) end)
	end },
	{ "4,194,305 bytes of JSON are refused (105)", "refused", function(service)
		local store = service:GetDataStore("bench")
		return refused(function() put(store, "big", string.rep("x", 4194305 - 2)) end)
	end },
	{ "A GetAsync spends one of the GetAsync budget", "yes", function(service)
		local store = service:GetDataStore("bench")
		local before = service:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.GetAsync)
		settle(function() store:GetAsync("never") end)
		local after = service:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.GetAsync)
		return if after == before - 1 then "yes" else `no: {before}, then {after}`
	end },
}

for _, entry in stores do
	local name, make = entry[1], entry[2]
	local ok, service = pcall(make)
	if not ok then
		print(`loads | {name} | no | {short(service)}`)
		continue
	end
	local right = 0
	for _, check in checks do
		local ran, said = pcall(check[3], service)
		said = if ran then said else "stopped: " .. short(said)
		local agrees = string.sub(said, 1, #check[2]) == check[2]
		if agrees then right += 1 end
		print(`check | {name} | {check[1]} | {said} | {if agrees then "as Roblox" else "unlike Roblox"}`)
	end
	print(`checks | {name} | {right} of {#checks} as Roblox`)
end

-- The memory store stand-in, alone of its kind: a sorted map's expiry, and its limits
-- (MemoryStoreSortedMap.yaml: 45 days at most; sorted-map.md: keys of 128 characters at most).
do
	local name = "MockMemoryStoreService (easy-games)"
	local ok, service = pcall(require, Packages.MockMemoryStoreService)
	if not ok then
		print(`loads | {name} | no | {short(service)}`)
	else
		local map = service:GetSortedMap("bench")
		local mapChecks = {
			{ "GetAsync gives what SetAsync stored", "yes", function()
				settle(function() map:SetAsync("a", 5, 60) end)
				local _, value = settle(function() return map:GetAsync("a") end)
				return if value == 5 then "yes" else `no: {short(value)}`
			end },
			{ "An item is gone after its expiration", "yes", function()
				settle(function() map:SetAsync("e", 5, 2) end)
				settle(function() task.wait(3) end)
				local _, value = settle(function() return map:GetAsync("e") end)
				return if value == nil then "yes" else `no: {short(value)} after 3 s of 2`
			end },
			{ "An expiration over 45 days is refused", "refused", function()
				return refused(function() map:SetAsync("long", 1, 3888001) end)
			end },
			{ "A key of 129 characters is refused", "refused", function()
				return refused(function() map:SetAsync(string.rep("k", 129), 1, 60) end)
			end },
			{ "GetAsync of a key not read before waits", "yes", function()
				local _, _, _, _, waited = settle(function() return map:GetAsync("unread") end)
				return if waited then "yes" else "no: it answers at once"
			end },
		}
		local right = 0
		for _, check in mapChecks do
			local ran, said = pcall(check[3])
			said = if ran then said else "stopped: " .. short(said)
			local agrees = string.sub(said, 1, #check[2]) == check[2]
			if agrees then right += 1 end
			print(`check | {name} | {check[1]} | {said} | {if agrees then "as Roblox" else "unlike Roblox"}`)
		end
		print(`checks | {name} | {right} of {#mapChecks} as Roblox`)
	end
end
