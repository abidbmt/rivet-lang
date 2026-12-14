--!optimize 2
-- Written by Rivet from try-roblox.rivet at -O1. Edit the Rivet file, not this one.
local TextService = game:GetService("TextService")
local Players = game:GetService("Players")
local rivet_thread
do
	local map, files, shift = "1 0 79 1 80 2 85 3 88 2 89 5 90 6 92 7 93 6 94 9 95 10 105 11 109 12 112 13 115 14 117 16 121 17 123 0", {"try-roblox.rivet", 0}, debug.info(1, "l") - 7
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
local rivet_err = table.freeze({})
local function rivet_result_eq(a: any, b: any): boolean
	local err = type(a) == "table" and a[1] == rivet_err
	if err ~= (type(b) == "table" and b[1] == rivet_err) then
		return false
	end
	if err then
		return a[2] == b[2]
	end
	return a == b
end
local function shown(player, text)
	local _1, result = pcall(TextService.FilterStringAsync, TextService, text, player.UserId)
	if not _1 then return {rivet_err, tostring(result)} end
	if result == nil then
		return {rivet_err, "no result"}
	end
	local _3, _2 = pcall(result.GetNonChatStringForBroadcastAsync, result)
	if not _3 then return {rivet_err, tostring(_2)} end
	return _2
end
local function name_of(id)
	local _4, name = pcall(Players.GetNameFromUserIdAsync, Players, id)
	if not _4 then return {rivet_err, tostring(name)} end
	return name
end
Players.PlayerAdded:Connect(rivet_thread("`on` at try-roblox.rivet:9", function(player)
	local head
	local it = player.Character
	if it ~= nil then
		head = it:FindFirstChild("Head")
	else
		head = nil
	end
	if head ~= nil and not head:IsA("BasePart") then
		head = nil
	end
	local it_ = head
	if it_ ~= nil then
		it_:Destroy()
	end
	local _5 = shown(player, "hello")
	if type(_5) ~= "table" then
		local text = _5
		print(text)
	else
		local why = _5[2]
		print(`filter failed: {why}`)
	end
	local name = name_of(User.fromId(-5))
	if type(name) == "table" then
		name = "someone"
	end
	print(name)
end))
return nil
