--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from threads.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 151 1 152 3 153 4 154 3 155 7 156 8 157 9 159 12 160 13 162 16 163 17 165 20 166 21 168 20 175 24 176 25 177 26 178 27 180 29 182 24 189 0", {"threads.rivet", 0}, debug.info(1, "l") - 11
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
		return tostring(v)
	end
	local function call_text(call: { any }): string
		local values = {}
		for k = 1, call[5].n do
			table.insert(values, said(call[5][k], string.sub(call[4], k, k)))
		end
		return `{call[2].Name} ({call[2].UserId}): {call[3]}({table.concat(values, ", ")})`
	end
	local slow, begin, finish = {}, debug.profilebegin, debug.profileend
	function rivet_thread(started: string, f: (...any) -> ...any, timed: boolean?): (...any) -> ()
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
				error(text, 0)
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
local remote_crunch = Instance.new("RemoteEvent")
remote_crunch.Name = "crunch"
remote_crunch.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
local scores: {any} = {3, 5}
local function score_of(place: number)
	return scores[place] or rivet_past_end(scores, place)
end
task.spawn(rivet_thread("`spawn` at threads.rivet:7", function()
	task.wait(1)
	print(score_of(3))
end))
task.delay(2, rivet_thread("`after` at threads.rivet:12", function()
	error("the timer stopped")
end, true))
Players.PlayerAdded:Connect(rivet_thread("`on` at threads.rivet:16", function(player)
	print(player.Name)
end, true))
local function wave(player, times: number)
	print(`{player.Name} waves {10 // (if times == 0 then rivet_nonzero(0, "//") else times)}`)
end
remote_wave.OnServerEvent:Connect(rivet_thread("remote `wave`", function(player, times)
	if not (type(times) == "number" and times // 1 == times and times * 0 == 0) then
		return
	end
	rivet_heard(player, "wave", "v", times)
	wave(player, times)
end, true))
@native local function crunch(player, count: number)
	local sum: number = 0
	for i = 1, count do
		sum += i % 7
	end
	print(`{player.Name} crunched {sum}`)
end
remote_crunch.OnServerEvent:Connect(rivet_thread("remote `crunch`", function(player, count)
	if not (type(count) == "number" and count // 1 == count and count * 0 == 0) then
		return
	end
	rivet_heard(player, "crunch", "v", count)
	crunch(player, count)
end, true))
return nil
