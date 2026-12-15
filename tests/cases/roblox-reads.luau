--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from roblox-reads.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 178 6 179 7 180 8 185 10 186 11 190 12 195 16 196 17 200 18 205 22 206 23 207 24 208 25 211 28 212 29 214 30 215 31 218 34 219 35 220 36 221 37 224 40 225 41 231 42 236 46 237 47 241 48 242 49 247 0", {"roblox-reads.rivet", 0}, debug.info(1, "l") - 12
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

local towers = {size = {}, hits = {}}
local spots: {any} = {Vector3.new(0, 1, 0), Vector3.new(4, 1, 0)}
local base = Instance.new("Part")
base.Name = "Base"
base.Anchored = true
base.Parent = workspace

base.Changed:Connect(rivet_thread("`on` at roblox-reads.rivet:10", @native function(name: string)
	do
		local towers_size: {number} = towers.size

		for t = 1, #towers_size do
			towers_size[t] += 1
		end
	end
end, true))

base.Touched:Connect(rivet_thread("`on` at roblox-reads.rivet:16", @native function(hit)
	do
		local towers_hits: {number} = towers.hits

		for t = 1, #towers.size do
			towers_hits[t] += 1
		end
	end
end, true))

local function grow(t: {any})
	local before: number = t.size
	base.Transparency = 0.5
	print(before + t.size)
end

local function count(t: {any})
	local t_hits: number = t.hits
	local before: number = t_hits
	base.Transparency = 0.25
	print(before + t_hits)
end

local function wait_for(t: {any})
	local before: number = t.hits
	local found = workspace:WaitForChild("Base", 5)
	print(before + t.hits)
end

@native local function place()
	local spots: {any} = spots

	do
		local towers_size: {number} = towers.size

		for t = 1, #towers_size do
			print((spots[1] + spots[2] * towers_size[t]).X)
		end
	end
end

@native local function place_slowly()
	do
		local towers_size: {number} = towers.size

		for t = 1, #towers_size do
			local found = workspace:WaitForChild("Base", 5)
			print((spots[1] + spots[2] * towers_size[t]).X)
		end
	end
end

return nil
