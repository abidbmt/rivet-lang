--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from main.av, the client's part, at -O1. Edit the Anvil file, not this one.
local SoundService = game:GetService("SoundService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local anvil_thread

do
	local map, files, shift = "1 0 1413 74 1414 75 1415 74 1417 107 1418 108 1419 109 1420 110 1421 317 1432 318 1443 320 1445 323 1446 324 1448 325 1450 327 1451 328 1452 329 1458 323 1460 624 1461 625 1462 624 1464 634 1465 635 1466 636 1467 637 1470 638 1473 641 1476 638 1478 646 1479 647 1480 648 1483 647 1485 662 1486 663 1487 664 1498 663 1500 667 1501 668 1505 669 1506 668 1508 670 1509 668 1510 667 1512 675 1513 676 1514 675 1516 680 1517 681 1522 682 1524 683 1525 684 1526 685 1527 682 1530 688 1532 689 1533 690 1534 691 1535 692 1536 693 1537 694 1538 695 1539 696 1540 688 1544 681 1545 688 1547 735 1561 701 1563 702 1564 703 1570 704 1572 706 1573 707 1574 708 1575 709 1577 710 1583 712 1584 713 1587 714 1592 715 1593 716 1594 717 1595 718 1596 719 1597 713 1601 707 1604 724 1609 725 1610 726 1611 727 1612 728 1613 729 1614 730 1616 731 1617 732 1623 734 1625 735 1639 736 1640 737 1641 738 1642 739 1643 740 1644 741 1645 734 1648 744 1651 745 1687 746 1688 747 1689 748 1690 749 1691 750 1692 744 1696 725 1697 754 1699 755 1704 756 1705 757 1706 758 1707 759 1709 760 1710 761 1716 762 1717 763 1720 754 1721 766 1722 767 1723 768 1724 769 1725 770 1726 771 1728 772 1729 773 1735 774 1743 775 1749 777 1751 778 1752 779 1753 780 1754 781 1755 782 1756 777 1759 785 1761 786 1764 787 1769 788 1770 789 1771 790 1772 791 1773 792 1774 786 1787 766 1788 797 1790 798 1796 799 1801 800 1802 801 1803 802 1804 803 1805 804 1806 805 1807 806 1809 807 1810 808 1817 797 1820 724 1826 0", {"assets.av", 0, "rules.av", 55, "look.av", 100, "forest.av", 110, "round.av", 287, "anvil/time.av", 622, "screen.av", 654, "main.av", 811}, debug.info(1, "l") - 11
	local source = debug.info(1, "s")
	local starts, lines

	-- The Anvil place, as `file:line`, of one of this module's Luau lines.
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
		return string.find(at, "^anvil[/.]") ~= nil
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

	-- On Roblox, a stop's first line (its Anvil place and message) is the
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

	function anvil_thread(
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

local function anvil_field(row: any, set: (any) -> (), field: string)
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

local function anvil_rows(owner: Instance, body: () -> (), listed: boolean, copy: string, fields: { [string]: boolean }?, ...: AnvilSet)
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
				r.item[field] = if flat then item[field] else anvil_copy(item[field], 1)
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

		-- A row is kept while its item is the same, and over `enumerate()`
		-- its place too.
		local function row(item: any, make: (any, any, number?) -> (), place: number?)
			local at = #new + 1
			local r = old[at]

			if r ~= nil and not taken[at] and r.place == place and anvil_same(r.item, item) then
				taken[at] = true
				keep(r, item)
				return
			end

			for i, r in old do
				if not taken[i] and r.place == place and anvil_same(r.item, item) then
					taken[i] = true
					keep(r, item)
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

			keep(r, item)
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
		table.clear(by_item)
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

local anvil_ticks = { { {}, {}, {} } }

local anvil_shows = {
	anvil_set(), -- round
	anvil_set(), -- board
	anvil_set(), -- note
	anvil_set(), -- Row.logs
	anvil_set(), -- Row.score
	anvil_set(), -- Round.ends
	anvil_set(), -- Round.stage
	anvil_set(), -- Tree.size
	anvil_set(), -- Tree.hits
	anvil_set(), -- UserInputService.PreferredInput
	anvil_set(), -- the clock
}

local anvil_tags = game:GetService("CollectionService")

local function anvil_tag(i: Instance, tag: string, ...: any): any
	for k = 1, select("#", ...), 2 do
		local name, value = select(k, ...)
		i:SetAttribute(name, value)
	end

	i:AddTag(tag)
	return i
end

local function anvil_as_tag(i: Instance?, tag: string, class: string): any
	if i ~= nil and i:HasTag(tag) and i:IsA(class) then
		return i
	end

	return nil
end

local function anvil_tagged(tag: string, class: string): { any }
	local out = {}

	for _, i in anvil_tags:GetTagged(tag) do
		if i:IsA(class) then
			table.insert(out, i)
		end
	end

	return out
end

local function anvil_tag_signal(tag: string, class: string, added: boolean)
	return {
		Connect = function(_, f)
			if not added then
				return anvil_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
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

			local gone = anvil_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
				seen[i] = nil
			end)

			local came = anvil_tags:GetInstanceAddedSignal(tag):Connect(run)

			for _, i in anvil_tags:GetTagged(tag) do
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

local function anvil_watch_tag(tag: string, class: string, attribute: string?, set: any)
	local seen = setmetatable({}, { __mode = "k" })

	local function watch(i: Instance)
		if not i:IsA(class) then
			return
		end

		if attribute == nil then
			anvil_show(set)
		elseif not seen[i] then
			seen[i] = true

			i:GetAttributeChangedSignal(attribute):Connect(function()
				anvil_show(set)
			end)
		end
	end

	anvil_tags:GetInstanceAddedSignal(tag):Connect(watch)

	if attribute == nil then
		anvil_tags:GetInstanceRemovedSignal(tag):Connect(watch)
	else
		for _, i in anvil_tags:GetTagged(tag) do
			watch(i)
		end
	end
end

game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(function() anvil_show(anvil_shows[10]) end)
game:GetService("RunService").PreRender:Connect(@native function() anvil_clock = workspace:GetServerTimeNow() local ok, message = pcall(anvil_tick_all, anvil_shows[11]) anvil_clock = nil if not ok then error(message, 0) end end)
anvil_watch_tag("Tree", "Part", "size", anvil_shows[8])
anvil_watch_tag("Tree", "Part", "hits", anvil_shows[9])

local function anvil_Tree_size(i: Instance): any
	local v = i:GetAttribute("size")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 1
end

local function anvil_Tree_hits(i: Instance): any
	local v = i:GetAttribute("hits")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 0
end

local function anvil_as_kids(x: Instance?, kids: { any }, class: boolean?): Instance?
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
		elseif anvil_as_kids(c, kind) == nil then
			return nil
		end
	end

	return x
end

local function anvil_lacks(x: Instance, kind: any): string?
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

		local m = anvil_lacks(c, kind[i + 1])

		if m ~= nil then
			return m
		end
	end

	return nil
end

local function anvil_wait_kids(x: Instance?, name: string?, kind: any, at: string): Instance?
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

		return anvil_as_kids(c, kind)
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
			local why = if c == nil then `{x:GetFullName()} has no {name}` else anvil_lacks(c, kind)
			warn(`{at}: still waiting after 5 s: {why}`)
		end
	end)

	local v = coroutine.yield()
	added:Disconnect()
	gone:Disconnect()
	return v
end

local Stage_Chopping = table.freeze({"Chopping"})
local anvil_remotes = game:GetService("ReplicatedStorage"):WaitForChild("AnvilRemotes")
local remote_tell = anvil_remotes:WaitForChild("tell")
local remote_synced_round = anvil_remotes:WaitForChild("synced_round")
local remote_synced_board = anvil_remotes:WaitForChild("synced_board")
local remote_input_Net_chop = anvil_remotes:WaitForChild("input Net.chop")
local remote_input_Net_lift = anvil_remotes:WaitForChild("input Net.lift")
local anvil_pack, anvil_unpack = {}, {}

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

	function anvil_unpack.synced_round(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local c2 = buffer.readu8(b, at)
			at += 1
			local v1

			if c2 == 0 then
				v1 = Stage_Chopping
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

	@native function anvil_unpack.synced_board(b, x)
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
				v3 = {name = v4, score = v6, logs = v7}
			end

			a1[i2] = v3
		end

		return a1
	end
end

local anvil_touch_column: Frame? = nil

local function anvil_touch_button(text: string, binding: InputBinding)
	local column = anvil_touch_column

	if column == nil then
		local input = game:GetService("UserInputService")
		local player = game:GetService("Players").LocalPlayer

		local gui = player and player:WaitForChild("PlayerGui", math.huge)

		if gui == nil then
			return
		end

		local screen = Instance.new("ScreenGui")
		screen.Name = "Anvil touch"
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
		anvil_touch_column = column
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

local function anvil_input(name: string, actions: { any })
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
			task.spawn(anvil_touch_button, a[4], binding)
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

local input_Net, input_Net_actions = anvil_input("Net", {
	{ "chop", "Bool", { { KeyCode = Enum.KeyCode.MouseLeftButton }, { KeyCode = Enum.KeyCode.ButtonR2 } }, "Chop", "presses", remote_input_Net_chop },
	{ "lift", "Bool", { { KeyCode = Enum.KeyCode.E }, { KeyCode = Enum.KeyCode.ButtonX } }, "Lift", "presses", remote_input_Net_lift },
})

local function anvil_template(item: any): Instance
	local t = item.template

	if t == nil then
		t = Instance.new(item.class)
		t.Name = item.name

		if item.class == "Animation" then
			t.AnimationId = item.id
		else
			t.SoundId = item.id

			for k, v in item.props do
				t[k] = v
			end
		end

		item.template = t
	end

	return t
end

local function anvil_animator(x: Instance, ...): Animator
	if x:IsA("Animator") then
		return x
	end

	local holder = x

	if x:IsA("Model") then
		holder = x:FindFirstChildOfClass("Humanoid") or x:FindFirstChildOfClass("AnimationController")

		if holder == nil then
			error(`{x:GetFullName()} has no Humanoid or AnimationController to play an animation`, 3)
		end
	end

	local a = holder:FindFirstChildOfClass("Animator")

	if a == nil then
		if game:GetService("RunService"):IsClient() then
			error(`{holder:GetFullName()} has no Animator yet: the server makes it`, 3)
		end

		a = Instance.new("Animator")
		a.Parent = holder
	end

	return a
end

local anvil_held = setmetatable({}, { __mode = "k" })
local anvil_voices = setmetatable({}, { __mode = "k" })

local function anvil_asset(item: any, x: Instance, ...): any
	local held = anvil_held[x]

	if held == nil then
		held = {}
		anvil_held[x] = held

		x.Destroying:Connect(function()
			anvil_held[x] = nil
		end)
	end

	local v = held[item]

	if v == nil then
		if item.class == "Animation" then
			v = anvil_animator(x):LoadAnimation(anvil_template(item))

			for k, value in item.props do
				v[k] = value
			end
		else
			v = anvil_template(item):Clone()
			v.Parent = x
			anvil_voices[v] = {}
		end

		held[item] = v
	end

	return v
end

local function anvil_sound_play(s: Sound)
	local copies = anvil_voices[s]

	if copies == nil or not s.IsPlaying or s.Looped then
		s:Play()
		return
	end

	local copy = s:Clone()
	copy.TimePosition = 0
	copy.Parent = s.Parent
	copies[copy] = true

	copy.Ended:Once(function()
		copies[copy] = nil
		copy:Destroy()
	end)

	copy:Play()
end

local function anvil_sound_stop(s: Sound)
	s:Stop()
	local copies = anvil_voices[s]

	if copies ~= nil then
		for copy in copies do
			copy:Destroy()
		end

		table.clear(copies)
	end
end

local asset_Forest = {
	birds = { name = "birds", class = "Sound", id = "rbxassetid://9116971178", props = { Volume = 0.35, Looped = true } },
	ding = { name = "ding", class = "Sound", id = "rbxassetid://10128760939", props = { Volume = 0.5 } },
}

local function hits_for(size: number)
	return size + 2
end

local PANEL: Color3 = Color3.fromRGB(28, 24, 20)
local LIGHT: Color3 = Color3.fromRGB(246, 240, 228)
local DIM: Color3 = Color3.fromRGB(176, 166, 150)
local GOLD: Color3 = Color3.fromRGB(255, 204, 92)
local round: {any} = {stage = Stage_Chopping, ends = (anvil_clock or workspace:GetServerTimeNow())}

local function synced_round(value: {any})
	round = value
	anvil_show(anvil_shows[1])
end

remote_synced_round.OnClientEvent:Connect(anvil_thread("remote `synced_round`", function(...)
	synced_round(anvil_unpack.synced_round(...))
end, true))

local board: {any} = {}

local function synced_board(value: {any})
	board = value
	anvil_show(anvil_shows[2])
end

remote_synced_board.OnClientEvent:Connect(anvil_thread("remote `synced_board`", function(...)
	synced_board(anvil_unpack.synced_board(...))
end, true))

local note: string = ""

local function tell(text: string)
	note = text
	anvil_show(anvil_shows[3])
	anvil_sound_play(anvil_asset(asset_Forest.ding, SoundService))

	task.delay(3, anvil_thread("`after` at round.av:40", function()
		if note == text then
			note = ""
			anvil_show(anvil_shows[3])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(anvil_thread("remote `tell`", tell, true))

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

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _3 = math.ceil((ends - (anvil_clock or workspace:GetServerTimeNow())) * scale - 1e-6)
	if _3 * 0 ~= 0 then anvil_whole("math.ceil") end
	return clock(_3 / scale, places)
end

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

@native local function headline()
	local _6 = round.stage
	local _7 = _6[1]

	if _7 == "Chopping" then
		return clock_to(round.ends, 0) .. " left"
	else
		local winner = _6[2]
		return (winner or "Nobody") .. " sawed the most!"
	end
end

local function by_touch()
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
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

table.insert(anvil_tick_runs, @native function()
	local _10 = anvil_ticks[1]
	local _11, _12 = _10[1], _10[2]

	for _13 = #_11, 1, -1 do
		local _14 = headline()

		if _14 ~= _12[_13] then
			_12[_13] = _14
			_11[_13].Text = _14
		end
	end
end)

do
	local function _15()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = anvil_wait_kids(me, "PlayerGui", "PlayerGui", "screen.av:49")

		if gui == nil then
			return
		end

		anvil_sound_play(anvil_asset(asset_Forest.birds, SoundService))

		anvil_tag_signal("Tree", "Part", true):Connect(anvil_thread("`on` at screen.av:52", function(tree)
			local billboardgui = Instance.new("BillboardGui")
			billboardgui.Size = UDim2.new(0, 90, 0, 26)
			billboardgui.StudsOffset = Vector3.new(tree.Size.X / 2 + 1, 0, 0)

			local function _16()
				billboardgui.Enabled = anvil_Tree_hits(tree) > 0
			end

			anvil_follow(billboardgui, _16, anvil_shows[9])

			do
				do
					local _17 = Instance.new("TextLabel")

					local function _18()
						_17.Text = `{hits_for(anvil_Tree_size(tree)) - anvil_Tree_hits(tree)} to go`
					end

					anvil_follow(_17, _18, anvil_shows[8], anvil_shows[9])
					_17.Size = UDim2.new(1, 0, 1, 0)
					_17.BackgroundTransparency = 1
					_17.TextColor3 = LIGHT
					_17.TextStrokeTransparency = 0.3
					_17.TextScaled = true
					_17.Parent = billboardgui
				end
			end

			billboardgui.Parent = tree
		end, true))

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Timber"
		screengui.ResetOnSpawn = false

		do
			local frame_ = Instance.new("Frame")
			frame_.AnchorPoint = Vector2.new(0.5, 0)
			frame_.Position = UDim2.new(0.5, 0, 0, 10)
			frame_.Size = UDim2.new(0, 360, 0, 76)
			frame_.BackgroundColor3 = PANEL
			frame_.BackgroundTransparency = 0.25

			do
				do
					local _19 = Instance.new("UICorner")
					_19.CornerRadius = UDim.new(0, 10)
					_19.Parent = frame_
				end

				do
					local _20 = Instance.new("TextLabel")
					local _21 = anvil_tick(anvil_ticks[1], _20, nil)

					local function _22()
						local _23
						_23 = headline()
						local _24 = _21[1]

						if _24 ~= nil and _23 ~= anvil_ticks[1][2][_24] then
							anvil_ticks[1][2][_24] = _23
							_20.Text = _23
						end
					end

					anvil_follow(_20, _22, anvil_shows[1], anvil_shows[6], anvil_shows[7])
					_20.Position = UDim2.new(0, 12, 0, 6)
					_20.Size = UDim2.new(1, -24, 0, 36)
					_20.BackgroundTransparency = 1
					_20.TextColor3 = LIGHT
					_20.TextScaled = true
					_20.Font = Enum.Font.BuilderSansBold
					_20.Parent = frame_
				end

				do
					local _25 = Instance.new("TextLabel")

					local function _26()
						local _28
						local it________: {any}? = mine()

						if it________ ~= nil then
							_28 = it________.score
						else
							_28 = nil
						end

						local _27 = _28

						if _27 == nil then
							_27 = 0
						end

						local _29 = _27
						local _31
						local it_________: {any}? = mine()

						if it_________ ~= nil then
							_31 = it_________.logs
						else
							_31 = nil
						end

						local _30 = _31

						if _30 == nil then
							_30 = 0
						end

						_25.Text = `{_29} points, {_30} logs sawn`
					end

					anvil_follow(_25, _26, anvil_shows[2], anvil_shows[4], anvil_shows[5])
					_25.Position = UDim2.new(0, 12, 0, 44)
					_25.Size = UDim2.new(1, -24, 0, 24)
					_25.BackgroundTransparency = 1
					_25.TextColor3 = GOLD
					_25.TextScaled = true
					_25.Parent = frame_
				end
			end

			frame_.Parent = screengui
			local frame__ = Instance.new("Frame")

			local function _32()
				frame__.Visible = not by_touch()
			end

			anvil_follow(frame__, _32, anvil_shows[10])
			frame__.AnchorPoint = Vector2.new(0, 1)
			frame__.Position = UDim2.new(0, 16, 1, -16)
			frame__.Size = UDim2.new(0, 220, 0, 66)
			frame__.BackgroundTransparency = 1

			do
				do
					local _33 = Instance.new("UIListLayout")
					_33.Padding = UDim.new(0, 6)
					_33.Parent = frame__
				end

				hint(input_Net_actions.chop, "Chop").Parent = frame__
				hint(input_Net_actions.lift, "Lift or put down a log").Parent = frame__
			end

			frame__.Parent = screengui
			local frame___ = Instance.new("Frame")
			frame___.AnchorPoint = Vector2.new(1, 0)
			frame___.Position = UDim2.new(1, -16, 0, 10)
			frame___.Size = UDim2.new(0, 200, 0, 220)
			frame___.BackgroundColor3 = PANEL
			frame___.BackgroundTransparency = 0.35

			do
				do
					local _34 = Instance.new("UICorner")
					_34.CornerRadius = UDim.new(0, 10)
					_34.Parent = frame___
				end

				do
					local _35 = Instance.new("UIPadding")
					_35.PaddingTop = UDim.new(0, 8)
					_35.PaddingLeft = UDim.new(0, 12)
					_35.PaddingRight = UDim.new(0, 12)
					_35.Parent = frame___
				end

				do
					local _36 = Instance.new("UIListLayout")
					_36.Padding = UDim.new(0, 4)
					_36.Parent = frame___
				end

				do
					local _37 = Instance.new("TextLabel")
					_37.Text = "Sawn this round"
					_37.Size = UDim2.new(1, 0, 0, 24)
					_37.BackgroundTransparency = 1
					_37.TextColor3 = DIM
					_37.TextScaled = true
					_37.Parent = frame___
				end

				@native local function _38()
					local function _39(row: {any}, _40)
						do
							local _41 = Instance.new("TextLabel")

							local function _42()
								_41.Text = `{row.name}: {row.score}`
							end

							anvil_follow(_41, _42, anvil_shows[5])
							_41.Size = UDim2.new(1, 0, 0, 22)
							_41.BackgroundTransparency = 1
							_41.TextColor3 = LIGHT
							_41.TextScaled = true
							_41.TextXAlignment = Enum.TextXAlignment.Left
							_41.Parent = frame___
							anvil_made(_40, _41)
						end
					end

					for _, row: {any} in board do
						anvil_row(row, _39)
					end
				end

				anvil_rows(frame___, _38, true, "flat", { logs = true }, anvil_shows[2])
			end

			frame___.Parent = screengui
			local textlabel = Instance.new("TextLabel")

			local function _43()
				textlabel.Text = note
			end

			anvil_follow(textlabel, _43, anvil_shows[3])

			local function _44()
				textlabel.Visible = note ~= ""
			end

			anvil_follow(textlabel, _44, anvil_shows[3])
			textlabel.AnchorPoint = Vector2.new(0.5, 0)
			textlabel.Position = UDim2.new(0.5, 0, 0, 96)
			textlabel.Size = UDim2.new(0, 260, 0, 30)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.3
			textlabel.TextColor3 = GOLD
			textlabel.TextScaled = true

			do
				do
					local _45 = Instance.new("UICorner")
					_45.CornerRadius = UDim.new(0, 8)
					_45.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
		end

		screengui.Parent = gui
	end

	_15()
end

return {
	["assets"] = {},
	["rules"] = {
		hits_for = hits_for,
	},
	["forest"] = {},
	["round"] = {},
}
