-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_kids_Chest__Controller = {"AnimationController", "Animator", "Animator"}
local rivet_kids_Chest = {"Model", "Controller", rivet_kids_Chest__Controller, "Open", "Animation"}
local rivet_kids_Body = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}

local function rivet_is_Body(x: Instance?, class: boolean?)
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

local function open(found)
	local chest = rivet_as_kids(found, rivet_kids_Chest)

	if chest == nil then
		return
	end

	local track = rivet_child_sure(rivet_child_sure(chest, "Controller"), "Animator"):LoadAnimation(rivet_child_sure(chest, "Open"))
	track:Play()
	local glow = rivet_child(chest, "Glow", "BasePart")

	if glow ~= nil then
		glow.Transparency = 1
	end

	local it_
	local it = rivet_child(chest, "Lock", "BasePart")

	if it ~= nil then
		it_ = rivet_child(it, "Sparks", "ParticleEmitter")
	else
		it_ = nil
	end

	if it_ ~= nil then
		it_:Emit(10)
	end

	print(chest.Name)
end

local function near(player, at: vector)
	local body, _4, _5 = rivet_is_Body(player.Character, false)

	if body == nil then
		return false
	end

	return _4.Health > 0 and vector.magnitude(_5.Position - at) < 10
end

workspace.ChildAdded:Connect(rivet_thread("`on` at children.rivet:38", @native function(child)
	open(child)

	for _, player in Players_playing(Players) do
		if near(player, Vector3.new(0, 0, 0)) then
			print(player.Name)
		end
	end
end, true))
