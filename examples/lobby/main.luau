--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_pending = setmetatable({}, { __mode = "k" })

local function rivet_defer(f: () -> ()): () -> ()
	local co = coroutine.running()
	local list = rivet_pending[co]

	if list == nil then
		rivet_pending[co] = { f }
	else
		table.insert(list, f)
	end

	return f
end

local function rivet_done(f: () -> ())
	local list = rivet_pending[coroutine.running()]

	while true do
		local g = table.remove(list)
		g()

		if g == f then
			return
		end
	end
end

local rivet_thread, rivet_unwind

do
	local map, files, shift = "1 0 1559 106 1566 0 1568 15 1569 16 1571 18 1572 19 1573 20 1574 21 1577 24 1580 27 1581 28 1582 29 1586 34 1587 35 1588 36 1589 37 1592 38 1595 41 1598 43 1599 41 1601 52 1602 53 1603 54 1606 53 1608 58 1609 59 1610 58 1612 68 1613 69 1615 78 1617 79 1618 80 1619 81 1620 82 1621 83 1622 84 1623 85 1624 78 1626 88 1628 89 1629 90 1630 91 1631 92 1632 88 1634 103 1637 106 1647 107 1660 113 1661 114 1667 115 1671 118 1672 119 1678 120 1681 124 1682 125 1688 126 1689 125 1691 129 1692 130 1698 131 1701 135 1702 138 1706 139 1708 140 1710 141 1717 138 1721 148 1722 149 1723 150 1724 151 1725 152 1726 153 1727 154 1728 155 1729 158 1731 160 1732 161 1742 162 1748 163 1749 164 1751 166 1752 167 1753 168 1757 172 1758 168 1760 177 1761 178 1763 180 1764 181 1767 184 1769 186 1770 187 1771 188 1772 189 1773 190 1777 194 1780 195 1784 198 1786 200 1787 201 1805 206 1806 207 1807 208 1808 209 1809 210 1810 211 1811 212 1812 213 1813 214 1814 217 1815 218 1816 219 1818 221 1819 222 1820 223 1821 224 1822 225 1824 227 1825 228 1826 229 1829 232 1835 233 1836 234 1837 235 1839 237 1840 238 1841 239 1842 240 1847 245 1848 246 1849 247 1851 249 1852 250 1854 251 1856 252 1873 254 1876 255 1880 259 1881 260 1882 261 1883 262 1885 264 1890 266 1893 267 1894 268 1896 270 1898 272 1899 273 1902 276 1904 266 1906 279 1907 280 1913 285 1914 286 1920 288 1921 289 1924 292 1925 293 1926 294 1927 293 1929 298 1930 299 1931 300 1933 301 1934 302 1935 303 1938 305 1939 306 1942 309 1943 310 1948 357 1949 358 1950 359 1951 360 1955 0", {"rivet/note.rivet", 0, "rivet/round.rivet", 14, "rivet/time.rivet", 31, "main.rivet", 60}, debug.info(1, "l") - 43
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

	-- What a thread left to clean up when it stopped or `until` ended it:
	-- each `defer` it reached, last first. Their stops, as text, or nil.
	function rivet_unwind(thread: thread): string?
		local list = rivet_pending[thread]

		if list == nil then
			return nil
		end

		rivet_pending[thread] = nil
		local failed

		for i = #list, 1, -1 do
			local ok, message = xpcall(list[i], trace)

			if not ok then
				failed = if failed then `{failed}\n{message}` else message
			end
		end

		return failed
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
				local failed = rivet_unwind(coroutine.running())

				if failed then
					text ..= `\nthen, cleaning up: {failed}`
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

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local rivet_started = 0

local function rivet_end(thread: thread)
	local status = coroutine.status(thread)

	if status == "suspended" then
		task.cancel(thread)
		local failed = rivet_unwind(thread)

		if failed then
			task.spawn(error, `{failed}\n  in a \`defer\`, run as \`until\` ended its thread`, 0)
		end
	elseif status ~= "dead" then
		task.defer(rivet_end, thread)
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

			local ending = {}

			for thread, n in bag.threads do
				table.insert(ending, { n, thread })
			end

			table.sort(ending, function(a, b)
				return a[1] > b[1]
			end)

			for _, t in ending do
				rivet_end(t[2])
			end
		end)
	end

	if type(item) == "thread" then
		rivet_started += 1
		bag.threads[item] = rivet_started
	else
		table.insert(bag.connections, item)
	end

	return item
end

local rivet_tied = 0
local rivet_lives = {}
rivet_lives.__index = rivet_lives

local function rivet_untie(item: any)
	if type(item) == "thread" then
		rivet_end(item)
	elseif type(item) == "function" then
		task.spawn(item)
	else
		item:Disconnect()
	end
end

local function rivet_tie<T>(item: T, life: any): T
	if not life.live then
		rivet_untie(item)

		if type(item) == "thread" then
			return coroutine.create(function() end) :: any
		end

		return item
	end

	rivet_tied += 1

	if type(item) == "thread" then
		life.threads[item] = rivet_tied
	else
		life.items[item] = rivet_tied
	end

	return item
end

local function rivet_life_end(life: any)
	if not life.live then
		return
	end

	life.live = false

	if life.watch ~= nil then
		life.watch:Disconnect()
	end

	if life.within ~= nil then
		life.within.items[life] = nil
	end

	local ending = {}

	for item, n in life.items do
		table.insert(ending, { n, item })
	end

	for thread, n in life.threads do
		table.insert(ending, { n, thread })
	end

	table.sort(ending, function(a, b)
		return a[1] > b[1]
	end)

	for _, e in ending do
		rivet_untie(e[2])
	end
end

rivet_lives.Disconnect = rivet_life_end

function rivet_lives.Connect(life: any, f: () -> ()): any
	rivet_tie(f, life)

	return {
		Disconnect = function()
			life.items[f] = nil
		end,
	}
end

local function rivet_life(within: any?): any
	local life = setmetatable({ live = true, items = {}, threads = setmetatable({}, { __mode = "k" }) }, rivet_lives)

	if getmetatable(within) == rivet_lives then
		life.within = within
		rivet_tie(life, within)
	elseif within ~= nil then
		life.watch = within.Destroying:Connect(function()
			rivet_life_end(life)
		end)
	end

	return life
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

local rivet_shows = {
	false,
	false,
	rivet_set(), -- Record.wins
}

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
local Stage_Joining = table.freeze({"Joining"})
local Stage_Waiting = table.freeze({"Waiting"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_knocked = Instance.new("RemoteEvent")
remote_knocked.Name = "knocked"
remote_knocked.Parent = rivet_remotes
local remote_synced_stage = Instance.new("RemoteEvent")
remote_synced_stage.Name = "synced_stage"
remote_synced_stage.Parent = rivet_remotes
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

	function rivet_pack.synced_stage(a1)
		local at = 0
		local c1 = a1[1]
		buffer.writeu8(out, at, if c1 == "Joining" then 0 elseif c1 == "Waiting" then 1 elseif c1 == "Break" then 2 else 3)
		at += 1

		if c1 == "Break" then
			buffer.writef64(out, at, a1[2])
			at += 8
		elseif c1 == "Match" then
			at = int(at, a1[2])
			buffer.writef64(out, at, a1[3])
			at += 8
		end

		return taken(at)
	end
end

-- How a data store keeps each kind of value: JSON, so a Vector3 is three
-- numbers and an enum's case is its name. A value that does not fit its
-- shape gives false.
local function rivet_decode(shape: any, raw: any): (boolean, any)
	if type(shape) == "string" then
		if shape == "int" then
			return type(raw) == "number" and raw // 1 == raw and raw * 0 == 0, raw
		elseif shape == "number" then
			return type(raw) == "number" and raw * 0 == 0, raw
		elseif shape == "string" then
			return type(raw) == "string" and utf8.len(raw) ~= nil, raw
		elseif shape == "bool" then
			return type(raw) == "boolean", raw
		end

		local count = if shape == "CFrame" then 12 else 3

		if type(raw) ~= "table" or #raw ~= count then
			return false, nil
		end

		for i = 1, count do
			local n = raw[i]

			if type(n) ~= "number" or n * 0 ~= 0 then
				return false, nil
			end
		end

		if shape == "Vector3" then
			return true, Vector3.new(raw[1], raw[2], raw[3])
		elseif shape == "Color3" then
			return true, Color3.new(raw[1], raw[2], raw[3])
		end

		return true, CFrame.new(table.unpack(raw))
	end

	if shape.cases then
		-- A case is kept by its name, and is its place from 0 in Luau.
		local at = if type(raw) == "string" then table.find(shape.cases, raw) else nil
		return at ~= nil, if at then at - 1 else nil
	elseif shape.maybe then
		if raw == nil then
			return true, nil
		end

		return rivet_decode(shape.maybe, raw)
	elseif type(raw) ~= "table" then
		return false, nil
	elseif shape.list then
		-- An item that does not fit is left out.
		local out = {}

		for _, item in ipairs(raw) do
			local fits, value = rivet_decode(shape.list, item)

			if fits and value ~= nil then
				table.insert(out, value)
			end
		end

		return true, out
	elseif shape.map then
		local out = {}

		for k, item in raw do
			local key_fits, key = rivet_decode(shape.key, if shape.key == "int" then tonumber(k) else k)
			local fits, value = rivet_decode(shape.map, item)

			if key_fits and fits and value ~= nil then
				out[key] = value
			end
		end

		return true, out
	end

	-- A struct: a field that does not fit takes its default, and a struct
	-- missing a field with none does not fit.
	local out = {}

	for _, field in shape.fields do
		local v = raw[field[1]]

		if v == nil and field[4] ~= nil then
			v = raw[field[4]]
		end

		local fits, value = rivet_decode(field[2], v)

		if fits then
			out[field[1]] = value
		elseif field[3] ~= nil then
			out[field[1]] = field[3]()
		else
			return false, nil
		end
	end

	return true, out
end

-- The JSON a data store keeps for a value. A number that is NaN or infinite,
-- or a string that is not UTF-8, gives false: the save leaves it out.
local function rivet_encode(shape: any, v: any): (boolean, any)
	if type(shape) == "string" then
		if shape == "int" or shape == "number" then
			return v * 0 == 0, v
		elseif shape == "string" then
			return utf8.len(v) ~= nil, v
		elseif shape == "bool" then
			return true, v
		end

		local out = if shape == "Vector3" then { v.X, v.Y, v.Z }
			elseif shape == "Color3" then { v.R, v.G, v.B }
			else { v:GetComponents() }

		for _, n in out do
			if n * 0 ~= 0 then
				return false, nil
			end
		end

		return true, out
	end

	if shape.cases then
		return true, shape.cases[v + 1]
	elseif shape.maybe then
		if v == nil then
			return true, nil
		end

		return rivet_encode(shape.maybe, v)
	elseif shape.list then
		local out = {}

		for _, item in v do
			local fits, value = rivet_encode(shape.list, item)

			if not fits then
				return false, nil
			end

			table.insert(out, value)
		end

		return true, out
	elseif shape.map then
		local out = {}

		for k, item in v do
			local fits, value = rivet_encode(shape.map, item)

			if not fits or (shape.key == "string" and utf8.len(k) == nil) then
				return false, nil
			end

			out[if type(shape.key) == "table" then shape.key.cases[k + 1] else tostring(k)] = value
		end

		return true, out
	end

	local out = {}

	for _, field in shape.fields do
		local fits, value = rivet_encode(field[2], v[field[1]])

		if not fits then
			return false, nil
		end

		out[field[1]] = value
	end

	return true, out
end

local function rivet_saved(name: string, fresh: () -> any, fields: { any }, mirror: any, touched: (() -> ())?)
	local handlers = {}

	return {
		name = name,
		fresh = fresh,
		fields = fields,
		mirror = mirror,
		touched = touched,
		changed = {},
		sent = setmetatable({}, { __mode = "k" }),
		changed_all = false,
		saves = {},
		sessions = {},
		handlers = handlers,
		loaded = {
			Connect = function(_, f)
				table.insert(handlers, f)

				return {
					Disconnect = function()
						local i = table.find(handlers, f)

						if i ~= nil then
							table.remove(handlers, i)
						end
					end,
				}
			end,
		},
	}
end

local function rivet_saved_start(kinds: { any }, products: { [number]: { any } }?, play: any?)
	local Players = game:GetService("Players")
	local DataStoreService = game:GetService("DataStoreService")
	local HttpService = game:GetService("HttpService")

	-- A join waits this long for another server to let go of a player's
	-- save, then takes it; a lock no save has touched for STALE is taken at
	-- once. Each save is written every EVERY seconds, which keeps its lock.
	local WAIT, STALE, EVERY = 30, 180, 60

	-- Codes that no retry can mend: a bad request, Studio without API access,
	-- a server shutting down, bad metadata.
	local final = {
		[101] = true, [102] = true, [103] = true, [104] = true, [105] = true, [106] = true,
		[107] = true, [401] = true, [402] = true, [403] = true, [509] = true, [511] = true,
		[512] = true, [513] = true,
	}

	-- Four tries, about 1, 2 and 4 seconds apart, each with up to a second
	-- more at random so servers don't retry together.
	-- In a test, `crash(after_writes: n)` stops this server just after its
	-- next n writes: each thread that asked for a request before then never
	-- hears back, nothing more is written, and the locks stay. Players who
	-- join again come to what is in effect a new server.
	local crash = { epoch = 0, writes = nil, sessions = setmetatable({}, { __mode = "k" }) }

	local function hang()
		while true do
			task.wait(3600)
		end
	end

	local function attempt(f, at: number)
		if at ~= crash.epoch then
			hang()
		end

		local err

		for try = 1, 4 do
			local ok, result = pcall(f)

			if at ~= crash.epoch then
				hang()
			end

			if ok then
				return true, result
			end

			err = result
			local text = tostring(err)
			local code = tonumber(string.match(text, "^(%d%d%d):"))

			if (code ~= nil and final[code]) or string.find(text, "403", 1, true) or string.find(text, "publish", 1, true) then
				break
			end

			if try < 4 then
				task.wait(2 ^ (try - 1) + math.random())
			end
		end

		return false, err
	end

	-- A struct a client reads as `.mine` has a RemoteEvent, by its name.
	local folder = nil

	for _, saved in kinds do
		if saved.mirror then
			if folder == nil then
				folder = Instance.new("Folder")
				folder.Name = "RivetSaved"
			end

			local remote = Instance.new("RemoteEvent")
			remote.Name = saved.name
			remote.Parent = folder
			saved.remote = remote
		end
	end

	if folder ~= nil then
		folder.Parent = game:GetService("ReplicatedStorage")
	end

	local stores = {}

	local function store(saved)
		local s = stores[saved]

		if s == nil then
			if game.PlaceId == 0 then
				error("this place is not published, so it has no data stores", 0)
			end

			s = DataStoreService:GetDataStore(saved.name)
			stores[saved] = s
		end

		return s
	end

	local trades = nil

	local function trade_store()
		if trades == nil then
			trades = DataStoreService:GetDataStore("RivetTrades")
		end

		return trades
	end

	local function wrote(_: number) end

	-- One write, with the lock checked inside the same UpdateAsync: if
	-- another server has taken the save, nothing is written and this server
	-- stops saving it. Keys the struct doesn't know are kept, so an older
	-- server never erases what a newer one added.
	local function write(saved, player, session)
		local record = session.record
		local last = session.final
		local lost, left_out = false, 0

		local ok, err = attempt(function()
			store(saved):UpdateAsync("player_" .. player.UserId, function(data, info)
				local meta = if info then info:GetMetadata() else {}

				if meta.rivet_lock ~= session.lock then
					lost = true
					return nil
				end

				lost, left_out = false, 0
				local out = if type(data) == "table" then data else {}

				-- A trade not yet marked in RivetTrades is written as if it
				-- hadn't happened; once marked, with what it changed as it
				-- was before, which a load reads unless the trade is done.
				local trade = session.trade
				local hide = trade ~= nil and not trade.marked

				for _, field in saved.fields do
					local v = record[field[1]]

					if hide and trade.changed[field[1]] then
						out[field[1]] = trade.before[field[1]]
					elseif v == nil then
						out[field[1]] = nil
					else
						local fits, value = rivet_encode(field[2], v)

						if fits then
							out[field[1]] = value
						else
							left_out += 1
						end
					end

					if field[4] ~= nil then
						out[field[4]] = nil
					end
				end

				-- The purchases given, newest last, so none is given twice.
				out.rivet_receipts = if #session.bought > 0 then table.clone(session.bought) else nil

				out.rivet_trade = if trade ~= nil and trade.marked
					then { id = trade.id, before = trade.before, cleared = trade.cleared }
					else nil

				if last then
					meta.rivet_lock = nil
				end

				return out, { player.UserId }, meta
			end)
		end, session.epoch)

		if ok and not lost then
			wrote(session.epoch)
		end

		session.ok = ok and not lost

		if lost then
			session.live = false
			warn(`{saved.name} for {player.Name} was taken by another server, so this one stops saving it`)
		elseif not ok then
			warn(`{saved.name} for {player.Name} was not saved: {err}`)
		else
			if last then
				session.live = false
			end

			if left_out > 0 then
				warn(`{saved.name} for {player.Name}: a value was NaN, infinite or not UTF-8, so its field keeps what was saved before`)
			end
		end
	end

	-- Saves of one player's record run one at a time, in order; a save asked
	-- for while one runs is one more write after it, of the latest record.
	local busy = 0

	local function save(saved, player, session, last)
		if not session.live then
			return
		end

		if last then
			-- A trade under way ends first, so the last save holds its end.
			while session.trade ~= nil and session.live do
				task.wait()
			end

			if not session.live then
				return
			end

			session.final = true
		end

		if session.busy then
			session.again = true
			return
		end

		session.busy = true
		busy += 1

		repeat
			session.again = false
			write(saved, player, session)
		until not session.again or not session.live

		session.busy = false
		busy -= 1
	end

	-- A save written now, after any already running, with what the record
	-- holds now: whether it was written.
	local function save_now(saved, player, session)
		session.ok = false
		save(saved, player, session, false)

		while session.busy do
			task.wait()
		end

		return session.ok and session.live
	end

	local function load(saved, player)
		local key = "player_" .. player.UserId
		local lock = HttpService:GenerateGUID(false)
		local started = os.clock()
		local at = crash.epoch
		local ok, err, blocked, taken, raw

		while true do
			ok, err = attempt(function()
				store(saved):UpdateAsync(key, function(data, info)
					local meta = if info then info:GetMetadata() else {}
					local held = meta.rivet_lock
					blocked, taken = false, false

					if held ~= nil and held ~= lock then
						if DateTime.now().UnixTimestampMillis - info.UpdatedTime < STALE * 1000
							and os.clock() - started < WAIT

						then
							blocked = true
							return nil
						end

						taken = true
					end

					raw = data
					meta.rivet_lock = lock
					return (if data == nil then {} else data), { player.UserId }, meta
				end)
			end, at)

			if ok and not blocked then
				wrote(at)
			end

			if not ok or not blocked or player.Parent == nil then
				break
			end

			task.wait(3)
		end

		ok = ok and not blocked

		-- A save that holds a trade: done, or still pending and undone now,
		-- so the server that started it can't finish it after this one read.
		local held = if ok and type(raw) == "table" then raw.rivet_trade else nil

		if type(held) == "table" and type(held.id) == "string" then
			local status, changed = nil, false

			ok, err = attempt(function()
				trade_store():UpdateAsync(held.id, function(old)
					status, changed = old, false

					if old == "pending" then
						status, changed = "undone", true
						return "undone"
					end

					return nil
				end)
			end, at)

			if ok and changed then
				wrote(at)
			end

			if ok and status == "undone" then
				if type(held.before) == "table" then
					for name, v in held.before do
						raw[name] = v
					end
				end

				if type(held.cleared) == "table" then
					for _, name in held.cleared do
						raw[name] = nil
					end
				end
			end
		end

		if ok and taken then
			warn(`{saved.name} for {player.Name} was still open on another server, and is taken over`)
		end

		local record = saved.fresh()

		local session = {
			lock = lock, record = record, live = ok, busy = false, again = false, final = false,
			ok = false, receipts = {}, bought = {}, trade = nil, epoch = at,
		}

		crash.sessions[session] = true

		if ok then
			if type(raw) == "table" and type(raw.rivet_receipts) == "table" then
				for _, id in raw.rivet_receipts do
					if type(id) == "string" and not session.receipts[id] then
						session.receipts[id] = true
						table.insert(session.bought, id)
					end
				end
			end

			if type(raw) == "table" then
				for _, field in saved.fields do
					local v = raw[field[1]]

					if v == nil and field[4] ~= nil then
						v = raw[field[4]]
					end

					if v ~= nil then
						local fits, value = rivet_decode(field[2], v)

						if fits then
							record[field[1]] = value
						end
					end
				end
			end
		elseif player.Parent ~= nil then
			warn(`{saved.name} for {player.Name} did not load, so it starts fresh and is not saved: {err}`)
		end

		if player.Parent == nil then
			-- Left while it loaded: let go of the lock.
			save(saved, player, session, true)
			return
		end

		saved.saves[player] = record
		saved.sessions[player] = session

		if saved.mirror then
			saved.mirror(saved, record)
		end

		for _, f in saved.handlers do
			task.spawn(f, player, record)
		end

		-- Each player's first save comes at a random time in the period, so
		-- servers that start together don't all write together.
		task.wait(math.random() * EVERY)

		while session.live and not session.final do
			save(saved, player, session, false)
			task.wait(EVERY)
		end
	end

	local function join(player)
		for _, saved in kinds do
			task.spawn(load, saved, player)
		end
	end

	Players.PlayerAdded:Connect(join)

	-- A purchase of a product: given once, in the player's save, which is
	-- written before Roblox hears it was given. If anything fails, Roblox
	-- is told it is not given yet, and asks again later, on this server or
	-- the next one the player joins.
	if products ~= nil then
		local NOT_YET = Enum.ProductPurchaseDecision.NotProcessedYet

		game:GetService("MarketplaceService").ProcessReceipt = function(info)
			local product = products[info.ProductId]

			if product == nil then
				warn(`a purchase of product {info.ProductId}, which this game doesn't sell, waits`)
				return NOT_YET
			end

			local saved, give = product[1], product[3]
			local player = Players:GetPlayerByUserId(info.PlayerId)

			-- Bought outside the game, it comes as they join: wait for their save.
			local started = os.clock()

			while player ~= nil and player.Parent ~= nil and saved.sessions[player] == nil and os.clock() - started < 60 do
				task.wait(0.5)
			end

			local session = if player ~= nil then saved.sessions[player] else nil

			if session == nil or not session.live then
				return NOT_YET
			end

			local id = tostring(info.PurchaseId)

			if not session.receipts[id] then
				local given, err = pcall(give, player, saved.saves[player])

				if not given then
					task.spawn(error, err, 0)
					return NOT_YET
				end

				session.receipts[id] = true
				table.insert(session.bought, id)

				if #session.bought > 100 then
					session.receipts[table.remove(session.bought, 1)] = nil
				end
			end

			if save_now(saved, player, session) then
				return Enum.ProductPurchaseDecision.PurchaseGranted
			end

			return NOT_YET
		end
	end

	for _, player in Players:GetPlayers() do
		join(player)
	end

	Players.PlayerRemoving:Connect(function(player)
		for _, saved in kinds do
			local session = saved.sessions[player]
			saved.saves[player] = nil
			saved.sessions[player] = nil

			if session ~= nil then
				task.spawn(save, saved, player, session, true)
			end
		end
	end)

	-- Roblox says this server will restart, for an update or for its own
	-- maintenance, usually some minutes ahead: every save is written at
	-- once, and keeps its lock, since the players are still here.
	game.ServerRestartScheduled:Connect(function()
		for _, saved in kinds do
			for player, session in saved.sessions do
				task.spawn(save, saved, player, session, false)
			end
		end
	end)

	game:BindToClose(function()
		for _, saved in kinds do
			for player, session in saved.sessions do
				task.spawn(save, saved, player, session, true)
			end
		end

		local started = os.clock()

		while busy > 0 and os.clock() - started < 25 do
			task.wait(0.1)
		end
	end)
end

local Record = rivet_saved("Record", function()
	return {wins = 0, played = 0}
end, {
	{"wins", "int", nil},
	{"played", "int", nil},
}, false)

local tile_at, standing

@native local function count_down(seconds: number, shown)
	local left: number = seconds

	while left > 0 do
		shown(left)
		task.wait(1)
		left -= 1
	end

	shown(0)
end

@native local function wait_for_players(count: number)
	while #Players:GetPlayers() < count do
		task.wait(1)
	end
end

local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _1 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _1 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _1
		return string.format(`%s.%0{places}d`, clock(ticks // scale, 0), ticks % scale)
	end

	local _2 = math.floor(math.max(seconds, 0) + 1e-6)
	if _2 * 0 ~= 0 then rivet_whole("math.floor") end
	local whole: number = _2
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _3 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _3 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_3 / scale, places)
end

local function clock_since(start: number, places: number)
	return clock(workspace:GetServerTimeNow() - start, places)
end

local LOBBY: vector = Vector3.new(0, 3, 0)
local ARENA: vector = Vector3.new(0, 80, 160)

do
	local _4 = Instance.new("Part")
	_4.Name = "Lobby"
	_4.Size = Vector3.new(70, 2, 70)
	_4.CFrame = CFrame.new(Vector3.new(0, -1, 0))
	_4.Color = Color3.fromRGB(110, 160, 110)
	_4.Material = Enum.Material.Grass
	_4.Anchored = true
	_4.Parent = workspace
end

do
	local _5 = Instance.new("SpawnLocation")
	_5.Size = Vector3.new(10, 1, 10)
	_5.CFrame = CFrame.new(Vector3.new(0, 0.5, 0))
	_5.Anchored = true
	_5.Parent = workspace
end

local stage: {any} = Stage_Joining
rivet_syncs[1] = rivet_sync(function() return stage end, function(v) remote_synced_stage:FireAllClients(rivet_pack.synced_stage(v)) end, function(p, v) remote_synced_stage:FireClient(p, rivet_pack.synced_stage(v)) end)

Record.loaded:Connect(rivet_thread("`on` at main.rivet:46", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _6 = Instance.new("Folder")
		_6.Name = "leaderstats"
		_6.Parent = rivet_player
		rivet_board = _6
	end

	do
		local _7 = Instance.new("IntValue")
		_7.Name = "Wins"

		local function _8()
			_7.Value = rivet_it.wins
		end

		rivet_follow(_7, _8, rivet_shows[3])
		_7.Parent = rivet_board
	end
end, true))

@native local function add_win(player)
	local record: {any} = Record.saves[player]

	if record == nil then
		return
	end

	record.wins += 1
	rivet_show(rivet_shows[3])
end

@native local function add_played(player)
	local record: {any} = Record.saves[player]

	if record == nil then
		return
	end

	record.played += 1
end

@native local function root_of(player)
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return nil
	end

	return if rivet_child_sure(body, "Humanoid").Health > 0 then rivet_child_sure(body, "HumanoidRootPart") else nil
end

@native local function send(player, to: vector)
	local character = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if character == nil then
		return
	end

	character:PivotTo(CFrame.new(to))
end

local function build_arena()
	local folder = Instance.new("Folder")
	folder.Name = "Arena"

	do
		do
			for x = 1, 9 do
				do
					for z = 1, 9 do
						tile_at(x - 5, z - 5).Parent = folder
					end
				end
			end
		end
	end

	folder.Parent = workspace
	return folder
end

function tile_at(x: number, z: number)
	local tile = Instance.new("Part")
	tile.Name = "Tile"
	tile.Size = Vector3.new(7.7, 1, 7.7)
	tile.CFrame = CFrame.new(ARENA + Vector3.new(x * 8, 0, z * 8))
	tile.Color = if (x + z) % 2 == 0 then Color3.fromRGB(235, 235, 245) else Color3.fromRGB(150, 160, 200)
	tile.Material = Enum.Material.SmoothPlastic
	tile.Anchored = true
	local untouched = rivet_life(tile)

	rivet_tie(tile.Touched:Connect(rivet_thread("`on` at main.rivet:100", function(hit)
		local character = hit.Parent

		if character ~= nil and not character:IsA("Model") then
			character = nil
		end

		if character == nil then
			return
		end

		local _9 = Players:GetPlayerFromCharacter(character)

		if _9 == nil then
			return
		end

		rivet_life_end(untouched)
		tile.Color = Color3.fromRGB(230, 70, 60)

		rivet_until(task.delay(0.5, rivet_thread("`after` at main.rivet:106", function()
			tile.Anchored = false
			tile.CanCollide = false
		end, true)), tile)
	end, true)), untouched)

	return tile
end

@native local function play(players: {any})
	local arena = build_arena()

	local _10 = rivet_defer(function()
		arena:Destroy()
	end)

	local alive: {any} = {}

	for _, player in players do
		if root_of(player) ~= nil then
			send(player, ARENA + Vector3.new(math.random(-3, 3) * 8, 4, math.random(-3, 3) * 8))
			table.insert(alive, player)
			add_played(player)
		end
	end

	local alive_len: number = #alive

	if alive_len < 1 then
		rivet_done(_10)
		return
	end

	local alone: boolean = alive_len == 1

	rivet_until(Players.PlayerRemoving:Connect(rivet_thread("`on` at main.rivet:140", @native function(player)
		do
			local _11 = 0

			for _12 = 1, #alive do
				local p = alive[_12]

				if p ~= player then
					_11 += 1
					alive[_11] = p
				end
			end

			for _12 = #alive, _11 + 1, -1 do
				alive[_12] = nil
			end
		end
	end, true)), arena)

	local sweeper = Instance.new("Part")
	sweeper.Name = "Sweeper"
	sweeper.Size = Vector3.new(36, 2, 2)
	sweeper.CFrame = CFrame.new(ARENA + Vector3.new(0, 2.5, 0))
	sweeper.Color = Color3.fromRGB(250, 170, 40)
	sweeper.Material = Enum.Material.Neon
	sweeper.Anchored = true
	sweeper.CanCollide = false
	sweeper.Parent = arena
	local angle: number = 0
	local speed: number = 0.5
	local hit_at: {any} = {}

	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at main.rivet:161", @native function(dt: number)
		speed += dt * 0.02
		angle += speed * dt
		sweeper.CFrame = CFrame.new(ARENA + Vector3.new(0, 2.5, 0)) * CFrame.Angles(0, angle, 0)
		local now: number = os.clock()

		for _, player in alive do
			if now < (hit_at[player] or 0) then
				continue
			end

			local root = root_of(player)

			if root == nil then
				continue
			end

			local offset: vector = root.Position - sweeper.Position
			local along: number = vector.dot(offset, sweeper.CFrame.RightVector)
			local across: number = vector.dot(offset, sweeper.CFrame.LookVector)

			if math.abs(along) < 18 and math.abs(offset.Y) < 4 and math.abs(across) < 2.5 then
				hit_at[player] = now + 1
				local side: number = if across > 0 then 1 else -1
				remote_knocked:FireClient(player, sweeper.CFrame.LookVector * side * 70 + Vector3.new(0, 35, 0))
			end
		end
	end, true)), arena)

	remote_tell:FireAllClients("Go! Don't fall")
	local start: number = workspace:GetServerTimeNow()
	local ends: number = start + 90

	while workspace:GetServerTimeNow() < ends do
		stage = {"Match", #alive, ends}
		rivet_synced(1)
		task.wait(0.25)

		do
			local _13 = 0

			for _14 = 1, #alive do
				local player = alive[_14]

				if standing(player) then
					_13 += 1
					alive[_13] = player
				end
			end

			for _14 = #alive, _13 + 1, -1 do
				alive[_14] = nil
			end
		end

		local alive_len_: number = #alive

		if alive_len_ == 0 or not alone and alive_len_ == 1 then
			break
		end
	end

	if alone then
		if #alive == 1 then
			remote_tell:FireAllClients("You lasted the whole match!")
			add_win(alive[1] or rivet_past_end(alive, 1))
		else
			local _15 = math.floor(workspace:GetServerTimeNow() - start)
			if _15 * 0 ~= 0 then rivet_whole("math.floor") end
			remote_tell:FireAllClients(`You lasted {_15} s`)
		end
	else
		local alive_len__: number = #alive

		if alive_len__ == 1 then
			remote_tell:FireAllClients(`{alive[1].Name} wins!`)
			add_win(alive[1] or rivet_past_end(alive, 1))
		elseif alive_len__ > 1 then
			remote_tell:FireAllClients(`Time! {alive_len__} players share the win`)

			for _, player in alive do
				add_win(player)
			end
		else
			remote_tell:FireAllClients("Nobody is left standing")
		end
	end

	for _, player in alive do
		send(player, LOBBY)
	end

	rivet_done(_10)
end

@native function standing(player)
	local root = root_of(player)

	if root == nil then
		return false
	end

	if root.Position.Y >= 50 then
		return true
	end

	remote_tell:FireAllClients(`{player.Name} fell`)
	send(player, LOBBY)
	return false
end

@native local function wait_in_lobby()
	while true do
		stage = Stage_Waiting
		rivet_synced(1)
		wait_for_players(1)
		local ends: number = workspace:GetServerTimeNow() + 15
		stage = {"Break", ends}
		rivet_synced(1)

		while workspace:GetServerTimeNow() < ends and #Players:GetPlayers() >= 1 do
			task.wait(1)
		end

		if #Players:GetPlayers() >= 1 then
			return
		end
	end
end

task.spawn(rivet_thread("`spawn` at main.rivet:297", @native function()
	while true do
		wait_in_lobby()
		play(Players:GetPlayers())
	end
end))

rivet_saved_start({Record})
return nil
