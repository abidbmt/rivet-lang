--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from try-roblox.rivet at -O1. Edit the Rivet file, not this one.
local TextService = game:GetService("TextService")
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 275 1 276 2 283 3 286 2 288 6 289 7 291 8 292 7 294 11 295 12 304 13 310 15 314 16 317 17 320 20 326 21 329 0", {"try-roblox.rivet", 0}, debug.info(1, "l") - 10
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

local rivet_logs = nil

pcall(function()
	local service = game:GetService("LogService")

	if service.Output ~= nil and service.Warn ~= nil then
		rivet_logs = service
	end
end)

if rivet_logs == nil then
	local function fill(template: string, values: { [string]: any }): string
		local out, at = {}, 1

		while true do
			local brace = string.find(template, "[{}]", at)

			if brace == nil then
				table.insert(out, string.sub(template, at))
				return table.concat(out)
			end

			table.insert(out, string.sub(template, at, brace - 1))
			local c = string.sub(template, brace, brace)
			local close = string.find(template, "}", brace + 1, true)

			if string.sub(template, brace + 1, brace + 1) == c then
				table.insert(out, c)
				at = brace + 2
			elseif c == "{" and close ~= nil then
				local v = values[string.sub(template, brace + 1, close - 1)]
				table.insert(out, if v == nil then string.sub(template, brace, close) else tostring(v))
				at = close + 1
			else
				table.insert(out, c)
				at = brace + 1
			end
		end
	end

	rivet_logs = {
		Output = function(_, template: string, values: { [string]: any })
			print(fill(template, values))
		end,
		Warn = function(_, template: string, values: { [string]: any })
			warn(fill(template, values))
		end,
	}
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

local function rivet_as_kids(x: Instance?, kids: { any }, class: boolean?): Instance?
	if x == nil or class ~= false and not x:IsA(kids[1]) then
		return nil
	end

	for i = 2, #kids, 2 do
		local c = x:FindFirstChild(kids[i])
		local kind = kids[i + 1]

		if type(kind) == "string" then
			if c == nil or not c:IsA(kind) then
				return nil
			end
		elseif rivet_as_kids(c, kind) == nil then
			return nil
		end
	end

	return x
end

local function rivet_child(x: Instance, name: string, class: string): Instance?
	local c = x:FindFirstChild(name)

	if c ~= nil and c:IsA(class) then
		return c
	end

	return nil
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}

local function shown(player, text: string)
	local _1, result = pcall(TextService.FilterStringAsync, TextService, text, player.UserId)
	if not _1 then return {rivet_err, tostring(result)} end

	if result == nil then
		return {rivet_err, "no result"}
	end

	local _3, _2 = pcall(result.GetNonChatStringForBroadcastAsync, result)
	if not _3 then return {rivet_err, tostring(_2)} end
	return _2
end

local function name_of(id: User)
	local _4, name = pcall(Players.GetNameFromUserIdAsync, Players, id)
	if not _4 then return {rivet_err, tostring(name)} end
	return name
end

Players.PlayerAdded:Connect(rivet_thread("`on` at try-roblox.rivet:11", function(player)
	local head
	local it = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it ~= nil then
		head = rivet_child(it, "Head", "BasePart")
	else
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
		rivet_logs:Output("filter failed: {why}", { why = why })
	end

	local name: string = name_of(User.fromId(-5))

	if type(name) == "table" then
		name = "someone"
	end

	print(name)
end))

return nil
