--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread
do
	local map, files, shift = "1 0 98 5 100 6 101 7 102 8 103 9 104 5 105 18 106 19 107 22 108 23 109 22 110 26 111 27 112 26 113 30 114 32 115 33 118 34 124 37 125 38 127 40 128 41 130 44 131 45 133 48 134 49 135 50 137 51 138 52 139 53 140 54 141 55 142 56 143 57 144 58 145 59 146 61 147 62 148 63 151 64 158 65 162 66 166 67 167 68 168 69 169 70 170 71 171 72 172 73 176 78 177 79 179 0", {"main.rivet", 0}, debug.info(1, "l") - 8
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
	local function trace(message: any): string
		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)
			return if at then `{at}: ` else nil
		end)
		local out = { text }
		local level = 2
		while true do
			local s, l, name = debug.info(level, "sln")
			if s == nil then
				break
			end
			local at = s == source and place(l)
			if at then
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end
			level += 1
		end
		return table.concat(out, "\n")
	end
	local slow, begin, finish = {}, debug.profilebegin, debug.profileend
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
			local ok, message = xpcall(f, trace, ...)
			if timed then
				local took = os.clock() - t
				if finish then
					finish()
				end
				if took > 0.004 and t - (slow[started] or -1000) >= 30 then
					slow[started] = t
					warn(`slow: the {started} ran {string.format("%.1f", took * 1000)} ms in one go (a frame has 16.7 ms)`)
				end
			end
			if not ok then
				if stopped then
					-- A remote's client hears that it will get no value.
					pcall(stopped, ...)
				end
				local text = `{message}\n  in the {started}`
				error(text, 0)
			end
		end
	end
end
do
	local _1 = Instance.new("SpawnLocation")
	_1.Size = Vector3.new(6, 1, 6)
	_1.Position = Vector3.new(0, 0.5, 0)
	_1.Anchored = true
	_1.Parent = workspace
end
local COMMON: {any} = {value = 1, size = 2.5, color = Color3.fromRGB(255, 200, 40)}
local RARE: {any} = {value = 5, size = 4, color = Color3.fromRGB(230, 40, 40)}
local function kind_for(roll: number)
	return if roll <= 20 then RARE else COMMON
end
local function random_spot()
	return Vector3.new(math.random(-48, 48), 3, math.random(-48, 48))
end
local counters: {any} = {}
local function add_counter(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player
	local _2 = Instance.new("IntValue")
	_2.Name = "Coins"
	_2.Value = 0
	_2.Parent = stats
	counters[player] = _2
end
Players.PlayerAdded:Connect(rivet_thread("`on` at main.rivet:37", function(player)
	add_counter(player)
end, true))
for _, player in Players:GetPlayers() do
	add_counter(player)
end
Players.PlayerRemoving:Connect(rivet_thread("`on` at main.rivet:44", function(player)
	counters[player] = nil
end, true))
local function place_coin()
	local kind: {any} = kind_for(math.random(1, 100))
	local kind_size: number = kind.size
	local coin = Instance.new("Part")
	coin.Name = "Coin"
	coin.Shape = Enum.PartType.Cylinder
	coin.Size = Vector3.new(0.4, kind_size, kind_size)
	coin.Color = kind.color
	coin.Material = Enum.Material.Neon
	coin.Anchored = true
	coin.CanCollide = false
	coin.Position = random_spot()
	coin.Parent = workspace
	local taken: boolean = false
	coin.Touched:Connect(rivet_thread("`on` at main.rivet:62", function(hit)
		if taken then
			return
		end
		local character = hit.Parent
		if character ~= nil and not character:IsA("Model") then
			character = nil
		end
		if character == nil then
			return
		end
		local player = Players:GetPlayerFromCharacter(character)
		if player == nil then
			return
		end
		local counter = counters[player]
		if counter == nil then
			return
		end
		taken = true
		counter.Value += kind.value
		coin.Parent = nil
		task.delay(5, rivet_thread("`after` at main.rivet:70", function()
			coin.Position = random_spot()
			coin.Parent = workspace
			taken = false
		end, true))
	end, true))
end
for _ = 1, 30 do
	place_coin()
end
return nil
