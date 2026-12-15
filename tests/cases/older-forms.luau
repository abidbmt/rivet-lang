--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from older-forms.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 520 311 535 17 536 18 537 19 538 20 540 23 541 24 543 26 544 27 547 30 549 32 550 33 554 38 555 39 556 40 559 43 560 44 562 46 563 47 564 48 565 49 570 55 571 56 574 57 575 58 578 61 596 63 597 64 601 65 602 66 607 73 608 74 609 75 612 78 613 79 615 81 616 82 617 83 619 85 623 89 624 90 627 93 628 94 629 95 631 97 636 103 637 104 638 105 641 108 642 109 643 110 645 112 646 113 650 131 652 133 653 152 654 153 655 152 657 158 658 159 659 160 660 161 661 162 662 163 663 164 665 165 666 166 667 167 668 168 671 169 672 170 675 171 676 172 678 174 679 175 682 178 683 179 686 188 687 189 688 188 690 200 691 201 692 200 694 216 695 217 697 219 698 220 699 221 702 224 719 225 723 229 724 230 727 233 730 234 733 237 734 234 736 240 738 242 739 243 740 244 741 243 743 247 749 248 755 250 756 251 757 252 760 255 761 256 765 257 773 256 776 261 777 262 778 264 783 266 784 267 794 268 800 269 803 272 804 273 807 276 808 277 809 278 810 280 813 281 814 283 816 284 819 285 820 286 821 304 822 305 823 306 824 307 840 308 841 309 842 310 843 311 844 0", {"rivet/players.rivet", 0, "older-forms.rivet", 155}, debug.info(1, "l") - 14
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

local function rivet_run(f: (...any) -> (), ...)
	local ok, message = pcall(f, ...)

	if not ok then
		task.spawn(error, message, 0)
	end
end

local rivet_logs = nil

pcall(function()
	local service = game:GetService("LogService")

	if service.Output ~= nil and service.Warn ~= nil then
		rivet_logs = service
	end
end)

if rivet_logs == nil then
	local function fill(template: string, values: { [string]: any }): string
		local out, at = {}, 1

		while true do
			local brace = string.find(template, "[{}]", at)

			if brace == nil then
				table.insert(out, string.sub(template, at))
				return table.concat(out)
			end

			table.insert(out, string.sub(template, at, brace - 1))
			local c = string.sub(template, brace, brace)
			local close = string.find(template, "}", brace + 1, true)

			if string.sub(template, brace + 1, brace + 1) == c then
				table.insert(out, c)
				at = brace + 2
			elseif c == "{" and close ~= nil then
				local v = values[string.sub(template, brace + 1, close - 1)]
				table.insert(out, if v == nil then string.sub(template, brace, close) else tostring(v))
				at = close + 1
			else
				table.insert(out, c)
				at = brace + 1
			end
		end
	end

	rivet_logs = {
		Output = function(_, template: string, values: { [string]: any })
			print(fill(template, values))
		end,
		Warn = function(_, template: string, values: { [string]: any })
			warn(fill(template, values))
		end,
	}
end

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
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

local function rivet_map_len(map: { [any]: any }): number
	local n = 0

	for _ in map do
		n += 1
	end

	return n
end

local rivet_quote

do
	local escapes = {["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t", ['"'] = '\\"', ["\\"] = "\\\\", ["{"] = "\\{"}

	function rivet_quote(text: string): string
		local escaped = string.gsub(text, '[%c"\\{]', function(c: string): string
			return escapes[c] or string.format("\\%03d", string.byte(c))
		end)

		return `"{escaped}"`
	end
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

local greet

@native local function rivet_show_list_string_int(value: {any})
	local parts: {any} = {}

	for item: string, held: number in value do
		table.insert(parts, `{rivet_quote(item)}: {held}`)
	end

	local function _1(a: string, b: string)
		return a < b
	end

	rivet_sort(parts, _1)
	return if rivet_map_len(value) == 0 then "[:]" else "[" .. table.concat(parts, ", ") .. "]"
end

local players_in: {any} = {}
local players_loading: {any} = {}
local players_heard: boolean = false
local greeters: {any} = {}

@native local function player_comes(player)
	players_loading[player] = nil

	if player.Parent == nil or table.find(players_in, player) ~= nil then
		return
	end

	table.insert(players_in, player)

	for _, g: {any} in table.clone(greeters) do
		greet(g, player)
	end
end

@native local function player_loads(player)
	if players_loading[player] ~= nil then
		return
	end

	local watch = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	players_loading[player] = watch

	rivet_tie(player:GetPropertyChangedSignal("Presence"):Connect(rivet_thread("`on` at rivet/players.rivet:46", function()
		if player.Presence == Enum.PlayerPresence.Connected then
			rivet_life_end(watch)
			player_comes(player)
		end
	end, true)), watch)
end

@native local function player_leaves(player)
	local watch = players_loading[player]

	if watch ~= nil then
		players_loading[player] = nil
		rivet_life_end(watch)
	end

	do
		local _2 = players_in
		local _3 = 0

		for _4 = 1, #_2 do
			local p = _2[_4]

			if p ~= player then
				_3 += 1
				_2[_3] = p
			end
		end

		for _4 = #_2, _3 + 1, -1 do
			_2[_4] = nil
		end
	end

	for _, g: {any} in table.clone(greeters) do
		local g_stays: {any} = g.stays
		local stay = g_stays[player]

		if stay ~= nil then
			g_stays[player] = nil
			rivet_life_end(stay)
		end
	end
end

@native local function hear_players()
	if players_heard then
		return
	end

	players_heard = true
	local always = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	rivet_tie(Players.PlayerAdded:Connect(rivet_thread("`on` at rivet/players.rivet:81", function(player)
		if player.Presence == Enum.PlayerPresence.Connected then
			player_comes(player)
		else
			player_loads(player)
		end
	end, true)), always)

	rivet_tie(Players.PlayerRemoving:Connect(rivet_thread("`on` at rivet/players.rivet:89", function(player)
		player_leaves(player)
	end, true)), always)

	for _, player in Players:GetPlayers() do
		if player.Presence == Enum.PlayerPresence.Connected then
			table.insert(players_in, player)
		else
			player_loads(player)
		end
	end
end

@native function greet(g: {any}, player)
	if not g.live or g.stays[player] ~= nil then
		return
	end

	local stay = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	local run = g.heard
	g.stays[player] = stay

	task.spawn(rivet_thread("`spawn` at rivet/players.rivet:112", function()
		rivet_run(run, player, stay)
	end))
end

hear_players()

local function Players_playing(self)
	hear_players()
	return table.clone(players_in)
end

local coins: number = 125
coins += 5
coins += 5
local name: string = "Ana"
name ..= "!"
local list: {any} = {1, 2}
local _5 = list[1] + 1
list[1] = _5
local greeting: string = "hi " .. name
local joined: string = name .. name
local kind_text: string = `{name} has {coins} coins`
local _6 = coins // 40
if _6 * 0 ~= 0 then rivet_whole("math.floor") end
local crates: number = _6
local shares: number = coins // 40
local _7 = coins // 2.5
if _7 * 0 ~= 0 then rivet_whole("math.floor") end
local scale: number = _7
local flag: boolean = coins > 3
local maybe: boolean? = nil

if flag == true then
	print("yes")
end

if maybe == true then
	print("maybe")
end

local function pick_text(pick: number)
	return if pick == 0 then "one" else if pick == 1 or pick == 2 then "two or three" else if pick == 2 then "three" else "none"
end

local function first_word(pick: number)
	return if pick == 0 then "one" else if coins == 3 then "three" else if pick == 1 then "two" else "none"
end

@native local function top_row(rows: {any})
	local top: {any}? = nil

	for _, row: {any} in rows do
		if top == nil or row.score > (top or error("`top` is nil")).score then
			top = row
		end

		local _8 = row.score
		local _10
		local it: {any}? = top

		if it ~= nil then
			_10 = it.score
		else
			_10 = nil
		end

		local _9 = _10

		if _9 == nil then
			_9 = 0
		end

		if _8 > _9 then
			top = row
		end
	end

	if top ~= nil then
		print((top or error("`top` is nil")).score)
	end

	local t: {any}? = top

	if t ~= nil then
		print(t.score)
	end

	return top
end

local scores: {any} = {}

local function local_scores()
	local mine: {any} = {}
	return rivet_map_len(mine)
end

local function _11()
	print("now")
end

task.spawn(_11)

local function _12()
	print("later")
end

task.delay(1, _12)

task.spawn(rivet_thread("`spawn` at older-forms.rivet:95", function()
	local lamp = workspace:WaitForChild("Lamp", 5)
	print((if lamp ~= nil then lamp.Name else nil) or "none")
end))

Players.PlayerAdded:Connect(rivet_thread("`on` at older-forms.rivet:100", function(player)
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"

	do
		do
			local _13 = Instance.new("IntValue")
			_13.Name = "Coins"
			_13.Value = 0
			_13.Parent = folder
		end
	end

	folder.Parent = player
end, true))

print(#Players:GetPlayers())
print(#Players_playing(Players))
local pad = Instance.new("Part")
pad.Name = "Pad"
pad.Anchored = true
pad.Parent = workspace

pad.Touched:Connect(rivet_thread("`on` at older-forms.rivet:111", function(hit)
	local body = hit.Parent

	if body ~= nil and not body:IsA("Model") then
		body = nil
	end

	if body == nil then
		return
	end

	local toucher = Players:GetPlayerFromCharacter(body)

	if toucher == nil then
		return
	end

	print(toucher.Name)
end, true))

pad.Touched:Connect(rivet_thread("`on` at older-forms.rivet:117", function(hit)
	rivet_logs:Output("{hit.Name} bumped the pad", { ["hit.Name"] = hit.Name })
end, true))

print(workspace:GetServerTimeNow() > 0)
local shared_now: number = workspace:GetServerTimeNow()
print(shared_now - 1 < shared_now)
local ding = Instance.new("Sound")
ding.SoundId = "rbxassetid://9120972444"
ding.Parent = workspace
ding.SoundId = "rbxassetid://9120972445"
local hud = Instance.new("ScreenGui")
hud.Parent = workspace
local coin = Instance.new("ImageLabel")
coin.Image = "rbxassetid://86471768414552"
coin.Parent = hud
coin.Image = "rbxasset://textures/ui/GuiImagePlaceholder.png"
coin.Image = "rbxthumb://type=AvatarHeadShot&id=1&w=150&h=150"
print(crates + shares + scale + list[1])
print(greeting .. joined .. kind_text .. pick_text(0) .. first_word(1))
print(rivet_map_len(scores) + local_scores())
local _15
local it__: {any}? = top_row({{score = 3}})

if it__ ~= nil then
	_15 = it__.score
else
	_15 = nil
end

local _14 = _15

if _14 == nil then
	_14 = 0
end

print(_14)
local caught: {any} = {}
caught["cod"] = (caught["cod"] or 0) + 1
caught["cod"] = (caught["cod"] or 0) + 1
print(rivet_show_list_string_int(caught))
return nil
