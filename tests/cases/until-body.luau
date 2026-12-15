--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from until-body.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local rivet_thread

do
	local map, files, shift = "1 0 739 3 740 4 741 5 747 6 748 7 750 9 751 10 755 13 756 14 759 17 760 18 765 23 766 24 769 26 770 27 774 30 775 31 778 34 779 35 783 0", {"until-body.rivet", 0}, debug.info(1, "l") - 10
	local source = debug.info(1, "s")
	local starts, lines

	-- The Rivet place, as `file:line`, of one of this module's Luau lines.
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
		return string.find(at, "^rivet[/.]") ~= nil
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

	-- On Roblox, a stop's first line (its Rivet place and message) is the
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

	function rivet_thread(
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

local rivet_logs = nil

pcall(function()
	local service = game:GetService("LogService")

	if service.Output ~= nil and service.Warn ~= nil then
		rivet_logs = service
	end
end)

if rivet_logs == nil then
	local function fill(template: string, values: { [string]: any }): string
		local out, at = {}, 1

		while true do
			local brace = string.find(template, "[{}]", at)

			if brace == nil then
				table.insert(out, string.sub(template, at))
				return table.concat(out)
			end

			table.insert(out, string.sub(template, at, brace - 1))
			local c = string.sub(template, brace, brace)
			local close = string.find(template, "}", brace + 1, true)

			if string.sub(template, brace + 1, brace + 1) == c then
				table.insert(out, c)
				at = brace + 2
			elseif c == "{" and close ~= nil then
				local v = values[string.sub(template, brace + 1, close - 1)]
				table.insert(out, if v == nil then string.sub(template, brace, close) else tostring(v))
				at = close + 1
			else
				table.insert(out, c)
				at = brace + 1
			end
		end
	end

	rivet_logs = {
		Output = function(_, template: string, values: { [string]: any })
			print(fill(template, values))
		end,
		Warn = function(_, template: string, values: { [string]: any })
			warn(fill(template, values))
		end,
	}
end

local rivet_owned = setmetatable({}, { __mode = "k" })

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
end

local rivet_tied = 0
local rivet_lives = {}
rivet_lives.__index = rivet_lives
local rivet_weak = { __mode = "k" }

local function rivet_untie(item: any)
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

local function rivet_tie<T>(item: T, life: any): T
	local items = life.items

	if items == true then
		rivet_untie(item)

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
			rivet_tied += 1
			items[a] = rivet_tied
			life.a = false
		end

		if b then
			rivet_tied += 1
			items[b] = rivet_tied
			life.b = false
		end
	end

	rivet_tied += 1

	if type(item) == "thread" then
		local threads = life.threads

		if not threads then
			threads = setmetatable({}, rivet_weak)
			life.threads = threads
		end

		threads[item] = rivet_tied
	else
		items[item] = rivet_tied
	end

	return item
end

local function rivet_loose(life: any, item: any)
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

local function rivet_last_first(x: any, y: any): boolean
	return x[1] > y[1]
end

local function rivet_life_end(life: any)
	local items = life.items

	if items == true then
		return
	end

	life.items = true
	local up = life.up

	if up then
		if getmetatable(up) == rivet_lives then
			rivet_loose(up, life)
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
				rivet_untie(b)
			end
		end

		if a then
			if type(a) == "table" then
				a:Disconnect()
			else
				rivet_untie(a)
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

	table.sort(ending, rivet_last_first)

	for _, e in ending do
		rivet_untie(e[2])
	end
end

rivet_lives.Disconnect = rivet_life_end

function rivet_lives.Connect(life: any, f: () -> ()): any
	rivet_tie(f, life)

	return {
		Disconnect = function()
			rivet_loose(life, f)
		end,
	}
end

local function rivet_life(within: any?): any
	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	if within == nil then
		return life
	end

	if getmetatable(within) == rivet_lives then
		life.up = within
		rivet_tie(life, within)
	else
		life.up = within.Destroying:Connect(function()
			rivet_life_end(life)
		end)
	end

	return life
end

local rivet_in_players = game:GetService("Players")
local rivet_in_list = {}
local rivet_in_waits = {}
local rivet_live = { players = {}, heard = {} }

function rivet_live.run(h: any, player: Player)
	local l = rivet_live.players[player]

	if h.live and l ~= nil and l.life ~= nil and h.lives[player] == nil then
		local life = rivet_life()
		h.lives[player] = life
		task.spawn(h.f, player, l.body, life)
	end
end

function rivet_live.stop(player: Player)
	local l = rivet_live.players[player]

	if l == nil then
		return
	end

	for _, c in l.hears do
		c:Disconnect()
	end

	table.clear(l.hears)
	local life = l.life
	l.life = nil
	l.body = nil

	if life == nil then
		return
	end

	for _, h in table.clone(rivet_live.heard) do
		local own = h.lives[player]

		if own ~= nil then
			h.lives[player] = nil
			rivet_life_end(own)
		end
	end

	rivet_life_end(life)
end

function rivet_live.begin(player: Player, l: any, body: Instance): boolean
	local humanoid = body:FindFirstChild("Humanoid")
	local root = body:FindFirstChild("HumanoidRootPart")

	if not body:IsA("Model") or humanoid == nil or not humanoid:IsA("Humanoid") or root == nil or not root:IsA("BasePart") then
		return false
	end

	for _, c in l.hears do
		c:Disconnect()
	end

	table.clear(l.hears)

	if humanoid.Health <= 0 then
		return true
	end

	local life = rivet_life()
	l.body = body
	l.life = life

	local function gone()
		if l.life == life then
			rivet_live.stop(player)
		end
	end

	table.insert(l.hears, humanoid:GetPropertyChangedSignal("Health"):Connect(function()
		if humanoid.Health <= 0 then
			gone()
		end
	end))

	table.insert(l.hears, humanoid.Died:Connect(gone))
	table.insert(l.hears, body.Destroying:Connect(gone))

	for _, h in table.clone(rivet_live.heard) do
		rivet_live.run(h, player)
	end

	return true
end

function rivet_live.start(player: Player, body: Instance?)
	rivet_live.stop(player)
	local l = rivet_live.players[player]

	if l == nil or body == nil or rivet_live.begin(player, l, body) then
		return
	end

	table.insert(l.hears, body.ChildAdded:Connect(function()
		if l.life == nil and player.Character == body then
			rivet_live.begin(player, l, body)
		end
	end))
end

function rivet_live.of(player: Player): any
	local l = rivet_live.players[player]
	return if l == nil then nil else l.life
end

local function rivet_in_come(player: Player)
	rivet_in_waits[player] = nil

	if player.Parent == nil or table.find(rivet_in_list, player) ~= nil then
		return
	end

	table.insert(rivet_in_list, player)
	local l = { body = nil, life = nil, hears = {}, own = {} }
	rivet_live.players[player] = l

	table.insert(l.own, player.CharacterAdded:Connect(function(body)
		rivet_live.start(player, body)
	end))

	table.insert(l.own, player.CharacterRemoving:Connect(function(body)
		if l.body == nil or l.body == body then
			rivet_live.stop(player)
		end
	end))

	rivet_live.start(player, player.Character)
end

local function rivet_in_join(player: Player)
	if rivet_in_waits[player] ~= nil then
		return
	end

	if player.Presence == Enum.PlayerPresence.Connected then
		rivet_in_come(player)
		return
	end

	local watch: any

	watch = player:GetPropertyChangedSignal("Presence"):Connect(function()
		if player.Presence == Enum.PlayerPresence.Connected then
			watch:Disconnect()
			rivet_in_come(player)
		end
	end)

	rivet_in_waits[player] = watch
end

rivet_in_players.PlayerAdded:Connect(rivet_in_join)

rivet_in_players.PlayerRemoving:Connect(function(player: Player)
	local watch = rivet_in_waits[player]

	if watch ~= nil then
		rivet_in_waits[player] = nil
		watch:Disconnect()
	end

	local i = table.find(rivet_in_list, player)

	if i ~= nil then
		table.remove(rivet_in_list, i)
	end

	local l = rivet_live.players[player]

	if l ~= nil then
		rivet_live.stop(player)

		for _, c in l.own do
			c:Disconnect()
		end

		rivet_live.players[player] = nil
	end
end)

for _, player in rivet_in_players:GetPlayers() do
	rivet_in_join(player)
end

local function rivet_playing(): { Player }
	return table.clone(rivet_in_list)
end

function rivet_live.spawned(): any
	return {
		Connect = function(_, f)
			local h = { f = f, lives = {}, live = true }
			table.insert(rivet_live.heard, h)

			for _, player in table.clone(rivet_in_list) do
				rivet_live.run(h, player)
			end

			return {
				Disconnect = function()
					if not h.live then
						return
					end

					h.live = false
					local i = table.find(rivet_live.heard, h)

					if i ~= nil then
						table.remove(rivet_live.heard, i)
					end

					for player, life in h.lives do
						h.lives[player] = nil
						rivet_life_end(life)
					end
				end,
			}
		end,
	}
end

local function rivet_as_kids(x: Instance?, kids: { any }, class: boolean?): Instance?
	if x == nil or class ~= false and not x:IsA(kids[1]) then
		return nil
	end

	for i = 2, #kids, 2 do
		local c = x:FindFirstChild(kids[i])
		local kind = kids[i + 1]

		if type(kind) == "string" then
			if c == nil or not c:IsA(kind) then
				return nil
			end
		elseif rivet_as_kids(c, kind) == nil then
			return nil
		end
	end

	return x
end

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}

local function rivet_is_Character(x: Instance?, class: boolean?)
	if x == nil or class ~= false and not x:IsA("Model") then
		return nil, nil, nil
	end

	local c1 = x:FindFirstChild("Humanoid")

	if c1 == nil or not c1:IsA("Humanoid") then
		return nil, nil, nil
	end

	local c2 = x:FindFirstChild("HumanoidRootPart")

	if c2 == nil or not c2:IsA("BasePart") then
		return nil, nil, nil
	end

	return x, c1, c2
end

Players.PlayerAdded:Connect(rivet_thread("`on` at until-body.rivet:3", function(player)
	rivet_until(player.CharacterAdded:Connect(rivet_thread("`on` at until-body.rivet:4", function(body)
		local character, _1, _2 = rivet_is_Character(body, false)

		if character == nil then
			return
		end

		local root = _2
		local carrying = rivet_life(body)

		rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at until-body.rivet:9", @native function()
			local character_Humanoid = rivet_child_sure(character, "Humanoid")
			character_Humanoid.Health += 1
		end, true)), character)

		rivet_until(task.delay(3, rivet_thread("`after` at until-body.rivet:13", function()
			rivet_logs:Output("{player.Name} still standing", { ["player.Name"] = player.Name })
		end, true)), root)

		carrying:Connect(rivet_thread("`on` at until-body.rivet:17", function()
			rivet_logs:Output("{player.Name} put it down", { ["player.Name"] = player.Name })
		end, true))
	end, true)), player)
end, true))

rivet_live.spawned():Connect(rivet_thread("`on` at until-body.rivet:23", function(player, character, life)
	local glow = Instance.new("Highlight")
	glow.Parent = character

	rivet_tie(RunService.Heartbeat:Connect(rivet_thread("`on` at until-body.rivet:26", @native function()
		local character_Humanoid_ = rivet_child_sure(character, "Humanoid")
		character_Humanoid_.Health += 1
	end, true)), life)

	rivet_tie(task.delay(3, rivet_thread("`after` at until-body.rivet:30", function()
		rivet_logs:Output("{player.Name} still standing", { ["player.Name"] = player.Name })
	end, true)), life)

	life:Connect(rivet_thread("`on` at until-body.rivet:34", function()
		glow.FillColor = Color3.new(0.4, 0.4, 0.4)
	end, true))
end, true))

return nil
