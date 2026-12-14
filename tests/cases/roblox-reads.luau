--!optimize 2
-- Written by Rivet from roblox-reads.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local rivet_thread
do
	local map, files, shift = "1 0 69 6 70 7 71 8 75 10 76 11 79 12 83 16 84 17 87 18 91 22 92 23 93 24 94 25 96 28 97 29 99 30 100 31 102 34 103 35 104 36 105 37 107 40 108 41 112 42 116 46 117 47 120 48 121 49 125 0", {"roblox-reads.rivet", 0}, debug.info(1, "l") - 8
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
	function rivet_thread(started: string, f: (...any) -> ...any): (...any) -> ()
		return function(...)
			local ok, message = xpcall(f, trace, ...)
			if not ok then
				error(`{message}\n  in the {started}`, 0)
			end
		end
	end
end
local towers = {size = {}, hits = {}}
local spots = {Vector3.new(0, 1, 0), Vector3.new(4, 1, 0)}
local base = Instance.new("Part")
base.Name = "Base"
base.Anchored = true
base.Parent = workspace
base.Changed:Connect(rivet_thread("`on` at roblox-reads.rivet:10", function(name)
	do
		local towers_size = towers.size
		for t = 1, #towers_size do
			towers_size[t] += 1
		end
	end
end))
base.Touched:Connect(rivet_thread("`on` at roblox-reads.rivet:16", function(hit)
	do
		local towers_hits = towers.hits
		for t = 1, #towers.size do
			towers_hits[t] += 1
		end
	end
end))
local function grow(t)
	local before = t.size
	base.Transparency = 0.5
	print(before + t.size)
end
local function count(t)
	local t_hits = t.hits
	local before = t_hits
	base.Transparency = 0.25
	print(before + t_hits)
end
local function wait_for(t)
	local before = t.hits
	local found = workspace:WaitForChild("Base", 5)
	print(before + t.hits)
end
local function place()
	local spots = spots
	do
		local towers_size = towers.size
		for t = 1, #towers_size do
			print(((spots[1] or rivet_past_end(spots, 1)) + (spots[2] or rivet_past_end(spots, 2)) * towers_size[t]).X)
		end
	end
end
local function place_slowly()
	do
		local towers_size = towers.size
		for t = 1, #towers_size do
			local found = workspace:WaitForChild("Base", 5)
			print(((spots[1] or rivet_past_end(spots, 1)) + (spots[2] or rivet_past_end(spots, 2)) * towers_size[t]).X)
		end
	end
end
return nil
