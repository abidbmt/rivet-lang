--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from children.av at -O1. Edit the Anvil file, not this one.
local anvil_thread

do
	local map, files, shift = "1 0 300 20 301 21 307 22 308 23 309 25 312 26 315 29 328 30 331 33 332 34 338 35 339 34 341 38 342 39 344 41 345 42 346 43 351 0", {"children.av", 0}, debug.info(1, "l") - 8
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

local function anvil_as_kids(x: Instance?, kids: { any }, class: boolean?): Instance?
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
		elseif anvil_as_kids(c, kind) == nil then
			return nil
		end
	end

	return x
end

local function anvil_child(x: Instance, name: string, class: string): Instance?
	local c = x:FindFirstChild(name)

	if c ~= nil and c:IsA(class) then
		return c
	end

	return nil
end

local function anvil_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local anvil_kids_Chest__Controller = {"AnimationController", "Animator", "Animator"}
local anvil_kids_Chest = {"Model", "Controller", anvil_kids_Chest__Controller, "Open", "Animation"}
local anvil_kids_Body = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}

local function anvil_is_Body(x: Instance?, class: boolean?)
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

local function open(found)
	local chest = anvil_as_kids(found, anvil_kids_Chest)

	if chest == nil then
		return
	end

	local track = anvil_child_sure(anvil_child_sure(chest, "Controller"), "Animator"):LoadAnimation(anvil_child_sure(chest, "Open"))
	track:Play()
	local glow = anvil_child(chest, "Glow", "BasePart")

	if glow ~= nil then
		glow.Transparency = 1
	end

	local it_
	local it = anvil_child(chest, "Lock", "BasePart")

	if it ~= nil then
		it_ = anvil_child(it, "Sparks", "ParticleEmitter")
	else
		it_ = nil
	end

	if it_ ~= nil then
		it_:Emit(10)
	end

	print(chest.Name)
end

local function near(player, at: vector)
	local body, _1, _2 = anvil_is_Body(player.Character, false)

	if body == nil then
		return false
	end

	return _1.Health > 0 and vector.magnitude(_2.Position - at) < 10
end

workspace.ChildAdded:Connect(anvil_thread("`on` at children.av:38", @native function(child)
	open(child)

	for _, player in anvil_playing() do
		if near(player, Vector3.new(0, 0, 0)) then
			print(player.Name)
		end
	end
end, true))

return nil
