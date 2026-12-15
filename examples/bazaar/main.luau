--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 2460 91 2471 0 2557 914 2565 0 2568 2 2569 8 2570 9 2573 10 2574 9 2575 11 2576 9 2577 12 2578 9 2583 16 2584 17 2585 16 2586 18 2587 16 2588 19 2589 16 2590 9 2592 29 2594 31 2595 32 2596 31 2598 35 2599 36 2610 35 2612 40 2613 41 2614 42 2616 44 2617 45 2629 47 2630 48 2631 49 2635 53 2636 49 2638 57 2639 58 2640 59 2642 61 2643 62 2644 63 2645 64 2649 68 2650 64 2652 91 2662 92 2674 95 2687 109 2690 112 2691 113 2704 114 2706 115 2710 118 2711 119 2732 122 2733 123 2738 127 2739 128 2740 129 2743 132 2744 133 2747 136 2750 137 2753 138 2754 137 2756 142 2757 143 2758 144 2759 145 2760 146 2761 147 2762 148 2763 149 2765 151 2766 152 2767 153 2768 152 2769 154 2770 152 2771 155 2772 152 2773 151 2775 178 2776 179 2777 180 2780 183 2781 184 2782 185 2784 187 2785 188 2786 189 2787 190 2792 239 2793 240 2794 241 2795 242 2796 243 2797 244 2798 245 2800 249 2801 250 2802 251 2805 254 2811 256 2814 257 2817 260 2818 261 2819 262 2821 264 2822 265 2825 268 2827 269 2828 270 2829 272 2830 270 2832 283 2833 284 2834 285 2835 287 2836 288 2837 289 2838 290 2839 291 2840 292 2841 293 2842 294 2843 295 2844 296 2845 298 2846 296 2848 319 2849 320 2850 321 2851 323 2852 324 2853 325 2854 326 2855 327 2856 328 2857 329 2858 330 2859 331 2860 332 2861 333 2862 334 2863 336 2865 354 2866 355 2869 358 2870 360 2872 366 2873 367 2876 370 2877 371 2878 372 2879 374 2880 372 2882 382 2883 383 2884 384 2886 386 2887 387 2893 388 2894 389 2896 391 2899 392 2900 393 2901 394 2902 396 2905 397 2907 399 2908 400 2912 404 2913 405 2914 406 2917 409 2918 410 2921 413 2922 414 2923 415 2924 416 2925 415 2927 420 2928 421 2929 422 2931 424 2932 425 2933 426 2935 428 2936 429 2937 430 2938 431 2939 432 2941 434 2942 435 2947 437 2948 438 2950 439 2953 440 2955 442 2956 443 2957 444 2958 445 2961 438 2965 451 2966 452 2967 453 2970 456 2973 457 2976 458 2979 459 2984 464 2987 465 2988 466 2989 467 2993 471 2994 472 2997 473 3003 481 3004 482 3007 485 3009 487 3010 488 3013 489 3014 490 3017 492 3018 493 3021 496 3022 497 3025 500 3026 501 3031 506 3034 511 3035 512 3036 513 3039 516 3041 518 3042 519 3043 520 3046 523 3052 524 3069 526 3070 527 3073 530 3074 531 3080 532 3081 533 3085 537 3086 540 3088 542 3089 543 3092 546 3093 547 3094 548 3095 549 3097 551 3098 552 3104 554 3107 555 3111 559 3112 555 3114 537 3115 565 3116 566 3117 568 3120 569 3122 571 3124 573 3125 574 3126 575 3131 580 3132 581 3135 584 3136 585 3137 586 3139 588 3140 589 3145 626 3146 627 3147 628 3148 629 3149 630 3150 631 3151 632 3152 633 3153 634 3154 635 3155 636 3156 627 3157 626 3159 641 3160 642 3161 643 3162 642 3163 644 3164 642 3165 645 3166 642 3167 641 3169 649 3170 650 3172 653 3173 654 3179 655 3180 657 3184 658 3186 659 3187 660 3188 661 3189 662 3190 663 3191 664 3192 658 3195 667 3197 668 3198 669 3199 670 3200 671 3201 672 3202 673 3203 674 3204 667 3207 677 3209 678 3210 679 3211 680 3212 681 3213 682 3214 683 3215 677 3218 686 3220 687 3221 688 3222 689 3223 690 3224 691 3225 692 3226 686 3229 695 3231 696 3232 697 3233 698 3234 699 3235 700 3236 701 3237 695 3241 657 3243 705 3244 706 3245 707 3246 708 3247 709 3248 710 3249 711 3250 712 3251 713 3252 714 3253 706 3256 718 3257 719 3260 723 3261 724 3274 726 3275 727 3276 728 3277 729 3278 730 3279 731 3280 732 3281 733 3282 734 3283 735 3284 736 3285 737 3287 740 3288 741 3292 746 3293 747 3294 748 3300 750 3303 751 3309 752 3310 753 3313 756 3314 757 3315 758 3324 763 3325 764 3331 766 3332 767 3333 768 3336 771 3337 772 3338 773 3339 774 3342 777 3343 778 3344 777 3346 782 3347 783 3353 785 3354 786 3355 787 3356 788 3358 790 3361 793 3365 797 3366 798 3367 799 3368 800 3373 805 3374 806 3380 807 3383 855 3385 859 3386 860 3387 861 3393 863 3397 872 3398 873 3400 875 3404 876 3411 877 3414 878 3418 882 3420 875 3424 885 3425 875 3427 890 3428 891 3429 892 3431 894 3432 895 3438 896 3440 898 3441 899 3442 900 3446 904 3451 905 3452 904 3454 919 3455 920 3456 919 3458 924 3459 925 3472 926 3474 928 3475 929 3476 930 3479 933 3480 934 3486 935 3492 936 3498 937 3504 939 3505 940 3506 941 3509 944 3510 945 3511 946 3514 949 3520 950 3521 951 3523 952 3526 955 3527 956 3528 957 3532 961 3533 962 3539 963 3545 964 3547 966 3548 967 3554 968 3560 970 3561 971 3564 974 3565 975 3566 976 3567 977 3568 978 3570 979 3576 982 3577 983 3578 984 3580 986 3584 990 3585 991 3591 992 3597 993 3598 994 3601 998 3602 999 3603 1000 3609 1002 3610 1003 3615 1009 3616 1010 3617 1011 3618 1012 3619 1013 3620 1014 3621 1013 3623 1263 3624 0", {"rules.rivet", 0, "hoard.rivet", 87, "look.rivet", 139, "rivet/note.rivet", 157, "rivet/prelude.rivet", 171, "rivet/parts.rivet", 193, "market.rivet", 593, "rivet/hits.rivet", 845, "trading.rivet", 906, "screen.rivet", 1094, "main.rivet", 1260}, debug.info(1, "l") - 11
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

local function rivet_run(f: (...any) -> (), ...)
	local ok, message = pcall(f, ...)

	if not ok then
		task.spawn(error, message, 0)
	end
end

local function rivet_sort(list: { any }, before: (any, any) -> boolean)
	local n = #list

	for lo = 1, n, 16 do
		local hi = math.min(lo + 15, n)

		for i = lo + 1, hi do
			local x = list[i]
			local j = i - 1

			while j >= lo and before(x, list[j]) do
				list[j + 1] = list[j]
				j -= 1
			end

			list[j + 1] = x
		end
	end

	if n <= 16 then
		return
	end

	local from, to = list, table.create(n)
	local width = 16

	while width < n do
		for lo = 1, n, 2 * width do
			local mid = math.min(lo + width, n + 1)
			local hi = math.min(lo + 2 * width, n + 1)
			local i, j = lo, mid

			for k = lo, hi - 1 do
				if j < hi and (i >= mid or before(from[j], from[i])) then
					to[k] = from[j]
					j += 1
				else
					to[k] = from[i]
					i += 1
				end
			end
		end

		from, to = to, from
		width *= 2
	end

	if from ~= list then
		table.move(from, 1, n, 1, list)
	end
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
	rivet_set(), -- Hoard.coins
	false,
	rivet_set(), -- Hoard.necklaces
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

local rivet_names_Gem = {"Ruby", "Sapphire", "Emerald"}

local function rivet_Vein_gem(i: Instance): any
	local v = i:GetAttribute("gem")
	local c = if type(v) == "string" then table.find(rivet_names_Gem, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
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

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_synced_diggers = Instance.new("RemoteEvent")
remote_synced_diggers.Name = "synced_diggers"
remote_synced_diggers.Parent = rivet_remotes
local remote_input_Hands_work = Instance.new("RemoteEvent")
remote_input_Hands_work.Name = "input Hands.work"
remote_input_Hands_work.Parent = rivet_remotes
local remote_input_Hands_swap = Instance.new("RemoteEvent")
remote_input_Hands_swap.Name = "input Hands.swap"
remote_input_Hands_swap.Parent = rivet_remotes
local remote_input_Hands_accept = Instance.new("RemoteEvent")
remote_input_Hands_accept.Name = "input Hands.accept"
remote_input_Hands_accept.Parent = rivet_remotes
local remote_input_Hands_decline = Instance.new("RemoteEvent")
remote_input_Hands_decline.Name = "input Hands.decline"
remote_input_Hands_decline.Parent = rivet_remotes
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

	@native function rivet_pack.synced_diggers(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 1 > room then
				grow(at + 1)
			end

			buffer.writeu8(out, at, v3.gem)
			at += 1
		end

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

local input_Hands = rivet_heard({
	{ "work", "Bool", "presses", remote_input_Hands_work, nil, 1 },
	{ "swap", "Bool", "presses", remote_input_Hands_swap, nil, 2 },
	{ "accept", "Bool", "presses", remote_input_Hands_accept, nil, 3 },
	{ "decline", "Bool", "presses", remote_input_Hands_decline, nil, 4 },
})

rivet_said[1] = {"Hands.work.Pressed", false}
rivet_said[2] = {"Hands.swap.Pressed", false}
rivet_said[3] = {"Hands.accept.Pressed", false}
rivet_said[4] = {"Hands.decline.Pressed", false}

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

local function rivet_mirror_kind(kind: any, name: string, fields: { any })
	kind.fields = fields
	kind.saves = kind.of
	kind.changed = {}
	kind.sent = setmetatable({}, { __mode = "k" })
	kind.changed_all = false
	kind.remote = rivet_mirror_remote(name)

	kind.added:Connect(function(_, record)
		rivet_dirty(kind, record)
	end)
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

	-- Trades. Each is a key in the RivetTrades store: "pending" until both
	-- saves are written holding the trade, then "done", or "undone" by this
	-- server when a save could not be written, or by another that loads one
	-- of the saves first. A save holding a trade reads as it was before it
	-- unless the trade is done; a "done" key is removed once set, and a key
	-- that isn't there counts as done. So wherever a server stops, both
	-- saves hold the trade or neither does.
	local function same(a: any, b: any): boolean
		if a == b then
			return true
		elseif type(a) ~= "table" or type(b) ~= "table" then
			return false
		end

		for k, v in a do
			if not same(v, b[k]) then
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

	-- What encoded gives for a field no save can hold: not false, which a
	-- bool field holds.
	local UNFIT = {}

	-- Each field as a save holds it, UNFIT for one no save can hold.
	local function encoded(saved, record)
		local out = {}

		for _, field in saved.fields do
			local v = record[field[1]]

			if v == nil then
				out[field[1]] = nil
			else
				local fits, value = rivet_encode(field[2], v)
				out[field[1]] = if fits then value else UNFIT
			end
		end

		return out
	end

	-- What a change did to one save: the fields it changed, as they were.
	local function changes(saved, record, before)
		local after = encoded(saved, record)
		local changed, kept, cleared = {}, {}, {}

		for _, field in saved.fields do
			local name = field[1]
			local was, now = before[name], after[name]

			if was ~= UNFIT and now ~= UNFIT and not same(was, now) then
				changed[name] = true

				if was == nil then
					table.insert(cleared, name)
				else
					kept[name] = was
				end
			end
		end

		return { changed = changed, before = kept, cleared = cleared, marked = false, id = "" }
	end

	local function put_back(saved, record, trade)
		local any = false

		for _, field in saved.fields do
			local name = field[1]

			if trade.changed[name] then
				any = true
				local was = trade.before[name]

				if was == nil then
					record[name] = nil
				else
					local _, value = rivet_decode(field[2], was)
					record[name] = value
				end
			end
		end

		if any then
			if saved.touched then
				saved.touched()
			end

			if saved.mirror then
				saved.mirror(saved, record)
			end
		end
	end

	-- Ends a trade in RivetTrades: done when `keep`, else undone, unless
	-- another server undid it first. Asks again until it hears.
	local function settle(id: string, keep: boolean, at: number): string
		while true do
			local status, changed = nil, false

			local ok = attempt(function()
				trade_store():UpdateAsync(id, function(old)
					status, changed = old, false

					if old == "pending" then
						status, changed = if keep then "done" else "undone", true
						return status
					end

					return nil
				end)
			end, at)

			if ok then
				if changed then
					wrote(at)
				end

				if status ~= "undone" then
					if changed then
						task.spawn(function()
							if attempt(function()
								trade_store():RemoveAsync(id)
							end, at) then
								wrote(at)
							end
						end)
					end

					return "done"
				end

				return "undone"
			end

			task.wait(5)
		end
	end

	local function trade(saved, a: Player, b: Player, change: (any, any) -> ()): boolean
		if a == b then
			return false
		end

		-- One trade at a time for each save.
		while true do
			local sa, sb = saved.sessions[a], saved.sessions[b]

			if sa == nil or sb == nil or not sa.live or not sb.live or sa.final or sb.final then
				return false
			end

			if sa.trade == nil and sb.trade == nil then
				break
			end

			task.wait()
		end

		local sa, sb = saved.sessions[a], saved.sessions[b]
		local ra, rb = sa.record, sb.record
		local ea, eb = encoded(saved, ra), encoded(saved, rb)
		local ran, err = pcall(change, ra, rb)
		local ta, tb = changes(saved, ra, ea), changes(saved, rb, eb)

		if not ran then
			put_back(saved, ra, ta)
			put_back(saved, rb, tb)
			error(err, 0)
		end

		-- A trade that changes nothing was refused by its own lines.
		if next(ta.changed) == nil and next(tb.changed) == nil then
			return false
		end

		local at = crash.epoch
		local id = HttpService:GenerateGUID(false)
		ta.id, tb.id = id, id
		sa.trade, sb.trade = ta, tb

		local function finish(kept: boolean): boolean
			if not kept then
				put_back(saved, ra, ta)
				put_back(saved, rb, tb)
			end

			sa.trade, sb.trade = nil, nil
			return kept
		end

		if not attempt(function()
			trade_store():SetAsync(id, "pending")
		end, at) then
			return finish(false)
		end

		wrote(at)
		ta.marked, tb.marked = true, true
		local written, left = 0, 2

		for _, side in { { a, sa }, { b, sb } } do
			task.spawn(function()
				if save_now(saved, side[1], side[2]) then
					written += 1
				end

				left -= 1
			end)
		end

		while left > 0 do
			task.wait()
		end

		return finish(settle(id, written == 2, at) == "done")
	end

	for _, saved in kinds do
		saved.trade = trade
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

local Hoard = rivet_saved("Hoard", function()
	return {necklaces = 0, coins = 0, gem = nil, gems = {}, swaps = 0}
end, {
	{"necklaces", "int", nil},
	{"coins", "int", nil},
	{"gem", {maybe = {cases = {"Ruby", "Sapphire", "Emerald"}}}, nil},
	{"gems", {key = {cases = {"Ruby", "Sapphire", "Emerald"}}, map = "int"}, nil},
	{"swaps", "int", nil},
}, rivet_dirty, function() rivet_show_sets(nil, nil, rivet_shows[3], rivet_shows[5]) end)

Hoard.remote = rivet_mirror_remote("Hoard")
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

local Trader = rivet_per_player(function()
	return {from = nil, offered = ""}
end, { "from", "offered" })

rivet_mirror_kind(Trader, "Trader", {
	{"offered", "string", nil},
})

rivet_per_player_start()
local player_of

@native local function Gem_name(self: number, count: number)
	if count == 1 then
		local _1

		if self == 0 then
			_1 = "a Ruby"
		elseif self == 1 then
			_1 = "a Sapphire"
		else
			_1 = "an Emerald"
		end

		return _1
	end

	if self == 0 then
		return `{count} Rubies`
	elseif self == 1 then
		return `{count} Sapphires`
	else
		return `{count} Emeralds`
	end
end

local START: vector = Vector3.new(0, 3, 30)

@native local function held(bag: {any}, gem: number)
	return bag[gem] or 0
end

local function can_make(bag: {any})
	local _2 = {0, 1, 2}
	local _3 = nil

	for _, gem: number in _2 do
		if held(bag, gem) < 2 then
			_3 = gem
			break
		end
	end

	return _3 == nil
end

@native local function least_dug(digging: {any})
	local best: number = 0
	local fewest: number = #digging + 1

	for gem: number = 0, 2 do
		local _4 = {}
		local _5 = 0

		for _, g: number in digging do
			if g == gem then
				_5 += 1
				_4[_5] = g
			end
		end

		local count: number = #_4

		if count < fewest then
			best = gem
			fewest = count
		end
	end

	return best
end

@native local function wanted(bag: {any}, own: number)
	local best: number = own
	local fewest: number = 0

	for gem: number = 0, 2 do
		if gem ~= own and (best == own or held(bag, gem) < fewest) then
			best = gem
			fewest = held(bag, gem)
		end
	end

	return best
end

Hoard.loaded:Connect(rivet_thread("`on` at hoard.rivet:4", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _6 = Instance.new("Folder")
		_6.Name = "leaderstats"
		_6.Parent = rivet_player
		rivet_board = _6
	end

	do
		local _7 = Instance.new("IntValue")
		_7.Name = "Necklaces"

		local function _8()
			_7.Value = rivet_it.necklaces
		end

		rivet_follow(_7, _8, rivet_shows[5])
		_7.Parent = rivet_board
	end

	do
		local _9 = Instance.new("IntValue")
		_9.Name = "Coins"

		local function _10()
			_9.Value = rivet_it.coins
		end

		rivet_follow(_9, _10, rivet_shows[3])
		_9.Parent = rivet_board
	end
end, true))

local diggers: {any} = {}
rivet_syncs[1] = rivet_sync(function() return diggers end, function(v) remote_synced_diggers:FireAllClients(rivet_pack.synced_diggers(v)) end, function(p, v) remote_synced_diggers:FireClient(p, rivet_pack.synced_diggers(v)) end)

Hoard.loaded:Connect(rivet_thread("`on` at hoard.rivet:25", function(player, hoard: {any})
	local gem: number = hoard.gem

	if gem == nil then
		local _11 = diggers
		local _12 = table.create(#_11)

		for _13, d: {any} in _11 do
			_12[_13] = d.gem
		end

		gem = least_dug(_12)
	end

	hoard.gem = gem
	rivet_dirty(Hoard, hoard)
	table.insert(diggers, {name = player.Name, gem = gem})
	rivet_synced(1)
end, true))

Players.PlayerRemoving:Connect(rivet_thread("`on` at hoard.rivet:31", @native function(player)
	do
		local _14 = diggers
		local _15 = 0

		for _16 = 1, #_14 do
			local d = _14[_16]

			if d.name ~= player.Name then
				_15 += 1
				_14[_15] = d
			end
		end

		for _16 = #_14, _15 + 1, -1 do
			_14[_16] = nil
		end
	end

	rivet_synced(1)
end, true))

@native local function add(hoard: {any}, gem: number, count: number)
	local hoard_gems: {any} = hoard.gems
	hoard_gems[gem] = held(hoard_gems, gem) + count
	rivet_dirty(Hoard, hoard)
end

@native local function make_necklace(hoard: {any})
	if not can_make(hoard.gems) then
		return false
	end

	for gem: number = 0, 2 do
		add(hoard, gem, -2)
	end

	hoard.necklaces += 1
	rivet_show(rivet_shows[5])
	rivet_dirty(Hoard, hoard)
	hoard.coins += 30
	rivet_show(rivet_shows[3])
	rivet_dirty(Hoard, hoard)
	return true
end

local STONE: Color3 = Color3.fromRGB(196, 178, 150)
local SAND: Color3 = Color3.fromRGB(226, 206, 160)
local WOOD: Color3 = Color3.fromRGB(122, 84, 52)
local CLOTH: Color3 = Color3.fromRGB(176, 60, 66)
local PANEL: Color3 = Color3.fromRGB(30, 26, 36)
local LIGHT: Color3 = Color3.fromRGB(246, 240, 226)
local DIM: Color3 = Color3.fromRGB(160, 154, 146)
local GOLD: Color3 = Color3.fromRGB(255, 206, 84)

@native local function gem_colour(gem: number)
	if gem == 0 then
		return Color3.fromRGB(224, 40, 70)
	elseif gem == 1 then
		return Color3.fromRGB(50, 96, 230)
	else
		return Color3.fromRGB(40, 190, 110)
	end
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

local part_hearers: {any} = {}
local parts_beat = nil
local parts_clock: number = 0
local roots_last: {any} = {}
local roots_spare: {any} = {}
local stays_ending: {any} = {}
local stays_coming: {any} = {}

@native local function body_box(player)
	if player.Presence ~= Enum.PlayerPresence.Connected then
		return nil
	end

	local body, _17, _18 = rivet_is_Character(player.Character, false)

	if body == nil then
		return nil
	end

	local body_Humanoid = _17

	if body_Humanoid.Health <= 0 then
		return nil
	end

	local root = _18
	local size: vector = root.Size
	local legs: number = body_Humanoid.HipHeight

	if legs <= 0 then
		legs = 2
	end

	local size_Y: number = size.Y
	local down: number = size_Y / 2 + legs + 0.5
	local up: number = size_Y / 2 + 1.5
	local half: vector = Vector3.new(size.X / 2, (up + down) / 2, size.Z / 2)
	return {player = player, at = root.CFrame * CFrame.new(0, (up - down) / 2, 0), half = half, reach = vector.magnitude(half), root = root, moved = nil}
end

@native local function boxes_overlap(a: CFrame, ha: vector, b: CFrame, hb: vector)
	local a0: vector, a1: vector, a2: vector = a.RightVector, a.UpVector, a.LookVector
	local b0: vector, b1: vector, b2: vector = b.RightVector, b.UpVector, b.LookVector
	local r00: number, r01: number, r02: number = vector.dot(a0, b0), vector.dot(a0, b1), vector.dot(a0, b2)
	local r10: number, r11: number, r12: number = vector.dot(a1, b0), vector.dot(a1, b1), vector.dot(a1, b2)
	local r20: number, r21: number, r22: number = vector.dot(a2, b0), vector.dot(a2, b1), vector.dot(a2, b2)
	local q00: number, q01: number, q02: number = math.abs(r00) + 1e-5, math.abs(r01) + 1e-5, math.abs(r02) + 1e-5
	local q10: number, q11: number, q12: number = math.abs(r10) + 1e-5, math.abs(r11) + 1e-5, math.abs(r12) + 1e-5
	local q20: number, q21: number, q22: number = math.abs(r20) + 1e-5, math.abs(r21) + 1e-5, math.abs(r22) + 1e-5
	local d: vector = b.Position - a.Position
	local t0: number, t1: number, t2: number = vector.dot(d, a0), vector.dot(d, a1), vector.dot(d, a2)
	local x0: number, x1: number, x2: number = ha.X, ha.Y, ha.Z
	local y0: number, y1: number, y2: number = hb.X, hb.Y, hb.Z
	return not (math.abs(t0) > x0 + y0 * q00 + y1 * q01 + y2 * q02 or math.abs(t1) > x1 + y0 * q10 + y1 * q11 + y2 * q12 or math.abs(t2) > x2 + y0 * q20 + y1 * q21 + y2 * q22 or math.abs(t0 * r00 + t1 * r10 + t2 * r20) > x0 * q00 + x1 * q10 + x2 * q20 + y0 or math.abs(t0 * r01 + t1 * r11 + t2 * r21) > x0 * q01 + x1 * q11 + x2 * q21 + y1 or math.abs(t0 * r02 + t1 * r12 + t2 * r22) > x0 * q02 + x1 * q12 + x2 * q22 + y2 or math.abs(t2 * r10 - t1 * r20) > x1 * q20 + x2 * q10 + y1 * q02 + y2 * q01 or math.abs(t2 * r11 - t1 * r21) > x1 * q21 + x2 * q11 + y0 * q02 + y2 * q00 or math.abs(t2 * r12 - t1 * r22) > x1 * q22 + x2 * q12 + y0 * q01 + y1 * q00 or math.abs(t0 * r20 - t2 * r00) > x0 * q20 + x2 * q00 + y1 * q12 + y2 * q11 or math.abs(t0 * r21 - t2 * r01) > x0 * q21 + x2 * q01 + y0 * q12 + y2 * q10 or math.abs(t0 * r22 - t2 * r02) > x0 * q22 + x2 * q02 + y0 * q11 + y1 * q10 or math.abs(t1 * r00 - t0 * r10) > x0 * q10 + x1 * q00 + y1 * q22 + y2 * q21 or math.abs(t1 * r01 - t0 * r11) > x0 * q11 + x1 * q01 + y0 * q22 + y2 * q20 or math.abs(t1 * r02 - t0 * r12) > x0 * q12 + x1 * q02 + y0 * q21 + y1 * q20)
end

@native local function box_sweeps(a: CFrame, ha: vector, b: CFrame, hb: vector, d: vector)
	local a0: vector, a1: vector, a2: vector = a.RightVector, a.UpVector, a.LookVector
	local b0: vector, b1: vector, b2: vector = b.RightVector, b.UpVector, b.LookVector
	local r00: number, r01: number, r02: number = vector.dot(a0, b0), vector.dot(a0, b1), vector.dot(a0, b2)
	local r10: number, r11: number, r12: number = vector.dot(a1, b0), vector.dot(a1, b1), vector.dot(a1, b2)
	local r20: number, r21: number, r22: number = vector.dot(a2, b0), vector.dot(a2, b1), vector.dot(a2, b2)
	local q00: number, q01: number, q02: number = math.abs(r00) + 1e-5, math.abs(r01) + 1e-5, math.abs(r02) + 1e-5
	local q10: number, q11: number, q12: number = math.abs(r10) + 1e-5, math.abs(r11) + 1e-5, math.abs(r12) + 1e-5
	local q20: number, q21: number, q22: number = math.abs(r20) + 1e-5, math.abs(r21) + 1e-5, math.abs(r22) + 1e-5
	local c: vector = b.Position - d / 2 - a.Position
	local t0: number, t1: number, t2: number = vector.dot(c, a0), vector.dot(c, a1), vector.dot(c, a2)
	local u0: number, u1: number, u2: number = vector.dot(d, a0) / 2, vector.dot(d, a1) / 2, vector.dot(d, a2) / 2
	local v0: number, v1: number, v2: number = vector.dot(d, b0) / 2, vector.dot(d, b1) / 2, vector.dot(d, b2) / 2
	local x0: number, x1: number, x2: number = ha.X, ha.Y, ha.Z
	local y0: number, y1: number, y2: number = hb.X, hb.Y, hb.Z
	local by_faces: boolean = math.abs(t0) > x0 + y0 * q00 + y1 * q01 + y2 * q02 + math.abs(u0) or math.abs(t1) > x1 + y0 * q10 + y1 * q11 + y2 * q12 + math.abs(u1) or math.abs(t2) > x2 + y0 * q20 + y1 * q21 + y2 * q22 + math.abs(u2) or math.abs(t0 * r00 + t1 * r10 + t2 * r20) > x0 * q00 + x1 * q10 + x2 * q20 + y0 + math.abs(v0) or math.abs(t0 * r01 + t1 * r11 + t2 * r21) > x0 * q01 + x1 * q11 + x2 * q21 + y1 + math.abs(v1) or math.abs(t0 * r02 + t1 * r12 + t2 * r22) > x0 * q02 + x1 * q12 + x2 * q22 + y2 + math.abs(v2) or math.abs(t2 * r10 - t1 * r20) > x1 * q20 + x2 * q10 + y1 * q02 + y2 * q01 + math.abs(u2 * r10 - u1 * r20) or math.abs(t2 * r11 - t1 * r21) > x1 * q21 + x2 * q11 + y0 * q02 + y2 * q00 + math.abs(u2 * r11 - u1 * r21) or math.abs(t2 * r12 - t1 * r22) > x1 * q22 + x2 * q12 + y0 * q01 + y1 * q00 + math.abs(u2 * r12 - u1 * r22) or math.abs(t0 * r20 - t2 * r00) > x0 * q20 + x2 * q00 + y1 * q12 + y2 * q11 + math.abs(u0 * r20 - u2 * r00) or math.abs(t0 * r21 - t2 * r01) > x0 * q21 + x2 * q01 + y0 * q12 + y2 * q10 + math.abs(u0 * r21 - u2 * r01) or math.abs(t0 * r22 - t2 * r02) > x0 * q22 + x2 * q02 + y0 * q11 + y1 * q10 + math.abs(u0 * r22 - u2 * r02) or math.abs(t1 * r00 - t0 * r10) > x0 * q10 + x1 * q00 + y1 * q22 + y2 * q21 + math.abs(u1 * r00 - u0 * r10) or math.abs(t1 * r01 - t0 * r11) > x0 * q11 + x1 * q01 + y0 * q22 + y2 * q20 + math.abs(u1 * r01 - u0 * r11) or math.abs(t1 * r02 - t0 * r12) > x0 * q12 + x1 * q02 + y0 * q21 + y1 * q20 + math.abs(u1 * r02 - u0 * r12)

	if by_faces then
		return false
	end

	local n: number = (math.abs(u0) + math.abs(u1) + math.abs(u2)) * 1e-5
	local by_way: boolean = math.abs(u1 * t2 - u2 * t1) > x1 * math.abs(u2) + x2 * math.abs(u1) + y0 * math.abs(u1 * r20 - u2 * r10) + y1 * math.abs(u1 * r21 - u2 * r11) + y2 * math.abs(u1 * r22 - u2 * r12) + n or math.abs(u2 * t0 - u0 * t2) > x0 * math.abs(u2) + x2 * math.abs(u0) + y0 * math.abs(u2 * r00 - u0 * r20) + y1 * math.abs(u2 * r01 - u0 * r21) + y2 * math.abs(u2 * r02 - u0 * r22) + n or math.abs(u0 * t1 - u1 * t0) > x0 * math.abs(u1) + x1 * math.abs(u0) + y0 * math.abs(u0 * r10 - u1 * r00) + y1 * math.abs(u0 * r11 - u1 * r01) + y2 * math.abs(u0 * r12 - u1 * r02) + n

	if by_way then
		return false
	end

	local w00: number, w10: number, w20: number = v1 * r02 - v2 * r01, v1 * r12 - v2 * r11, v1 * r22 - v2 * r21
	local w01: number, w11: number, w21: number = v2 * r00 - v0 * r02, v2 * r10 - v0 * r12, v2 * r20 - v0 * r22
	local w02: number, w12: number, w22: number = v0 * r01 - v1 * r00, v0 * r11 - v1 * r10, v0 * r21 - v1 * r20
	return not (math.abs(t0 * w00 + t1 * w10 + t2 * w20) > x0 * math.abs(w00) + x1 * math.abs(w10) + x2 * math.abs(w20) + y1 * math.abs(v2) + y2 * math.abs(v1) + n or math.abs(t0 * w01 + t1 * w11 + t2 * w21) > x0 * math.abs(w01) + x1 * math.abs(w11) + x2 * math.abs(w21) + y0 * math.abs(v2) + y2 * math.abs(v0) + n or math.abs(t0 * w02 + t1 * w12 + t2 * w22) > x0 * math.abs(w02) + x1 * math.abs(w12) + x2 * math.abs(w22) + y0 * math.abs(v1) + y1 * math.abs(v0) + n)
end

@native local function body_boxes()
	local seen: {any} = roots_spare
	local bodies: {any} = {}

	for _, player in Players:GetPlayers() do
		local b: {any} = body_box(player)

		if b == nil then
			continue
		end

		local here: vector = b.at.Position
		local b_root = b.root
		local was: {any} = roots_last[b_root] or {at = here, since = parts_clock, speed = 0}
		local was_at: vector = was.at

		if here ~= was_at then
			local d: vector = here - was_at
			local far: number = vector.magnitude(d)
			local speed: number = 0
			local b_half: vector = b.half

			if far > math.min(b_half.X, b_half.Y, b_half.Z) then
				speed = vector.magnitude(b_root.AssemblyLinearVelocity)

				if far <= math.max(speed, was.speed) * (parts_clock - was.since) * 1.5 then
					b.moved = d
				end
			end

			was.at = here
			was.since = parts_clock
			was.speed = speed
		end

		seen[b_root] = was
		table.insert(bodies, b)
	end

	roots_spare = roots_last
	roots_last = seen
	table.clear(roots_spare)
	return bodies
end

@native local function parts_frame(dt: number)
	parts_clock += dt
	local bodies: {any} = body_boxes()

	for part, heard: {any} in part_hearers do
		local now: {any} = {}
		local crossed: {any}? = nil

		if part:IsDescendantOf(workspace) then
			local at: CFrame = part.CFrame
			local half: vector = part.Size / 2
			local middle: vector = at.Position
			local reach: number = vector.magnitude(half)

			for _, b: {any} in bodies do
				local b_at_: CFrame = b.at
				local b_at_Position: vector = b_at_.Position
				local b_reach: number = b.reach
				local near: boolean = vector.magnitude(middle - b_at_Position) <= b_reach + reach

				if near and boxes_overlap(at, half, b_at_, b.half) then
					now[b.player] = true
				else
					local d: vector? = b.moved

					if d ~= nil then
						local swept: boolean = vector.magnitude(middle - b_at_Position + d / 2) <= b_reach + reach + vector.magnitude(d) / 2

						if swept and box_sweeps(at, half, b_at_, b.half, d) then
							local more: {any} = crossed or {}
							more[b.player] = true
							crossed = more
						end
					end
				end
			end
		end

		for _, h: {any} in heard do
			if not h.live then
				continue
			end

			local passed: {any}? = crossed

			if passed ~= nil then
				local h_inside: {any} = h.inside

				for _, b: {any} in bodies do
					local b_player = b.player

					if passed[b_player] ~= nil and h_inside[b_player] == nil then
						table.insert(stays_coming, {h = h, part = part, player = b_player, through = true})
					end
				end
			end

			local h_inside_: {any} = h.inside

			for player, stay in h_inside_ do
				if not (now[player] ~= nil) then
					h_inside_[player] = nil
					table.insert(stays_ending, stay)
				end
			end

			for _, b: {any} in bodies do
				local b_player_ = b.player

				if now[b_player_] ~= nil and h_inside_[b_player_] == nil then
					table.insert(stays_coming, {h = h, part = part, player = b_player_, through = false})
				end
			end
		end
	end

	for _, stay in stays_ending do
		rivet_life_end(stay)
	end

	table.clear(stays_ending)

	for _, c: {any} in stays_coming do
		local c_h: {any} = c.h

		if c_h.live and c_h.inside[c.player] == nil and c.part.Parent ~= nil then
			local stay = rivet_life(c.part)
			local c_h_: {any} = c.h
			local run = c_h_.heard

			if not c.through then
				c_h_.inside[c.player] = stay
			end

			task.spawn(rivet_thread("`spawn` at rivet/parts.rivet:303", function()
				rivet_run(run, c.player, stay)
			end))

			if c.through then
				rivet_life_end(stay)
			end
		end
	end

	table.clear(stays_coming)
end

@native local function drop_hearer(part, h: {any})
	if not h.live then
		return
	end

	h.live = false

	for player, stay in table.clone(h.inside) do
		h.inside[player] = nil
		rivet_life_end(stay)
	end

	local heard: {any} = part_hearers[part]

	if heard == nil then
		return
	end

	do
		local _19 = 0

		for _20 = 1, #heard do
			local x = heard[_20]

			if x ~= h then
				_19 += 1
				heard[_19] = x
			end
		end

		for _20 = #heard, _19 + 1, -1 do
			heard[_20] = nil
		end
	end

	if #heard == 0 then
		part_hearers[part] = nil
	end

	if next(part_hearers) == nil then
		local it = parts_beat

		if it ~= nil then
			rivet_life_end(it)
		end

		parts_beat = nil
		table.clear(roots_last)
	end
end

@native local function BasePart_players(self)
	local out: {any} = {}

	if not self:IsDescendantOf(workspace) then
		return out
	end

	local at: CFrame = self.CFrame
	local half: vector = self.Size / 2
	local middle: vector = at.Position
	local reach: number = vector.magnitude(half)

	for _, player in Players:GetPlayers() do
		local b: {any} = body_box(player)

		if b == nil then
			continue
		end

		local b_at: CFrame = b.at

		if vector.magnitude(middle - b_at.Position) <= b.reach + reach and boxes_overlap(at, half, b_at, b.half) then
			table.insert(out, player)
		end
	end

	return out
end

local function BasePart_entered(self, heard, life)
	local h: {any} = {heard = heard, inside = {}, live = true}
	local part = self
	local mine: {any}? = part_hearers[part]

	if mine ~= nil then
		table.insert(mine, h)
	else
		part_hearers[part] = {h}

		part.Destroying:Connect(rivet_thread("`on` at rivet/parts.rivet:380", @native function()
			for _, x: {any} in table.clone(part_hearers[part] or {}) do
				drop_hearer(part, x)
			end
		end, true))
	end

	life:Connect(rivet_thread("`on` at rivet/parts.rivet:387", function()
		drop_hearer(part, h)
	end, true))

	if parts_beat == nil then
		local b = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
		parts_beat = b

		rivet_tie(RunService.Heartbeat:Connect(rivet_thread("`on` at rivet/parts.rivet:395", @native function(dt: number)
			parts_frame(dt)
		end, true)), b)
	end
end

local function area(name: string, size: vector, at: vector, parent)
	local _21 = Instance.new("Part")
	_21.Name = name
	_21.Size = size
	_21.CFrame = CFrame.new(at)
	_21.Transparency = 1
	_21.Anchored = true
	_21.CanCollide = false
	_21.CanQuery = false
	_21.CanTouch = false
	_21.Parent = parent
	return _21
end

@native local function vein_at(gem: number)
	if gem == 0 then
		return Vector3.new(-40, 0.5, -30)
	elseif gem == 1 then
		return Vector3.new(0, 0.5, -48)
	else
		return Vector3.new(40, 0.5, -30)
	end
end

local BENCH_AT: vector = Vector3.new(-30, 3, 20)
local STALL_AT: vector = Vector3.new(30, 3, 20)

@native local function build_market()
	local it_ = workspace:FindFirstChild("Baseplate")

	if it_ ~= nil then
		it_:Destroy()
	end

	Lighting.ClockTime = 16
	local square = Instance.new("Model")
	square.Name = "Bazaar"

	do
		do
			local _22 = Instance.new("Part")
			_22.Name = "Square"
			_22.Size = Vector3.new(140, 2, 140)
			_22.CFrame = CFrame.new(0, -1, 0)
			_22.Color = SAND
			_22.Material = Enum.Material.Sand
			_22.Anchored = true
			_22.Parent = square
		end

		do
			local _23 = Instance.new("SpawnLocation")
			_23.Name = "Start"
			_23.Size = Vector3.new(10, 1, 10)
			_23.CFrame = CFrame.new(START + Vector3.new(0, -2.5, 0))
			_23.Color = STONE
			_23.Material = Enum.Material.Cobblestone
			_23.Anchored = true
			_23.Neutral = true
			_23.Parent = square
		end

		do
			local _24 = Instance.new("Part")
			_24.Name = "Workbench"
			_24.Size = Vector3.new(8, 3, 4)
			_24.CFrame = CFrame.new(BENCH_AT + Vector3.new(0, -1.5, -4))
			_24.Color = WOOD
			_24.Material = Enum.Material.Wood
			_24.Anchored = true
			_24.Parent = square
		end

		do
			local _25 = Instance.new("Part")
			_25.Name = "Awning"
			_25.Size = Vector3.new(10, 0.4, 6)
			_25.CFrame = CFrame.new(STALL_AT + Vector3.new(0, 6, -4))
			_25.Color = CLOTH
			_25.Material = Enum.Material.Fabric
			_25.Anchored = true
			_25.Parent = square
		end

		do
			local _26 = Instance.new("Part")
			_26.Name = "Counter"
			_26.Size = Vector3.new(8, 3, 2)
			_26.CFrame = CFrame.new(STALL_AT + Vector3.new(0, -1.5, -5))
			_26.Color = WOOD
			_26.Material = Enum.Material.Wood
			_26.Anchored = true
			_26.Parent = square
		end
	end

	square.Parent = workspace

	for gem: number = 0, 2 do
		local _27 = Instance.new("Part")
		_27.Name = Gem_name(gem, 2) .. " vein"
		_27.Size = Vector3.new(16, 1, 16)
		_27.CFrame = CFrame.new(vein_at(gem))
		_27.Color = gem_colour(gem)
		_27.Material = Enum.Material.Glass
		_27.Transparency = 0.2
		_27.Anchored = true
		_27.Parent = square
		rivet_tag(_27, "Vein", "gem", rivet_names_Gem[gem + 1])
	end

	rivet_tag(area("Bench", Vector3.new(12, 6, 10), BENCH_AT, square), "Bench")
	rivet_tag(area("Stall", Vector3.new(12, 6, 10), STALL_AT, square), "Stall")
end

local function sparkle(player, gem: number)
	local root
	local it__ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it__ ~= nil then
		root = rivet_child_sure(it__, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	local flash = Instance.new("Part")
	flash.Name = "Gem"
	flash.Shape = Enum.PartType.Ball
	flash.Size = Vector3.new(1, 1, 1)
	flash.CFrame = CFrame.new(root.Position + Vector3.new(0, 4, 0))
	flash.Color = gem_colour(gem)
	flash.Material = Enum.Material.Neon
	flash.Anchored = true
	flash.CanCollide = false
	flash.CanQuery = false
	flash.CanTouch = false
	flash.Parent = workspace

	task.delay(0.6, rivet_thread("`after` at market.rivet:147", function()
		flash:Destroy()
	end, true))
end

rivet_tag_signal("Vein", "Part", true):Connect(rivet_thread("`on` at market.rivet:153", function(vein)
	local _28 = rivet_thread("`entered` at market.rivet:154", function(player, stay)
		local hoard: {any} = Hoard.saves[player]

		if hoard == nil then
			return
		end

		local hoard_gem: number? = hoard.gem

		if hoard_gem ~= rivet_Vein_gem(vein) then
			local own: number = hoard_gem

			if own == nil then
				return
			end

			remote_tell:FireClient(player, `You dig {rivet_rich(Gem_name(own, 2))}, in their vein`)
			return
		end

		local _29 = rivet_thread("`every` at market.rivet:163", function()
			add(hoard, rivet_Vein_gem(vein), 1)
			sparkle(player, rivet_Vein_gem(vein))
		end, true)

		every(2, _29, stay)
	end, true)

	BasePart_entered(vein, _28, rivet_life(vein))
end, true))

local function barter(player, hoard: {any})
	local own: number = hoard.gem

	if own == nil then
		return
	end

	if held(hoard.gems, own) < 3 then
		remote_tell:FireClient(player, `The merchant takes {rivet_rich(Gem_name(own, 3))} for one of another`)
		return
	end

	local gem: number = wanted(hoard.gems, own)
	add(hoard, own, -3)
	add(hoard, gem, 1)
	remote_tell:FireClient(player, `The merchant gave you {rivet_rich(Gem_name(gem, 1))} for {rivet_rich(Gem_name(own, 3))}`)
end

local function stands_in(player, area_)
	return table.find(BasePart_players(area_), player) ~= nil
end

input_Hands.work.Pressed:Connect(rivet_thread("`on` at market.rivet:189", @native function(player)
	local hoard: {any} = Hoard.saves[player]

	if hoard == nil then
		return
	end

	for _, bench in rivet_tagged("Bench", "Part") do
		if stands_in(player, bench) then
			if make_necklace(hoard) then
				remote_tell:FireClient(player, `You made a necklace: {hoard.necklaces} so far`)
			else
				remote_tell:FireClient(player, "A necklace takes two of every gem")
			end

			return
		end
	end

	for _, stall in rivet_tagged("Stall", "Part") do
		if stands_in(player, stall) then
			barter(player, hoard)
			return
		end
	end
end, true, nil, 1))

local function put(player, at: vector)
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return
	end

	body:PivotTo(CFrame.new(at))
end

local params: RaycastParams = RaycastParams.new()

local function ray(from: vector, to: vector, except: {any})
	params.ExcludeInstances = except
	local found: RaycastResult = workspace:Raycast(from, to - from, params)

	if found == nil then
		return nil
	end

	local found_Instance = found.Instance
	return {part = found_Instance, at = found.Position, normal = found.Normal, player = player_of(found_Instance)}
end

@native function player_of(part)
	local at = part.Parent

	while true do
		local here = at

		if here ~= nil then
			local body = here

			if not body:IsA("Model") then
				body = nil
			end

			if body ~= nil then
				local player = Players:GetPlayerFromCharacter(body)

				if player ~= nil then
					return player
				end
			end

			at = here.Parent
		else
			break
		end
	end

	return nil
end

@native local function players_near(at: vector, reach: number, except: {any})
	local near: {any} = {}
	local away: {any} = {}

	for _, player in rivet_playing() do
		local body, _30, _31 = rivet_is_Character(player.Character, false)

		if body == nil then
			continue
		end

		local distance: number = vector.magnitude(_31.Position - at)

		if distance <= reach and _30.Health > 0 and not (table.find(except, player) ~= nil) then
			table.insert(near, player)
			away[player] = distance
		end
	end

	local function _32(a, b)
		return (away[a] or error("`away[a]` is nil")) < (away[b] or error("`away[b]` is nil"))
	end

	rivet_sort(near, _32)
	return near
end

local function swap_text(give: number, get: number)
	return Gem_name(give, 1) .. " for " .. Gem_name(get, 1)
end

input_Hands.swap.Pressed:Connect(rivet_thread("`on` at trading.rivet:18", function(player)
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

	local near: {any} = players_near(root.Position, 16, {player})

	if #near == 0 then
		remote_tell:FireClient(player, "Stand near someone to offer a swap")
		return
	end

	local to = near[1]
	local mine: {any} = Hoard.saves[player]

	if mine == nil then
		return
	end

	local theirs: {any} = Hoard.saves[to]

	if theirs == nil then
		return
	end

	local give: number = mine.gem

	if give == nil then
		return
	end

	local get: number = theirs.gem

	if get == nil then
		return
	end

	if give == get then
		remote_tell:FireClient(player, `{rivet_rich(to.Name)} digs {rivet_rich(Gem_name(get, 2))} too`)
		return
	end

	if held(mine.gems, give) < 1 then
		remote_tell:FireClient(player, `Dig {rivet_rich(Gem_name(give, 1))} to offer first`)
		return
	end

	local trader: {any} = Trader.of[to]

	if trader == nil then
		return
	end

	trader.from = player
	trader.offered = player.Name .. " offers " .. swap_text(give, get)
	rivet_dirty(Trader, trader)
	remote_tell:FireClient(player, `You offered {rivet_rich(to.Name)} {rivet_rich(swap_text(give, get))}`)
end, true, nil, 2))

local function withdraw(trader: {any})
	trader.from = nil
	trader.offered = ""
	rivet_dirty(Trader, trader)
end

input_Hands.accept.Pressed:Connect(rivet_thread("`on` at trading.rivet:55", function(player)
	local trader: {any} = Trader.of[player]

	if trader == nil then
		return
	end

	local from = trader.from

	if from == nil then
		return
	end

	withdraw(trader)

	local function _33(giver: {any}, taker: {any})
		local give: number = giver.gem

		if give == nil then
			return
		end

		local get: number = taker.gem

		if get == nil then
			return
		end

		if held(giver.gems, give) < 1 or held(taker.gems, get) < 1 then
			return
		end

		add(giver, give, -1)
		add(giver, get, 1)
		add(taker, get, -1)
		add(taker, give, 1)
		giver.swaps += 1
		rivet_dirty(Hoard, giver)
		taker.swaps += 1
		rivet_dirty(Hoard, taker)
	end

	local swapped: boolean = Hoard:trade(from, player, _33)

	if swapped then
		remote_tell:FireClient(from, `{rivet_rich(player.Name)} took your swap`)
		remote_tell:FireClient(player, `Swapped with {rivet_rich(from.Name)}`)
	else
		remote_tell:FireClient(player, `The swap with {rivet_rich(from.Name)} didn't happen: a gem is gone, or they left`)
	end
end, nil, nil, 3))

input_Hands.decline.Pressed:Connect(rivet_thread("`on` at trading.rivet:84", function(player)
	local trader: {any} = Trader.of[player]

	if trader == nil then
		return
	end

	local from = trader.from

	if from == nil then
		return
	end

	withdraw(trader)
	remote_tell:FireClient(from, `{rivet_rich(player.Name)} turned down your swap`)
end, true, nil, 4))

Players.PlayerRemoving:Connect(rivet_thread("`on` at trading.rivet:92", @native function(player)
	for _, other in rivet_playing() do
		local trader: {any} = Trader.of[other]

		if trader == nil then
			continue
		end

		if trader.from == player then
			withdraw(trader)
		end
	end
end, true))

local function stock(ana, bo)
	local a: number = (Hoard.saves[ana] or error("`Hoard.of(ana)` is nil")).gem or error("`Hoard.of(ana)!.gem` is nil")
	local b: number = (Hoard.saves[bo] or error("`Hoard.of(bo)` is nil")).gem or error("`Hoard.of(bo)!.gem` is nil")
	add(Hoard.saves[ana] or error("`Hoard.of(ana)` is nil"), a, 3)
	add(Hoard.saves[bo] or error("`Hoard.of(bo)` is nil"), b, 3)
	return a, b
end

build_market()
rivet_saved_start({Hoard})

return {
	["rules"] = {
		held = held,
		can_make = can_make,
		least_dug = least_dug,
		wanted = wanted,
		Gem = {
			Ruby = 0,
			Sapphire = 1,
			Emerald = 2,
			name = Gem_name,
		},
	},
	["hoard"] = {
		add = add,
		make_necklace = make_necklace,
	},
	["look"] = {
		gem_colour = gem_colour,
	},
	["market"] = {
		vein_at = vein_at,
		build_market = build_market,
		put = put,
	},
}
