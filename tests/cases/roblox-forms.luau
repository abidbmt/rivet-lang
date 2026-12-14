--!optimize 2
-- Written by Rivet from roblox-forms.rivet at -O1. Edit the Rivet file, not this one.
local rivet_thread
do
	local map, files, shift = "1 0 66 1 70 2 71 3 72 4 73 5 74 7 75 8 77 10 78 12 82 13 83 14 87 15 88 16 89 18 90 19 92 22 93 23 94 24 95 23 96 26 97 0", {"roblox-forms.rivet", 0}, debug.info(1, "l") - 5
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
local base = Instance.new("Part")
base.Name = "Base"
base.Anchored = true
base.Parent = workspace
local up = Vector3.new(0, 1, 0)
base.Position = base.Position + up * 2
base.Material = Enum.Material.Slate
print(base.Position.Y + up:Dot(Vector3.zero))
local function paint(part, color)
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
local named = (found or base).Name
print(named)
task.delay(1.5, rivet_thread("`after` at roblox-forms.rivet:18", function()
	base:Destroy()
end))
local function first_part()
	print("once")
	return base
end
first_part().Transparency += 0.5
return nil
