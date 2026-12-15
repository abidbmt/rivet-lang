--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread

do
	local map, files, shift = "1 0 1021 91 1022 92 1023 93 1024 94 1025 235 1036 265 1047 395 1048 396 1050 398 1051 399 1053 400 1054 401 1056 403 1057 404 1058 405 1064 398 1066 538 1067 539 1080 541 1081 542 1082 543 1086 547 1087 543 1089 551 1090 552 1091 551 1093 555 1094 556 1095 557 1096 558 1097 559 1098 560 1099 561 1100 562 1101 556 1102 555 1104 566 1106 567 1107 568 1113 570 1118 571 1119 572 1120 573 1121 574 1122 575 1123 576 1125 577 1126 578 1132 580 1135 581 1140 582 1141 583 1142 584 1143 585 1144 586 1145 587 1146 580 1149 590 1150 591 1151 592 1152 593 1154 594 1155 595 1161 597 1163 598 1168 599 1170 600 1171 601 1178 597 1181 590 1184 571 1185 606 1186 607 1187 608 1188 609 1189 610 1190 611 1192 612 1193 613 1199 614 1207 615 1213 616 1261 617 1277 618 1293 620 1304 621 1306 622 1307 623 1308 624 1309 621 1312 627 1314 628 1315 629 1316 630 1317 631 1318 632 1319 633 1320 634 1321 627 1325 620 1328 606 1329 639 1330 640 1331 641 1332 642 1333 643 1334 644 1336 645 1337 646 1343 647 1351 648 1357 649 1359 651 1361 652 1374 639 1375 656 1377 657 1383 658 1388 659 1389 660 1390 661 1391 662 1392 663 1393 664 1394 665 1396 666 1397 667 1404 656 1407 570 1413 0", {"rules.rivet", 0, "look.rivet", 85, "world.rivet", 94, "events.rivet", 205, "board.rivet", 222, "hive.rivet", 254, "bees.rivet", 311, "meadow.rivet", 369, "rivet/note.rivet", 394, "purse.rivet", 408, "quests.rivet", 434, "screen.rivet", 530, "main.rivet", 670}, debug.info(1, "l") - 10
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

-- A set with one function runs it alone, with no walk.
local function rivet_join(sets: { RivetSet }, show: (any?, string?) -> ())
	for _, set in sets do
		table.insert(set.list, show)
		set.live[show] = true
		set.one = if #set.list - set.dead == 1 then show else nil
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

local rivet_row: (any, (any, any) -> ()) -> () = nil :: any

local function rivet_made(row: any, instance: Instance)
	if row.made == nil then
		row.made = instance
	elseif row.more == nil then
		row.more = { instance }
	else
		table.insert(row.more, instance)
	end
end

local function rivet_field(row: any, set: (any) -> (), field: string)
	local fields = row.fields

	if fields == nil then
		row.fields = { [field] = set }
	else
		local before = fields[field]

		fields[field] = if before == nil
			then set
			else function(item)
				before(item)
				set(item)
			end
	end
end

local function rivet_rows(owner: Instance, body: () -> (), listed: boolean, copy: string, fields: { [string]: boolean }?, ...: RivetSet)
	local sets = { ... }
	local flat = copy == "flat"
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
		-- One item's field changed: its row's properties that read it are
		-- set again, and the row stays. Anything else runs the whole list.
		if field ~= nil and fields ~= nil and fields[field] then
			local r = by_item[item]

			if r then
				r.item[field] = if flat then item[field] else rivet_copy(item[field], 1)
				local setters = r.fields
				local set = setters and setters[field]

				if set ~= nil then
					set(item)
				end

				return
			end
		end

		local old, new, taken = rows, {}, {}
		local known = if listed then nil else {}

		if known ~= nil then
			for _, child in owner:GetChildren() do
				known[child] = true
			end
		end

		table.clear(by_item)

		local function keep(r, item)
			by_item[item] = if by_item[item] == nil then r else false
			table.insert(new, r)
		end

		local function row(item: any, make: (any, any) -> ())
			local at = #new + 1
			local r = old[at]

			if r ~= nil and not taken[at] and rivet_same(r.item, item) then
				taken[at] = true
				keep(r, item)
				return
			end

			for i, r in old do
				if not taken[i] and rivet_same(r.item, item) then
					taken[i] = true
					keep(r, item)
					return
				end
			end

			r = { item = if flat then table.clone(item) else rivet_copy(item, 0) }
			local outer = rivet_scope
			rivet_scope = r
			make(item, r)
			rivet_scope = outer

			if known ~= nil then
				for _, child in owner:GetChildren() do
					if not known[child] then
						known[child] = true
						rivet_made(r, child)
					end
				end
			end

			keep(r, item)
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

	local function stop(gone: boolean?)
		rivet_leave(sets, run)

		for _, r in rows do
			clear(r, gone)
		end

		table.clear(rows)
		table.clear(by_item)
	end

	rivet_join(sets, run)
	run()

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
local remote_input_Bee = rivet_remotes:WaitForChild("input Bee")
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

local function rivet_input(name: string, actions: { any }, remote: RemoteEvent?)
	local context = Instance.new("InputContext")
	context.Name = name

	local out = {}

	for i, a in actions do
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

		if remote ~= nil then
			if a[2] == "Bool" then
				action.StateChanged:Connect(function(v)
					remote:FireServer(i, v == true)
				end)
			else
				local last, waiting = -1, false

				local function send()
					waiting = false
					last = os.clock()
					remote:FireServer(i, action:GetState())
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
	{ "gather", "Bool", { { KeyCode = Enum.KeyCode.E }, { KeyCode = Enum.KeyCode.ButtonX } }, "Gather" },
}, remote_input_Bee)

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

@native local function mine()
	local me: string
	local it_ = Players.LocalPlayer

	if it_ ~= nil then
		me = it_.Name
	else
		me = nil
	end

	if me == nil then
		return nil
	end

	for _, row: {any} in board do
		if row.name == me then
			return row
		end
	end

	return nil
end

local function by_touch()
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function label(text: string, colour: Color3, high: number)
	local _1 = Instance.new("TextLabel")
	_1.Text = text
	_1.Size = UDim2.new(1, 0, 0, high)
	_1.BackgroundTransparency = 1
	_1.TextColor3 = colour
	_1.TextScaled = true
	_1.TextXAlignment = Enum.TextXAlignment.Left
	return _1
end

do
	local function _2()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:38")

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
					local _3 = Instance.new("UICorner")
					_3.CornerRadius = UDim.new(0, 10)
					_3.Parent = frame
				end

				do
					local _4 = Instance.new("TextLabel")

					local function _5()
						_4.Text = `The hive: {hive.nectar} of {30} nectar, {hive.jars} jars made`
					end

					rivet_follow(_4, _5, rivet_shows[2], rivet_shows[4], rivet_shows[5])
					_4.Position = UDim2.new(0, 12, 0, 6)
					_4.Size = UDim2.new(1, -24, 0, 28)
					_4.BackgroundTransparency = 1
					_4.TextColor3 = LIGHT
					_4.TextScaled = true
					_4.Font = Enum.Font.BuilderSansBold
					_4.Parent = frame
				end

				local frame_ = Instance.new("Frame")
				frame_.Position = UDim2.new(0, 12, 0, 42)
				frame_.Size = UDim2.new(1, -24, 0, 16)
				frame_.BackgroundColor3 = DIM

				do
					do
						local _6 = Instance.new("UICorner")
						_6.CornerRadius = UDim.new(0, 6)
						_6.Parent = frame_
					end

					local frame__ = Instance.new("Frame")

					local function _7()
						frame__.Size = UDim2.new(hive.nectar / 30, 0, 1, 0)
					end

					rivet_follow(frame__, _7, rivet_shows[2], rivet_shows[5])
					frame__.BackgroundColor3 = HONEY

					do
						do
							local _8 = Instance.new("UICorner")
							_8.CornerRadius = UDim.new(0, 6)
							_8.Parent = frame__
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
					local _9 = Instance.new("UICorner")
					_9.CornerRadius = UDim.new(0, 10)
					_9.Parent = frame___
				end

				do
					local _10 = Instance.new("UIPadding")
					_10.PaddingTop = UDim.new(0, 8)
					_10.PaddingLeft = UDim.new(0, 12)
					_10.PaddingRight = UDim.new(0, 12)
					_10.Parent = frame___
				end

				do
					local _11 = Instance.new("UIListLayout")
					_11.Padding = UDim.new(0, 4)
					_11.Parent = frame___
				end

				local _13
				local it__: {any}? = mine()

				if it__ ~= nil then
					_13 = it__.quest
				else
					_13 = nil
				end

				local _12 = _13

				if _12 == nil then
					_12 = ""
				end

				local _14 = _12
				local _16
				local it___: {any}? = mine()

				if it___ ~= nil then
					_16 = it___.done
				else
					_16 = nil
				end

				local _15 = _16

				if _15 == nil then
					_15 = 0
				end

				local _17 = _15
				local _19
				local it____: {any}? = mine()

				if it____ ~= nil then
					_19 = it____.goal
				else
					_19 = nil
				end

				local _18 = _19

				if _18 == nil then
					_18 = 0
				end

				label(`{_14}: {_17} of {_18}`, LIGHT, 24).Parent = frame___
				local _21
				local it_____: {any}? = mine()

				if it_____ ~= nil then
					_21 = it_____.pouch
				else
					_21 = nil
				end

				local _20 = _21

				if _20 == nil then
					_20 = 0
				end

				label(`Pouch: {_20} of {6} nectar`, HONEY, 22).Parent = frame___
				local _23
				local it______: {any}? = mine()

				if it______ ~= nil then
					_23 = it______.coins
				else
					_23 = nil
				end

				local _22 = _23

				if _22 == nil then
					_22 = 0
				end

				label(`{_22} coins`, HONEY, 22).Parent = frame___
				local frame____ = Instance.new("Frame")

				local function _24()
					frame____.Visible = not by_touch()
				end

				rivet_follow(frame____, _24, rivet_shows[6])
				frame____.Size = UDim2.new(1, 0, 0, 24)
				frame____.BackgroundTransparency = 1

				do
					do
						local _25 = Instance.new("InputActionLabel")
						_25.InputAction = input_Bee_actions.gather
						_25.Size = UDim2.new(0, 24, 0, 24)
						_25.TextColor3 = LIGHT
						_25.Parent = frame____
					end

					do
						local _26 = Instance.new("TextLabel")
						_26.Text = "Gather from a flower, or empty the pouch at the hive"
						_26.Position = UDim2.new(0, 30, 0, 0)
						_26.Size = UDim2.new(1, -30, 1, 0)
						_26.BackgroundTransparency = 1
						_26.TextColor3 = DIM
						_26.TextScaled = true
						_26.TextXAlignment = Enum.TextXAlignment.Left
						_26.Parent = frame____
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
					local _27 = Instance.new("UICorner")
					_27.CornerRadius = UDim.new(0, 10)
					_27.Parent = frame_____
				end

				do
					local _28 = Instance.new("UIPadding")
					_28.PaddingTop = UDim.new(0, 8)
					_28.PaddingLeft = UDim.new(0, 12)
					_28.PaddingRight = UDim.new(0, 12)
					_28.Parent = frame_____
				end

				do
					local _29 = Instance.new("UIListLayout")
					_29.Padding = UDim.new(0, 4)
					_29.Parent = frame_____
				end

				label("Coins", DIM, 24).Parent = frame_____

				@native local function _30()
					local function _31(row: {any}, _32)
						local _33 = label(`{row.name}: {row.coins}`, LIGHT, 22)
						_33.Parent = frame_____
						rivet_made(_32, _33)
					end

					for _, row: {any} in board do
						rivet_row(row, _31)
					end
				end

				rivet_rows(frame_____, _30, true, "flat", { pouch = true, quest = true, done = true, goal = true }, rivet_shows[1])
			end

			frame_____.Parent = screengui
			local textlabel = Instance.new("TextLabel")

			local function _34()
				textlabel.Text = note
			end

			rivet_follow(textlabel, _34, rivet_shows[3])

			local function _35()
				textlabel.Visible = note ~= ""
			end

			rivet_follow(textlabel, _35, rivet_shows[3])
			textlabel.AnchorPoint = Vector2.new(0.5, 0)
			textlabel.Position = UDim2.new(0.5, 0, 0, 90)
			textlabel.Size = UDim2.new(0, 300, 0, 30)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.3
			textlabel.TextColor3 = HONEY
			textlabel.TextScaled = true

			do
				do
					local _36 = Instance.new("UICorner")
					_36.CornerRadius = UDim.new(0, 8)
					_36.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
		end

		screengui.Parent = gui
	end

	_2()
end

return nil
