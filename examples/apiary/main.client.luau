--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread

do
	local map, files, shift = "1 0 1098 91 1099 92 1100 93 1101 94 1102 235 1113 259 1124 401 1125 402 1127 404 1128 405 1130 406 1131 407 1133 409 1134 410 1135 411 1141 404 1143 544 1144 545 1145 546 1156 545 1158 550 1159 551 1160 550 1162 554 1163 555 1164 556 1165 557 1166 558 1167 559 1168 560 1169 561 1170 555 1171 554 1173 565 1175 566 1176 567 1182 569 1187 570 1188 571 1189 572 1190 573 1191 574 1192 575 1194 576 1195 577 1201 579 1204 580 1209 581 1210 582 1211 583 1212 584 1213 585 1214 586 1215 579 1218 589 1219 590 1220 591 1221 592 1223 593 1224 594 1230 596 1232 597 1237 598 1239 599 1240 600 1247 596 1250 589 1253 570 1254 605 1255 606 1256 607 1257 608 1258 609 1259 610 1261 611 1262 612 1268 613 1276 614 1282 615 1330 616 1346 617 1362 619 1373 620 1375 621 1376 622 1377 623 1378 620 1381 626 1383 627 1384 628 1385 629 1386 630 1387 631 1388 632 1389 633 1390 626 1394 619 1397 605 1398 638 1399 639 1400 640 1401 641 1402 642 1403 643 1405 644 1406 645 1412 646 1420 647 1426 648 1428 650 1430 651 1488 638 1489 655 1493 656 1499 657 1504 658 1505 659 1506 660 1507 661 1508 662 1509 663 1510 664 1512 665 1513 666 1520 655 1523 569 1529 0", {"rules.rivet", 0, "look.rivet", 85, "world.rivet", 94, "events.rivet", 205, "board.rivet", 222, "hive.rivet", 248, "bees.rivet", 317, "meadow.rivet", 375, "rivet/note.rivet", 400, "purse.rivet", 414, "quests.rivet", 440, "screen.rivet", 536, "main.rivet", 669}, debug.info(1, "l") - 10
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

local rivet_owned = setmetatable({}, { __mode = "k" })

local function rivet_until<T>(item: T, owner: Instance): T
	local bag = rivet_owned[owner]

	if bag == nil then
		bag = { connections = {}, threads = setmetatable({}, { __mode = "k" }) }
		rivet_owned[owner] = bag

		owner.Destroying:Connect(function()
			rivet_owned[owner] = nil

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

local function rivet_same(a: any, b: any): boolean
	if a == b then
		return true
	elseif type(a) ~= "table" or type(b) ~= "table" then
		return false
	end

	for k, v in a do
		if not rivet_same(v, b[k]) then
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

local rivet_scope: { any }? = nil

type RivetSet = {
	list: { (any?, string?) -> () },
	live: { [(any?, string?) -> ()]: boolean },
	dead: number,
	one: ((any?, string?) -> ())?,
}

local function rivet_set(): RivetSet
	return { list = {}, live = {}, dead = 0, one = nil }
end

local function rivet_show_each(set: RivetSet, item: any?, field: string?)
	local list, live = set.list, set.live

	for j = 1, #list do
		local show = list[j]

		if live[show] then
			show(item, field)
		end
	end
end

-- Small enough that Luau writes it in place at -O2.
local function rivet_show(set: RivetSet, item: any?, field: string?)
	local one = set.one

	if one ~= nil then
		one(item, field)
	else
		rivet_show_each(set, item, field)
	end
end

-- What follows several of the changes runs once.
local function rivet_show_sets(item: any?, field: string?, ...: RivetSet)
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

-- A set whose one function is a kept list's tells its `fast`, which the
-- compiler writes, that list's function for each field it sets again on one
-- item's row: where the field is changed, that function is called at once.
-- Any other function, or none, tells it no fields.
local rivet_fast: { [any]: { [string]: (any) -> () } } = setmetatable({}, { __mode = "k" }) :: any

local function rivet_one(set: any, one: ((any?, string?) -> ())?)
	set.one = one
	local tell = set.fast

	if tell ~= nil then
		local fast = if one ~= nil then rivet_fast[one] else nil
		tell(fast or {})
	end
end

-- A set with one function runs it alone, with no walk.
local function rivet_join(sets: { RivetSet }, show: (any?, string?) -> ())
	for _, set in sets do
		table.insert(set.list, show)
		set.live[show] = true
		rivet_one(set, if #set.list - set.dead == 1 then show else nil)
	end
end

local function rivet_leave(sets: { RivetSet }, show: (any?, string?) -> ())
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

			local one = nil

			if #set.list - set.dead == 1 then
				for _, f in set.list do
					if set.live[f] then
						one = f
					end
				end
			end

			rivet_one(set, one)
		end
	end
end

local function rivet_follow(instance: Instance, show: () -> (), ...: RivetSet)
	show()
	local sets = { ... }
	rivet_join(sets, show)

	local function stop()
		rivet_leave(sets, show)
	end

	-- A block that takes its Instance away stops it at once: Destroying may
	-- come later, after a change it can no longer read.
	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({ Disconnect = stop }, instance)
end

local function rivet_remake(owner: Instance, body: () -> (), ...: RivetSet)
	local sets = { ... }
	local made, inner = {}, {}

	local function run()
		local before = {}

		for _, child in owner:GetChildren() do
			before[child] = true
		end

		local outer = rivet_scope
		rivet_scope = inner
		local ok, err = pcall(body)
		rivet_scope = outer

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
		rivet_leave(sets, show)
		clear()
	end

	rivet_join(sets, show)
	run()

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({ Disconnect = stop }, owner)
end

local function rivet_copy(v: any, depth: number): any
	if type(v) ~= "table" then
		return v
	elseif depth > 32 then
		return {}
	end

	local out = {}

	for k, x in v do
		out[k] = rivet_copy(x, depth + 1)
	end

	return out
end

local rivet_row: (any, (any, any, number?) -> (), number?) -> () = nil :: any

local function rivet_made(row: { any }, instance: Instance)
	if row[3] == false then
		row[3] = instance
	elseif row[4] == false then
		row[4] = { instance }
	else
		table.insert(row[4], instance)
	end
end

local function rivet_rows(owner: Instance, body: () -> (), listed: boolean, copy: string | { string }, size: number, patch: { [string]: (any, () -> ()) -> (any) -> () }?, ...: RivetSet)
	local sets = { ... }
	local flat = copy == "flat"
	local fields = if type(copy) == "table" then copy else nil
	local rows = {}

	-- Each item's row, or false when the item has two.
	local by_item = {}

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
		for i = size + 1, #r do
			r[i]()
		end

		local made = r[3]

		if made then
			drop(made, gone)
		end

		local more = r[4]

		if more then
			for _, child in more do
				drop(child, gone)
			end
		end
	end

	-- Whether a row was made for an item the same as this one.
	local function same(r, item: any): boolean
		if fields == nil then
			return rivet_same(r[1], item)
		end

		for j, field in fields do
			if r[4 + j] ~= item[field] then
				return false
			end
		end

		return true
	end

	local function all()
		local old, new, taken = rows, {}, {}
		local known = if listed then nil else {}

		if known ~= nil then
			for _, child in owner:GetChildren() do
				known[child] = true
			end
		end

		table.clear(by_item)

		-- A row is kept while its item is the same, and over `enumerate()`
		-- its place too.
		local function row(item: any, make: (any, any, number?) -> (), place: number?)
			local at = #new + 1
			local where = if place == nil then false else place
			local r = old[at]

			if r ~= nil and not taken[at] and r[2] == where and same(r, item) then
				taken[at] = true
			else
				r = nil

				for i, o in old do
					if not taken[i] and o[2] == where and same(o, item) then
						taken[i] = true
						r = o
						break
					end
				end

				if r == nil then
					r = table.create(size, false)

					if fields ~= nil then
						for j, field in fields do
							r[4 + j] = item[field]
						end
					else
						r[1] = if flat then table.clone(item) else rivet_copy(item, 0)
					end

					r[2] = where
					local outer = rivet_scope
					rivet_scope = r
					make(item, r, place)
					rivet_scope = outer

					if known ~= nil then
						for _, child in owner:GetChildren() do
							if not known[child] then
								known[child] = true
								rivet_made(r, child)
							end
						end
					end
				end
			end

			by_item[item] = if by_item[item] == nil then r else false
			new[at] = r
		end

		-- A stop in a row leaves the list as it was before this run.
		local outer, scope = rivet_row, rivet_scope
		rivet_row = row
		local ok, err = pcall(body)
		rivet_row, rivet_scope = outer, scope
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

	-- Each field's function, made from `patch` with this list's rows: one
	-- item's field changed, so its row's properties that read it are set
	-- again, and the row stays. An item with no row, or two, runs it all.
	local fast: { [string]: (any) -> () }? = nil

	if patch ~= nil then
		fast = {}

		for field, make in patch do
			fast[field] = make(by_item, all)
		end
	end

	local function run(item: any?, field: string?)
		if field ~= nil and fast ~= nil then
			local f = fast[field]

			if f ~= nil then
				f(item)
				return
			end
		end

		all()
	end

	if fast ~= nil then
		rivet_fast[run] = fast
	end

	local function stop(gone: boolean?)
		rivet_leave(sets, run)

		for _, r in rows do
			clear(r, gone)
		end

		table.clear(rows)
		table.clear(by_item)
	end

	rivet_join(sets, run)
	all()

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({
		Disconnect = function()
			stop(true)
		end,
	}, owner)
end

local rivet_shows = {
	rivet_set(), -- board
	rivet_set(), -- hive
	rivet_set(), -- note
	rivet_set(), -- Hive.jars
	rivet_set(), -- Hive.nectar
	rivet_set(), -- UserInputService.PreferredInput
}

game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(function() rivet_show(rivet_shows[6]) end)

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

local function rivet_lacks(x: Instance, kind: any): string?
	if type(kind) == "string" then
		return if x:IsA(kind) then nil else `{x:GetFullName()} is not a {kind}`
	end

	if not x:IsA(kind[1]) then
		return `{x:GetFullName()} is not a {kind[1]}`
	end

	for i = 2, #kind, 2 do
		local c = x:FindFirstChild(kind[i])

		if c == nil then
			return `{x:GetFullName()} has no {kind[i]}`
		end

		local m = rivet_lacks(c, kind[i + 1])

		if m ~= nil then
			return m
		end
	end

	return nil
end

local function rivet_wait_kids(x: Instance?, name: string?, kind: any, at: string): Instance?
	if x == nil then
		return nil
	end

	local function look(): Instance?
		local c = if name == nil then x else x:FindFirstChild(name)

		if c == nil then
			return nil
		elseif type(kind) == "string" then
			return if c:IsA(kind) then c else nil
		end

		return rivet_as_kids(c, kind)
	end

	local found = look()

	if found ~= nil then
		return found
	end

	local me, done = coroutine.running(), false

	local function finish(v: Instance?)
		if not done then
			done = true

			if coroutine.status(me) == "suspended" then
				task.spawn(me, v)
			end
		end
	end

	local added = x.DescendantAdded:Connect(function()
		local c = look()

		if c ~= nil then
			finish(c)
		end
	end)

	local gone = x.Destroying:Connect(function()
		finish(nil)
	end)

	task.delay(5, function()
		if not done then
			local c = if name == nil then x else x:FindFirstChild(name)
			local why = if c == nil then `{x:GetFullName()} has no {name}` else rivet_lacks(c, kind)
			warn(`{at}: still waiting after 5 s: {why}`)
		end
	end)

	local v = coroutine.yield()
	added:Disconnect()
	gone:Disconnect()
	return v
end

local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_synced_board = rivet_remotes:WaitForChild("synced_board")
local remote_synced_hive = rivet_remotes:WaitForChild("synced_hive")
local remote_input_Bee_gather = rivet_remotes:WaitForChild("input Bee.gather")
local rivet_pack, rivet_unpack = {}, {}

do
	local out, room = buffer.create(256), 256

	@native local function grow(need: number)
		while room < need do
			room *= 2
		end

		local bigger = buffer.create(room)
		buffer.copy(bigger, 0, out)
		out = bigger
	end

	local function taken(at: number): buffer
		local b = buffer.create(at)
		buffer.copy(b, 0, out, 0, at)
		return b
	end

	-- A count: 7 bits a byte, low first, the high bit on all but the last.
	@native local function uint(b: buffer, at: number, n: number): number
		while n >= 128 do
			buffer.writeu8(b, at, n % 128 + 128)
			n //= 128
			at += 1
		end

		buffer.writeu8(b, at, n)
		return at + 1
	end

	-- The bytes a count takes.
	@native local function uintsize(n: number): number
		local size = 1

		while n >= 128 do
			n //= 128
			size += 1
		end

		return size
	end

	-- An int: zigzag, so a small negative int is small too, then as a count.
	-- Past 2^52 either way, eight bytes no count starts with, then the f64.
	@native local function int(at: number, n: number): number
		if n >= 0 then
			if n < 64 then
				buffer.writeu8(out, at, n + n)
				return at + 1
			elseif n < 4503599627370496 then
				return uint(out, at, n + n)
			end
		elseif n >= -64 then
			buffer.writeu8(out, at, -n - n - 1)
			return at + 1
		elseif n > -4503599627370496 then
			return uint(out, at, -n - n - 1)
		end

		buffer.writeu32(out, at, 0x80808080)
		buffer.writeu32(out, at + 4, 0x80808080)
		buffer.writef64(out, at + 8, n)
		return at + 16
	end

	@native local function str(at: number, s: string): number
		local n = #s

		if at + n + 8 > room then
			grow(at + n + 8)
		end

		at = uint(out, at, n)
		buffer.writestring(out, at, s, n)
		return at + n
	end

	-- A count at `at`, and where the next value starts; nil past the end, or
	-- when all eight bytes go on.
	@native local function readuint(b: buffer, at: number, len: number): (number?, number)
		local n, scale = 0, 1

		for i = at, math.min(at + 7, len - 1) do
			local c = buffer.readu8(b, i)

			if c < 128 then
				return n + c * scale, i + 1
			end

			n += (c - 128) * scale
			scale *= 128
		end

		return nil, at
	end

	@native local function readint(b: buffer, at: number, len: number): (number?, number)
		if at < len then
			local c = buffer.readu8(b, at)

			if c < 128 then
				return if c % 2 == 0 then c // 2 else -(c + 1) // 2, at + 1
			end
		end

		local z, after = readuint(b, at, len)

		if z ~= nil then
			return if z % 2 == 0 then z // 2 else -(z + 1) // 2, after
		end

		if at + 16 <= len and buffer.readu32(b, at) == 0x80808080 and buffer.readu32(b, at + 4) == 0x80808080 then
			local n = buffer.readf64(b, at + 8)

			if n // 1 == n and n * 0 == 0 then
				return n, at + 16
			end
		end

		return nil, at
	end

	@native function rivet_unpack.synced_board(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local n5
				n5, at = readuint(b, at, len)
				local v4 = buffer.readstring(b, at, n5)
				at += n5
				local v6
				v6, at = readint(b, at, len)
				local v7
				v7, at = readint(b, at, len)
				local n9
				n9, at = readuint(b, at, len)
				local v8 = buffer.readstring(b, at, n9)
				at += n9
				local v10
				v10, at = readint(b, at, len)
				local v11
				v11, at = readint(b, at, len)
				v3 = {name = v4, coins = v6, pouch = v7, quest = v8, done = v10, goal = v11}
			end

			a1[i2] = v3
		end

		return a1
	end

	function rivet_unpack.synced_hive(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local v1
			v1, at = readint(b, at, len)
			local v2
			v2, at = readint(b, at, len)
			a1 = {nectar = v1, jars = v2}
		end

		return a1
	end
end

local rivet_touch_column: Frame? = nil

local function rivet_touch_button(text: string, binding: InputBinding)
	local column = rivet_touch_column

	if column == nil then
		local input = game:GetService("UserInputService")
		local player = game:GetService("Players").LocalPlayer

		local gui = player and player:WaitForChild("PlayerGui", math.huge)

		if gui == nil then
			return
		end

		local screen = Instance.new("ScreenGui")
		screen.Name = "Rivet touch"
		screen.ResetOnSpawn = false

		screen.Enabled = input.PreferredInput == Enum.PreferredInput.Touch

		input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
			screen.Enabled = input.PreferredInput == Enum.PreferredInput.Touch
		end)

		-- A column at the right, above Roblox's jump button, each button
		-- a seventh of the screen's height across.
		column = Instance.new("Frame")
		column.Name = "Buttons"
		column.AnchorPoint = Vector2.new(1, 1)
		column.Position = UDim2.new(1, -16, 0.6, 0)
		column.Size = UDim2.new(0.15, 0, 0.6, 0)
		column.SizeConstraint = Enum.SizeConstraint.RelativeYY
		column.BackgroundTransparency = 1
		local list = Instance.new("UIListLayout")
		list.VerticalAlignment = Enum.VerticalAlignment.Bottom
		list.HorizontalAlignment = Enum.HorizontalAlignment.Right
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Padding = UDim.new(0.03, 0)
		list.Parent = column
		column.Parent = screen
		screen.Parent = gui
		rivet_touch_column = column
	end

	local button = Instance.new("TextButton")
	button.Name = text
	button.Text = text
	button.LayoutOrder = -#column:GetChildren()
	button.Size = UDim2.new(1, 0, 1, 0)
	button.BackgroundColor3 = Color3.new(0, 0, 0)
	button.BackgroundTransparency = 0.45
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextScaled = true
	button.FontFace = Font.fromEnum(Enum.Font.GothamBold)
	local square = Instance.new("UIAspectRatioConstraint")
	square.Parent = button
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = button
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.15, 0)
	pad.PaddingRight = UDim.new(0.15, 0)
	pad.Parent = button
	button.Parent = column
	binding.UIButton = button
end

local function rivet_input(name: string, actions: { any })
	local context = Instance.new("InputContext")
	context.Name = name

	local out = {}

	for _, a in actions do
		local action = Instance.new("InputAction")
		action.Name = a[1]

		action.Type = Enum.InputActionType[a[2]]

		for _, keys in a[3] do
			local binding = Instance.new("InputBinding")

			for k, v in keys do
				binding[k] = v
			end

			binding.Parent = action
		end

		if a[4] ~= nil then
			local binding = Instance.new("InputBinding")
			binding.Name = "Touch"
			binding.Parent = action
			task.spawn(rivet_touch_button, a[4], binding)
		end

		action.Parent = context
		out[a[1]] = action

		local hears, remote = a[5], a[6]

		if remote ~= nil then
			if hears == "presses" then
				action.Pressed:Connect(function()
					remote:FireServer()
				end)
			elseif hears == "releases" then
				action.Released:Connect(function()
					remote:FireServer()
				end)
			elseif a[2] == "Bool" then
				action.StateChanged:Connect(function(v)
					remote:FireServer(v == true)
				end)
			else
				local last, waiting = -1, false

				local function send()
					waiting = false
					last = os.clock()
					remote:FireServer(action:GetState())
				end

				action.StateChanged:Connect(function()
					if waiting then
						return
					end

					local wait = last + 0.05 - os.clock()

					if wait <= 0 then
						send()
					else
						waiting = true
						task.delay(wait, send)
					end
				end)
			end
		end
	end

	context.Parent = game:GetService("ReplicatedStorage")
	return context, out
end

local input_Bee, input_Bee_actions = rivet_input("Bee", {
	{ "gather", "Bool", { { KeyCode = Enum.KeyCode.E }, { KeyCode = Enum.KeyCode.ButtonX } }, "Gather", "presses", remote_input_Bee_gather },
})

local PANEL: Color3 = Color3.fromRGB(40, 30, 14)
local LIGHT: Color3 = Color3.fromRGB(252, 244, 226)
local DIM: Color3 = Color3.fromRGB(196, 176, 140)
local HONEY: Color3 = Color3.fromRGB(255, 190, 40)
local board: {any} = {}

local function synced_board(value: {any})
	board = value
	rivet_show(rivet_shows[1])
end

remote_synced_board.OnClientEvent:Connect(rivet_thread("remote `synced_board`", function(...)
	synced_board(rivet_unpack.synced_board(...))
end, true))

local hive: {any} = {nectar = 0, jars = 0}

local function synced_hive(value: {any})
	hive = value
	rivet_show(rivet_shows[2])
end

remote_synced_hive.OnClientEvent:Connect(rivet_thread("remote `synced_hive`", function(...)
	synced_hive(rivet_unpack.synced_hive(...))
end, true))

local note: string = ""
local notes: number = 0

local function tell(text: string)
	note = text
	rivet_show(rivet_shows[3])
	notes += 1
	local this_note: number = notes

	task.delay(4, rivet_thread("`after` at rivet/note.rivet:9", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[3])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))

local function mine()
	local me: string = (Players.LocalPlayer or error("`Players.LocalPlayer` is nil")).Name
	local _1 = board
	local _2 = nil

	for _, row: {any} in _1 do
		if row.name == me then
			_2 = row
			break
		end
	end

	return _2
end

local function by_touch()
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function label(text: string, colour: Color3, high: number)
	local _3 = Instance.new("TextLabel")
	_3.Text = text
	_3.Size = UDim2.new(1, 0, 0, high)
	_3.BackgroundTransparency = 1
	_3.TextColor3 = colour
	_3.TextScaled = true
	_3.TextXAlignment = Enum.TextXAlignment.Left
	return _3
end

do
	local function _4()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:31")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Apiary"
		screengui.ResetOnSpawn = false

		do
			local frame = Instance.new("Frame")
			frame.AnchorPoint = Vector2.new(0.5, 0)
			frame.Position = UDim2.new(0.5, 0, 0, 10)
			frame.Size = UDim2.new(0, 380, 0, 70)
			frame.BackgroundColor3 = PANEL
			frame.BackgroundTransparency = 0.25

			do
				do
					local _5 = Instance.new("UICorner")
					_5.CornerRadius = UDim.new(0, 10)
					_5.Parent = frame
				end

				do
					local _6 = Instance.new("TextLabel")

					local function _7()
						_6.Text = `The hive: {hive.nectar} of {30} nectar, {hive.jars} jars made`
					end

					rivet_follow(_6, _7, rivet_shows[2], rivet_shows[4], rivet_shows[5])
					_6.Position = UDim2.new(0, 12, 0, 6)
					_6.Size = UDim2.new(1, -24, 0, 28)
					_6.BackgroundTransparency = 1
					_6.TextColor3 = LIGHT
					_6.TextScaled = true
					_6.Font = Enum.Font.BuilderSansBold
					_6.Parent = frame
				end

				local frame_ = Instance.new("Frame")
				frame_.Position = UDim2.new(0, 12, 0, 42)
				frame_.Size = UDim2.new(1, -24, 0, 16)
				frame_.BackgroundColor3 = DIM

				do
					do
						local _8 = Instance.new("UICorner")
						_8.CornerRadius = UDim.new(0, 6)
						_8.Parent = frame_
					end

					local frame__ = Instance.new("Frame")

					local function _9()
						frame__.Size = UDim2.new(hive.nectar / 30, 0, 1, 0)
					end

					rivet_follow(frame__, _9, rivet_shows[2], rivet_shows[5])
					frame__.BackgroundColor3 = HONEY

					do
						do
							local _10 = Instance.new("UICorner")
							_10.CornerRadius = UDim.new(0, 6)
							_10.Parent = frame__
						end
					end

					frame__.Parent = frame_
				end

				frame_.Parent = frame
			end

			frame.Parent = screengui
			local frame___ = Instance.new("Frame")
			frame___.AnchorPoint = Vector2.new(0, 1)
			frame___.Position = UDim2.new(0, 16, 1, -16)
			frame___.Size = UDim2.new(0, 300, 0, 112)
			frame___.BackgroundColor3 = PANEL
			frame___.BackgroundTransparency = 0.35

			do
				do
					local _11 = Instance.new("UICorner")
					_11.CornerRadius = UDim.new(0, 10)
					_11.Parent = frame___
				end

				do
					local _12 = Instance.new("UIPadding")
					_12.PaddingTop = UDim.new(0, 8)
					_12.PaddingLeft = UDim.new(0, 12)
					_12.PaddingRight = UDim.new(0, 12)
					_12.Parent = frame___
				end

				do
					local _13 = Instance.new("UIListLayout")
					_13.Padding = UDim.new(0, 4)
					_13.Parent = frame___
				end

				local _15
				local it__: {any}? = mine()

				if it__ ~= nil then
					_15 = it__.quest
				else
					_15 = nil
				end

				local _14 = _15

				if _14 == nil then
					_14 = ""
				end

				local _16 = _14
				local _18
				local it___: {any}? = mine()

				if it___ ~= nil then
					_18 = it___.done
				else
					_18 = nil
				end

				local _17 = _18

				if _17 == nil then
					_17 = 0
				end

				local _19 = _17
				local _21
				local it____: {any}? = mine()

				if it____ ~= nil then
					_21 = it____.goal
				else
					_21 = nil
				end

				local _20 = _21

				if _20 == nil then
					_20 = 0
				end

				label(`{_16}: {_19} of {_20}`, LIGHT, 24).Parent = frame___
				local _23
				local it_____: {any}? = mine()

				if it_____ ~= nil then
					_23 = it_____.pouch
				else
					_23 = nil
				end

				local _22 = _23

				if _22 == nil then
					_22 = 0
				end

				label(`Pouch: {_22} of {6} nectar`, HONEY, 22).Parent = frame___
				local _25
				local it______: {any}? = mine()

				if it______ ~= nil then
					_25 = it______.coins
				else
					_25 = nil
				end

				local _24 = _25

				if _24 == nil then
					_24 = 0
				end

				label(`{_24} coins`, HONEY, 22).Parent = frame___
				local frame____ = Instance.new("Frame")

				local function _26()
					frame____.Visible = not by_touch()
				end

				rivet_follow(frame____, _26, rivet_shows[6])
				frame____.Size = UDim2.new(1, 0, 0, 24)
				frame____.BackgroundTransparency = 1

				do
					do
						local _27 = Instance.new("InputActionLabel")
						_27.InputAction = input_Bee_actions.gather
						_27.Size = UDim2.new(0, 24, 0, 24)
						_27.TextColor3 = LIGHT
						_27.Parent = frame____
					end

					do
						local _28 = Instance.new("TextLabel")
						_28.Text = "Gather from a flower, or empty the pouch at the hive"
						_28.Position = UDim2.new(0, 30, 0, 0)
						_28.Size = UDim2.new(1, -30, 1, 0)
						_28.BackgroundTransparency = 1
						_28.TextColor3 = DIM
						_28.TextScaled = true
						_28.TextXAlignment = Enum.TextXAlignment.Left
						_28.Parent = frame____
					end
				end

				frame____.Parent = frame___
			end

			frame___.Parent = screengui
			local frame_____ = Instance.new("Frame")
			frame_____.AnchorPoint = Vector2.new(1, 0)
			frame_____.Position = UDim2.new(1, -16, 0, 10)
			frame_____.Size = UDim2.new(0, 200, 0, 220)
			frame_____.BackgroundColor3 = PANEL
			frame_____.BackgroundTransparency = 0.35

			do
				do
					local _29 = Instance.new("UICorner")
					_29.CornerRadius = UDim.new(0, 10)
					_29.Parent = frame_____
				end

				do
					local _30 = Instance.new("UIPadding")
					_30.PaddingTop = UDim.new(0, 8)
					_30.PaddingLeft = UDim.new(0, 12)
					_30.PaddingRight = UDim.new(0, 12)
					_30.Parent = frame_____
				end

				do
					local _31 = Instance.new("UIListLayout")
					_31.Padding = UDim.new(0, 4)
					_31.Parent = frame_____
				end

				label("Coins", DIM, 24).Parent = frame_____

				@native local function _32()
					local function _33(row: {any}, _34)
						local _35 = label(`{row.name}: {row.coins}`, LIGHT, 22)
						_35.Parent = frame_____
						rivet_made(_34, _35)
					end

					for _, row: {any} in board do
						rivet_row(row, _33)
					end
				end

				rivet_rows(frame_____, _32, true, {"name", "coins", "pouch", "quest", "done", "goal"}, 10, {
					pouch = function(_36, _37)
						return function(row)
							local _38 = _36[row]

							if _38 then
								_38[7] = row.pouch
							else
								_37()
							end
						end
					end,
					quest = function(_39, _40)
						return function(row)
							local _41 = _39[row]

							if _41 then
								_41[8] = row.quest
							else
								_40()
							end
						end
					end,
					done = function(_42, _43)
						return function(row)
							local _44 = _42[row]

							if _44 then
								_44[9] = row.done
							else
								_43()
							end
						end
					end,
					goal = function(_45, _46)
						return function(row)
							local _47 = _45[row]

							if _47 then
								_47[10] = row.goal
							else
								_46()
							end
						end
					end,
				}, rivet_shows[1])
			end

			frame_____.Parent = screengui
			local textlabel = Instance.new("TextLabel")
			textlabel.AutoLocalize = false
			textlabel.RichText = true

			local function _48()
				textlabel.Text = note
			end

			rivet_follow(textlabel, _48, rivet_shows[3])

			local function _49()
				textlabel.Visible = note ~= ""
			end

			rivet_follow(textlabel, _49, rivet_shows[3])
			textlabel.AnchorPoint = Vector2.new(0.5, 0)
			textlabel.Position = UDim2.new(0.5, 0, 0, 90)
			textlabel.Size = UDim2.new(0, 300, 0, 30)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.3
			textlabel.TextColor3 = HONEY
			textlabel.TextScaled = true

			do
				do
					local _50 = Instance.new("UICorner")
					_50.CornerRadius = UDim.new(0, 8)
					_50.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
		end

		screengui.Parent = gui
	end

	_4()
end

return {
	["rules"] = {},
	["world"] = {},
	["board"] = {},
	["hive"] = {},
	["bees"] = {},
}
