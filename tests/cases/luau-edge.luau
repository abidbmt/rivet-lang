-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local greet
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
		local _1 = players_in
		local _2 = 0

		for _3 = 1, #_1 do
			local p = _1[_3]

			if p ~= player then
				_2 += 1
				_1[_2] = p
			end
		end

		for _3 = #_1, _2 + 1, -1 do
			_1[_3] = nil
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

local network = ReplicatedStorage:FindFirstChild("network") or error("`ReplicatedStorage.FindFirstChild(\"network\")` is nil")
local hits = network:FindFirstChild("hit")

if hits ~= nil and not hits:IsA("BindableEvent") then
	hits = nil
end

if hits == nil then
	hits = error("`network.FindFirstChild(\"hit\") as? BindableEvent` is nil")
end

local log = network:FindFirstChild("log")

if log ~= nil and not log:IsA("BindableEvent") then
	log = nil
end

if log == nil then
	log = error("`network.FindFirstChild(\"log\") as? BindableEvent` is nil")
end

hits.Event:Connect(rivet_thread("`on` at luau-edge.rivet:7", function(who, target, at, kind)
	local player = who

	if not (typeof(player) == "Instance" and player:IsA("Player")) then
		player = nil
	end

	if player == nil then
		return
	end

	local part = target

	if not (typeof(part) == "Instance" and part:IsA("BasePart")) then
		part = nil
	end

	if part == nil then
		return
	end

	local spot: vector = (if typeof(at) == "Vector3" then at else nil) or part.Position
	local name: string = (if type(kind) == "string" then kind else nil) or "none"
	log:Fire("hit", player.Name, part, spot.X, name)
	log:Fire()
end, true))

local _4 = Players_playing(Players)
hits:Fire(_4[1] or rivet_past_end(_4, 1), workspace:FindFirstChild("Goblin"), Vector3.new(1, 2, 3), "slash")

for _, player in Players_playing(Players) do
	local body = player.Character

	if body ~= nil and not body:IsA("Model") then
		body = nil
	end

	if body == nil then
		continue
	end

	log:Fire("body", body.PrimaryPart)
end
