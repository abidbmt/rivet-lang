--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local rivet_thread

do
	local map, files, shift = "1 0 1156 8 1157 23 1158 24 1159 23 1160 25 1161 23 1162 26 1163 23 1164 8 1166 49 1167 50 1168 51 1169 52 1170 53 1171 54 1173 158 1174 159 1175 160 1176 159 1177 161 1178 159 1179 162 1180 159 1181 158 1183 242 1184 243 1186 245 1187 246 1189 247 1190 248 1192 250 1193 251 1194 252 1200 245 1201 285 1212 286 1223 419 1224 420 1225 419 1227 429 1228 430 1229 431 1230 432 1233 433 1236 436 1239 433 1241 441 1242 442 1243 443 1246 442 1248 463 1250 465 1251 466 1252 467 1263 466 1265 470 1266 471 1282 470 1284 475 1285 476 1286 475 1288 480 1289 481 1292 482 1293 481 1294 483 1295 481 1296 484 1297 481 1298 480 1300 488 1301 489 1305 490 1306 489 1308 491 1309 489 1310 488 1312 496 1313 497 1318 498 1320 499 1321 500 1322 501 1323 498 1326 504 1328 505 1329 506 1330 507 1331 508 1332 509 1333 510 1334 511 1335 512 1336 504 1340 497 1341 504 1343 538 1357 517 1359 518 1360 519 1366 521 1367 522 1371 525 1376 526 1387 528 1388 529 1389 530 1390 531 1391 532 1392 533 1394 534 1395 535 1401 537 1403 538 1417 539 1418 540 1419 541 1420 542 1421 543 1422 544 1423 537 1426 547 1429 548 1449 549 1450 550 1451 551 1453 552 1458 553 1459 547 1463 528 1464 557 1466 558 1471 559 1472 560 1473 561 1474 562 1476 563 1477 564 1483 565 1484 566 1485 567 1488 557 1489 570 1491 571 1496 572 1497 573 1498 574 1499 575 1500 576 1502 577 1503 578 1509 579 1517 580 1523 582 1525 583 1526 584 1527 585 1528 586 1529 587 1530 582 1533 590 1535 591 1538 592 1543 593 1544 594 1546 595 1551 596 1552 597 1553 591 1566 570 1567 602 1571 603 1577 604 1582 605 1583 606 1584 607 1585 608 1586 609 1587 610 1588 611 1590 612 1591 613 1598 602 1601 525 1607 0", {"rules.rivet", 0, "look.rivet", 44, "meadow.rivet", 54, "rivet/prelude.rivet", 131, "flies.rivet", 153, "rivet/note.rivet", 241, "round.rivet", 255, "rivet/time.rivet", 417, "screen.rivet", 449, "main.rivet", 616}, debug.info(1, "l") - 11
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

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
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

local rivet_clock: number? = nil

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

local function rivet_rows(owner: Instance, body: () -> (), listed: boolean, copy: string | { string }, size: number, ...: RivetSet)
	local sets = { ... }
	local flat = copy == "flat"
	local fields = if type(copy) == "table" then copy else nil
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

	local run = all

	local function stop(gone: boolean?)
		rivet_leave(sets, run)

		for _, r in rows do
			clear(r, gone)
		end

		table.clear(rows)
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

local rivet_ticking = false
local rivet_tick_gone: { () -> () } = {}

local function rivet_tick(list: { { any } }, instance: Instance, last: any, ...: any): { number? }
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
		if rivet_ticking then
			table.insert(rivet_tick_gone, stop)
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

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({ Disconnect = stop }, instance)
	return handle
end

local rivet_tick_runs: { () -> () } = {}

local function rivet_tick_end()
	rivet_ticking = false

	if #rivet_tick_gone > 0 then
		local gone = rivet_tick_gone
		rivet_tick_gone = {}

		for _, stop in gone do
			stop()
		end
	end
end

-- A frame that stopped on an error ends its rows first.
@native local function rivet_tick_all(set: RivetSet)
	rivet_tick_end()
	rivet_ticking = true

	for i = 1, #rivet_tick_runs do
		rivet_tick_runs[i]()
	end

	rivet_tick_end()

	if #set.list > 0 then
		rivet_show(set)
	end
end

local rivet_ticks = { { {}, {}, {} } }

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- round
	rivet_set(), -- board
	rivet_set(), -- showing
	rivet_set(), -- Row.caught
	rivet_set(), -- Row.jar
	rivet_set(), -- Round.ends
	rivet_set(), -- Round.stage
	rivet_set(), -- GuiService.ViewportDisplaySize
	rivet_set(), -- UserInputService.PreferredInput
	rivet_set(), -- the clock
}

game:GetService("GuiService"):GetPropertyChangedSignal("ViewportDisplaySize"):Connect(function() rivet_show(rivet_shows[9]) end)
game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(function() rivet_show(rivet_shows[10]) end)
game:GetService("RunService").PreRender:Connect(@native function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_tick_all, rivet_shows[11]) rivet_clock = nil if not ok then error(message, 0) end end)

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

			local v7 = buffer.readf64(b, at)
			a1 = {stage = v1, ends = v7}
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
local round: {any} = {stage = Stage_Catching, ends = (rivet_clock or workspace:GetServerTimeNow())}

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

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale_: number = 10 ^ places
		local _1 = math.floor(math.max(seconds, 0) * scale_ + 1e-6)
		if _1 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _1
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale_), ticks % scale_)
	end

	local _2 = math.floor(math.max(seconds, 0) + 1e-6)
	if _2 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_2)
end

@native local function clock_to(ends: number, places: number)
	local scale_: number = 10 ^ places
	local _3 = math.ceil((ends - (rivet_clock or workspace:GetServerTimeNow())) * scale_ - 1e-6)
	if _3 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_3 / scale_, places)
end

local showing: boolean = false

local function mine()
	local me: string = (Players.LocalPlayer or error("`Players.LocalPlayer` is nil")).Name
	local _4 = board
	local _5 = nil

	for _, row: {any} in _4 do
		if row.name == me then
			_5 = row
			break
		end
	end

	return _5
end

local function jar()
	local _7
	local it_______: {any}? = mine()

	if it_______ ~= nil then
		_7 = it_______.jar
	else
		_7 = nil
	end

	local _6 = _7

	if _6 == nil then
		_6 = 0
	end

	return _6
end

local function by_touch()
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function scale()
	local _8 = GuiService.ViewportDisplaySize

	if _8 == Enum.DisplaySize.Small then
		return 0.8
	elseif _8 == Enum.DisplaySize.Large then
		return 1.6
	else
		return 1
	end
end

@native local function headline()
	local _9 = round.stage
	local _10 = _9[1]

	if _10 == "Catching" then
		return clock_to(round.ends, 0) .. " left"
	else
		local winner = _9[2]
		return (winner or "Nobody") .. " caught the most!"
	end
end

local function hint(action, text: string)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 30)
	frame.BackgroundTransparency = 1

	do
		do
			local _11 = Instance.new("InputActionLabel")
			_11.InputAction = action
			_11.Size = UDim2.new(0, 30, 0, 30)
			_11.TextColor3 = LIGHT
			_11.Parent = frame
		end

		do
			local _12 = Instance.new("TextLabel")
			_12.Text = text
			_12.Position = UDim2.new(0, 38, 0, 0)
			_12.Size = UDim2.new(1, -38, 1, 0)
			_12.BackgroundTransparency = 1
			_12.TextColor3 = LIGHT
			_12.TextStrokeTransparency = 0.5
			_12.TextScaled = true
			_12.TextXAlignment = Enum.TextXAlignment.Left
			_12.Parent = frame
		end
	end

	return frame
end

table.insert(rivet_tick_runs, @native function()
	local _13 = rivet_ticks[1]
	local _14, _15 = _13[1], _13[2]

	for _16 = #_14, 1, -1 do
		local _17 = headline()

		if _17 ~= _15[_16] then
			_15[_16] = _17
			_14[_16].Text = _17
		end
	end
end)

do
	local function _18()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:70")

		if gui == nil then
			return
		end

		input_Menu_actions.scores.Pressed:Connect(rivet_thread("`on` at screen.rivet:72", function()
			showing = not showing
			rivet_show(rivet_shows[4])
		end, true))

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Fireflies"
		screengui.ResetOnSpawn = false

		do
			do
				local _19 = Instance.new("UIScale")

				local function _20()
					_19.Scale = scale()
				end

				rivet_follow(_19, _20, rivet_shows[9])
				_19.Parent = screengui
			end

			local frame_ = Instance.new("Frame")
			frame_.AnchorPoint = Vector2.new(0.5, 0)
			frame_.Position = UDim2.new(0.5, 0, 0, 10)
			frame_.Size = UDim2.new(0, 360, 0, 76)
			frame_.BackgroundColor3 = PANEL
			frame_.BackgroundTransparency = 0.25

			do
				do
					local _21 = Instance.new("UICorner")
					_21.CornerRadius = UDim.new(0, 10)
					_21.Parent = frame_
				end

				do
					local _22 = Instance.new("TextLabel")
					local _23 = rivet_tick(rivet_ticks[1], _22, nil)

					local function _24()
						local _25
						_25 = headline()
						local _26 = _23[1]

						if _26 ~= nil and _25 ~= rivet_ticks[1][2][_26] then
							rivet_ticks[1][2][_26] = _25
							_22.Text = _25
						end
					end

					rivet_follow(_22, _24, rivet_shows[2], rivet_shows[7], rivet_shows[8])
					_22.Position = UDim2.new(0, 12, 0, 6)
					_22.Size = UDim2.new(1, -24, 0, 36)
					_22.BackgroundTransparency = 1
					_22.TextColor3 = LIGHT
					_22.TextScaled = true
					_22.Font = Enum.Font.BuilderSansBold
					_22.Parent = frame_
				end

				do
					local _27 = Instance.new("TextLabel")

					local function _28()
						local _30
						local it________: {any}? = mine()

						if it________ ~= nil then
							_30 = it________.caught
						else
							_30 = nil
						end

						local _29 = _30

						if _29 == nil then
							_29 = 0
						end

						_27.Text = `{_29} caught, {Glow_name(jar())} jar`
					end

					rivet_follow(_27, _28, rivet_shows[3], rivet_shows[5], rivet_shows[6])
					_27.Position = UDim2.new(0, 12, 0, 44)
					_27.Size = UDim2.new(1, -24, 0, 24)
					_27.BackgroundTransparency = 1

					local function _31()
						_27.TextColor3 = color_of(jar())
					end

					rivet_follow(_27, _31, rivet_shows[3], rivet_shows[6])
					_27.TextScaled = true
					_27.Parent = frame_
				end
			end

			frame_.Parent = screengui
			local frame__ = Instance.new("Frame")

			local function _32()
				frame__.Visible = not by_touch()
			end

			rivet_follow(frame__, _32, rivet_shows[10])
			frame__.AnchorPoint = Vector2.new(0, 1)
			frame__.Position = UDim2.new(0, 16, 1, -16)
			frame__.Size = UDim2.new(0, 220, 0, 102)
			frame__.BackgroundTransparency = 1

			do
				do
					local _33 = Instance.new("UIListLayout")
					_33.Padding = UDim.new(0, 6)
					_33.Parent = frame__
				end

				hint(input_Net_actions.swing, "Swing the net").Parent = frame__
				hint(input_Net_actions.jar, "Next jar").Parent = frame__
				hint(input_Menu_actions.scores, "Scores").Parent = frame__
			end

			frame__.Parent = screengui
			local frame___ = Instance.new("Frame")

			local function _34()
				frame___.Visible = showing
			end

			rivet_follow(frame___, _34, rivet_shows[4])
			frame___.AnchorPoint = Vector2.new(0.5, 0.5)
			frame___.Position = UDim2.new(0.5, 0, 0.5, 0)
			frame___.Size = UDim2.new(0, 280, 0, 260)
			frame___.BackgroundColor3 = PANEL
			frame___.BackgroundTransparency = 0.15

			do
				do
					local _35 = Instance.new("UICorner")
					_35.CornerRadius = UDim.new(0, 10)
					_35.Parent = frame___
				end

				do
					local _36 = Instance.new("UIPadding")
					_36.PaddingTop = UDim.new(0, 10)
					_36.PaddingLeft = UDim.new(0, 14)
					_36.PaddingRight = UDim.new(0, 14)
					_36.Parent = frame___
				end

				do
					local _37 = Instance.new("UIListLayout")
					_37.Padding = UDim.new(0, 4)
					_37.Parent = frame___
				end

				do
					local _38 = Instance.new("TextLabel")
					_38.Text = "Caught this round"
					_38.Size = UDim2.new(1, 0, 0, 28)
					_38.BackgroundTransparency = 1
					_38.TextColor3 = DIM
					_38.TextScaled = true
					_38.Parent = frame___
				end

				@native local function _39()
					local function _40(row: {any}, _41)
						do
							local _42 = Instance.new("TextLabel")

							local function _43()
								_42.Text = `{row.name}: {row.caught}`
							end

							rivet_follow(_42, _43, rivet_shows[5])
							_42.Size = UDim2.new(1, 0, 0, 24)
							_42.BackgroundTransparency = 1

							local function _44()
								_42.TextColor3 = color_of(row.jar)
							end

							rivet_follow(_42, _44, rivet_shows[6])
							_42.TextScaled = true
							_42.TextXAlignment = Enum.TextXAlignment.Left
							_42.Parent = frame___
							rivet_made(_41, _42)
						end
					end

					for _, row: {any} in board do
						rivet_row(row, _40)
					end
				end

				rivet_rows(frame___, _39, true, {"name", "caught", "jar"}, 7, rivet_shows[3])
			end

			frame___.Parent = screengui
			local textlabel = Instance.new("TextLabel")
			textlabel.AutoLocalize = false
			textlabel.RichText = true

			local function _45()
				textlabel.Text = note
			end

			rivet_follow(textlabel, _45, rivet_shows[1])

			local function _46()
				textlabel.Visible = note ~= ""
			end

			rivet_follow(textlabel, _46, rivet_shows[1])
			textlabel.AnchorPoint = Vector2.new(0.5, 0)
			textlabel.Position = UDim2.new(0.5, 0, 0, 96)
			textlabel.Size = UDim2.new(0, 320, 0, 30)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.3
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true

			do
				do
					local _47 = Instance.new("UICorner")
					_47.CornerRadius = UDim.new(0, 8)
					_47.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
		end

		screengui.Parent = gui
	end

	_18()
end

return {
	["rules"] = {
		Glow = {
			Amber = 0,
			Green = 1,
			Blue = 2,
			name = Glow_name,
		},
	},
	["meadow"] = {},
	["flies"] = {
		color_of = color_of,
	},
	["round"] = {},
}
