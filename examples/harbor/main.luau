--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1922 323 1934 0 2020 424 2024 508 2028 0 2031 544 2049 3 2050 4 2052 6 2053 7 2056 10 2058 12 2059 13 2061 15 2062 16 2066 20 2069 21 2072 24 2073 21 2075 30 2076 41 2077 42 2078 41 2079 43 2080 41 2081 44 2082 41 2083 45 2084 41 2085 46 2086 41 2087 47 2088 41 2089 48 2090 41 2091 30 2094 54 2097 55 2098 54 2099 56 2100 54 2101 57 2102 54 2103 58 2104 54 2105 59 2106 54 2107 60 2108 54 2109 61 2110 54 2112 64 2113 54 2115 30 2116 69 2117 70 2118 69 2119 71 2120 69 2121 72 2122 69 2123 73 2124 69 2125 74 2126 69 2127 75 2128 69 2129 76 2130 69 2131 30 2134 82 2135 83 2136 82 2137 84 2138 82 2139 85 2140 82 2141 86 2142 82 2143 87 2144 82 2145 88 2146 82 2147 89 2148 82 2149 30 2152 94 2153 30 2155 103 2156 104 2158 109 2159 110 2163 119 2164 120 2165 121 2168 120 2170 125 2171 126 2174 125 2176 130 2177 131 2178 130 2180 140 2181 141 2182 142 2185 145 2186 142 2188 149 2189 150 2192 151 2193 150 2195 155 2196 156 2197 155 2199 160 2200 161 2201 160 2203 164 2204 165 2205 164 2207 169 2208 170 2210 172 2211 173 2214 176 2215 173 2217 179 2218 180 2219 179 2221 192 2222 193 2223 194 2225 196 2226 197 2228 199 2229 200 2230 201 2234 205 2235 201 2237 208 2238 209 2240 211 2241 212 2244 215 2245 212 2247 218 2248 219 2250 221 2251 222 2252 223 2256 227 2257 223 2259 323 2269 324 2281 331 2294 337 2295 339 2301 341 2302 342 2303 343 2306 346 2308 348 2309 349 2310 350 2313 353 2316 354 2318 355 2321 338 2332 359 2333 360 2334 361 2335 362 2336 363 2337 364 2338 365 2339 366 2340 367 2341 368 2343 370 2344 371 2345 372 2346 371 2347 373 2348 371 2349 374 2350 371 2351 375 2352 371 2353 376 2354 371 2355 377 2356 371 2357 378 2358 371 2359 370 2361 383 2362 384 2363 383 2365 398 2366 399 2367 400 2370 403 2371 404 2372 405 2374 407 2375 408 2376 409 2377 410 2382 419 2383 420 2384 421 2386 428 2387 429 2388 428 2390 433 2391 434 2392 435 2397 438 2403 439 2408 443 2409 444 2410 445 2412 446 2432 447 2433 448 2436 450 2437 451 2440 454 2441 455 2457 456 2463 457 2466 458 2471 463 2472 465 2478 466 2491 468 2492 469 2493 470 2496 473 2497 474 2498 475 2501 478 2506 479 2507 480 2510 481 2512 482 2513 483 2517 464 2528 487 2530 489 2531 490 2536 493 2537 494 2542 518 2543 519 2549 520 2555 521 2556 522 2559 525 2560 526 2562 528 2563 529 2564 530 2567 533 2572 534 2573 535 2575 536 2579 537 2582 538 2584 540 2585 541 2589 544 2590 545 2593 548 2594 549 2595 550 2596 551 2597 552 2598 553 2599 554 2600 555 2601 556 2602 557 2603 558 2604 559 2605 560 2607 563 2608 564 2612 568 2613 569 2616 573 2617 574 2618 575 2624 576 2630 578 2633 579 2634 580 2637 583 2650 585 2651 586 2652 587 2655 590 2656 591 2657 592 2660 595 2661 596 2662 597 2665 600 2671 601 2672 602 2673 604 2674 605 2675 606 2676 607 2677 608 2678 609 2679 610 2680 611 2681 612 2682 613 2683 614 2684 617 2685 618 2686 619 2688 621 2689 622 2690 623 2691 624 2692 625 2693 626 2694 627 2695 628 2699 662 2700 663 2701 665 2705 666 2707 667 2708 668 2709 669 2710 670 2711 671 2712 672 2713 673 2714 666 2717 676 2719 677 2720 678 2721 679 2722 680 2723 681 2724 682 2725 676 2728 685 2730 686 2731 687 2732 688 2733 689 2734 690 2735 691 2736 685 2739 694 2741 695 2742 696 2743 697 2744 698 2745 699 2746 700 2747 694 2751 665 2753 704 2754 705 2755 706 2758 709 2759 710 2762 713 2763 714 2765 715 2766 716 2767 717 2768 718 2769 719 2770 720 2771 714 2773 723 2774 724 2775 725 2776 726 2777 727 2778 728 2779 729 2780 730 2781 731 2783 733 2784 734 2793 723 2796 739 2797 740 2799 741 2800 742 2801 743 2802 744 2803 745 2804 746 2805 747 2806 740 2808 750 2810 751 2811 752 2812 753 2813 754 2814 755 2815 756 2816 757 2817 750 2819 760 2821 761 2822 762 2823 763 2824 764 2825 765 2826 766 2827 760 2829 769 2831 770 2832 771 2833 772 2834 773 2835 774 2836 775 2837 769 2839 778 2840 779 2841 780 2842 781 2843 782 2844 783 2846 785 2847 786 2852 787 2854 788 2855 789 2856 790 2857 791 2858 792 2859 793 2860 787 2863 796 2865 797 2870 786 2873 778 2876 803 2877 804 2879 805 2884 806 2885 807 2886 808 2888 809 2897 810 2898 811 2899 812 2900 804 2901 803 2903 817 2904 818 2905 819 2906 820 2907 821 2908 822 2909 823 2910 824 2912 826 2913 827 2919 828 2922 829 2927 830 2928 831 2929 832 2930 833 2931 834 2932 828 2935 837 2937 838 2938 839 2939 840 2940 841 2941 842 2942 843 2943 837 2947 827 2950 818 2953 1008 2954 0", {"rivet/random.rivet", 0, "rules.rivet", 25, "rivet/note.rivet", 304, "angler.rivet", 318, "look.rivet", 356, "rivet/prelude.rivet", 391, "market.rivet", 413, "fishing.rivet", 495, "harbor.rivet", 657, "screen.rivet", 847, "main.rivet", 1005}, debug.info(1, "l") - 10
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
		local first = table.create(4, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(4, false)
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
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 4))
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

local function rivet_run(f: (...any) -> (), ...)
	local ok, message = pcall(f, ...)

	if not ok then
		task.spawn(error, message, 0)
	end
end

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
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

local function rivet_in_come(player: Player)
	rivet_in_waits[player] = nil

	if player.Parent == nil or table.find(rivet_in_list, player) ~= nil then
		return
	end

	table.insert(rivet_in_list, player)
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
end)

for _, player in rivet_in_players:GetPlayers() do
	rivet_in_join(player)
end

local function rivet_playing(): { Player }
	return table.clone(rivet_in_list)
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

local rivet_shows = {
	false,
	rivet_set(), -- wants
	rivet_set(), -- wanted
	rivet_set(), -- chest
	false,
	false,
	false,
	false,
	rivet_set(), -- Angler.coins
	rivet_set(), -- Angler.landed
	false,
	false,
	false,
	rivet_set(), -- the entries of every [Fish: int]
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
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_buy_rod = Instance.new("RemoteEvent")
remote_buy_rod.Name = "buy_rod"
remote_buy_rod.Parent = rivet_remotes
local remote_sell = Instance.new("RemoteEvent")
remote_sell.Name = "sell"
remote_sell.Parent = rivet_remotes
local remote_input_Fishing_cast = Instance.new("RemoteEvent")
remote_input_Fishing_cast.Name = "input Fishing.cast"
remote_input_Fishing_cast.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local function rivet_limit(per_second: number): (Player) -> boolean
	local most = math.max(per_second, 1)
	local buckets = {}

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		buckets[player] = nil
	end)

	return function(player)
		local now = os.clock()
		local bucket = buckets[player]

		if bucket == nil then
			bucket = { most, now }
			buckets[player] = bucket
		end

		local calls = math.min(most, bucket[1] + (now - bucket[2]) * per_second)
		bucket[2] = now

		if calls < 1 then
			bucket[1] = calls
			return false
		end

		bucket[1] = calls - 1
		return true
	end
end

local remote_buy_rod_limit = rivet_limit(2)
local remote_sell_limit = rivet_limit(2)
local remote_input_Fishing_cast_limit = rivet_limit(4)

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

	local rest = { Bool = false, Aim = false, Direction1D = 0, Direction2D = Vector2.zero }

	-- Where a client says its player aimed: a finite point, and a part or
	-- nothing; the press is dropped otherwise.
	local function aimed(at, part)
		if typeof(at) ~= "Vector3" or (at.X + at.Y + at.Z) * 0 ~= 0 then
			return nil
		elseif part ~= nil and not (typeof(part) == "Instance" and part:IsA("BasePart")) then
			return nil
		end

		return { at = at, part = part }
	end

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

		if hears == "presses" and kind == "Aim" then
			remote.OnServerEvent:Connect(function(player, at, part)
				local aim = aimed(at, part)

				if allowed(player, limit) and aim ~= nil then
					noted(player, pressed, aim)
					s.Pressed.fire(player, aim)
				end
			end)

			continue
		elseif hears == "presses" then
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

		remote.OnServerEvent:Connect(function(player, v, at, part)
			local aim = nil

			if not allowed(player) then
				return
			elseif kind == "Bool" or kind == "Aim" then
				if type(v) ~= "boolean" then
					return
				elseif kind == "Aim" and v then
					aim = aimed(at, part)

					if aim == nil then
						return
					end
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

			if kind == "Bool" or kind == "Aim" then
				if v then
					noted(player, pressed, aim)
					s.Pressed.fire(player, aim)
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

local input_Fishing = rivet_heard({
	{ "cast", "Aim", "presses", remote_input_Fishing_cast, remote_input_Fishing_cast_limit, 3 },
})

rivet_said[3] = {"Fishing.cast.Pressed", false, "a"}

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

local rivet_sending = false
local rivet_changed = {}

-- Each marked record goes to its player: only the fields that differ from
-- what that player was sent last, and the names of optional fields now nil
-- under "-nil", a key no field can have. Nothing goes when nothing differs.
local function rivet_send()
	rivet_sending = false

	for saved in rivet_changed do
		local all = saved.changed_all
		saved.changed_all = false

		for player, record in saved.saves do
			if all or saved.changed[record] then
				local last = saved.sent[record]
				local first = last == nil

				if first then
					last = {}
					saved.sent[record] = last
				end

				local out, any = {}, first

				for _, field in saved.fields do
					local name = field[1]
					local v = record[name]

					if v == nil then
						if last[name] ~= nil then
							last[name] = nil
							out["-nil"] = out["-nil"] or {}
							table.insert(out["-nil"], name)
							any = true
						end
					else
						local fits, value = rivet_encode(field[2], v)

						if fits and (first or not rivet_same(last[name], value)) then
							out[name] = value
							last[name] = value
							any = true
						end
					end
				end

				if any then
					saved.remote:FireClient(player, out)
				end
			end
		end

		table.clear(saved.changed)
	end

	table.clear(rivet_changed)
end

local function rivet_dirty(saved: any, record: any?)
	if saved.remote == nil then
		return
	end

	if record == nil then
		saved.changed_all = true
	else
		saved.changed[record] = true
	end

	rivet_changed[saved] = true

	if not rivet_sending then
		rivet_sending = true
		task.defer(rivet_send)
	end
end

-- Each struct a client reads as `.mine` has a RemoteEvent, by its name, in
-- one Folder.
local rivet_mirrors = nil

local function rivet_mirror_remote(name: string): RemoteEvent
	if rivet_mirrors == nil then
		rivet_mirrors = Instance.new("Folder")
		rivet_mirrors.Name = "RivetSaved"
		rivet_mirrors.Parent = game:GetService("ReplicatedStorage")
	end

	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = rivet_mirrors
	return remote
end

local function rivet_saved(name: string, fresh: () -> any, fields: { any }, mirror: any, touched: (() -> ())?)
	local handlers = {}

	return {
		name = name,
		-- Its data store: its name, or the old name `@was` gives.
		store = name,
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

	-- In Studio every store is opened under the scope "studio", so a
	-- playtest never loads, locks or writes a live player's save.
	local studio = game:GetService("RunService"):IsStudio()

	local function open(name: string): DataStore
		if studio then
			return DataStoreService:GetDataStore(name, "studio")
		end

		return DataStoreService:GetDataStore(name)
	end

	local stores = {}

	local function store(saved)
		local s = stores[saved]

		if s == nil then
			if game.PlaceId == 0 then
				error("this place is not published, so it has no data stores", 0)
			end

			s = open(saved.store)
			stores[saved] = s
		end

		return s
	end

	local trades = nil

	local function trade_store()
		if trades == nil then
			trades = open("RivetTrades")
		end

		return trades
	end

	-- Studio without access to data stores says so once, not for each save
	-- of each player.
	local told = false

	local function not_loaded(saved, player, err)
		local text = tostring(err)

		if studio and (string.find(text, "403", 1, true) or string.find(text, "publish", 1, true)) then
			if not told then
				told = true

				if string.find(text, "publish", 1, true) then
					warn("This place is not published, so it has no data stores: saves start fresh and are not kept")
				else
					warn("Studio has no access to data stores (File, Experience Settings, Security), so saves start fresh and are not kept")
				end
			end

			return
		end

		warn(`{saved.name} for {player.Name} did not load, so it starts fresh and is not saved: {err}`)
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
			not_loaded(saved, player, err)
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

local rivet_shape_Catch = {}

rivet_shape_Catch.fields = {
	{"fish", {cases = {"Sardine", "Mackerel", "Cod", "Salmon", "Tuna", "Swordfish", "Moonfish"}}, nil},
	{"weight", "number", nil},
}

local Angler = rivet_saved("Angler", function()
	return {coins = 0, rod = 1, bucket = {}, caught = {}, landed = 0, record = nil}
end, {
	{"coins", "int", nil},
	{"rod", "int", nil},
	{"bucket", {list = rivet_shape_Catch}, nil},
	{"caught", {key = {cases = {"Sardine", "Mackerel", "Cod", "Salmon", "Tuna", "Swordfish", "Moonfish"}}, map = "int"}, nil},
	{"landed", "int", nil},
	{"record", {maybe = rivet_shape_Catch}, nil},
}, rivet_dirty)

Angler.remote = rivet_mirror_remote("Angler")
local rivet_joined = {}
local rivet_per_players = {}

local function rivet_per_player(fresh: () -> any, keys: { string })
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

local Caster = rivet_per_player(function()
	return {last_cast = -1000}
end, { "last_cast" })

local Fisher = rivet_per_player(function()
	return {line = nil}
end, { "line" })

rivet_per_player_start()
local splash, post, stall, price_row, chest_box

local function rivet_show_Fish(value: number)
	if value == 0 then
		return "Sardine"
	elseif value == 1 then
		return "Mackerel"
	elseif value == 2 then
		return "Cod"
	elseif value == 3 then
		return "Salmon"
	elseif value == 4 then
		return "Tuna"
	elseif value == 5 then
		return "Swordfish"
	else
		return "Moonfish"
	end
end

@native local function pick(items: {any}, chance, roll: number)
	local all: number = 0

	for _, item in items do
		all = all + chance(item)
	end

	local left: number = roll * all

	for _, item in items do
		left = left - chance(item)

		if left < 0 then
			return item
		end
	end

	local items_len: number = #items

	if items_len == 0 then
		return nil
	end

	return items[items_len]
end

local function Fish_rarity(self: number)
	if self == 0 then
		return 0
	elseif self == 1 then
		return 1
	elseif self == 2 then
		return 2
	elseif self == 3 then
		return 3
	elseif self == 4 then
		return 4
	elseif self == 5 then
		return 5
	else
		return 6
	end
end

local function Fish_chance(self: number, rod: number)
	local base: number

	if self == 0 then
		base = 40
	elseif self == 1 then
		base = 30
	elseif self == 2 then
		base = 18
	elseif self == 3 then
		base = 8
	elseif self == 4 then
		base = 3
	elseif self == 5 then
		base = 1
	else
		base = 0.2
	end

	return base * (1 + (rod - 1) * Fish_rarity(self) / 4)
end

local function Fish_weight_range(self: number)
	if self == 0 then
		return Vector3.new(0.1, 0.3, 0)
	elseif self == 1 then
		return Vector3.new(0.4, 1.2, 0)
	elseif self == 2 then
		return Vector3.new(2, 8, 0)
	elseif self == 3 then
		return Vector3.new(3, 12, 0)
	elseif self == 4 then
		return Vector3.new(20, 80, 0)
	elseif self == 5 then
		return Vector3.new(50, 200, 0)
	else
		return Vector3.new(1, 3, 0)
	end
end

local function Fish_per_kg(self: number)
	if self == 0 then
		return 20
	elseif self == 1 then
		return 12
	elseif self == 2 then
		return 5
	elseif self == 3 then
		return 6
	elseif self == 4 then
		return 3
	elseif self == 5 then
		return 2
	else
		return 400
	end
end

local function Fish_all()
	return {0, 1, 2, 3, 4, 5, 6}
end

local STALL: vector = Vector3.new(-34, 0, 14)
local CHEST: vector = Vector3.new(7, 3, -16)

local function in_water(at: vector)
	local at_Z: number = at.Z
	return at_Z < -12 and at_Z > -170 and math.abs(at.X) < 118 and at.Y < 3
end

local function weigh(fish: number, roll: number)
	local range: vector = Fish_weight_range(fish)
	local _1 = math.round(math.lerp(range.X, range.Y, roll) * 10)
	if _1 * 0 ~= 0 then rivet_whole("math.round") end
	return math.max(0.1, _1 / 10)
end

local function worth(c: {any}, want_: number)
	local _2 = math.round(c.weight * Fish_per_kg(c.fish) * want_ / 100)
	if _2 * 0 ~= 0 then rivet_whole("math.round") end
	return math.max(1, _2)
end

local function tax(sale: number)
	return sale * 10 // 100
end

local function share(chest: number, people: number)
	if people == 0 then
		return {each = 0, left = chest}
	end

	return {each = chest // people, left = chest % people}
end

@native local function drift(want_: number, roll: number)
	local _3 = want_ + (100 - want_) // 4 + math.round((roll - 0.5) * 30)
	if _3 * 0 ~= 0 then rivet_whole("math.round") end
	local pushed: number = _3
	return math.clamp(pushed, 60, 180)
end

local function bite_wait(rod: number, roll: number)
	return (2 + roll * 5) * (1 - (rod - 1) * 0.12)
end

local function bite_window(rod: number)
	return 1.2 + rod * 0.25
end

local function bucket_size(rod: number)
	return 6 + rod * 2
end

@native local function rod_price(rod: number)
	local p: number = 60

	for _ = 3, rod do
		p = p * 5 // 2
	end

	return p
end

local function title(caught: number)
	return if caught >= 200 then "Harbor master" else if caught >= 60 then "Skipper" else if caught >= 15 then "Angler" else "Deckhand"
end

@native local function best(items: {any}, score)
	local top = nil
	local high: number = 0

	for _, item in items do
		local s: number = score(item)

		if top == nil or s > high then
			top = item
			high = s
		end
	end

	return top
end

@native local function total(items: {any}, value)
	local sum: number = 0

	for _, item in items do
		sum = sum + value(item)
	end

	return sum
end

@native local function count(items: {any}, keep)
	local n: number = 0

	for _, item in items do
		if keep(item) then
			n += 1
		end
	end

	return n
end

Angler.loaded:Connect(rivet_thread("`on` at angler.rivet:5", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _4 = Instance.new("Folder")
		_4.Name = "leaderstats"
		_4.Parent = rivet_player
		rivet_board = _4
	end

	do
		local _5 = Instance.new("IntValue")
		_5.Name = "Coins"

		local function _6()
			_5.Value = rivet_it.coins
		end

		rivet_follow(_5, _6, rivet_shows[9])
		_5.Parent = rivet_board
	end

	do
		local _7 = Instance.new("IntValue")
		_7.Name = "Fish"

		local function _8()
			_7.Value = rivet_it.landed
		end

		rivet_follow(_7, _8, rivet_shows[10])
		_7.Parent = rivet_board
	end
end, true))

local function buy_rod(player)
	local angler: {any} = Angler.saves[player]

	if angler == nil then
		return
	end

	if angler.rod >= 5 then
		remote_tell:FireClient(player, "Your rod is the best on the coast")
		return
	end

	local price: number = rod_price(angler.rod + 1)

	if angler.coins < price then
		remote_tell:FireClient(player, `The next rod costs {price} coins`)
		return
	end

	angler.coins -= price
	rivet_show(rivet_shows[9])
	rivet_dirty(Angler, angler)
	angler.rod += 1
	rivet_dirty(Angler, angler)
	remote_tell:FireClient(player, "A new rod: fish bite sooner, hold longer, and rarer ones find you")
end

remote_buy_rod.OnServerEvent:Connect(rivet_thread("remote `buy_rod`", function(player)
	if not remote_buy_rod_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 1
	buy_rod(player)
end, true, nil, 1))

rivet_said[1] = {"buy_rod", false}
local PANEL: Color3 = Color3.fromRGB(22, 30, 42)
local LIGHT: Color3 = Color3.fromRGB(238, 234, 222)
local GOLD: Color3 = Color3.fromRGB(246, 196, 84)
local GREY: Color3 = Color3.fromRGB(96, 100, 112)
local SEA: Color3 = Color3.fromRGB(36, 92, 128)
local SAND: Color3 = Color3.fromRGB(214, 190, 140)
local WOOD: Color3 = Color3.fromRGB(110, 80, 54)
local AWNING: Color3 = Color3.fromRGB(196, 72, 60)
local FLOAT: Color3 = Color3.fromRGB(240, 240, 240)
local BITE: Color3 = Color3.fromRGB(255, 70, 50)

local function fish_color(fish: number)
	if fish == 0 then
		return Color3.fromRGB(170, 190, 210)
	elseif fish == 1 then
		return Color3.fromRGB(80, 150, 140)
	elseif fish == 2 then
		return Color3.fromRGB(170, 150, 110)
	elseif fish == 3 then
		return Color3.fromRGB(240, 130, 110)
	elseif fish == 4 then
		return Color3.fromRGB(70, 90, 150)
	elseif fish == 5 then
		return Color3.fromRGB(120, 120, 200)
	else
		return Color3.fromRGB(250, 240, 160)
	end
end

local function short(n: number)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end

local function every(seconds: number, turn, life)
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`)
	end

	task.spawn(rivet_tie(coroutine.create(rivet_thread("`spawn` at rivet/prelude.rivet:12", @native function()
		local start: number = os.clock()
		local n: number = 1

		while true do
			task.wait(start + n * seconds - os.clock())
			rivet_run(turn)
			n = math.max(n + 1, (os.clock() - start) // seconds + 1)
		end
	end)), life))
end

local wants: {any} = {}
local wanted: number = 2
local chest: number = 0

@native local function want(fish: number)
	return wants[fish] or 100
end

@native local function move_market()
	for _, fish: number in Fish_all() do
		wants[fish] = drift(want(fish), math.random())
		rivet_show_sets(nil, nil, rivet_shows[14], rivet_shows[2])
		rivet_dirty(Angler)
	end

	local function _9(f: number)
		return if f == wanted then 0 else 1
	end

	wanted = pick(Fish_all(), _9, math.random()) or 2
	rivet_show(rivet_shows[3])
	wants[wanted] = 180
	rivet_show_sets(nil, nil, rivet_shows[14], rivet_shows[2])
	rivet_dirty(Angler)
end

@native local function share_chest()
	local now: number = os.clock()
	local anglers: {any} = rivet_playing()

	local function _10(p)
		local _12
		local it_: {any}? = Caster.of[p]

		if it_ ~= nil then
			_12 = it_.last_cast
		else
			_12 = nil
		end

		local _11 = _12

		if _11 == nil then
			_11 = -1000
		end

		return now - _11 < 90
	end

	local fishing: number = count(anglers, _10)
	local parts: {any} = share(chest, fishing)
	chest = parts.left
	rivet_show(rivet_shows[4])

	if parts.each == 0 then
		return
	end

	for _, player in anglers do
		local _14
		local it__: {any}? = Caster.of[player]

		if it__ ~= nil then
			_14 = it__.last_cast
		else
			_14 = nil
		end

		local _13 = _14

		if _13 == nil then
			_13 = -1000
		end

		if now - _13 < 90 then
			local angler: {any} = Angler.saves[player]

			if angler == nil then
				continue
			end

			angler.coins += parts.each
			rivet_show(rivet_shows[9])
			rivet_dirty(Angler, angler)
			remote_tell:FireClient(player, `The harbor chest shares out: +{parts.each} coins`)
		end
	end
end

local function sell(player)
	local angler: {any} = Angler.saves[player]

	if angler == nil then
		return
	end

	local root
	local it___ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it___ ~= nil then
		root = rivet_child_sure(it___, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	if vector.magnitude(root.Position - STALL) > 20 then
		remote_tell:FireClient(player, "Walk to the market stall on the beach to sell")
		return
	end

	if #angler.bucket == 0 then
		remote_tell:FireClient(player, "Your bucket is empty")
		return
	end

	local function _15(c: {any})
		return worth(c, want(c.fish))
	end

	local sale: number = total(angler.bucket, _15)
	local cut: number = tax(sale)
	angler.coins += sale - cut
	rivet_show(rivet_shows[9])
	rivet_dirty(Angler, angler)
	chest += cut
	rivet_show(rivet_shows[4])
	remote_tell:FireClient(player, `Sold {#angler.bucket} fish for {sale - cut} coins, and {cut} to the harbor chest`)
	table.clear(angler.bucket)
	rivet_dirty(Angler, angler)
end

remote_sell.OnServerEvent:Connect(rivet_thread("remote `sell`", function(player)
	if not remote_sell_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 2
	sell(player)
end, true, nil, 2))

rivet_said[2] = {"sell", false}
move_market()

local _16 = rivet_thread("`every` at market.rivet:76", function()
	move_market()
end, true)

every(30, _16, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))

local _17 = rivet_thread("`every` at market.rivet:80", function()
	share_chest()
end, true)

every(90, _17, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))

local function end_line(player)
	local fisher: {any} = Fisher.of[player]

	if fisher == nil then
		return
	end

	local line: {any} = fisher.line

	if line == nil then
		return
	end

	fisher.line = nil
	line.float:Destroy()
end

local function reel(player, angler: {any}, line: {any})
	end_line(player)

	if not line.biting then
		remote_tell:FireClient(player, "Too soon: wait for the float to dip")
		return
	end

	local function _18(f: number)
		return Fish_chance(f, angler.rod)
	end

	local fish: number = pick(Fish_all(), _18, math.random()) or 0
	local caught: {any} = {fish = fish, weight = weigh(fish, math.random())}
	table.insert(angler.bucket, caught)
	rivet_dirty(Angler, angler)
	local angler_caught: {any} = angler.caught
	angler_caught[fish] = (angler_caught[fish] or 0) + 1
	rivet_show(rivet_shows[14])
	rivet_dirty(Angler, angler)
	angler.landed += 1
	rivet_show(rivet_shows[10])
	rivet_dirty(Angler, angler)
	local record_: {any}? = angler.record

	if record_ == nil or worth(caught, 100) > worth(record_ or caught, 100) then
		angler.record = caught
		rivet_dirty(Angler, angler)
	end

	remote_tell:FireClient(player, `A {caught.weight} kg {rivet_rich(rivet_show_Fish(fish))}!`)
	splash(line.float.Position, fish)
end

function splash(at: vector, fish: number)
	local drop = Instance.new("Part")
	drop.Name = "Splash"
	drop.Shape = Enum.PartType.Ball
	drop.Size = Vector3.new(2.4, 2.4, 2.4)
	drop.CFrame = CFrame.new(at + Vector3.new(0, 0.6, 0))
	drop.Color = fish_color(fish)
	drop.Material = Enum.Material.Neon
	drop.Transparency = 0.35
	drop.Anchored = true
	drop.CanCollide = false
	drop.CanQuery = false
	drop.Parent = workspace

	task.delay(0.6, rivet_thread("`after` at fishing.rivet:68", function()
		drop:Destroy()
	end, true))
end

Players.PlayerRemoving:Connect(rivet_thread("`on` at fishing.rivet:73", function(player)
	end_line(player)
end, true))

input_Fishing.cast.Pressed:Connect(rivet_thread("`on` at fishing.rivet:78", function(player, aim: {any})
	local at: vector = aim.at
	local angler: {any} = Angler.saves[player]

	if angler == nil then
		return
	end

	local fisher: {any} = Fisher.of[player]

	if fisher == nil then
		return
	end

	local line: {any}? = fisher.line

	if line ~= nil then
		reel(player, angler, line)
		return
	end

	local root
	local it____ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it____ ~= nil then
		root = rivet_child_sure(it____, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	if not in_water(at) then
		remote_tell:FireClient(player, "Click the sea to cast")
		return
	end

	if vector.magnitude(at - root.Position) > 70 then
		remote_tell:FireClient(player, "That is too far to cast: walk out along the pier")
		return
	end

	if #angler.bucket >= bucket_size(angler.rod) then
		remote_tell:FireClient(player, "Your bucket is full: sell at the market stall")
		return
	end

	local caster: {any} = Caster.of[player]

	if caster == nil then
		return
	end

	caster.last_cast = os.clock()
	local spot: vector = Vector3.new(at.X, 0.7, at.Z)
	local float = Instance.new("Part")
	float.Name = "Float"
	float.Shape = Enum.PartType.Ball
	float.Size = Vector3.new(0.9, 0.9, 0.9)
	float.CFrame = CFrame.new(spot)
	float.Color = FLOAT
	float.Material = Enum.Material.SmoothPlastic
	float.Anchored = true
	float.CanCollide = false
	float.CanQuery = false
	float.Parent = workspace
	local line: {any} = {float = float, biting = false}
	fisher.line = line
	local rod: number = angler.rod

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at fishing.rivet:126", function()
		task.wait(bite_wait(rod, math.random()))
		line.biting = true
		float.Color = BITE
		float.CFrame = CFrame.new(spot - Vector3.new(0, 0.35, 0))
		task.wait(bite_window(rod))
		remote_tell:FireClient(player, "It got away. Click as soon as the float dips")
		end_line(player)
	end)), float))
end, true, nil, 3))

@native local function build_harbor()
	Lighting.ClockTime = 17.6
	local harbor = Instance.new("Folder")
	harbor.Name = "Harbor"

	do
		do
			local _19 = Instance.new("Part")
			_19.Name = "Sea"
			_19.Size = Vector3.new(240, 1, 160)
			_19.CFrame = CFrame.new(0, 0, -92)
			_19.Color = SEA
			_19.Material = Enum.Material.Glass
			_19.Transparency = 0.2
			_19.Anchored = true
			_19.Parent = harbor
		end

		do
			local _20 = Instance.new("Part")
			_20.Name = "Beach"
			_20.Size = Vector3.new(240, 0.8, 90)
			_20.CFrame = CFrame.new(0, 0.4, 33)
			_20.Color = SAND
			_20.Material = Enum.Material.Sand
			_20.Anchored = true
			_20.Parent = harbor
		end

		do
			local _21 = Instance.new("Part")
			_21.Name = "Pier"
			_21.Size = Vector3.new(10, 1, 74)
			_21.CFrame = CFrame.new(0, 2.5, -45)
			_21.Color = WOOD
			_21.Material = Enum.Material.WoodPlanks
			_21.Anchored = true
			_21.Parent = harbor
		end

		do
			local _22 = Instance.new("Part")
			_22.Name = "Steps"
			_22.Size = Vector3.new(10, 1, 8)
			_22.CFrame = CFrame.new(0, 1.5, -5)
			_22.Color = WOOD
			_22.Material = Enum.Material.WoodPlanks
			_22.Anchored = true
			_22.Parent = harbor
		end
	end

	harbor.Parent = workspace

	for i = 0, 7 do
		post(Vector3.new(-5.5, 0, -12 - i * 10), harbor)
		post(Vector3.new(5.5, 0, -12 - i * 10), harbor)
	end

	stall(harbor)
	chest_box(harbor)
end

@native function post(at: vector, harbor)
	do
		local _23 = Instance.new("Part")
		_23.Name = "Post"
		_23.Size = Vector3.new(1, 7, 1)
		_23.CFrame = CFrame.new(at + Vector3.new(0, 2, 0))
		_23.Color = WOOD
		_23.Anchored = true
		_23.Parent = harbor
	end

	local part = Instance.new("Part")
	part.Name = "Lamp"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(1, 1, 1)
	part.CFrame = CFrame.new(at + Vector3.new(0, 6, 0))
	part.Color = GOLD
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false

	do
		do
			local _24 = Instance.new("PointLight")
			_24.Color = GOLD
			_24.Range = 12
			_24.Brightness = 1
			_24.Parent = part
		end
	end

	part.Parent = harbor
end

function stall(harbor)
	do
		local _25 = Instance.new("Part")
		_25.Name = "Counter"
		_25.Size = Vector3.new(14, 3.5, 4)
		_25.CFrame = CFrame.new(STALL + Vector3.new(0, 2.5, 0))
		_25.Color = WOOD
		_25.Material = Enum.Material.WoodPlanks
		_25.Anchored = true
		_25.Parent = harbor
	end

	do
		local _26 = Instance.new("Part")
		_26.Name = "Awning"
		_26.Size = Vector3.new(16, 0.6, 8)
		_26.CFrame = CFrame.new(STALL + Vector3.new(0, 9, 1))
		_26.Color = AWNING
		_26.Material = Enum.Material.Fabric
		_26.Anchored = true
		_26.Parent = harbor
	end

	do
		local _27 = Instance.new("Part")
		_27.Name = "Pole"
		_27.Size = Vector3.new(0.6, 8, 0.6)
		_27.CFrame = CFrame.new(STALL + Vector3.new(-7, 5, 4))
		_27.Color = WOOD
		_27.Anchored = true
		_27.Parent = harbor
	end

	do
		local _28 = Instance.new("Part")
		_28.Name = "Pole"
		_28.Size = Vector3.new(0.6, 8, 0.6)
		_28.CFrame = CFrame.new(STALL + Vector3.new(7, 5, 4))
		_28.Color = WOOD
		_28.Anchored = true
		_28.Parent = harbor
	end

	local part_ = Instance.new("Part")
	part_.Name = "Board"
	part_.Size = Vector3.new(12, 8, 0.4)
	part_.CFrame = CFrame.new(STALL + Vector3.new(0, 9, -3))
	part_.Color = PANEL
	part_.Anchored = true

	do
		local surfacegui = Instance.new("SurfaceGui")
		surfacegui.Face = Enum.NormalId.Back
		surfacegui.CanvasSize = Vector2.new(480, 320)

		do
			do
				local _29 = Instance.new("TextLabel")
				_29.Text = "Market: coins a kilogram"
				_29.Size = UDim2.new(1, 0, 0, 40)
				_29.BackgroundTransparency = 1
				_29.TextColor3 = GOLD
				_29.TextScaled = true
				_29.Font = Enum.Font.BuilderSansBold
				_29.Parent = surfacegui
			end

			do
				for i: number, fish: number in Fish_all() do
					price_row(fish, i).Parent = surfacegui
				end
			end
		end

		surfacegui.Parent = part_
	end

	part_.Parent = harbor
end

function price_row(fish: number, i: number)
	local _30 = Instance.new("TextLabel")

	local function _31()
		_30.Text = `{rivet_show_Fish(fish)}   {Fish_per_kg(fish) * (wants[fish] or 100) // 100}{if fish == wanted then "   wanted!" else ""}`
	end

	rivet_follow(_30, _31, rivet_shows[2], rivet_shows[3], rivet_shows[14])
	_30.Position = UDim2.new(0, 16, 0, 4 + i * 38)
	_30.Size = UDim2.new(1, -32, 0, 34)
	_30.BackgroundTransparency = 1

	local function _32()
		if fish == wanted then
			_30.TextColor3 = GOLD
		else
			_30.TextColor3 = fish_color(fish)
		end
	end

	rivet_follow(_30, _32, rivet_shows[3])
	_30.TextScaled = true
	_30.TextXAlignment = Enum.TextXAlignment.Left
	_30.Font = Enum.Font.BuilderSans
	return _30
end

function chest_box(harbor)
	local part__ = Instance.new("Part")
	part__.Name = "Chest"
	part__.Size = Vector3.new(3, 2, 2)
	part__.CFrame = CFrame.new(CHEST)
	part__.Color = Color3.fromRGB(150, 100, 50)
	part__.Material = Enum.Material.Wood
	part__.Anchored = true

	do
		local billboardgui = Instance.new("BillboardGui")
		billboardgui.Size = UDim2.new(0, 220, 0, 50)
		billboardgui.StudsOffset = Vector3.new(0, 3, 0)
		billboardgui.MaxDistance = 120

		do
			do
				local _33 = Instance.new("TextLabel")

				local function _34()
					_33.Text = `Harbor chest: {chest} coins`
				end

				rivet_follow(_33, _34, rivet_shows[4])
				_33.Size = UDim2.new(1, 0, 0.6, 0)
				_33.BackgroundTransparency = 1
				_33.TextColor3 = GOLD
				_33.TextScaled = true
				_33.Font = Enum.Font.BuilderSansBold
				_33.Parent = billboardgui
			end

			do
				local _35 = Instance.new("TextLabel")
				_35.Text = `shared every {90} s among anglers`
				_35.Position = UDim2.new(0, 0, 0.6, 0)
				_35.Size = UDim2.new(1, 0, 0.4, 0)
				_35.BackgroundTransparency = 1
				_35.TextColor3 = LIGHT
				_35.TextScaled = true
				_35.Parent = billboardgui
			end
		end

		billboardgui.Parent = part__
	end

	part__.Parent = harbor
end

build_harbor()
rivet_saved_start({Angler})

return {
	["rules"] = {
		in_water = in_water,
		weigh = weigh,
		worth = worth,
		tax = tax,
		share = share,
		drift = drift,
		bite_wait = bite_wait,
		bite_window = bite_window,
		bucket_size = bucket_size,
		rod_price = rod_price,
		title = title,
		Fish = {
			Sardine = 0,
			Mackerel = 1,
			Cod = 2,
			Salmon = 3,
			Tuna = 4,
			Swordfish = 5,
			Moonfish = 6,
			rarity = Fish_rarity,
			chance = Fish_chance,
			weight_range = Fish_weight_range,
			per_kg = Fish_per_kg,
			all = Fish_all,
		},
	},
	["look"] = {
		fish_color = fish_color,
		short = short,
	},
	["harbor"] = {
		build_harbor = build_harbor,
	},
}
