--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_trace, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1294 262 1298 0 1400 10 1401 16 1405 17 1406 16 1408 18 1409 16 1410 19 1411 16 1412 10 1415 24 1419 25 1420 24 1422 26 1423 24 1424 27 1425 24 1426 10 1429 33 1433 34 1434 33 1436 35 1437 33 1438 36 1439 33 1440 10 1442 42 1443 43 1446 44 1447 43 1448 45 1449 43 1450 46 1451 43 1452 47 1453 43 1454 42 1456 52 1457 53 1458 54 1461 57 1462 54 1464 61 1465 62 1466 61 1468 86 1469 87 1470 88 1471 89 1472 90 1473 91 1474 92 1475 93 1476 94 1477 103 1479 106 1480 107 1481 108 1482 109 1483 110 1484 111 1485 112 1486 113 1487 114 1489 116 1490 117 1492 118 1493 119 1494 120 1495 121 1496 122 1497 123 1498 117 1502 107 1503 127 1504 107 1506 131 1507 132 1508 133 1510 134 1513 137 1514 138 1515 139 1518 143 1519 144 1520 145 1522 147 1523 148 1524 149 1526 151 1527 152 1528 153 1532 157 1533 153 1535 161 1536 162 1542 163 1543 165 1547 166 1549 167 1550 168 1551 169 1552 170 1553 171 1554 172 1555 166 1558 175 1560 176 1561 177 1562 178 1563 179 1564 180 1565 181 1566 182 1567 175 1570 185 1572 186 1573 187 1574 188 1575 189 1576 190 1577 191 1578 192 1579 185 1583 165 1585 196 1586 197 1587 198 1588 199 1589 200 1590 201 1593 204 1594 201 1596 235 1599 237 1600 238 1611 237 1613 241 1614 242 1616 243 1619 246 1620 247 1641 259 1644 266 1645 267 1651 268 1652 269 1654 271 1657 272 1660 275 1661 276 1663 277 1665 278 1667 280 1668 281 1681 283 1682 284 1686 288 1687 289 1690 332 1691 333 1697 334 1703 335 1704 336 1705 338 1708 339 1709 340 1711 341 1712 342 1715 345 1721 346 1724 348 1725 349 1728 352 1729 353 1731 354 1734 381 1735 382 1736 383 1739 386 1741 388 1742 389 1743 390 1748 396 1749 397 1750 398 1754 421 1755 422 1757 424 1758 425 1761 428 1762 429 1768 430 1769 431 1771 432 1775 436 1776 437 1782 438 1784 439 1787 448 1788 449 1794 450 1795 451 1796 452 1797 453 1799 454 1802 456 1803 457 1808 459 1809 460 1812 463 1813 464 1815 466 1816 467 1820 471 1823 473 1824 474 1825 475 1829 480 1830 481 1831 482 1835 487 1836 488 1837 489 1839 491 1840 492 1847 500 1848 501 1851 672 1853 0", {"rules.rivet", 0, "look.rivet", 85, "world.rivet", 94, "events.rivet", 205, "board.rivet", 222, "hive.rivet", 248, "bees.rivet", 317, "meadow.rivet", 375, "rivet/note.rivet", 400, "purse.rivet", 414, "quests.rivet", 440, "screen.rivet", 536, "main.rivet", 669}, debug.info(1, "l") - 15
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

	rivet_trace = trace

	-- The last calls the server heard, for a stop to name. `rivet_stamp` is
	-- the frame's clock in ms times 4096, and a row holds it plus the
	-- remote's number. `rivet_said[n]` is that remote's name, its reader when
	-- its values come packed (or false), then how to write each value: an
	-- enum by its cases' names, an Instance by its place (`i`), a string in
	-- quotes (`s`), a case with values by its name (`c`), an `Aim` by its
	-- point and part (`a`). An input struct's press, release or change
	-- comes after the remotes, named by its event, `Fishing.cast.Pressed`.
	rivet_said, rivet_stamp = {}, os.clock() * 1000 // 1 * 4096

	do
		local first = table.create(3, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(3, false)
			row = row[1]
		end

		row[1] = first
		rivet_ring = first
	end

	game:GetService("RunService").Heartbeat:Connect(function()
		rivet_stamp = os.clock() * 1000 // 1 * 4096
	end)

	local function said(v: any, how: any): string
		if v == nil then
			return "nil"
		elseif type(how) == "table" then
			return `.{how[v + 1]}`
		elseif how == "i" and typeof(v) == "Instance" then
			return v:GetFullName()
		elseif how == "s" then
			return string.format("%q", v)
		elseif how == "a" and type(v) == "table" then
			return `at: {said(v.at)}, part: {said(v.part, "i")}`
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		elseif typeof(v) == "Vector2" then
			return `Vector2({v.X}, {v.Y})`
		end

		return if how == "c" then `.{v[1]}(…)` elseif type(v) == "table" then "{…}" else tostring(v)
	end

	-- A call of remote `n` as a stop writes it, from what came with it: the
	-- player, the call's number when `numbered`, then the values.
	local function call_text(n: number, numbered: boolean, player: Player, ...: any): string
		local remote = rivet_said[n]
		local values = if numbered then table.pack(select(2, ...)) else table.pack(...)
		local first = 1

		if remote[2] then
			local read = table.pack(pcall(remote[2], table.unpack(values, 1, values.n)))

			if read[1] and read[2] then
				values, first = read, 3
			end
		end

		local out = {}

		for k = 3, #remote do
			out[k - 2] = said(values[first + k - 3], remote[k])
		end

		return `{player.Name} ({player.UserId}): {remote[1]}({table.concat(out, ", ")})`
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

				if heard then
					text ..= `, sent by {call_text(heard, stopped ~= nil, ...)}`
				end

				local rows, row, now = {}, rivet_ring, os.clock()

				for _ = 1, 12 do
					if row[2] then
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 3))
						local ago = now - row[3] // 4096 / 1000
						table.insert(rows, `\n    {call}, {string.format("%.1f", math.max(ago, 0))} s before`)
					end

					row = row[1]
				end

				if #rows > 0 then
					text ..= "\n  the last calls the server heard, oldest first:" .. table.concat(rows)
				end

				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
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

local rivet_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function rivet_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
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

local rivet_in_players = game:GetService("Players")
local rivet_in_list = {}
local rivet_in_waits = {}
local rivet_in_heard = {}

local function rivet_in_run(h: any, player: Player)
	if h.live and h.stays[player] == nil then
		local stay = rivet_life()
		h.stays[player] = stay
		task.spawn(h.f, player, stay)
	end
end

local function rivet_in_come(player: Player)
	rivet_in_waits[player] = nil

	if player.Parent == nil or table.find(rivet_in_list, player) ~= nil then
		return
	end

	table.insert(rivet_in_list, player)

	for _, h in table.clone(rivet_in_heard) do
		rivet_in_run(h, player)
	end
end

local function rivet_in_join(player: Player)
	if rivet_in_waits[player] ~= nil then
		return
	end

	if player.Presence == Enum.PlayerPresence.Connected then
		rivet_in_come(player)
		return
	end

	local watch: any

	watch = player:GetPropertyChangedSignal("Presence"):Connect(function()
		if player.Presence == Enum.PlayerPresence.Connected then
			watch:Disconnect()
			rivet_in_come(player)
		end
	end)

	rivet_in_waits[player] = watch
end

rivet_in_players.PlayerAdded:Connect(rivet_in_join)

rivet_in_players.PlayerRemoving:Connect(function(player: Player)
	local watch = rivet_in_waits[player]

	if watch ~= nil then
		rivet_in_waits[player] = nil
		watch:Disconnect()
	end

	local i = table.find(rivet_in_list, player)

	if i ~= nil then
		table.remove(rivet_in_list, i)
	end

	for _, h in table.clone(rivet_in_heard) do
		local stay = h.stays[player]

		if stay ~= nil then
			h.stays[player] = nil
			rivet_life_end(stay)
		end
	end
end)

for _, player in rivet_in_players:GetPlayers() do
	rivet_in_join(player)
end

local function rivet_playing(): { Player }
	return table.clone(rivet_in_list)
end

local function rivet_game_entered(): any
	return {
		Connect = function(_, f)
			local h = { f = f, stays = {}, live = true }
			table.insert(rivet_in_heard, h)

			for _, player in table.clone(rivet_in_list) do
				rivet_in_run(h, player)
			end

			return {
				Disconnect = function()
					if not h.live then
						return
					end

					h.live = false
					local i = table.find(rivet_in_heard, h)

					if i ~= nil then
						table.remove(rivet_in_heard, i)
					end

					for player, stay in h.stays do
						h.stays[player] = nil
						rivet_life_end(stay)
					end
				end,
			}
		end,
	}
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

local rivet_syncs = {}
local rivet_sync_due = {}
local rivet_sync_going = false

local function rivet_sync_copy(v: any): any
	if type(v) ~= "table" then
		return v
	end

	local out = {}

	for k, x in v do
		out[k] = rivet_sync_copy(x)
	end

	return out
end

local function rivet_sync_send()
	rivet_sync_going = false

	for s in rivet_sync_due do
		local v = s.get()

		if not rivet_same(v, s.sent) then
			s.sent = rivet_sync_copy(v)
			s.all(v)
		end
	end

	table.clear(rivet_sync_due)
end

local function rivet_synced(i: number)
	local s = rivet_syncs[i]

	if s == nil then
		return
	end

	rivet_sync_due[s] = true

	if not rivet_sync_going then
		rivet_sync_going = true
		task.defer(rivet_sync_send)
	end
end

local function rivet_sync(get: () -> any, all: (any) -> (), one: (Player, any) -> ())
	local s = { get = get, all = all, sent = rivet_sync_copy(get()) }
	local first = rivet_sync_copy(s.sent)

	game:GetService("Players").PlayerAdded:Connect(function(player)
		if not rivet_same(s.sent, first) then
			one(player, s.sent)
		end
	end)

	return s
end

local rivet_tags = game:GetService("CollectionService")

local function rivet_tag(i: Instance, tag: string, ...: any): any
	for k = 1, select("#", ...), 2 do
		local name, value = select(k, ...)
		i:SetAttribute(name, value)
	end

	i:AddTag(tag)
	return i
end

local function rivet_as_tag(i: Instance?, tag: string, class: string): any
	if i ~= nil and i:HasTag(tag) and i:IsA(class) then
		return i
	end

	return nil
end

local function rivet_tagged(tag: string, class: string): { any }
	local out = {}

	for _, i in rivet_tags:GetTagged(tag) do
		if i:IsA(class) then
			table.insert(out, i)
		end
	end

	return out
end

local function rivet_tag_signal(tag: string, class: string, added: boolean)
	return {
		Connect = function(_, f)
			if not added then
				return rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
					if i:IsA(class) then
						f(i)
					end
				end)
			end

			local seen = setmetatable({}, { __mode = "k" })

			local function run(i)
				if i:IsA(class) and not seen[i] then
					seen[i] = true
					f(i)
				end
			end

			local gone = rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
				seen[i] = nil
			end)

			local came = rivet_tags:GetInstanceAddedSignal(tag):Connect(run)

			for _, i in rivet_tags:GetTagged(tag) do
				task.spawn(run, i)
			end

			return {
				Disconnect = function()
					came:Disconnect()
					gone:Disconnect()
				end,
			}
		end,
	}
end

local function rivet_Flower_nectar(i: Instance): any
	local v = i:GetAttribute("nectar")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 3
end

local function rivet_Flower_most(i: Instance): any
	local v = i:GetAttribute("most")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 3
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

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}

local function rivet_is_Character(x: Instance?, class: boolean?)
	if x == nil or class ~= false and not x:IsA("Model") then
		return nil, nil, nil
	end

	local c1 = x:FindFirstChild("Humanoid")

	if c1 == nil or not c1:IsA("Humanoid") then
		return nil, nil, nil
	end

	local c2 = x:FindFirstChild("HumanoidRootPart")

	if c2 == nil or not c2:IsA("BasePart") then
		return nil, nil, nil
	end

	return x, c1, c2
end

local Quest_Jar = table.freeze({"Jar"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_synced_board = Instance.new("RemoteEvent")
remote_synced_board.Name = "synced_board"
remote_synced_board.Parent = rivet_remotes
local remote_synced_hive = Instance.new("RemoteEvent")
remote_synced_hive.Name = "synced_hive"
remote_synced_hive.Parent = rivet_remotes
local remote_input_Bee_gather = Instance.new("RemoteEvent")
remote_input_Bee_gather.Name = "input Bee.gather"
remote_input_Bee_gather.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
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

	@native function rivet_pack.synced_board(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 32 > room then
				grow(at + 32)
			end

			at = int(at, v3.coins)
			at = int(at, v3.pouch)
			at = str(at, v3.quest)

			if at + 32 > room then
				grow(at + 32)
			end

			at = int(at, v3.done)
			at = int(at, v3.goal)
		end

		return taken(at)
	end

	function rivet_pack.synced_hive(a1)
		local at = 0
		at = int(at, a1.nectar)
		at = int(at, a1.jars)
		return taken(at)
	end
end

local function rivet_heard(actions: { any })
	local heard = { states = {}, actions = actions }

	local function event()
		local list = {}

		local e = {}

		function e.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })
			return c
		end

		function e.fire(...)
			for _, h in table.clone(list) do
				if h[1].Connected then
					task.spawn(h[2], ...)
				end
			end
		end

		return e
	end

	local rest = { Bool = false, Direction1D = 0, Direction2D = Vector2.zero }

	local function fresh()
		local t = {}

		for _, a in actions do
			if a[3] == "changes" then
				t[a[1]] = rest[a[2]]
			end
		end

		return t
	end

	-- A player whose client sent nothing yet holds every action at rest.
	function heard.of(player)
		return heard.states[player] or fresh()
	end

	local calls = {}

	-- At most 60 calls a second from one player over the whole struct, and
	-- as many as an action's own limit lets through.
	local function allowed(player, limit): boolean
		local now = os.clock()

		local c = calls[player]

		if c == nil or now - c[1] >= 1 then
			c = { now, 0 }
			calls[player] = c
		end

		c[2] += 1
		return c[2] <= 60 and (limit == nil or limit(player))
	end

	-- A press or release goes among the last calls the server heard, which
	-- a stop names: `n` is its event's number there, `aim` where it aimed.
	local function noted(player, n, aim)
		local r = rivet_ring
		rivet_ring, r[2], r[3], r[4] = r[1], player, rivet_stamp + n, aim
	end

	for _, a in actions do
		local n, kind, hears, remote, limit, pressed, released = a[1], a[2], a[3], a[4], a[5], a[6], a[7]

		if remote == nil then
			continue
		end

		local s = { Pressed = event(), Released = event(), StateChanged = event() }

		heard[n] = s

		if hears == "presses" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
					noted(player, pressed)
					s.Pressed.fire(player)
				end
			end)

			continue
		elseif hears == "releases" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
					noted(player, released)
					s.Released.fire(player)
				end
			end)

			continue
		end

		remote.OnServerEvent:Connect(function(player, v)
			if not allowed(player) then
				return
			elseif kind == "Bool" then
				if type(v) ~= "boolean" then
					return
				end
			elseif kind == "Direction1D" then
				if type(v) ~= "number" or not (v >= -1 and v <= 1) then
					return
				end
			elseif typeof(v) ~= "Vector2" or not (math.abs(v.X) <= 1 and math.abs(v.Y) <= 1) then
				return
			end

			local state = heard.states[player]

			if state == nil then
				state = fresh()
				heard.states[player] = state
			end

			if state[n] == v or (v == true and limit ~= nil and not limit(player)) then
				return
			end

			state[n] = v

			if kind == "Bool" then
				if v then
					noted(player, pressed)
					s.Pressed.fire(player)
				else
					noted(player, released)
					s.Released.fire(player)
				end
			end

			s.StateChanged.fire(player, v)
		end)
	end

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		heard.states[player] = nil
		calls[player] = nil
	end)

	return heard
end

local input_Bee = rivet_heard({
	{ "gather", "Bool", "presses", remote_input_Bee_gather, nil, 1 },
})

rivet_said[1] = {"Bee.gather.Pressed", false}
local rivet_joined = {}
local rivet_per_players = {}

local function rivet_per_player(fresh: () -> any, keys: { string }, life: { string }?)
	local handlers = {}
	local kind = { of = {}, fresh = fresh, keys = keys }

	kind.added = {
		Connect = function(_, f)
			table.insert(handlers, f)

			for _, p in rivet_joined do
				local x = kind.of[p]

				if x ~= nil then
					task.spawn(f, p, x)
				end
			end

			return {
				Disconnect = function()
					local i = table.find(handlers, f)

					if i ~= nil then
						table.remove(handlers, i)
					end
				end,
			}
		end,
	}

	kind.handlers = handlers
	table.insert(rivet_per_players, kind)
	return kind
end

local function rivet_join(p: Player)
	if table.find(rivet_joined, p) ~= nil then
		return
	end

	table.insert(rivet_joined, p)

	for _, kind in rivet_per_players do
		local x = kind.fresh()
		kind.of[p] = x

		for _, f in kind.handlers do
			task.spawn(f, p, x)
		end
	end
end

local function rivet_per_player_start()
	local Players = game:GetService("Players")
	Players.PlayerAdded:Connect(rivet_join)

	Players.PlayerRemoving:Connect(function(p)
		task.defer(function()
			local i = table.find(rivet_joined, p)

			if i ~= nil then
				table.remove(rivet_joined, i)
			end

			for _, kind in rivet_per_players do
				kind.of[p] = nil
			end
		end)
	end)

	for _, p in Players:GetPlayers() do
		rivet_join(p)
	end
end

local function rivet_reset(kind: any)
	for _, x in kind.of do
		local fresh = kind.fresh()

		for _, k in kind.keys do
			x[k] = fresh[k]
		end
	end
end

local Share = rivet_per_player(function()
	return {nectar = 0}
end, { "nectar" })

rivet_per_player_start()
local rivet_events = {}
rivet_events.__index = rivet_events

local function rivet_event(): any
	return setmetatable({ list = {}, dead = 0 }, rivet_events)
end

local function rivet_fire(event: any, ...: any)
	local list = event.list

	for i = 1, #list do
		local node = list[i]
		local f = node.f

		if f then
			local ok, message = xpcall(f, rivet_trace, ...)

			if not ok then
				task.spawn(rivet_thread(node.started, error), message, 0)
			end
		end
	end
end

local function rivet_hearing_off(node: any)
	if not node.f then
		return
	end

	node.f = false
	local event = node.event
	local list = event.list
	local dead = event.dead + 1
	local n = #list

	if dead * 2 > n then
		local live = table.create(n)
		local k = 0

		for i = 1, n do
			local x = list[i]

			if x.f then
				k += 1
				live[k] = x
			end
		end

		event.list = live
		event.dead = 0
	else
		event.dead = dead
	end
end

local function rivet_event_on(event: any, started: string, f: any, life: any?): any
	local list = event.list
	local node = { f = f, started = started, event = event, Disconnect = rivet_hearing_off }
	list[#list + 1] = node

	-- `until life`: the runtime of `Lifetime`s comes first in the module.
	if life ~= nil then
		if not life.items and not life.a then
			life.a = node
		else
			rivet_tie(node, life)
		end
	end

	return node
end

rivet_events.Connect = rivet_event_on

function rivet_events.ConnectThread(event: any, f: any): any
	return rivet_event_on(event, "", function(...)
		task.spawn(f, ...)
	end)
end

local function rivet_wait_event(event: any): ...any
	local thread = coroutine.running()
	local node

	node = rivet_event_on(event, "`await`", function(...)
		node:Disconnect()

		if coroutine.status(thread) == "suspended" then
			task.spawn(thread, ...)
		end
	end)

	return coroutine.yield()
end

local joined = rivet_event()
local gathered = rivet_event()
local brought = rivet_event()
local honey_made = rivet_event()
local quest_done = rivet_event()

local function Quest_reward(self: {any})
	local _1 = self[1]

	if _1 == "Gather" then
		local count = self[2]
		return count * 2
	elseif _1 == "Bring" then
		local count = self[2]
		return count * 3
	else
		return 25
	end
end

local function Quest_describe(self: {any})
	local _2 = self[1]

	if _2 == "Gather" then
		local count = self[2]
		return `Gather {count} nectar`
	elseif _2 == "Bring" then
		local count = self[2]
		return `Bring {count} nectar to the hive`
	else
		return "Help make a jar of honey"
	end
end

local function Quest_goal(self: {any})
	local _3 = self[1]

	if _3 == "Gather" then
		local count = self[2]
		return count
	elseif _3 == "Bring" then
		local count = self[2]
		return count
	else
		return 1
	end
end

local function quest_at(n: number)
	local _4 = n % 4

	if _4 == 0 then
		return {"Gather", 6}
	elseif _4 == 1 then
		return {"Bring", 12}
	elseif _4 == 2 then
		return Quest_Jar
	else
		return {"Gather", 18}
	end
end

local function share(mine_: number, all: number, jars: number)
	if all == 0 then
		return 0
	end

	return mine_ * 30 * jars // all
end

local function take(held: number, nectar: number)
	return math.max(0, math.min(nectar, 6 - held))
end

local GRASS: Color3 = Color3.fromRGB(96, 150, 70)
local STEM: Color3 = Color3.fromRGB(60, 120, 50)
local WAX: Color3 = Color3.fromRGB(232, 176, 52)
local WILTED: Color3 = Color3.fromRGB(128, 104, 74)
local PETALS: {any} = {Color3.fromRGB(240, 96, 140), Color3.fromRGB(250, 220, 90), Color3.fromRGB(170, 120, 240), Color3.fromRGB(250, 250, 250)}
local PANEL: Color3 = Color3.fromRGB(40, 30, 14)
local LIGHT: Color3 = Color3.fromRGB(252, 244, 226)
local DIM: Color3 = Color3.fromRGB(196, 176, 140)
local HONEY: Color3 = Color3.fromRGB(255, 190, 40)
local HIVE_AT: vector = Vector3.new(0, 0, 0)

@native local function plant(at: vector, most: number, colour: Color3, meadow)
	local bloom_ = Instance.new("Part")
	bloom_.Name = "Flower"
	bloom_.Shape = Enum.PartType.Ball
	bloom_.Size = Vector3.new(1.4 + most * 0.4, 1.4 + most * 0.4, 1.4 + most * 0.4)
	bloom_.Position = at + Vector3.new(0, 3, 0)
	bloom_.Color = colour
	bloom_.Material = Enum.Material.SmoothPlastic
	bloom_.Anchored = true

	do
		do
			local _5 = Instance.new("Part")
			_5.Name = "Stem"
			_5.Size = Vector3.new(0.3, 3, 0.3)
			_5.Position = at + Vector3.new(0, 1.5, 0)
			_5.Color = STEM
			_5.Anchored = true
			_5.CanCollide = false
			_5.Parent = bloom_
		end
	end

	bloom_.Parent = meadow
	return rivet_tag(bloom_, "Flower", "nectar", most, "most", most)
end

@native local function bloom(flower)
	flower:SetAttribute("nectar", rivet_Flower_most(flower))
	local _6 = 1 + rivet_Flower_most(flower) % rivet_nonzero(#PETALS, "%")
	flower.Color = PETALS[_6] or rivet_past_end(PETALS, _6)
	flower.Transparency = 0
end

local function wilt(flower)
	flower.Color = WILTED
	flower.Transparency = 0.3
end

@native local function nearest_flower(at: vector, reach: number)
	local best = nil
	local studs: number = reach

	for _, flower in rivet_tagged("Flower", "Part") do
		local gap: vector = flower.Position - at
		local away: number = vector.magnitude(Vector3.new(gap.X, 0, gap.Z))

		if rivet_Flower_nectar(flower) > 0 and away <= studs then
			best = flower
			studs = away
		end
	end

	return best
end

@native local function build_meadow()
	local it = workspace:FindFirstChild("Baseplate")

	if it ~= nil then
		it:Destroy()
	end

	Lighting.ClockTime = 13
	local meadow = Instance.new("Folder")
	meadow.Name = "Meadow"

	do
		do
			local _7 = Instance.new("Part")
			_7.Name = "Grass"
			_7.Size = Vector3.new(220, 2, 220)
			_7.CFrame = CFrame.new(0, -1, 0)
			_7.Color = GRASS
			_7.Material = Enum.Material.Grass
			_7.Anchored = true
			_7.Parent = meadow
		end

		do
			local _8 = Instance.new("SpawnLocation")
			_8.Name = "Start"
			_8.Size = Vector3.new(8, 1, 8)
			_8.CFrame = CFrame.new(0, 0.5, 16)
			_8.Color = WAX
			_8.Material = Enum.Material.SmoothPlastic
			_8.Anchored = true
			_8.Neutral = true
			_8.Parent = meadow
		end

		do
			local _9 = Instance.new("Part")
			_9.Name = "Hive"
			_9.Shape = Enum.PartType.Cylinder
			_9.Size = Vector3.new(8, 9, 9)
			_9.CFrame = CFrame.new(HIVE_AT + Vector3.new(0, 4, 0)) * CFrame.Angles(0, 0, math.rad(90))
			_9.Color = WAX
			_9.Material = Enum.Material.SmoothPlastic
			_9.Anchored = true
			_9.Parent = meadow
		end
	end

	meadow.Parent = workspace

	for i = 0, 23 do
		local turn: number = math.rad(i * 15 + 4)
		local most: number = 1 + i % 3
		local far: number = 26 + i % 4 * 11
		local flower = plant(Vector3.new(math.cos(turn) * far, 0, math.sin(turn) * far), most, PETALS[1], meadow)
		bloom(flower)
	end

	return meadow
end

local board: {any} = {}
rivet_syncs[1] = rivet_sync(function() return board end, function(v) remote_synced_board:FireAllClients(rivet_pack.synced_board(v)) end, function(p, v) remote_synced_board:FireClient(p, rivet_pack.synced_board(v)) end)

local function row_of(player)
	local _10 = board
	local _11 = nil

	for _, row: {any} in _10 do
		if row.name == player.Name then
			_11 = row
			break
		end
	end

	return _11
end

rivet_game_entered():Connect(rivet_thread("`on` at board.rivet:19", function(player)
	table.insert(board, {name = player.Name, coins = 0, pouch = 0, quest = "", done = 0, goal = 0})
	rivet_synced(1)
	rivet_fire(joined, player)
end, true))

Players.PlayerRemoving:Connect(rivet_thread("`on` at board.rivet:24", @native function(player)
	do
		local _12 = board
		local _13 = 0

		for _14 = 1, #_12 do
			local row = _12[_14]

			if row.name ~= player.Name then
				_13 += 1
				_12[_13] = row
			end
		end

		for _14 = #_12, _13 + 1, -1 do
			_12[_14] = nil
		end
	end

	rivet_synced(1)
end, true))

local hive: {any} = {nectar = 0, jars = 0}
rivet_syncs[2] = rivet_sync(function() return hive end, function(v) remote_synced_hive:FireAllClients(rivet_pack.synced_hive(v)) end, function(p, v) remote_synced_hive:FireClient(p, rivet_pack.synced_hive(v)) end)

rivet_event_on(brought, "`on` at hive.rivet:18", @native function(player, nectar: number)
	local share_: {any} = Share.of[player]

	if share_ == nil then
		return
	end

	share_.nectar += nectar
	hive.nectar += nectar
	rivet_synced(2)
	local hive_nectar: number = hive.nectar

	if hive_nectar < 30 then
		return
	end

	local jars: number = hive_nectar // 30
	hive.nectar = hive_nectar % 30
	rivet_synced(2)
	hive.jars += jars
	rivet_synced(2)
	local paid: {any} = {}

	for _, bee in rivet_playing() do
		local given: number
		local it_: {any}? = Share.of[bee]

		if it_ ~= nil then
			given = it_.nectar
		else
			given = nil
		end

		if given == nil then
			given = 0
		end

		if given > 0 then
			paid[bee] = given
		end
	end

	rivet_reset(Share)
	rivet_fire(honey_made, jars, paid)
end)

input_Bee.gather.Pressed:Connect(rivet_thread("`on` at bees.rivet:15", function(player)
	local row: {any} = row_of(player)

	if row == nil then
		return
	end

	local body, _15, _16 = rivet_is_Character(player.Character, false)

	if body == nil then
		return
	end

	local at: vector = _16.Position
	local gap: vector = at - HIVE_AT
	local row_pouch: number = row.pouch

	if row_pouch > 0 and vector.magnitude(Vector3.new(gap.X, 0, gap.Z)) <= 12 then
		local nectar: number = row_pouch
		row.pouch = 0
		rivet_synced(1)
		rivet_fire(brought, player, nectar)
		return
	end

	local flower = nearest_flower(at, 8)

	if flower == nil then
		return
	end

	local flower_nectar: number = rivet_Flower_nectar(flower)
	local sip: number = take(row.pouch, flower_nectar)

	if sip == 0 then
		return
	end

	flower:SetAttribute("nectar", flower_nectar - sip)
	row.pouch += sip
	rivet_synced(1)
	rivet_fire(gathered, player, flower, sip)
end, true, nil, 1))

rivet_event_on(gathered, "`on` at meadow.rivet:6", function(_, flower)
	if rivet_Flower_nectar(flower) > 0 then
		return
	end

	wilt(flower)

	rivet_until(task.delay(20, rivet_thread("`after` at meadow.rivet:13", function()
		if rivet_Flower_nectar(flower) == 0 then
			bloom(flower)
		end
	end, true)), flower)
end)

rivet_event_on(honey_made, "`on` at meadow.rivet:21", @native function()
	for _, flower in rivet_tagged("Flower", "Part") do
		bloom(flower)
	end
end)

rivet_event_on(honey_made, "`on` at purse.rivet:7", @native function(jars: number, shares: {any})
	local all: number = 0

	for _, nectar: number in shares do
		all += nectar
	end

	for player, nectar: number in table.clone(shares) do
		local row: {any} = row_of(player)

		if row == nil then
			continue
		end

		local coins: number = share(nectar, all, jars)
		row.coins += coins
		rivet_synced(1)
		remote_tell:FireClient(player, `Honey! +{coins} coins`)
	end
end)

rivet_event_on(quest_done, "`on` at purse.rivet:22", function(player, quest: {any})
	local row: {any} = row_of(player)

	if row == nil then
		return
	end

	row.coins += Quest_reward(quest)
	rivet_synced(1)
	remote_tell:FireClient(player, `{rivet_rich(Quest_describe(quest))}: +{Quest_reward(quest)} coins`)
end)

local function ask(player, n: number)
	local row: {any} = row_of(player)

	if row == nil then
		return
	end

	local quest: {any} = quest_at(n)
	local life = rivet_life(player)
	row.quest = Quest_describe(quest)
	row.done = 0
	rivet_synced(1)
	row.goal = Quest_goal(quest)
	rivet_synced(1)

	local function count(by: number)
		local row_goal: number = row.goal
		local row_done: number = math.min(row_goal, row.done + by)
		row.done = row_done
		rivet_synced(1)

		if row_done < row_goal then
			return
		end

		rivet_life_end(life)
		rivet_fire(quest_done, player, quest)

		rivet_until(task.delay(2, rivet_thread("`after` at quests.rivet:26", function()
			ask(player, n + 1)
		end, true)), player)
	end

	local _17 = quest[1]

	if _17 == "Gather" then
		rivet_event_on(gathered, "`on` at quests.rivet:33", function(who, _, nectar: number)
			if who == player then
				count(nectar)
			end
		end, life)
	elseif _17 == "Bring" then
		rivet_event_on(brought, "`on` at quests.rivet:40", function(who, nectar: number)
			if who == player then
				count(nectar)
			end
		end, life)
	else
		task.spawn(rivet_tie(coroutine.create(rivet_thread("`spawn` at quests.rivet:47", @native function()
			while true do
				local _, shares: {any} = rivet_wait_event(honey_made)

				if shares[player] ~= nil then
					count(1)
				end
			end
		end)), life))
	end
end

rivet_event_on(joined, "`on` at quests.rivet:60", function(player)
	ask(player, 0)
end)

build_meadow()

return {
	["rules"] = {
		quest_at = quest_at,
		share = share,
		take = take,
		Quest = {
			reward = Quest_reward,
			describe = Quest_describe,
			goal = Quest_goal,
		},
	},
	["world"] = {
		plant = plant,
		bloom = bloom,
		wilt = wilt,
		nearest_flower = nearest_flower,
		build_meadow = build_meadow,
	},
	["board"] = {
		row_of = row_of,
	},
	["hive"] = {},
	["bees"] = {},
}
