--!optimize 2
-- Written by Rivet from limit.rivet at -O1. Edit the Rivet file, not this one.
local rivet_thread
do
	local map, files, shift = "1 0 103 6 104 8 106 7 118 11 119 13 121 12 130 16 131 17 133 16 136 0", {"limit.rivet", 0}, debug.info(1, "l") - 5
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
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_cast = Instance.new("RemoteEvent")
remote_cast.Name = "cast"
remote_cast.Parent = rivet_remotes
local remote_report = Instance.new("RemoteEvent")
remote_report.Name = "report"
remote_report.Parent = rivet_remotes
local remote_free = Instance.new("RemoteEvent")
remote_free.Name = "free"
remote_free.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
local function rivet_limit(per_second: number): (Player) -> boolean
	local most = math.max(per_second, 1)
	local buckets = {}
	game:GetService("Players").PlayerRemoving:Connect(function(player)
		buckets[player] = nil
	end)
	return function(player)
		local now = os.clock()
		local bucket = buckets[player]
		if bucket == nil then
			bucket = { most, now }
			buckets[player] = bucket
		end
		local calls = math.min(most, bucket[1] + (now - bucket[2]) * per_second)
		bucket[2] = now
		if calls < 1 then
			bucket[1] = calls
			return false
		end
		bucket[1] = calls - 1
		return true
	end
end
local remote_cast_limit = rivet_limit(4)
local remote_report_limit = rivet_limit(0.5)
local function cast(player, ability, at)
	print(`{player.Name} casts at {at.X}`)
end
remote_cast.OnServerEvent:Connect(rivet_thread("remote `cast`", function(player, ability, at)
	if not remote_cast_limit(player) then
		return
	end
	if not (ability == "Sword" or ability == "Heal") then
		return
	end
	if not (typeof(at) == "Vector3" and (at.X + at.Y + at.Z) * 0 == 0) then
		return
	end
	cast(player, ability, at)
end))
local function report(player, text)
	print(text)
end
remote_report.OnServerEvent:Connect(rivet_thread("remote `report`", function(player, text)
	if not remote_report_limit(player) then
		return
	end
	if not (type(text) == "string") then
		return
	end
	report(player, text)
end))
local function free(player)
	print(player.Name)
end
remote_free.OnServerEvent:Connect(rivet_thread("remote `free`", function(player)
	free(player)
end))
return nil
