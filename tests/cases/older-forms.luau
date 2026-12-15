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
	local map, files, shift = "1 0 293 156 308 3 309 4 310 5 311 6 312 7 313 8 314 9 316 10 317 11 318 12 319 13 322 14 323 15 326 16 327 17 329 19 330 20 333 23 334 24 337 33 338 34 339 33 341 45 342 46 343 45 345 61 346 62 348 64 349 65 350 66 353 69 370 70 374 74 375 75 378 78 381 79 384 82 385 79 387 85 389 87 390 88 391 89 392 88 394 92 400 93 406 95 407 96 408 97 411 100 412 101 416 102 424 101 427 106 428 107 429 109 434 111 435 112 445 113 451 114 454 117 455 118 458 121 459 122 460 123 461 125 464 126 465 128 467 129 470 130 471 131 472 149 473 150 474 151 475 152 491 153 492 154 493 155 494 156 495 0", {"older-forms.rivet", 0}, debug.info(1, "l") - 14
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

local rivet_escapes = {["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t", ['"'] = '\\"', ["\\"] = "\\\\", ["{"] = "\\{"}

local function rivet_quote(text: string): string
	local escaped = string.gsub(text, '[%c"\\{]', function(c: string): string
		return rivet_escapes[c] or string.format("\\%03d", string.byte(c))
	end)

	return `"{escaped}"`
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

local coins: number = 125
coins += 5
coins += 5
local name: string = "Ana"
name ..= "!"
local list: {any} = {1, 2}
local _2 = list[1] + 1
list[1] = _2
local greeting: string = "hi " .. name
local joined: string = name .. name
local kind_text: string = `{name} has {coins} coins`
local _3 = coins // 40
if _3 * 0 ~= 0 then rivet_whole("math.floor") end
local crates: number = _3
local shares: number = coins // 40
local _4 = coins // 2.5
if _4 * 0 ~= 0 then rivet_whole("math.floor") end
local scale: number = _4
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

		local _5 = row.score
		local _7
		local it: {any}? = top

		if it ~= nil then
			_7 = it.score
		else
			_7 = nil
		end

		local _6 = _7

		if _6 == nil then
			_6 = 0
		end

		if _5 > _6 then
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

local function _8()
	print("now")
end

task.spawn(_8)

local function _9()
	print("later")
end

task.delay(1, _9)

task.spawn(rivet_thread("`spawn` at older-forms.rivet:95", function()
	local lamp = workspace:WaitForChild("Lamp", 5)
	print((if lamp ~= nil then lamp.Name else nil) or "none")
end))

Players.PlayerAdded:Connect(rivet_thread("`on` at older-forms.rivet:100", function(player)
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"

	do
		do
			local _10 = Instance.new("IntValue")
			_10.Name = "Coins"
			_10.Value = 0
			_10.Parent = folder
		end
	end

	folder.Parent = player
end, true))

print(#Players:GetPlayers())
print(#rivet_playing())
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
	print(hit.Name .. " bumped the pad")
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
local _12
local it__: {any}? = top_row({{score = 3}})

if it__ ~= nil then
	_12 = it__.score
else
	_12 = nil
end

local _11 = _12

if _11 == nil then
	_11 = 0
end

print(_11)
local caught: {any} = {}
caught["cod"] = (caught["cod"] or 0) + 1
caught["cod"] = (caught["cod"] or 0) + 1
print(rivet_show_list_string_int(caught))
return nil
