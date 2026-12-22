--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from luau-edge.av at -O1. Edit the Anvil file, not this one.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function anvil_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local anvil_thread

do
	local map, files, shift = "1 0 241 3 242 4 252 5 262 7 263 8 273 9 283 10 284 11 285 12 286 13 289 16 292 19 293 20 303 21 306 0", {"luau-edge.av", 0}, debug.info(1, "l") - 14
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

local anvil_in_players = game:GetService("Players")
local anvil_in_list = {}
local anvil_in_waits = {}

local function anvil_in_come(player: Player)
	anvil_in_waits[player] = nil

	if player.Parent == nil or table.find(anvil_in_list, player) ~= nil then
		return
	end

	table.insert(anvil_in_list, player)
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
end)

for _, player in anvil_in_players:GetPlayers() do
	anvil_in_join(player)
end

local function anvil_playing(): { Player }
	return table.clone(anvil_in_list)
end

local network = ReplicatedStorage:FindFirstChild("network") or error("`ReplicatedStorage.FindFirstChild(\"network\")` is nil")
local hits = network:FindFirstChild("hit")

if hits ~= nil and not hits:IsA("BindableEvent") then
	hits = nil
end

if hits == nil then
	hits = error("`network.FindFirstChild(\"hit\") as? BindableEvent` is nil")
end

local log = network:FindFirstChild("log")

if log ~= nil and not log:IsA("BindableEvent") then
	log = nil
end

if log == nil then
	log = error("`network.FindFirstChild(\"log\") as? BindableEvent` is nil")
end

hits.Event:Connect(anvil_thread("`on` at luau-edge.av:7", function(who, target, at, kind)
	local player = who

	if not (typeof(player) == "Instance" and player:IsA("Player")) then
		player = nil
	end

	if player == nil then
		return
	end

	local part = target

	if not (typeof(part) == "Instance" and part:IsA("BasePart")) then
		part = nil
	end

	if part == nil then
		return
	end

	local spot: vector = (if typeof(at) == "Vector3" then at else nil) or part.Position
	local name: string = (if type(kind) == "string" then kind else nil) or "none"
	log:Fire("hit", player.Name, part, spot.X, name)
	log:Fire()
end, true))

local _1 = anvil_playing()
hits:Fire(_1[1] or anvil_past_end(_1, 1), workspace:FindFirstChild("Goblin"), Vector3.new(1, 2, 3), "slash")

for _, player in anvil_playing() do
	local body = player.Character

	if body ~= nil and not body:IsA("Model") then
		body = nil
	end

	if body == nil then
		continue
	end

	log:Fire("body", body.PrimaryPart)
end

return nil
