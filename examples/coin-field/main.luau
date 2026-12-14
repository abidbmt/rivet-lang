--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 160 5 162 6 163 7 164 8 165 9 166 5 167 18 168 19 169 22 170 23 171 22 172 26 173 27 174 26 175 30 176 32 177 33 180 34 186 37 187 38 189 40 190 41 192 44 193 45 195 48 196 49 197 50 199 51 200 52 201 53 202 54 203 55 204 56 205 57 206 58 207 59 208 61 209 62 210 63 213 64 220 65 224 66 228 67 229 68 230 69 231 70 232 71 233 72 234 73 238 78 239 79 241 0", {"main.rivet", 0}, debug.info(1, "l") - 8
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
	-- The last remote calls the server heard, for a stop to name: who sent
	-- what, in order. `how` says how to write each value: an Instance by its
	-- place, an enum's case, a string in quotes.
	local heard, at, hearing = {}, 0, setmetatable({}, { __mode = "k" })
	function rivet_heard(player: Player, name: string, how: string, ...: any)
		local call = { os.clock(), player, name, how, table.pack(...) }
		at = at % 12 + 1
		heard[at] = call
		hearing[coroutine.running()] = call
	end
	local function said(v: any, how: string): string
		if v == nil then
			return "nil"
		elseif how == "i" and typeof(v) == "Instance" then
			return v:GetFullName()
		elseif how == "e" then
			return `.{v}`
		elseif how == "s" then
			return string.format("%q", v)
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		end
		return if how == "c" then `.{v[1]}(…)` elseif type(v) == "table" then "{…}" else tostring(v)
	end
	local function call_text(call: { any }): string
		local values = {}
		for k = 1, call[5].n do
			table.insert(values, said(call[5][k], string.sub(call[4], k, k)))
		end
		return `{call[2].Name} ({call[2].UserId}): {call[3]}({table.concat(values, ", ")})`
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
	function rivet_thread(
		started: string,
		f: (...any) -> ...any,
		timed: boolean?,
		stopped: ((...any) -> ())?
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
				local this = hearing[coroutine.running()]
				if this ~= nil and string.sub(started, 1, 6) == "remote" then
					text ..= `, sent by {call_text(this)}`
				end
				if at > 0 then
					text ..= "\n  the last calls the server heard, oldest first:"
					local now = os.clock()
					for k = 1, 12 do
						local call = heard[(at + k - 1) % 12 + 1]
						if call ~= nil then
							text ..= `\n    {call_text(call)}, {string.format("%.1f", now - call[1])} s before`
						end
					end
				end
				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")
				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end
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
