--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from goes.rivet at -O1. Edit the Rivet file, not this one.
local rivet_thread

do
	local map, files, shift = "1 0 478 16 479 17 495 20 496 21 500 22 501 21 503 23 504 21 506 24 507 21 509 27 512 30 513 31 514 32 515 37 518 39 520 40 523 42 524 43 526 44 529 47 530 48 535 54 536 57 538 59 539 60 542 63 543 64 558 65 559 66 573 67 574 68 575 0", {"goes.rivet", 0}, debug.info(1, "l") - 8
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

local function rivet_go(m: any, from: number, to: number, place: string, ...)
	if not m[from][to] then
		error(`{place} can't go from {m.names[from]} to {m.names[to]}: {m.ways[from]}`, 2)
	end
end

local rivet_goes_Door = {
	names = { "Shut", "Open", "Locked" },
	ways = {
		"Shut goes to Open or Locked",
		"Open goes to Shut",
		"Locked goes to Shut",
	},
	{ [2] = true, [3] = true },
	{ [1] = true },
	{ [1] = true },
}

local rivet_tied = 0
local rivet_lives = {}
rivet_lives.__index = rivet_lives
local rivet_weak = { __mode = "k" }

local function rivet_untie(item: any)
	if type(item) == "thread" then
		if not pcall(task.cancel, item) then
			task.defer(task.cancel, item)
		end
	elseif type(item) == "function" then
		task.spawn(item)
	else
		item:Disconnect()
	end
end

local function rivet_tie<T>(item: T, life: any): T
	local items = life.items

	if items == true then
		rivet_untie(item)

		if type(item) == "thread" then
			return coroutine.create(function() end) :: any
		end

		return item
	end

	if not items then
		if type(item) ~= "thread" then
			local a = life.a

			if not a then
				life.a = item
				return item
			end

			local b = life.b

			if not b then
				if a ~= item then
					life.b = item
				end

				return item
			elseif b == item then
				return item
			elseif a == item then
				life.a, life.b = b, item
				return item
			end
		end

		items = {}
		life.items = items
		local a, b = life.a, life.b

		if a then
			rivet_tied += 1
			items[a] = rivet_tied
			life.a = false
		end

		if b then
			rivet_tied += 1
			items[b] = rivet_tied
			life.b = false
		end
	end

	rivet_tied += 1

	if type(item) == "thread" then
		local threads = life.threads

		if not threads then
			threads = setmetatable({}, rivet_weak)
			life.threads = threads
		end

		threads[item] = rivet_tied
	else
		items[item] = rivet_tied
	end

	return item
end

local function rivet_loose(life: any, item: any)
	local items = life.items

	if items then
		if items ~= true then
			items[item] = nil
		end
	elseif life.a == item then
		life.a, life.b = life.b, false
	elseif life.b == item then
		life.b = false
	end
end

local function rivet_last_first(x: any, y: any): boolean
	return x[1] > y[1]
end

local function rivet_life_end(life: any)
	local items = life.items

	if items == true then
		return
	end

	life.items = true
	local up = life.up

	if up then
		if getmetatable(up) == rivet_lives then
			rivet_loose(up, life)
		else
			up:Disconnect()
		end
	end

	if not items then
		local a, b = life.a, life.b

		if b then
			if type(b) == "table" then
				b:Disconnect()
			else
				rivet_untie(b)
			end
		end

		if a then
			if type(a) == "table" then
				a:Disconnect()
			else
				rivet_untie(a)
			end
		end

		return
	end

	local ending = {}

	for item, n in items do
		table.insert(ending, { n, item })
	end

	local threads = life.threads

	if threads then
		for thread, n in threads do
			table.insert(ending, { n, thread })
		end
	end

	table.sort(ending, rivet_last_first)

	for _, e in ending do
		rivet_untie(e[2])
	end
end

rivet_lives.Disconnect = rivet_life_end

function rivet_lives.Connect(life: any, f: () -> ()): any
	rivet_tie(f, life)

	return {
		Disconnect = function()
			rivet_loose(life, f)
		end,
	}
end

local function rivet_life(within: any?): any
	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	if within == nil then
		return life
	end

	if getmetatable(within) == rivet_lives then
		life.up = within
		rivet_tie(life, within)
	else
		life.up = within.Destroying:Connect(function()
			rivet_life_end(life)
		end)
	end

	return life
end

local rivet_states = setmetatable({}, { __mode = "k" })
local rivet_var_states = {}

local function rivet_state_life(holder: any, key: any): any
	local lives = if holder == nil then rivet_var_states else rivet_states[holder]

	if lives == nil then
		lives = {}
		rivet_states[holder] = lives
	end

	local life = lives[key]

	if life == nil then
		life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
		lives[key] = life
	end

	return life
end

local function rivet_went(holder: any, key: any)
	local lives = if holder == nil then rivet_var_states else rivet_states[holder]

	if lives ~= nil then
		local life = lives[key]

		if life ~= nil then
			lives[key] = nil
			rivet_life_end(life)
		end
	end
end

local Door_Shut = table.freeze({"Shut"})

local function knock(house: {any}, by: string)
	local _1
	local _2 = house.door

	if _2 == "Shut" then
		_1 = 1
	elseif _2 == "Open" then
		_1 = 2
	else
		_1 = 3
	end

	rivet_go(rivet_goes_Door, _1, 2, "house.door")
	house.door, house.door_1 = "Open", by
	rivet_went(house, "door")
end

local function show(house: {any})
	local text: string
	local _3 = house.door

	if _3 == "Shut" then
		text = "shut"
	elseif _3 == "Open" then
		local by = house.door_1
		text = "opened by " .. by
	else
		local key = house.door_1
		text = `locked with key {key}`
	end

	rivet_logs:Output("{house.name}: {text}", { ["house.name"] = house.name, text = text })
end

local hall: {any} = {name = "Hall", door = "Shut", door_1 = false}
knock(hall, "Ana")
show(hall)
local _4 = hall.door

if _4 == "Open" then
	hall.door, hall.door_1 = "Shut", false
	rivet_went(hall, "door")
	hall.door, hall.door_1 = "Locked", 7
	rivet_went(hall, "door")

	rivet_tie(task.delay(1, rivet_thread("`after` at goes.rivet:42", function()
		hall.door, hall.door_1 = "Shut", false
		rivet_went(hall, "door")
		show(hall)
	end, true)), rivet_state_life(hall, "door"))

	rivet_tie(task.delay(2, rivet_thread("`after` at goes.rivet:47", function()
		print("never: the door moved at 1")
	end, true)), rivet_state_life(hall, "door"))
else
end

show(hall)
local door: {any} = Door_Shut

rivet_tie(task.delay(0.5, rivet_thread("`after` at goes.rivet:59", function()
	print("the porch door is still shut")
end, true)), rivet_state_life(nil, 7))

task.wait(3)
local _5
local _6 = door
local _7 = _6[1]

if _7 == "Shut" then
	_5 = 1
elseif _7 == "Open" then
	_5 = 2
else
	_5 = 3
end

rivet_go(rivet_goes_Door, _5, 3, "door")
door = {"Locked", 1}
rivet_went(nil, 7)
print("knocking at a locked door")
local _8
local _9 = hall.door

if _9 == "Shut" then
	_8 = 1
elseif _9 == "Open" then
	_8 = 2
else
	_8 = 3
end

rivet_go(rivet_goes_Door, _8, 3, "hall.door")
hall.door, hall.door_1 = "Locked", 2
rivet_went(hall, "door")
knock(hall, "Bo")
print("never")
return nil
