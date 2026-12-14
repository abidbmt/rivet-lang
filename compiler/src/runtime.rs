//! Luau that Rivet's written programs carry: small helpers, and the runtime
//! behind `saved struct`. Written once here, by hand, and copied into each
//! program that uses it.

/// A list read or written outside it stops here, naming the caller's line.
/// The `...` keeps Luau from inlining it at level 2, which would lose that line.
pub const PAST_END: &str = r#"local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end"#;

/// `until owner` on a handler, timer or `spawn` block: when the owner is
/// destroyed, the handler is disconnected and the thread cancelled. Each owner
/// has one bag and one `Destroying` handler, which Roblox removes with it.
/// Threads are held weakly, so one that has ended is let go before then.
/// A thread can't cancel itself: one that destroys its own owner is cancelled
/// as soon as it next waits.
pub const UNTIL: &str = r#"local rivet_owned = setmetatable({}, { __mode = "k" })
local function rivet_until<T>(item: T, owner: Instance): T
	local bag = rivet_owned[owner]
	if bag == nil then
		bag = { connections = {}, threads = setmetatable({}, { __mode = "k" }) }
		rivet_owned[owner] = bag
		owner.Destroying:Connect(function()
			rivet_owned[owner] = nil
			for _, connection in bag.connections do
				connection:Disconnect()
			end
			for thread in bag.threads do
				if not pcall(task.cancel, thread) then
					task.defer(task.cancel, thread)
				end
			end
		end)
	end
	if type(item) == "thread" then
		bag.threads[item] = true
	else
		table.insert(bag.connections, item)
	end
	return item
end"#;

/// `@limit(per_second: n)` on a server remote: each player has a bucket of n
/// calls, at least one, that fills at n a second; a call when it is empty is
/// dropped. A player's bucket goes when they leave.
pub const LIMIT: &str = r#"local function rivet_limit(per_second: number): (Player) -> boolean
	local most = math.max(per_second, 1)
	local buckets = {}
	game:GetService("Players").PlayerRemoving:Connect(function(player)
		buckets[player] = nil
	end)
	return function(player)
		local now = os.clock()
		local bucket = buckets[player]
		if bucket == nil then
			bucket = { most, now }
			buckets[player] = bucket
		end
		local calls = math.min(most, bucket[1] + (now - bucket[2]) * per_second)
		bucket[2] = now
		if calls < 1 then
			bucket[1] = calls
			return false
		end
		bucket[1] = calls - 1
		return true
	end
end"#;

/// `saved struct`: each one loads for a player when they join, and saves when
/// they leave, every minute and when the server closes. A save that did not
/// load is never written back, so an outage cannot wipe progress.
pub const SAVED: &str = r#"local function rivet_saved(name: string, fresh: () -> any, shape: { [string]: string })
	local handlers = {}
	return {
		name = name,
		fresh = fresh,
		shape = shape,
		saves = {},
		loaded_ok = {},
		handlers = handlers,
		loaded = { Connect = function(_, f) table.insert(handlers, f) end },
	}
end
local function rivet_saved_start(kinds: { any })
	local Players = game:GetService("Players")
	local DataStoreService = game:GetService("DataStoreService")
	-- Three tries, a second and two apart; none more once the place is refused.
	local function attempt(f)
		local err
		for try = 1, 3 do
			local ok, result = pcall(f)
			if ok then
				return true, result
			end
			err = result
			local text = tostring(err)
			if string.find(text, "403", 1, true) or string.find(text, "publish", 1, true) then
				break
			end
			if try < 3 then
				task.wait(try)
			end
		end
		return false, err
	end
	local function fits(kind, v)
		if kind == "int" then
			return type(v) == "number" and v // 1 == v and v * 0 == 0
		elseif kind == "number" then
			return type(v) == "number" and v * 0 == 0
		elseif kind == "string" then
			return type(v) == "string"
		end
		return type(v) == "boolean"
	end
	local stores = {}
	local function store(saved)
		local s = stores[saved]
		if s == nil then
			if game.PlaceId == 0 then
				error("this place is not published, so it has no data stores", 0)
			end
			s = DataStoreService:GetDataStore(saved.name)
			stores[saved] = s
		end
		return s
	end
	local function save(saved, player, record)
		if not saved.loaded_ok[player] then
			return
		end
		local data = {}
		for key in saved.shape do
			data[key] = record[key]
		end
		local ok, err = attempt(function()
			store(saved):UpdateAsync("player_" .. player.UserId, function()
				return data
			end)
		end)
		if not ok then
			warn(`{saved.name} for {player.Name} was not saved: {err}`)
		end
	end
	local function load(player)
		for _, saved in kinds do
			task.spawn(function()
				local ok, data = attempt(function()
					return store(saved):GetAsync("player_" .. player.UserId)
				end)
				if player.Parent == nil then
					return
				end
				local record = saved.fresh()
				if ok then
					if type(data) == "table" then
						for key, kind in saved.shape do
							if fits(kind, data[key]) then
								record[key] = data[key]
							end
						end
					end
					saved.loaded_ok[player] = true
				else
					warn(`{saved.name} for {player.Name} did not load, so it starts fresh and is not saved: {data}`)
				end
				saved.saves[player] = record
				for _, f in saved.handlers do
					task.spawn(f, player, record)
				end
			end)
		end
	end
	Players.PlayerAdded:Connect(load)
	for _, player in Players:GetPlayers() do
		load(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		for _, saved in kinds do
			local record = saved.saves[player]
			saved.saves[player] = nil
			if record ~= nil then
				save(saved, player, record)
			end
			saved.loaded_ok[player] = nil
		end
	end)
	local function save_all()
		local waiting = 0
		for _, saved in kinds do
			for player, record in saved.saves do
				waiting += 1
				task.spawn(function()
					save(saved, player, record)
					waiting -= 1
				end)
			end
		end
		return function()
			return waiting == 0
		end
	end
	game:BindToClose(function()
		local done = save_all()
		local started = os.clock()
		while not done() and os.clock() - started < 25 do
			task.wait(0.1)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(60)
			save_all()
		end
	end)
end"#;
