--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local rivet_thread

do
	local map, files, shift = "1 0 1009 8 1010 23 1011 24 1012 23 1013 25 1014 23 1015 26 1016 23 1017 8 1019 37 1020 38 1021 39 1022 40 1023 39 1025 62 1026 63 1027 64 1028 65 1029 66 1030 67 1032 149 1033 150 1034 151 1035 150 1036 152 1037 150 1038 153 1039 150 1040 149 1042 237 1043 238 1045 240 1046 241 1048 242 1049 243 1051 245 1052 246 1053 247 1059 240 1060 298 1071 299 1082 442 1084 444 1085 445 1086 446 1097 445 1099 449 1100 450 1116 449 1118 454 1119 455 1120 454 1122 459 1123 460 1126 461 1127 460 1128 462 1129 460 1130 463 1131 460 1132 459 1134 467 1135 468 1139 469 1140 468 1142 470 1143 468 1144 467 1146 475 1147 476 1152 477 1154 478 1155 479 1156 480 1157 477 1160 483 1162 484 1163 485 1164 486 1165 487 1166 488 1167 489 1168 490 1169 491 1170 483 1174 476 1175 483 1177 496 1179 497 1180 498 1186 500 1187 501 1191 504 1196 505 1207 507 1208 508 1209 509 1210 510 1211 511 1212 512 1214 513 1215 514 1221 516 1224 517 1229 518 1230 519 1231 520 1232 521 1233 522 1234 523 1235 516 1238 526 1241 527 1261 528 1262 529 1263 530 1265 531 1270 532 1271 526 1275 507 1276 536 1278 537 1283 538 1284 539 1285 540 1286 541 1288 542 1289 543 1295 544 1296 545 1297 546 1300 536 1301 549 1303 550 1308 551 1309 552 1310 553 1311 554 1312 555 1314 556 1315 557 1321 558 1329 559 1335 561 1337 562 1338 563 1339 564 1340 565 1341 566 1342 561 1345 569 1347 570 1350 571 1355 572 1356 573 1358 574 1363 575 1364 576 1365 570 1378 549 1379 581 1381 582 1387 583 1392 584 1393 585 1394 586 1395 587 1396 588 1397 589 1398 590 1400 591 1401 592 1408 581 1411 504 1417 0", {"rules.rivet", 0, "look.rivet", 57, "meadow.rivet", 67, "flies.rivet", 144, "rivet/note.rivet", 236, "rivet/round.rivet", 250, "round.rivet", 267, "screen.rivet", 429, "main.rivet", 595}, debug.info(1, "l") - 11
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

local function rivet_rows(owner: Instance, body: () -> (), listed: boolean, copy: string, ...: RivetSet)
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

		local function row(item: any, make: (any, any) -> ())
			local at = #new + 1
			local r = old[at]

			if r ~= nil and not taken[at] and rivet_same(r.item, item) then
				taken[at] = true
				table.insert(new, r)
				return
			end

			for i, r in old do
				if not taken[i] and rivet_same(r.item, item) then
					taken[i] = true
					table.insert(new, r)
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

			table.insert(new, r)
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
	rivet_set(), -- note
	rivet_set(), -- round
	rivet_set(), -- board
	rivet_set(), -- showing
	rivet_set(), -- Row.caught
	rivet_set(), -- Row.jar
	rivet_set(), -- Round.seconds
	rivet_set(), -- Round.stage
	rivet_set(), -- GuiService.ViewportDisplaySize
	rivet_set(), -- UserInputService.PreferredInput
}

game:GetService("GuiService"):GetPropertyChangedSignal("ViewportDisplaySize"):Connect(function() rivet_show(rivet_shows[9]) end)
game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(function() rivet_show(rivet_shows[10]) end)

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

local Stage_Catching = table.freeze({"Catching"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_synced_round = rivet_remotes:WaitForChild("synced_round")
local remote_synced_board = rivet_remotes:WaitForChild("synced_board")
local remote_input_Net_swing = rivet_remotes:WaitForChild("input Net.swing")
local remote_input_Net_jar = rivet_remotes:WaitForChild("input Net.jar")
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

	function rivet_unpack.synced_round(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local c2 = buffer.readu8(b, at)
			at += 1
			local v1

			if c2 == 0 then
				v1 = Stage_Catching
			else
				local v3
				local t4 = buffer.readu8(b, at)
				at += 1

				if t4 == 1 then
					local n6
					n6, at = readuint(b, at, len)
					local v5 = buffer.readstring(b, at, n6)
					at += n6
					v3 = v5
				end

				v1 = {"Resting", v3}
			end

			local v7
			v7, at = readint(b, at, len)
			a1 = {stage = v1, seconds = v7}
		end

		return a1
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
				local v7 = buffer.readu8(b, at)
				v3 = {name = v4, caught = v6, jar = v7}
			end

			a1[i2] = v3
			at += 1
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

local input_Net, input_Net_actions = rivet_input("Net", {
	{ "swing", "Bool", { { KeyCode = Enum.KeyCode.MouseLeftButton }, { KeyCode = Enum.KeyCode.ButtonR2 } }, "Swing", "presses", remote_input_Net_swing },
	{ "jar", "Bool", { { KeyCode = Enum.KeyCode.Q }, { KeyCode = Enum.KeyCode.ButtonY } }, "Jar", "presses", remote_input_Net_jar },
})

local input_Menu, input_Menu_actions = rivet_input("Menu", {
	{ "scores", "Bool", { { KeyCode = Enum.KeyCode.B }, { KeyCode = Enum.KeyCode.ButtonX } }, "Scores" },
})

local function Glow_name(self: number)
	if self == 0 then
		return "amber"
	elseif self == 1 then
		return "green"
	else
		return "blue"
	end
end

local function clock(seconds: number)
	local rest: number = seconds % 60
	local pad: string = if rest < 10 then "0" else ""
	return `{seconds // 60}:{pad}{rest}`
end

local AMBER: Color3 = Color3.fromRGB(255, 186, 70)
local GREEN: Color3 = Color3.fromRGB(150, 255, 120)
local BLUE: Color3 = Color3.fromRGB(110, 190, 255)
local PANEL: Color3 = Color3.fromRGB(14, 18, 30)
local LIGHT: Color3 = Color3.fromRGB(236, 238, 246)
local DIM: Color3 = Color3.fromRGB(150, 156, 176)

local function color_of(glow: number)
	if glow == 0 then
		return AMBER
	elseif glow == 1 then
		return GREEN
	else
		return BLUE
	end
end

local note: string = ""
local notes: number = 0

local function tell(text: string)
	note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note: number = notes

	task.delay(4, rivet_thread("`after` at rivet/note.rivet:9", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local round: {any} = {stage = Stage_Catching, seconds = 90}

local function synced_round(value: {any})
	round = value
	rivet_show(rivet_shows[2])
end

remote_synced_round.OnClientEvent:Connect(rivet_thread("remote `synced_round`", function(...)
	synced_round(rivet_unpack.synced_round(...))
end, true))

local board: {any} = {}

local function synced_board(value: {any})
	board = value
	rivet_show(rivet_shows[3])
end

remote_synced_board.OnClientEvent:Connect(rivet_thread("remote `synced_board`", function(...)
	synced_board(rivet_unpack.synced_board(...))
end, true))

local showing: boolean = false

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

local function jar()
	local _4
	local it_______: {any}? = mine()

	if it_______ ~= nil then
		_4 = it_______.jar
	else
		_4 = nil
	end

	local _3 = _4

	if _3 == nil then
		_3 = 0
	end

	return _3
end

local function by_touch()
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function scale()
	local _5 = GuiService.ViewportDisplaySize

	if _5 == Enum.DisplaySize.Small then
		return 0.8
	elseif _5 == Enum.DisplaySize.Large then
		return 1.6
	else
		return 1
	end
end

local function headline()
	local _6 = round.stage
	local _7 = _6[1]

	if _7 == "Catching" then
		return `{clock(round.seconds)} left`
	else
		local winner = _6[2]
		return `{winner or "Nobody"} caught the most!`
	end
end

local function hint(action, text: string)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 30)
	frame.BackgroundTransparency = 1

	do
		do
			local _8 = Instance.new("InputActionLabel")
			_8.InputAction = action
			_8.Size = UDim2.new(0, 30, 0, 30)
			_8.TextColor3 = LIGHT
			_8.Parent = frame
		end

		do
			local _9 = Instance.new("TextLabel")
			_9.Text = text
			_9.Position = UDim2.new(0, 38, 0, 0)
			_9.Size = UDim2.new(1, -38, 1, 0)
			_9.BackgroundTransparency = 1
			_9.TextColor3 = LIGHT
			_9.TextStrokeTransparency = 0.5
			_9.TextScaled = true
			_9.TextXAlignment = Enum.TextXAlignment.Left
			_9.Parent = frame
		end
	end

	return frame
end

do
	local function _10()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:69")

		if gui == nil then
			return
		end

		input_Menu_actions.scores.Pressed:Connect(rivet_thread("`on` at screen.rivet:71", function()
			showing = not showing
			rivet_show(rivet_shows[4])
		end, true))

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Fireflies"
		screengui.ResetOnSpawn = false

		do
			do
				local _11 = Instance.new("UIScale")

				local function _12()
					_11.Scale = scale()
				end

				rivet_follow(_11, _12, rivet_shows[9])
				_11.Parent = screengui
			end

			local frame_ = Instance.new("Frame")
			frame_.AnchorPoint = Vector2.new(0.5, 0)
			frame_.Position = UDim2.new(0.5, 0, 0, 10)
			frame_.Size = UDim2.new(0, 360, 0, 76)
			frame_.BackgroundColor3 = PANEL
			frame_.BackgroundTransparency = 0.25

			do
				do
					local _13 = Instance.new("UICorner")
					_13.CornerRadius = UDim.new(0, 10)
					_13.Parent = frame_
				end

				do
					local _14 = Instance.new("TextLabel")

					local function _15()
						_14.Text = headline()
					end

					rivet_follow(_14, _15, rivet_shows[2], rivet_shows[7], rivet_shows[8])
					_14.Position = UDim2.new(0, 12, 0, 6)
					_14.Size = UDim2.new(1, -24, 0, 36)
					_14.BackgroundTransparency = 1
					_14.TextColor3 = LIGHT
					_14.TextScaled = true
					_14.Font = Enum.Font.BuilderSansBold
					_14.Parent = frame_
				end

				do
					local _16 = Instance.new("TextLabel")

					local function _17()
						local _19
						local it________: {any}? = mine()

						if it________ ~= nil then
							_19 = it________.caught
						else
							_19 = nil
						end

						local _18 = _19

						if _18 == nil then
							_18 = 0
						end

						_16.Text = `{_18} caught, {Glow_name(jar())} jar`
					end

					rivet_follow(_16, _17, rivet_shows[3], rivet_shows[5], rivet_shows[6])
					_16.Position = UDim2.new(0, 12, 0, 44)
					_16.Size = UDim2.new(1, -24, 0, 24)
					_16.BackgroundTransparency = 1

					local function _20()
						_16.TextColor3 = color_of(jar())
					end

					rivet_follow(_16, _20, rivet_shows[3], rivet_shows[6])
					_16.TextScaled = true
					_16.Parent = frame_
				end
			end

			frame_.Parent = screengui
			local frame__ = Instance.new("Frame")

			local function _21()
				frame__.Visible = not by_touch()
			end

			rivet_follow(frame__, _21, rivet_shows[10])
			frame__.AnchorPoint = Vector2.new(0, 1)
			frame__.Position = UDim2.new(0, 16, 1, -16)
			frame__.Size = UDim2.new(0, 220, 0, 102)
			frame__.BackgroundTransparency = 1

			do
				do
					local _22 = Instance.new("UIListLayout")
					_22.Padding = UDim.new(0, 6)
					_22.Parent = frame__
				end

				hint(input_Net_actions.swing, "Swing the net").Parent = frame__
				hint(input_Net_actions.jar, "Next jar").Parent = frame__
				hint(input_Menu_actions.scores, "Scores").Parent = frame__
			end

			frame__.Parent = screengui
			local frame___ = Instance.new("Frame")

			local function _23()
				frame___.Visible = showing
			end

			rivet_follow(frame___, _23, rivet_shows[4])
			frame___.AnchorPoint = Vector2.new(0.5, 0.5)
			frame___.Position = UDim2.new(0.5, 0, 0.5, 0)
			frame___.Size = UDim2.new(0, 280, 0, 260)
			frame___.BackgroundColor3 = PANEL
			frame___.BackgroundTransparency = 0.15

			do
				do
					local _24 = Instance.new("UICorner")
					_24.CornerRadius = UDim.new(0, 10)
					_24.Parent = frame___
				end

				do
					local _25 = Instance.new("UIPadding")
					_25.PaddingTop = UDim.new(0, 10)
					_25.PaddingLeft = UDim.new(0, 14)
					_25.PaddingRight = UDim.new(0, 14)
					_25.Parent = frame___
				end

				do
					local _26 = Instance.new("UIListLayout")
					_26.Padding = UDim.new(0, 4)
					_26.Parent = frame___
				end

				do
					local _27 = Instance.new("TextLabel")
					_27.Text = "Caught this round"
					_27.Size = UDim2.new(1, 0, 0, 28)
					_27.BackgroundTransparency = 1
					_27.TextColor3 = DIM
					_27.TextScaled = true
					_27.Parent = frame___
				end

				@native local function _28()
					local function _29(row: {any}, _30)
						do
							local _31 = Instance.new("TextLabel")

							local function _32()
								_31.Text = `{row.name}: {row.caught}`
							end

							rivet_follow(_31, _32, rivet_shows[5])
							_31.Size = UDim2.new(1, 0, 0, 24)
							_31.BackgroundTransparency = 1

							local function _33()
								_31.TextColor3 = color_of(row.jar)
							end

							rivet_follow(_31, _33, rivet_shows[6])
							_31.TextScaled = true
							_31.TextXAlignment = Enum.TextXAlignment.Left
							_31.Parent = frame___
							rivet_made(_30, _31)
						end
					end

					for _, row: {any} in board do
						rivet_row(row, _29)
					end
				end

				rivet_rows(frame___, _28, true, "flat", rivet_shows[3])
			end

			frame___.Parent = screengui
			local textlabel = Instance.new("TextLabel")

			local function _34()
				textlabel.Text = note
			end

			rivet_follow(textlabel, _34, rivet_shows[1])

			local function _35()
				textlabel.Visible = note ~= ""
			end

			rivet_follow(textlabel, _35, rivet_shows[1])
			textlabel.AnchorPoint = Vector2.new(0.5, 0)
			textlabel.Position = UDim2.new(0.5, 0, 0, 96)
			textlabel.Size = UDim2.new(0, 320, 0, 30)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.3
			textlabel.TextColor3 = LIGHT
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

	_10()
end

return nil
