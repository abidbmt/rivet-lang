-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local greet

@native local function rivet_text_list_string_int(value: {any})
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
print(rivet_text_list_string_int(caught))
