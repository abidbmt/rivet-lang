--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from playing.av at -O1. Edit the Anvil file, not this one.
local Players = game:GetService("Players")
local anvil_thread

do
	local map, files, shift = "1 0 524 1 526 3 527 4 529 6 530 7 534 11 535 12 538 15 539 16 540 17 544 0", {"playing.av", 0}, debug.info(1, "l") - 9
	local source = debug.info(1, "s")
	local starts, lines

	-- The Anvil place, as `file:line`, of one of this module's Luau lines.
	local function place(luau: number): string?
		if starts == nil then
			starts, lines = {}, {}

			for at, line in string.gmatch(map, "(%d+) (%d+)") do
				table.insert(starts, tonumber(at))
				table.insert(lines, tonumber(line))
			end
		end

		local low, high, found = 1, #starts, 0

		while low <= high do
			local mid = (low + high) // 2

			if starts[mid] <= luau - shift then
				found, low = mid, mid + 1
			else
				high = mid - 1
			end
		end

		local line = lines[found]

		if line == nil or line == 0 then
			return nil
		end

		for i = #files - 1, 1, -2 do
			if files[i + 1] < line then
				return `{files[i]}:{line - files[i + 1]}`
			end
		end

		return nil
	end

	-- The framework's lines are its own: a stop names the game's.
	local function framework(at: string): boolean
		return string.find(at, "^anvil[/.]") ~= nil
	end

	local function trace(message: any): string
		local out = {}
		local first = nil
		local level = 2

		while true do
			local s, l, name = debug.info(level, "sln")

			if s == nil then
				break
			end

			local at = s == source and place(l)

			if at and not framework(at) then
				first = first or at
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end

			level += 1
		end

		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)

			if at and first and framework(at) then
				at = first
			end

			return if at then `{at}: ` else nil
		end)

		table.insert(out, 1, text)
		return table.concat(out, "\n")
	end

	-- On Roblox, a stop's first line (its Anvil place and message) is the
	-- error, which the Error Report counts by its text; the rest goes just
	-- before it as a structured warning, which the Report counts by its
	-- template. Off Roblox there is no LogService:Warn, and a stop is whole.
	local logs = nil

	pcall(function()
		local service = game:GetService("LogService")

		if service.Warn ~= nil then
			logs = service
		end
	end)

	local slow, begin, finish = {}, debug.profilebegin, debug.profileend

	-- The Developer Console's Luau heap names memory by this category.
	local setcategory, resetcategory = debug.setmemorycategory, debug.resetmemorycategory

	function anvil_thread(
		started: string,
		f: (...any) -> ...any,
		timed: boolean?,
		stopped: ((...any) -> ())?,
		heard: number?
	): (...any) -> ()
		return function(...)
			local t = 0

			if timed then
				if begin then
					begin(started)
				end

				t = os.clock()
			end

			if setcategory then
				setcategory(started)
			end

			local ok, message = xpcall(f, trace, ...)

			if setcategory then
				resetcategory()
			end

			if timed then
				local took = os.clock() - t

				if finish then
					finish()
				end

				if took > 0.004 and t - (slow[started] or -1000) >= 30 then
					slow[started] = t
					local ms = string.format("%.1f", took * 1000)

					if logs == nil or not pcall(logs.Warn, logs, "slow: the " .. started .. " ran {ms} ms in one go (a frame has 16.7 ms)", { ms = ms }) then
						warn(`slow: the {started} ran {ms} ms in one go (a frame has 16.7 ms)`)
					end
				end
			end

			if not ok then
				if stopped then
					-- A remote's client hears that it will get no value.
					pcall(stopped, ...)
				end

				local text = `{message}\n  in the {started}`
				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end

				error(text, 0)
			end
		end
	end
end

local anvil_owned = setmetatable({}, { __mode = "k" })

local function anvil_until<T>(item: T, owner: Instance): T
	local bag = anvil_owned[owner]

	if bag == nil then
		bag = { connections = {}, threads = setmetatable({}, { __mode = "k" }) }
		anvil_owned[owner] = bag

		owner.Destroying:Connect(function()
			anvil_owned[owner] = nil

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
end

local anvil_tied = 0
local anvil_lives = {}
anvil_lives.__index = anvil_lives
local anvil_weak = { __mode = "k" }

local function anvil_untie(item: any)
	if type(item) == "thread" then
		if not pcall(task.cancel, item) then
			task.defer(task.cancel, item)
		end
	elseif type(item) == "function" then
		task.spawn(item)
	else
		item:Disconnect()
	end
end

local function anvil_tie<T>(item: T, life: any): T
	local items = life.items

	if items == true then
		anvil_untie(item)

		if type(item) == "thread" then
			return coroutine.create(function() end) :: any
		end

		return item
	end

	if not items then
		if type(item) ~= "thread" then
			local a = life.a

			if not a then
				life.a = item
				return item
			end

			local b = life.b

			if not b then
				if a ~= item then
					life.b = item
				end

				return item
			elseif b == item then
				return item
			elseif a == item then
				life.a, life.b = b, item
				return item
			end
		end

		items = {}
		life.items = items
		local a, b = life.a, life.b

		if a then
			anvil_tied += 1
			items[a] = anvil_tied
			life.a = false
		end

		if b then
			anvil_tied += 1
			items[b] = anvil_tied
			life.b = false
		end
	end

	anvil_tied += 1

	if type(item) == "thread" then
		local threads = life.threads

		if not threads then
			threads = setmetatable({}, anvil_weak)
			life.threads = threads
		end

		threads[item] = anvil_tied
	else
		items[item] = anvil_tied
	end

	return item
end

local function anvil_loose(life: any, item: any)
	local items = life.items

	if items then
		if items ~= true then
			items[item] = nil
		end
	elseif life.a == item then
		life.a, life.b = life.b, false
	elseif life.b == item then
		life.b = false
	end
end

local function anvil_last_first(x: any, y: any): boolean
	return x[1] > y[1]
end

local function anvil_life_end(life: any)
	local items = life.items

	if items == true then
		return
	end

	life.items = true
	local up = life.up

	if up then
		if getmetatable(up) == anvil_lives then
			anvil_loose(up, life)
		else
			up:Disconnect()
		end
	end

	if not items then
		local a, b = life.a, life.b

		if b then
			if type(b) == "table" then
				b:Disconnect()
			else
				anvil_untie(b)
			end
		end

		if a then
			if type(a) == "table" then
				a:Disconnect()
			else
				anvil_untie(a)
			end
		end

		return
	end

	local ending = {}

	for item, n in items do
		table.insert(ending, { n, item })
	end

	local threads = life.threads

	if threads then
		for thread, n in threads do
			table.insert(ending, { n, thread })
		end
	end

	table.sort(ending, anvil_last_first)

	for _, e in ending do
		anvil_untie(e[2])
	end
end

anvil_lives.Disconnect = anvil_life_end

function anvil_lives.Connect(life: any, f: () -> ()): any
	anvil_tie(f, life)

	return {
		Disconnect = function()
			anvil_loose(life, f)
		end,
	}
end

local function anvil_life(within: any?): any
	local life = setmetatable({ a = false, b = false, items = false, up = false }, anvil_lives)

	if within == nil then
		return life
	end

	if getmetatable(within) == anvil_lives then
		life.up = within
		anvil_tie(life, within)
	else
		life.up = within.Destroying:Connect(function()
			anvil_life_end(life)
		end)
	end

	return life
end

local anvil_in_players = game:GetService("Players")
local anvil_in_list = {}
local anvil_in_waits = {}
local anvil_in_heard = {}

local function anvil_in_run(h: any, player: Player)
	if h.live and h.stays[player] == nil then
		local stay = anvil_life()
		h.stays[player] = stay
		task.spawn(h.f, player, stay)
	end
end

local function anvil_in_come(player: Player)
	anvil_in_waits[player] = nil

	if player.Parent == nil or table.find(anvil_in_list, player) ~= nil then
		return
	end

	table.insert(anvil_in_list, player)

	for _, h in table.clone(anvil_in_heard) do
		anvil_in_run(h, player)
	end
end

local function anvil_in_join(player: Player)
	if anvil_in_waits[player] ~= nil then
		return
	end

	if player.Presence == Enum.PlayerPresence.Connected then
		anvil_in_come(player)
		return
	end

	local watch: any

	watch = player:GetPropertyChangedSignal("Presence"):Connect(function()
		if player.Presence == Enum.PlayerPresence.Connected then
			watch:Disconnect()
			anvil_in_come(player)
		end
	end)

	anvil_in_waits[player] = watch
end

anvil_in_players.PlayerAdded:Connect(anvil_in_join)

anvil_in_players.PlayerRemoving:Connect(function(player: Player)
	local watch = anvil_in_waits[player]

	if watch ~= nil then
		anvil_in_waits[player] = nil
		watch:Disconnect()
	end

	local i = table.find(anvil_in_list, player)

	if i ~= nil then
		table.remove(anvil_in_list, i)
	end

	for _, h in table.clone(anvil_in_heard) do
		local stay = h.stays[player]

		if stay ~= nil then
			h.stays[player] = nil
			anvil_life_end(stay)
		end
	end
end)

for _, player in anvil_in_players:GetPlayers() do
	anvil_in_join(player)
end

local function anvil_playing(): { Player }
	return table.clone(anvil_in_list)
end

local function anvil_game_entered(): any
	return {
		Connect = function(_, f)
			local h = { f = f, stays = {}, live = true }
			table.insert(anvil_in_heard, h)

			for _, player in table.clone(anvil_in_list) do
				anvil_in_run(h, player)
			end

			return {
				Disconnect = function()
					if not h.live then
						return
					end

					h.live = false
					local i = table.find(anvil_in_heard, h)

					if i ~= nil then
						table.remove(anvil_in_heard, i)
					end

					for player, stay in h.stays do
						h.stays[player] = nil
						anvil_life_end(stay)
					end
				end,
			}
		end,
	}
end

local seen: {any} = {}

anvil_game_entered():Connect(anvil_thread("`on` at playing.av:3", function(player, stay)
	table.insert(seen, player.Name .. " in")

	stay:Connect(anvil_thread("`on` at playing.av:6", function()
		table.insert(seen, player.Name .. " out")
	end, true))
end, true))

Players.PlayerAdded:Connect(anvil_thread("`on` at playing.av:11", function(player)
	table.insert(seen, player.Name .. " joining")
end, true))

local function greet_while(sign)
	anvil_until(anvil_game_entered():Connect(anvil_thread("`on` at playing.av:16", function(player)
		table.insert(seen, "hello " .. player.Name)
	end, true)), sign)
end

return nil
