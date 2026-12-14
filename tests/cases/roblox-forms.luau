--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from roblox-forms.rivet at -O1. Edit the Rivet file, not this one.
local rivet_thread
do
	local map, files, shift = "1 0 97 1 101 2 102 3 103 4 104 5 105 7 106 8 108 10 109 12 113 13 114 14 118 15 119 16 120 18 121 19 123 22 124 23 125 24 126 23 127 26 128 0", {"roblox-forms.rivet", 0}, debug.info(1, "l") - 7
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
local base = Instance.new("Part")
base.Name = "Base"
base.Anchored = true
base.Parent = workspace
local up: vector = Vector3.new(0, 1, 0)
base.Position = base.Position + up * 2
base.Material = Enum.Material.Slate
print(base.Position.Y + vector.dot(up, Vector3.zero))
local function paint(part, color: Color3)
	part.Color = color
end
paint(base, Color3.new(1, 0, 0))
local same = base
if not same:IsA("BasePart") then
	same = nil
end
local found = workspace:FindFirstChild("Base")
local model = found
if model ~= nil and not model:IsA("Model") then
	model = nil
end
local named: string = (found or base).Name
print(named)
task.delay(1.5, rivet_thread("`after` at roblox-forms.rivet:18", function()
	base:Destroy()
end, true))
local function first_part()
	print("once")
	return base
end
first_part().Transparency += 0.5
return nil
