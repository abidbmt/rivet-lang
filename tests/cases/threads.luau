--!optimize 2
-- Written by Rivet from threads.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local rivet_thread
do
	local map, files, shift = "1 0 82 1 83 3 84 4 85 3 86 7 87 8 88 9 90 12 91 13 93 16 94 17 96 20 97 21 99 20 105 0", {"threads.rivet", 0}, debug.info(1, "l") - 9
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
local function rivet_nonzero(n: number, op: string, ...): number
	if n == 0 then
		error(`an int {op} by 0`, 2)
	end
	return n
end
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_wave = Instance.new("RemoteEvent")
remote_wave.Name = "wave"
remote_wave.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
local scores = {3, 5}
local function score_of(place)
	return scores[place] or rivet_past_end(scores, place)
end
task.spawn(rivet_thread("`spawn` at threads.rivet:7", function()
	task.wait(1)
	print(score_of(3))
end))
task.delay(2, rivet_thread("`after` at threads.rivet:12", function()
	error("the timer stopped")
end))
Players.PlayerAdded:Connect(rivet_thread("`on` at threads.rivet:16", function(player)
	print(player.Name)
end))
local function wave(player, times)
	print(`{player.Name} waves {10 // (if times == 0 then rivet_nonzero(0, "//") else times)}`)
end
remote_wave.OnServerEvent:Connect(rivet_thread("remote `wave`", function(player, times)
	if not (type(times) == "number" and times // 1 == times and times * 0 == 0) then
		return
	end
	wave(player, times)
end))
return nil
