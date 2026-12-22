--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from main.av at -O1. Edit the Anvil file, not this one.
local function anvil_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local anvil_owned = setmetatable({}, { __mode = "k" })

local function anvil_until<T>(item: T, owner: Instance): T
	local bag = anvil_owned[owner]

	if bag == nil then
		bag = { connections = {}, threads = setmetatable({}, { __mode = "k" }) }
		anvil_owned[owner] = bag

		owner.Destroying:Connect(function()
			anvil_owned[owner] = nil

			for _, connection in bag.connections do
				connection:Disconnect()
			end

			for thread in bag.threads do
				if not pcall(task.cancel, thread) then
					task.defer(task.cancel, thread)
				end
			end
		end)
	end

	if type(item) == "thread" then
		bag.threads[item] = true
	else
		table.insert(bag.connections, item)
	end

	return item
end

local anvil_clock: number? = nil

local function anvil_same(a: any, b: any): boolean
	if a == b then
		return true
	elseif type(a) ~= "table" or type(b) ~= "table" then
		return false
	end

	for k, v in a do
		if not anvil_same(v, b[k]) then
			return false
		end
	end

	for k in b do
		if a[k] == nil then
			return false
		end
	end

	return true
end

local anvil_scope: { any }? = nil

type AnvilSet = {
	list: { (any?, string?) -> () },
	live: { [(any?, string?) -> ()]: boolean },
	dead: number,
	one: ((any?, string?) -> ())?,
}

local function anvil_set(): AnvilSet
	return { list = {}, live = {}, dead = 0, one = nil }
end

local function anvil_show_each(set: AnvilSet, item: any?, field: string?)
	local list, live = set.list, set.live

	for j = 1, #list do
		local show = list[j]

		if live[show] then
			show(item, field)
		end
	end
end

-- Small enough that Luau writes it in place at -O2.
local function anvil_show(set: AnvilSet, item: any?, field: string?)
	local one = set.one

	if one ~= nil then
		one(item, field)
	else
		anvil_show_each(set, item, field)
	end
end

-- What follows several of the changes runs once.
local function anvil_show_sets(item: any?, field: string?, ...: AnvilSet)
	local ran = {}

	for i = 1, select("#", ...) do
		local set = select(i, ...)
		local list, live = set.list, set.live

		for j = 1, #list do
			local show = list[j]

			if live[show] and not ran[show] then
				ran[show] = true
				show(item, field)
			end
		end
	end
end

-- A set with one function runs it alone, with no walk.
local function anvil_join(sets: { AnvilSet }, show: (any?, string?) -> ())
	for _, set in sets do
		table.insert(set.list, show)
		set.live[show] = true
		set.one = if #set.list - set.dead == 1 then show else nil
	end
end

local function anvil_leave(sets: { AnvilSet }, show: (any?, string?) -> ())
	for _, set in sets do
		if set.live[show] then
			set.live[show] = nil
			set.dead += 1

			if set.dead * 2 > #set.list then
				local list = {}

				for _, f in set.list do
					if set.live[f] then
						table.insert(list, f)
					end
				end

				set.list = list
				set.dead = 0
			end

			set.one = nil

			if #set.list - set.dead == 1 then
				for _, f in set.list do
					if set.live[f] then
						set.one = f
					end
				end
			end
		end
	end
end

local function anvil_follow(instance: Instance, show: () -> (), ...: AnvilSet)
	show()
	local sets = { ... }
	anvil_join(sets, show)

	local function stop()
		anvil_leave(sets, show)
	end

	-- A block that takes its Instance away stops it at once: Destroying may
	-- come later, after a change it can no longer read.
	if anvil_scope ~= nil then
		table.insert(anvil_scope, stop)
	end

	anvil_until({ Disconnect = stop }, instance)
end

local function anvil_remake(owner: Instance, body: () -> (), ...: AnvilSet)
	local sets = { ... }
	local made, inner = {}, {}

	local function run()
		local before = {}

		for _, child in owner:GetChildren() do
			before[child] = true
		end

		local outer = anvil_scope
		anvil_scope = inner
		local ok, err = pcall(body)
		anvil_scope = outer

		if not ok then
			error(err, 0)
		end

		for _, child in owner:GetChildren() do
			if not before[child] then
				table.insert(made, child)
			end
		end
	end

	-- What it made goes, with what the blocks inside it made since.
	local function clear()
		for _, stop in inner do
			stop()
		end

		table.clear(inner)

		for _, child in made do
			child:Destroy()
		end

		table.clear(made)
	end

	local function show()
		clear()
		run()
	end

	local function stop()
		anvil_leave(sets, show)
		clear()
	end

	anvil_join(sets, show)
	run()

	if anvil_scope ~= nil then
		table.insert(anvil_scope, stop)
	end

	anvil_until({ Disconnect = stop }, owner)
end

local function anvil_copy(v: any, depth: number): any
	if type(v) ~= "table" then
		return v
	elseif depth > 32 then
		return {}
	end

	local out = {}

	for k, x in v do
		out[k] = anvil_copy(x, depth + 1)
	end

	return out
end

local anvil_row: (any, (any, any, number?) -> (), number?) -> () = nil :: any

local function anvil_made(row: any, instance: Instance)
	if row.made == nil then
		row.made = instance
	elseif row.more == nil then
		row.more = { instance }
	else
		table.insert(row.more, instance)
	end
end

local function anvil_rows(owner: Instance, body: () -> (), listed: boolean, copy: string, ...: AnvilSet)
	local sets = { ... }
	local flat = copy == "flat"
	local rows = {}

	-- What a row made goes, with what follows inside it. When its owner was
	-- destroyed, what is still in the owner went with it.
	local function drop(child: Instance, gone: boolean?)
		if gone then
			local at = child.Parent

			if at == nil or at == owner then
				return
			end
		end

		child:Destroy()
	end

	local function clear(r, gone: boolean?)
		for i = 1, #r do
			r[i]()
		end

		if r.made ~= nil then
			drop(r.made, gone)
		end

		if r.more ~= nil then
			for _, child in r.more do
				drop(child, gone)
			end
		end
	end

	local function run(item: any?, field: string?)
		local old, new, taken = rows, {}, {}
		local known = if listed then nil else {}

		if known ~= nil then
			for _, child in owner:GetChildren() do
				known[child] = true
			end
		end

		-- A row is kept while its item is the same, and over `enumerate()`
		-- its place too.
		local function row(item: any, make: (any, any, number?) -> (), place: number?)
			local at = #new + 1
			local r = old[at]

			if r ~= nil and not taken[at] and r.place == place and anvil_same(r.item, item) then
				taken[at] = true
				table.insert(new, r)
				return
			end

			for i, r in old do
				if not taken[i] and r.place == place and anvil_same(r.item, item) then
					taken[i] = true
					table.insert(new, r)
					return
				end
			end

			r = { item = if flat then table.clone(item) else anvil_copy(item, 0), place = place }
			local outer = anvil_scope
			anvil_scope = r
			make(item, r, place)
			anvil_scope = outer

			if known ~= nil then
				for _, child in owner:GetChildren() do
					if not known[child] then
						known[child] = true
						anvil_made(r, child)
					end
				end
			end

			table.insert(new, r)
		end

		-- A stop in a row leaves the list as it was before this run.
		local outer, scope = anvil_row, anvil_scope
		anvil_row = row
		local ok, err = pcall(body)
		anvil_row, anvil_scope = outer, scope
		rows = new

		for i, r in old do
			if not taken[i] then
				clear(r)
			end
		end

		if not ok then
			error(err, 0)
		end
	end

	local function stop(gone: boolean?)
		anvil_leave(sets, run)

		for _, r in rows do
			clear(r, gone)
		end

		table.clear(rows)
	end

	anvil_join(sets, run)
	run()

	if anvil_scope ~= nil then
		table.insert(anvil_scope, stop)
	end

	anvil_until({
		Disconnect = function()
			stop(true)
		end,
	}, owner)
end

local anvil_ticking = false
local anvil_tick_gone: { () -> () } = {}

local function anvil_tick(list: { { any } }, instance: Instance, last: any, ...: any): { number? }
	local insts = list[1]
	local n = #insts + 1
	local handle: { number? } = { n }
	insts[n] = instance
	list[2][n] = last
	list[3][n] = handle

	for k = 1, select("#", ...) do
		list[k + 3][n] = (select(k, ...))
	end

	local function stop()
		if anvil_ticking then
			table.insert(anvil_tick_gone, stop)
			return
		end

		local at = handle[1]

		if at ~= nil then
			handle[1] = nil
			local m = #insts

			for _, column in list do
				column[at] = column[m]
				column[m] = nil
			end

			if at ~= m then
				list[3][at][1] = at
			end
		end
	end

	if anvil_scope ~= nil then
		table.insert(anvil_scope, stop)
	end

	anvil_until({ Disconnect = stop }, instance)
	return handle
end

local anvil_tick_runs: { () -> () } = {}

local function anvil_tick_end()
	anvil_ticking = false

	if #anvil_tick_gone > 0 then
		local gone = anvil_tick_gone
		anvil_tick_gone = {}

		for _, stop in gone do
			stop()
		end
	end
end

-- A frame that stopped on an error ends its rows first.
@native local function anvil_tick_all(set: AnvilSet)
	anvil_tick_end()
	anvil_ticking = true

	for i = 1, #anvil_tick_runs do
		anvil_tick_runs[i]()
	end

	anvil_tick_end()

	if #set.list > 0 then
		anvil_show(set)
	end
end

local anvil_ticks = { { {}, {}, {} }, { {}, {}, {}, {}, {} } }

local anvil_shows = {
	anvil_set(), -- climbers
	anvil_set(), -- title
	false,
	anvil_set(), -- the clock
}

game:GetService("RunService").Heartbeat:Connect(@native function() anvil_clock = workspace:GetServerTimeNow() local ok, message = pcall(anvil_tick_all, anvil_shows[4]) anvil_clock = nil if not ok then error(message, 0) end end)

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _1 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _1 * 0 ~= 0 then anvil_whole("math.floor") end
		local ticks: number = _1
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _2 = math.floor(math.max(seconds, 0) + 1e-6)
	if _2 * 0 ~= 0 then anvil_whole("math.floor") end
	return whole_clock(_2)
end

local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _3 = math.ceil((ends - (anvil_clock or workspace:GetServerTimeNow())) * scale - 1e-6)
	if _3 * 0 ~= 0 then anvil_whole("math.ceil") end
	return clock(_3 / scale, places)
end

@native local function clock_since(start: number, places: number)
	return clock((anvil_clock or workspace:GetServerTimeNow()) - start, places)
end

local climbers: {any} = {}
local title: string = "Climb"
local opened: number = (anvil_clock or workspace:GetServerTimeNow())

table.insert(anvil_tick_runs, @native function()
	local _4 = anvil_ticks[1]
	local _5, _6 = _4[1], _4[2]

	for _7 = #_5, 1, -1 do
		local _8 = title .. " " .. clock_since(opened, 0)

		if _8 ~= _6[_7] then
			_6[_7] = _8
			_5[_7].Text = _8
		end
	end
end)

table.insert(anvil_tick_runs, @native function()
	local _9 = anvil_ticks[2]
	local _10, _11, _13, _14 = _9[1], _9[2], _9[4], _9[5]

	for _12 = #_10, 1, -1 do
		local _15: string = _13[_12]
		local _16: number = _14[_12]
		local _17 = _15 .. " " .. clock_since(_16, 0)

		if _17 ~= _11[_12] then
			_11[_12] = _17
			_10[_12].Text = _17
		end
	end
end)

local function board(holder)
	local folder = Instance.new("Folder")
	folder.Name = "Board"

	do
		do
			local _18 = Instance.new("TextLabel")
			_18.Name = "Title"
			local _19 = anvil_tick(anvil_ticks[1], _18, nil)

			local function _20()
				local _21
				_21 = title .. " " .. clock_since(opened, 0)
				local _22 = _19[1]

				if _22 ~= nil and _21 ~= anvil_ticks[1][2][_22] then
					anvil_ticks[1][2][_22] = _21
					_18.Text = _21
				end
			end

			anvil_follow(_18, _20, anvil_shows[2])
			_18.Parent = folder
		end

		@native local function _23()
			local function _24(climber: {any}, _25)
				do
					local _26 = Instance.new("TextLabel")
					_26.Name = climber.name
					local _27 = climber.name .. " " .. clock_since(climber.started, 0)
					_26.Text = _27
					anvil_tick(anvil_ticks[2], _26, _27, climber.name, climber.started)
					_26.Parent = folder
					anvil_made(_25, _26)
				end
			end

			for _, climber: {any} in climbers do
				anvil_row(climber, _24)
			end
		end

		anvil_rows(folder, _23, true, "flat", anvil_shows[1])
	end

	folder.Parent = holder
	return folder
end

local shelf = board(workspace)

local function shown(name: string)
	local label = shelf:FindFirstChild(name)

	if label ~= nil and not label:IsA("TextLabel") then
		label = nil
	end

	if label == nil then
		return "gone"
	end

	return label.Text
end

local function lap(holder)
	local from: number = (anvil_clock or workspace:GetServerTimeNow())
	local from_shows = anvil_set()

	do
		local _28 = Instance.new("TextLabel")
		_28.Name = "Lap"
		local _29

		@native local function _30()
			local _31
			_31 = clock_since(from, 0)

			if _31 ~= _29 then
				_29 = _31
				_28.Text = _31
			end
		end

		anvil_follow(_28, _30, from_shows, anvil_shows[4])
		_28.Parent = holder
	end

	from -= 5
	anvil_show(from_shows)
end

local function climb(name: string, ago: number)
	table.insert(climbers, {name = name, started = (anvil_clock or workspace:GetServerTimeNow()) - ago})
	anvil_show(anvil_shows[1])
end

return nil
