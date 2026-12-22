--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 1992 95 2000 30 2001 37 2004 38 2005 37 2007 39 2008 37 2010 40 2011 37 2012 30 2014 127 2015 128 2016 129 2017 130 2018 131 2019 132 2021 134 2022 135 2024 136 2025 137 2027 139 2028 140 2029 141 2035 134 2036 558 2047 559 2058 560 2069 702 2070 703 2071 702 2073 712 2074 713 2075 714 2076 715 2079 716 2082 719 2085 716 2087 724 2088 725 2089 726 2092 725 2094 744 2096 746 2097 747 2101 748 2102 747 2104 749 2105 747 2107 751 2108 752 2109 751 2110 746 2112 757 2113 758 2114 757 2116 762 2117 763 2118 762 2120 766 2121 767 2123 768 2129 769 2130 770 2131 771 2132 772 2133 773 2134 767 2135 766 2137 777 2138 778 2149 779 2157 781 2159 782 2160 783 2161 784 2162 785 2163 786 2164 787 2165 788 2166 781 2170 778 2171 781 2173 813 2187 793 2189 794 2190 795 2196 797 2197 798 2198 799 2199 800 2202 803 2205 805 2206 806 2212 811 2217 812 2218 813 2232 814 2233 815 2234 816 2235 817 2236 818 2237 819 2238 820 2239 821 2241 822 2242 823 2248 824 2256 812 2257 827 2259 828 2268 829 2269 830 2270 831 2271 832 2272 833 2273 834 2274 835 2276 836 2277 837 2284 827 2285 840 2286 841 2287 842 2288 843 2289 844 2290 845 2292 846 2293 847 2299 848 2307 849 2313 850 2318 851 2319 852 2322 840 2323 855 2324 856 2325 857 2326 858 2327 859 2328 860 2330 861 2331 862 2337 863 2345 864 2351 865 2353 867 2355 868 2372 855 2373 872 2377 873 2383 874 2388 875 2389 876 2390 877 2391 878 2392 879 2393 880 2394 881 2396 882 2397 883 2404 872 2407 811 2413 0", {"rules.rivet", 0, "champion.rivet", 91, "look.rivet", 116, "rivet/note.rivet", 130, "hill.rivet", 144, "rivet/hits.rivet", 328, "moves.rivet", 389, "rivet/round.rivet", 519, "round.rivet", 538, "rivet/time.rivet", 700, "screen.rivet", 732, "main.rivet", 886}, debug.info(1, "l") - 10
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

local rivet_zone_players = game:GetService("Players")
local rivet_zones = {}
local rivet_zone_beat = nil
local rivet_zone_time = 0
local rivet_zone_last = {}
local rivet_zone_spare = {}

local function rivet_body(player: any): (CFrame?, vector, number, BasePart?)
	local body = player.Character

	if body == nil or player.Presence ~= Enum.PlayerPresence.Connected then
		return nil, vector.zero, 0, nil
	end

	local root = body:FindFirstChild("HumanoidRootPart")
	local humanoid = body:FindFirstChildOfClass("Humanoid")

	if root == nil or not root:IsA("BasePart") or humanoid == nil or humanoid.Health <= 0 then
		return nil, vector.zero, 0, nil
	end

	local size: vector = root.Size
	local legs: number = humanoid.HipHeight

	if legs <= 0 then
		legs = 2
	end

	local down = size.y / 2 + legs + 0.5
	local up = size.y / 2 + 1.5
	local half = vector.create(size.x / 2, (up + down) / 2, size.z / 2)
	return root.CFrame * CFrame.new(0, (up - down) / 2, 0), half, vector.magnitude(half), root
end

local function rivet_overlaps(a: CFrame, ha: vector, b: CFrame, hb: vector): boolean
	local a0, a1, a2 = a.RightVector, a.UpVector, a.LookVector
	local b0, b1, b2 = b.RightVector, b.UpVector, b.LookVector
	local e = 0.00001
	local r00, r01, r02 = vector.dot(a0, b0), vector.dot(a0, b1), vector.dot(a0, b2)
	local r10, r11, r12 = vector.dot(a1, b0), vector.dot(a1, b1), vector.dot(a1, b2)
	local r20, r21, r22 = vector.dot(a2, b0), vector.dot(a2, b1), vector.dot(a2, b2)
	local q00, q01, q02 = math.abs(r00) + e, math.abs(r01) + e, math.abs(r02) + e
	local q10, q11, q12 = math.abs(r10) + e, math.abs(r11) + e, math.abs(r12) + e
	local q20, q21, q22 = math.abs(r20) + e, math.abs(r21) + e, math.abs(r22) + e
	local d = b.Position - a.Position
	local t0, t1, t2 = vector.dot(d, a0), vector.dot(d, a1), vector.dot(d, a2)
	local x0, x1, x2 = ha.x, ha.y, ha.z
	local y0, y1, y2 = hb.x, hb.y, hb.z
	if math.abs(t0) > x0 + y0 * q00 + y1 * q01 + y2 * q02 then return false end
	if math.abs(t1) > x1 + y0 * q10 + y1 * q11 + y2 * q12 then return false end
	if math.abs(t2) > x2 + y0 * q20 + y1 * q21 + y2 * q22 then return false end
	if math.abs(t0 * r00 + t1 * r10 + t2 * r20) > x0 * q00 + x1 * q10 + x2 * q20 + y0 then return false end
	if math.abs(t0 * r01 + t1 * r11 + t2 * r21) > x0 * q01 + x1 * q11 + x2 * q21 + y1 then return false end
	if math.abs(t0 * r02 + t1 * r12 + t2 * r22) > x0 * q02 + x1 * q12 + x2 * q22 + y2 then return false end
	if math.abs(t2 * r10 - t1 * r20) > x1 * q20 + x2 * q10 + y1 * q02 + y2 * q01 then return false end
	if math.abs(t2 * r11 - t1 * r21) > x1 * q21 + x2 * q11 + y0 * q02 + y2 * q00 then return false end
	if math.abs(t2 * r12 - t1 * r22) > x1 * q22 + x2 * q12 + y0 * q01 + y1 * q00 then return false end
	if math.abs(t0 * r20 - t2 * r00) > x0 * q20 + x2 * q00 + y1 * q12 + y2 * q11 then return false end
	if math.abs(t0 * r21 - t2 * r01) > x0 * q21 + x2 * q01 + y0 * q12 + y2 * q10 then return false end
	if math.abs(t0 * r22 - t2 * r02) > x0 * q22 + x2 * q02 + y0 * q11 + y1 * q10 then return false end
	if math.abs(t1 * r00 - t0 * r10) > x0 * q10 + x1 * q00 + y1 * q22 + y2 * q21 then return false end
	if math.abs(t1 * r01 - t0 * r11) > x0 * q11 + x1 * q01 + y0 * q22 + y2 * q20 then return false end
	if math.abs(t1 * r02 - t0 * r12) > x0 * q12 + x1 * q02 + y0 * q21 + y1 * q20 then return false end
	return true
end

local function rivet_sweeps(a: CFrame, ha: vector, b: CFrame, hb: vector, d: vector): boolean
	local a0, a1, a2 = a.RightVector, a.UpVector, a.LookVector
	local b0, b1, b2 = b.RightVector, b.UpVector, b.LookVector
	local e = 0.00001
	local r00, r01, r02 = vector.dot(a0, b0), vector.dot(a0, b1), vector.dot(a0, b2)
	local r10, r11, r12 = vector.dot(a1, b0), vector.dot(a1, b1), vector.dot(a1, b2)
	local r20, r21, r22 = vector.dot(a2, b0), vector.dot(a2, b1), vector.dot(a2, b2)
	local q00, q01, q02 = math.abs(r00) + e, math.abs(r01) + e, math.abs(r02) + e
	local q10, q11, q12 = math.abs(r10) + e, math.abs(r11) + e, math.abs(r12) + e
	local q20, q21, q22 = math.abs(r20) + e, math.abs(r21) + e, math.abs(r22) + e
	local c = b.Position - d / 2 - a.Position
	local t0, t1, t2 = vector.dot(c, a0), vector.dot(c, a1), vector.dot(c, a2)
	local u0, u1, u2 = vector.dot(d, a0) / 2, vector.dot(d, a1) / 2, vector.dot(d, a2) / 2
	local v0, v1, v2 = vector.dot(d, b0) / 2, vector.dot(d, b1) / 2, vector.dot(d, b2) / 2
	local x0, x1, x2 = ha.x, ha.y, ha.z
	local y0, y1, y2 = hb.x, hb.y, hb.z
	if math.abs(t0) > x0 + y0 * q00 + y1 * q01 + y2 * q02 + math.abs(u0) then return false end
	if math.abs(t1) > x1 + y0 * q10 + y1 * q11 + y2 * q12 + math.abs(u1) then return false end
	if math.abs(t2) > x2 + y0 * q20 + y1 * q21 + y2 * q22 + math.abs(u2) then return false end
	if math.abs(t0 * r00 + t1 * r10 + t2 * r20) > x0 * q00 + x1 * q10 + x2 * q20 + y0 + math.abs(v0) then return false end
	if math.abs(t0 * r01 + t1 * r11 + t2 * r21) > x0 * q01 + x1 * q11 + x2 * q21 + y1 + math.abs(v1) then return false end
	if math.abs(t0 * r02 + t1 * r12 + t2 * r22) > x0 * q02 + x1 * q12 + x2 * q22 + y2 + math.abs(v2) then return false end
	if math.abs(t2 * r10 - t1 * r20) > x1 * q20 + x2 * q10 + y1 * q02 + y2 * q01 + math.abs(u2 * r10 - u1 * r20) then return false end
	if math.abs(t2 * r11 - t1 * r21) > x1 * q21 + x2 * q11 + y0 * q02 + y2 * q00 + math.abs(u2 * r11 - u1 * r21) then return false end
	if math.abs(t2 * r12 - t1 * r22) > x1 * q22 + x2 * q12 + y0 * q01 + y1 * q00 + math.abs(u2 * r12 - u1 * r22) then return false end
	if math.abs(t0 * r20 - t2 * r00) > x0 * q20 + x2 * q00 + y1 * q12 + y2 * q11 + math.abs(u0 * r20 - u2 * r00) then return false end
	if math.abs(t0 * r21 - t2 * r01) > x0 * q21 + x2 * q01 + y0 * q12 + y2 * q10 + math.abs(u0 * r21 - u2 * r01) then return false end
	if math.abs(t0 * r22 - t2 * r02) > x0 * q22 + x2 * q02 + y0 * q11 + y1 * q10 + math.abs(u0 * r22 - u2 * r02) then return false end
	if math.abs(t1 * r00 - t0 * r10) > x0 * q10 + x1 * q00 + y1 * q22 + y2 * q21 + math.abs(u1 * r00 - u0 * r10) then return false end
	if math.abs(t1 * r01 - t0 * r11) > x0 * q11 + x1 * q01 + y0 * q22 + y2 * q20 + math.abs(u1 * r01 - u0 * r11) then return false end
	if math.abs(t1 * r02 - t0 * r12) > x0 * q12 + x1 * q02 + y0 * q21 + y1 * q20 + math.abs(u1 * r02 - u0 * r12) then return false end
	local n = (math.abs(u0) + math.abs(u1) + math.abs(u2)) * e
	if math.abs(u1 * t2 - u2 * t1) > x1 * math.abs(u2) + x2 * math.abs(u1) + y0 * math.abs(u1 * r20 - u2 * r10) + y1 * math.abs(u1 * r21 - u2 * r11) + y2 * math.abs(u1 * r22 - u2 * r12) + n then return false end
	if math.abs(u2 * t0 - u0 * t2) > x0 * math.abs(u2) + x2 * math.abs(u0) + y0 * math.abs(u2 * r00 - u0 * r20) + y1 * math.abs(u2 * r01 - u0 * r21) + y2 * math.abs(u2 * r02 - u0 * r22) + n then return false end
	if math.abs(u0 * t1 - u1 * t0) > x0 * math.abs(u1) + x1 * math.abs(u0) + y0 * math.abs(u0 * r10 - u1 * r00) + y1 * math.abs(u0 * r11 - u1 * r01) + y2 * math.abs(u0 * r12 - u1 * r02) + n then return false end
	local w00, w10, w20 = v1 * r02 - v2 * r01, v1 * r12 - v2 * r11, v1 * r22 - v2 * r21
	local w01, w11, w21 = v2 * r00 - v0 * r02, v2 * r10 - v0 * r12, v2 * r20 - v0 * r22
	local w02, w12, w22 = v0 * r01 - v1 * r00, v0 * r11 - v1 * r10, v0 * r21 - v1 * r20
	if math.abs(t0 * w00 + t1 * w10 + t2 * w20) > x0 * math.abs(w00) + x1 * math.abs(w10) + x2 * math.abs(w20) + y1 * math.abs(v2) + y2 * math.abs(v1) + n then return false end
	if math.abs(t0 * w01 + t1 * w11 + t2 * w21) > x0 * math.abs(w01) + x1 * math.abs(w11) + x2 * math.abs(w21) + y0 * math.abs(v2) + y2 * math.abs(v0) + n then return false end
	if math.abs(t0 * w02 + t1 * w12 + t2 * w22) > x0 * math.abs(w02) + x1 * math.abs(w12) + x2 * math.abs(w22) + y0 * math.abs(v1) + y1 * math.abs(v0) + n then return false end
	return true
end

local function rivet_inside(part: BasePart): { Player }
	local out = {}

	if not part:IsDescendantOf(workspace) then
		return out
	end

	local pcf = part.CFrame
	local phalf: vector = part.Size / 2
	local pat, preach = pcf.Position, vector.magnitude(phalf)

	for _, player in rivet_zone_players:GetPlayers() do
		local cf, half, reach = rivet_body(player)

		if cf ~= nil and vector.magnitude(pat - cf.Position) <= reach + preach and rivet_overlaps(pcf, phalf, cf, half) then
			table.insert(out, player)
		end
	end

	return out
end

local function rivet_zone_step(dt: number)
	rivet_zone_time += dt
	local time = rivet_zone_time
	local last = rivet_zone_last
	local seen = rivet_zone_spare
	local bodies = {}

	for _, player in rivet_zone_players:GetPlayers() do
		local cf, half, reach, root = rivet_body(player)

		if cf ~= nil then
			local at = cf.Position
			local was = last[root]
			local moved = nil

			if was == nil then
				was = { at = at, since = time, speed = 0 }
			elseif at ~= was.at then
				local d = at - was.at
				local far = vector.magnitude(d)
				local speed = 0

				if far > math.min(half.x, half.y, half.z) then
					speed = vector.magnitude((root :: BasePart).AssemblyLinearVelocity)

					if far <= math.max(speed, was.speed) * (time - was.since) * 1.5 then
						moved = d
					end
				end

				was.at = at
				was.since = time
				was.speed = speed
			end

			seen[root] = was
			table.insert(bodies, { player, cf, half, reach, moved })
		end
	end

	rivet_zone_last = seen
	rivet_zone_spare = last
	table.clear(last)

	for part, zone in rivet_zones do
		local now = {}
		local crossed = nil

		if part:IsDescendantOf(workspace) then
			local pcf = part.CFrame
			local phalf: vector = part.Size / 2
			local pat, preach = pcf.Position, vector.magnitude(phalf)

			for _, b in bodies do
				local cf, d = b[2], b[5]

				if vector.magnitude(pat - cf.Position) <= b[4] + preach and rivet_overlaps(pcf, phalf, cf, b[3]) then
					now[b[1]] = true
				elseif d ~= nil and vector.magnitude(pat - cf.Position + d / 2) <= b[4] + preach + vector.magnitude(d) / 2 and rivet_sweeps(pcf, phalf, cf, b[3], d) then
					crossed = crossed or {}
					crossed[b[1]] = true
				end
			end
		end

		for _, h in table.clone(zone.heard) do
			if h.live then
				if crossed ~= nil then
					for _, b in bodies do
						local player = b[1]

						if crossed[player] and h.inside[player] == nil and h.live and part.Parent ~= nil then
							local stay = rivet_life(part)
							task.spawn(h.f, player, stay)
							rivet_life_end(stay)
						end
					end
				end

				for player, stay in h.inside do
					if not now[player] then
						h.inside[player] = nil
						rivet_life_end(stay)
					end
				end

				for _, b in bodies do
					local player = b[1]

					if now[player] and h.inside[player] == nil and h.live and part.Parent ~= nil then
						local stay = rivet_life(part)
						h.inside[player] = stay
						task.spawn(h.f, player, stay)
					end
				end
			end
		end
	end
end

local function rivet_zone_drop(part: BasePart, h: any)
	local zone = rivet_zones[part]

	if not h.live then
		return
	end

	h.live = false

	for player, stay in h.inside do
		h.inside[player] = nil
		rivet_life_end(stay)
	end

	if zone ~= nil then
		local i = table.find(zone.heard, h)

		if i ~= nil then
			table.remove(zone.heard, i)
		end

		if #zone.heard == 0 then
			rivet_zones[part] = nil
			zone.gone:Disconnect()

			if next(rivet_zones) == nil and rivet_zone_beat ~= nil then
				rivet_zone_beat:Disconnect()
				rivet_zone_beat = nil
				table.clear(rivet_zone_last)
			end
		end
	end
end

local function rivet_entered(part: BasePart): any
	return {
		Connect = function(_, f)
			local h = { f = f, inside = {}, live = true }
			local zone = rivet_zones[part]

			if zone == nil then
				zone = { heard = {} }

				zone.gone = part.Destroying:Connect(function()
					for _, x in table.clone(zone.heard) do
						rivet_zone_drop(part, x)
					end
				end)

				rivet_zones[part] = zone
			end

			table.insert(zone.heard, h)

			if rivet_zone_beat == nil then
				rivet_zone_beat = game:GetService("RunService").Heartbeat:Connect(rivet_zone_step)
			end

			return {
				Disconnect = function()
					rivet_zone_drop(part, h)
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

-- The sets a value given to a function follows: those of where it is read,
-- then each list its parameters were given, none when a call gave none.
local function rivet_given(own: { RivetSet }, ...: { RivetSet }?): { RivetSet }
	local out = own

	for i = 1, select("#", ...) do
		local sets = select(i, ...)

		if sets ~= nil then
			if out == own then
				out = table.clone(own)
			end

			table.move(sets, 1, #sets, #out + 1, out)
		end
	end

	return out
end

-- A property that reads what a function was given: it follows the sets its
-- call gave, and is set once when the value given follows nothing.
local function rivet_follow_given(instance: Instance, show: () -> (), sets: { RivetSet }?)
	if sets == nil or #sets == 0 then
		show()
	else
		rivet_follow(instance, show, table.unpack(sets))
	end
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

		-- A row is kept while its item is the same, and over `enumerate()`
		-- its place too.
		local function row(item: any, make: (any, any, number?) -> (), place: number?)
			local at = #new + 1
			local r = old[at]

			if r ~= nil and not taken[at] and r.place == place and rivet_same(r.item, item) then
				taken[at] = true
				table.insert(new, r)
				return
			end

			for i, r in old do
				if not taken[i] and r.place == place and rivet_same(r.item, item) then
					taken[i] = true
					table.insert(new, r)
					return
				end
			end

			r = { item = if flat then table.clone(item) else rivet_copy(item, 0), place = place }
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
	rivet_set(), -- summit
	rivet_set(), -- crowned
	rivet_set(), -- Champion.best
	rivet_set(), -- Champion.coins
	rivet_set(), -- Champion.wins
	rivet_set(), -- Row.points
	rivet_set(), -- UserInputService.PreferredInput
	rivet_set(), -- the clock
}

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

local Summit_Empty = table.freeze({"Empty"})
local Round_Waiting = table.freeze({"Waiting"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_synced_round = rivet_remotes:WaitForChild("synced_round")
local remote_synced_board = rivet_remotes:WaitForChild("synced_board")
local remote_synced_summit = rivet_remotes:WaitForChild("synced_summit")
local remote_input_Moves_shove = rivet_remotes:WaitForChild("input Moves.shove")
local remote_input_Moves_sling = rivet_remotes:WaitForChild("input Moves.sling")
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
		local c1 = buffer.readu8(b, at)
		at += 1
		local a1

		if c1 == 0 then
			a1 = Round_Waiting
		elseif c1 == 1 then
			local v2 = buffer.readf64(b, at)
			a1 = {"Playing", v2}
			at += 8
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

			local v7 = buffer.readf64(b, at)
			a1 = {"Over", v3, v7}
			at += 8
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
				v3 = {name = v4, points = v6}
			end

			a1[i2] = v3
		end

		return a1
	end

	function rivet_unpack.synced_summit(b, x)
		local len, at = buffer.len(b), 0
		local c1 = buffer.readu8(b, at)
		at += 1
		local a1

		if c1 == 0 then
			a1 = Summit_Empty
		elseif c1 == 1 then
			local n3
			n3, at = readuint(b, at, len)
			local v2 = buffer.readstring(b, at, n3)
			at += n3
			a1 = {"Held", v2}
		else
			local v4
			v4, at = readint(b, at, len)
			a1 = {"Contested", v4}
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

local input_Moves, input_Moves_actions = rivet_input("Moves", {
	{ "shove", "Bool", { { KeyCode = Enum.KeyCode.F }, { KeyCode = Enum.KeyCode.ButtonX } }, "Shove", "presses", remote_input_Moves_shove },
	{ "sling", "Bool", { { KeyCode = Enum.KeyCode.MouseLeftButton }, { KeyCode = Enum.KeyCode.ButtonR2 } }, "Sling", "presses", remote_input_Moves_sling },
})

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

local function rivet_merge(shape: any, old: any, new: any): any
	if type(shape) ~= "table" or shape.cases then
		return new
	elseif shape.maybe then
		if new == nil then
			return nil
		end

		return rivet_merge(shape.maybe, old, new)
	elseif type(old) ~= "table" or type(new) ~= "table" then
		return new
	elseif shape.list then
		local n = #old

		for i, item in new do
			old[i] = rivet_merge(shape.list, old[i], item)
		end

		for i = #new + 1, n do
			old[i] = nil
		end
	elseif shape.map then
		for k in old do
			if new[k] == nil then
				old[k] = nil
			end
		end

		for k, item in new do
			old[k] = rivet_merge(shape.map, old[k], item)
		end
	else
		for _, field in shape.fields do
			old[field[1]] = rivet_merge(field[2], old[field[1]], new[field[1]])
		end
	end

	return old
end

local function rivet_mine(name: string, fresh: () -> any, fields: { any }, ...: RivetSet)
	local shows = { ... }
	local mine = { record = fresh() }
	local remote = game:GetService("ReplicatedStorage"):WaitForChild("RivetSaved"):WaitForChild(name)

	remote.OnClientEvent:Connect(function(raw)
		if type(raw) ~= "table" then
			return
		end

		local record = mine.record
		local gone = raw["-nil"]

		for _, field in fields do
			local v = raw[field[1]]

			if v == nil and type(gone) == "table" and type(field[2]) == "table" and field[2].maybe
				and table.find(gone, field[1]) then
				record[field[1]] = nil
			elseif v ~= nil then
				local fits, value = rivet_decode(field[2], v)

				if fits then
					record[field[1]] = rivet_merge(field[2], record[field[1]], value)
				end
			end
		end

		rivet_show_sets(nil, nil, table.unpack(shows))
	end)

	return mine
end

local Champion = rivet_mine("Champion", function()
	return {wins = 0, best = 0, coins = 0}
end, {
	{"wins", "int", nil},
	{"best", "int", nil},
	{"coins", "int", nil},
}, rivet_shows[6], rivet_shows[7], rivet_shows[8])

local function Summit_text(self: {any})
	local _1 = self[1]

	if _1 == "Empty" then
		return "Nobody holds the summit"
	elseif _1 == "Held" then
		local name = self[2]
		return name .. " holds the summit"
	else
		local count = self[2]
		return `{count} fight for the summit`
	end
end

local PANEL: Color3 = Color3.fromRGB(28, 26, 34)
local LIGHT: Color3 = Color3.fromRGB(246, 240, 226)
local DIM: Color3 = Color3.fromRGB(160, 154, 146)
local GOLD: Color3 = Color3.fromRGB(255, 206, 84)
local note: string = ""
local notes: number = 0

@native local function tell(text: string)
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
local round: {any} = Round_Waiting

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

local summit: {any} = Summit_Empty

local function synced_summit(value: {any})
	summit = value
	rivet_show(rivet_shows[4])
end

remote_synced_summit.OnClientEvent:Connect(rivet_thread("remote `synced_summit`", function(...)
	synced_summit(rivet_unpack.synced_summit(...))
end, true))

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _2 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _2 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _2
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _3 = math.floor(math.max(seconds, 0) + 1e-6)
	if _3 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_3)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _4 = math.ceil((ends - (rivet_clock or workspace:GetServerTimeNow())) * scale - 1e-6)
	if _4 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_4 / scale, places)
end

local crowned: boolean = false

@native local function round_text()
	local _5 = round
	local _6 = _5[1]

	if _6 == "Waiting" then
		return "Waiting for a climber"
	elseif _6 == "Playing" then
		local ends = _5[2]
		return `Stand alone in the crown: {30} points wins. {clock_to(ends, 0)} left`
	else
		local winner, next = _5[2], _5[3]
		local who: string = if winner ~= nil then winner .. " holds the hill" else "Nobody held the hill"
		return who .. ". Next round in " .. clock_to(next, 0)
	end
end

local function row_text(row: {any})
	return `{row.name}   {row.points}`
end

local function by_touch()
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function label(text: string, colour: Color3, high: number, text_get, text_sets)
	local _7 = Instance.new("TextLabel")

	local function _8()
		local text: string = if text_get then text_get() else text
		_7.Text = text
	end

	rivet_follow_given(_7, _8, text_sets)
	_7.Size = UDim2.new(1, 0, 0, high)
	_7.BackgroundTransparency = 1
	_7.TextColor3 = colour
	_7.TextScaled = true
	_7.TextXAlignment = Enum.TextXAlignment.Left
	return _7
end

local function hint(action, text: string)
	local frame = Instance.new("Frame")

	local function _9()
		frame.Visible = not by_touch()
	end

	rivet_follow(frame, _9, rivet_shows[10])
	frame.Size = UDim2.new(1, 0, 0, 22)
	frame.BackgroundTransparency = 1

	do
		do
			local _10 = Instance.new("InputActionLabel")
			_10.InputAction = action
			_10.Size = UDim2.new(0, 22, 0, 22)
			_10.TextColor3 = LIGHT
			_10.Parent = frame
		end

		do
			local _11 = Instance.new("TextLabel")
			_11.Text = text
			_11.Position = UDim2.new(0, 28, 0, 0)
			_11.Size = UDim2.new(1, -28, 1, 0)
			_11.BackgroundTransparency = 1
			_11.TextColor3 = DIM
			_11.TextScaled = true
			_11.TextXAlignment = Enum.TextXAlignment.Left
			_11.Parent = frame
		end
	end

	return frame
end

table.insert(rivet_tick_runs, @native function()
	local _12 = rivet_ticks[1]
	local _13, _14 = _12[1], _12[2]

	for _15 = #_13, 1, -1 do
		local _16 = round_text()

		if _16 ~= _14[_15] then
			_14[_15] = _16
			_13[_15].Text = _16
		end
	end
end)

do
	local function _17()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:63")

		if gui == nil then
			return
		end

		rivet_tag_signal("Crown", "Part", true):Connect(rivet_thread("`on` at screen.rivet:65", function(crown)
			rivet_entered(crown):Connect(rivet_thread("`on` at screen.rivet:66", function(player, stay)
				if player ~= me then
					return
				end

				crowned = true
				rivet_show(rivet_shows[5])

				stay:Connect(rivet_thread("`on` at screen.rivet:73", function()
					crowned = false
					rivet_show(rivet_shows[5])
				end, true))
			end, true))
		end, true))

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Summit"
		screengui.ResetOnSpawn = false

		do
			local textlabel = Instance.new("TextLabel")
			local _18 = rivet_tick(rivet_ticks[1], textlabel, nil)

			local function _19()
				local _20
				_20 = round_text()
				local _21 = _18[1]

				if _21 ~= nil and _20 ~= rivet_ticks[1][2][_21] then
					rivet_ticks[1][2][_21] = _20
					textlabel.Text = _20
				end
			end

			rivet_follow(textlabel, _19, rivet_shows[2])
			textlabel.AnchorPoint = Vector2.new(0.5, 0)
			textlabel.Position = UDim2.new(0.5, 0, 0, 10)
			textlabel.Size = UDim2.new(0, 560, 0, 40)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.25
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true
			textlabel.Font = Enum.Font.BuilderSansBold

			do
				do
					local _22 = Instance.new("UICorner")
					_22.CornerRadius = UDim.new(0, 10)
					_22.Parent = textlabel
				end

				do
					local _23 = Instance.new("UIPadding")
					_23.PaddingLeft = UDim.new(0, 12)
					_23.PaddingRight = UDim.new(0, 12)
					_23.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
			local textlabel_ = Instance.new("TextLabel")

			local function _24()
				if crowned then
					textlabel_.Text = "You stand in the crown"
				else
					textlabel_.Text = Summit_text(summit)
				end
			end

			rivet_follow(textlabel_, _24, rivet_shows[4], rivet_shows[5])
			textlabel_.AnchorPoint = Vector2.new(0.5, 0)
			textlabel_.Position = UDim2.new(0.5, 0, 0, 56)
			textlabel_.Size = UDim2.new(0, 340, 0, 30)
			textlabel_.BackgroundColor3 = PANEL
			textlabel_.BackgroundTransparency = 0.3
			textlabel_.TextColor3 = GOLD
			textlabel_.TextScaled = true

			do
				do
					local _25 = Instance.new("UICorner")
					_25.CornerRadius = UDim.new(0, 8)
					_25.Parent = textlabel_
				end
			end

			textlabel_.Parent = screengui
			local frame_ = Instance.new("Frame")
			frame_.AnchorPoint = Vector2.new(0, 1)
			frame_.Position = UDim2.new(0, 16, 1, -16)
			frame_.Size = UDim2.new(0, 280, 0, 104)
			frame_.BackgroundColor3 = PANEL
			frame_.BackgroundTransparency = 0.35

			do
				do
					local _26 = Instance.new("UICorner")
					_26.CornerRadius = UDim.new(0, 10)
					_26.Parent = frame_
				end

				do
					local _27 = Instance.new("UIPadding")
					_27.PaddingTop = UDim.new(0, 8)
					_27.PaddingLeft = UDim.new(0, 12)
					_27.PaddingRight = UDim.new(0, 12)
					_27.Parent = frame_
				end

				do
					local _28 = Instance.new("UIListLayout")
					_28.Padding = UDim.new(0, 4)
					_28.Parent = frame_
				end

				local function _29()
					return `{Champion.record.wins} wins, {Champion.record.coins} coins`
				end

				label(_29(), GOLD, 26, _29, { rivet_shows[7], rivet_shows[8] }).Parent = frame_
				hint(input_Moves_actions.shove, "Shove whoever is in front").Parent = frame_
				hint(input_Moves_actions.sling, "Sling a pebble where you face").Parent = frame_
			end

			frame_.Parent = screengui
			local frame__ = Instance.new("Frame")
			frame__.AnchorPoint = Vector2.new(1, 0)
			frame__.Position = UDim2.new(1, -16, 0, 10)
			frame__.Size = UDim2.new(0, 220, 0, 240)
			frame__.BackgroundColor3 = PANEL
			frame__.BackgroundTransparency = 0.35

			do
				do
					local _30 = Instance.new("UICorner")
					_30.CornerRadius = UDim.new(0, 10)
					_30.Parent = frame__
				end

				do
					local _31 = Instance.new("UIPadding")
					_31.PaddingTop = UDim.new(0, 8)
					_31.PaddingLeft = UDim.new(0, 12)
					_31.PaddingRight = UDim.new(0, 12)
					_31.Parent = frame__
				end

				do
					local _32 = Instance.new("UIListLayout")
					_32.Padding = UDim.new(0, 4)
					_32.Parent = frame__
				end

				label("Points", DIM, 24).Parent = frame__

				@native local function _33()
					local function _34(row: {any}, _35)
						local function _36()
							return row_text(row)
						end

						local _37 = label(_36(), LIGHT, 22, _36, { rivet_shows[9] })
						_37.Parent = frame__
						rivet_made(_35, _37)
					end

					for _, row: {any} in board do
						rivet_row(row, _34)
					end
				end

				rivet_rows(frame__, _33, true, "flat", rivet_shows[3])
			end

			frame__.Parent = screengui
			local textlabel__ = Instance.new("TextLabel")
			textlabel__.AutoLocalize = false
			textlabel__.RichText = true

			local function _38()
				textlabel__.Text = note
			end

			rivet_follow(textlabel__, _38, rivet_shows[1])

			local function _39()
				textlabel__.Visible = note ~= ""
			end

			rivet_follow(textlabel__, _39, rivet_shows[1])
			textlabel__.AnchorPoint = Vector2.new(0.5, 0)
			textlabel__.Position = UDim2.new(0.5, 0, 0, 94)
			textlabel__.Size = UDim2.new(0, 340, 0, 30)
			textlabel__.BackgroundColor3 = PANEL
			textlabel__.BackgroundTransparency = 0.3
			textlabel__.TextColor3 = LIGHT
			textlabel__.TextScaled = true

			do
				do
					local _40 = Instance.new("UICorner")
					_40.CornerRadius = UDim.new(0, 8)
					_40.Parent = textlabel__
				end
			end

			textlabel__.Parent = screengui
		end

		screengui.Parent = gui
	end

	_17()
end

return {
	["rules"] = {
		Summit = {
			text = Summit_text,
		},
	},
	["champion"] = {},
	["hill"] = {},
	["moves"] = {},
	["round"] = {},
}
