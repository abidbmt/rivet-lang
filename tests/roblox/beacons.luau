-- Beacons, the whole game, played by two test players on real Roblox. Part
-- one: they pick sides in the lobby, are split onto Red and Blue, buy and
-- hold weapons and abilities, fire scatter pellets, orbs and shells, shield,
-- mend and set a turret, take each other down, break the relays and the Blue
-- beacon, and see the results; then a test purchase of the coin pack is given
-- once, however often Roblox asks. Part two, a new server: Roblox asks again
-- for the same purchase, and it is not given twice. The client's screens are
-- made too, and follow what the server sends. tests/roblox/run.py runs it.
local real = game
local PART = "{{PART}}"
local store = real:GetService("DataStoreService"):GetDataStore("Fighter")
local PACK = 3746135600
local GRANTED = Enum.ProductPurchaseDecision.PurchaseGranted
local NOT_YET = Enum.ProductPurchaseDecision.NotProcessedYet

{{SERVERS}}

local NAMES = {
	"Field", "Cover", "Base", "RedSpawn", "BlueSpawn", "RedBeacon", "BlueBeacon", "RedRelay", "BlueRelay",
	"Lobby", "LobbySpawn", "Shot", "Shield", "Turret", "Fight", "Ava", "Bo",
}
local function tidy()
	for _, d in workspace:GetChildren() do
		if table.find(NAMES, d.Name) then
			d:Destroy()
		end
	end
	for _, t in real:GetService("Teams"):GetChildren() do
		if t.Name == "Red" or t.Name == "Blue" then
			t:Destroy()
		end
	end
end
tidy()

local function program(game, Instance, expose)
{{PROGRAM}}
end

-- A player's client, whose remotes the test fires, with its screens put in a
-- Folder standing in for the PlayerGui.
local heard = {}
local gui = RealInstance.new("Folder")
gui.Name = "PlayerGui"
-- Where the client's input actions go, as they would in ReplicatedStorage.
local storage = RealInstance.new("Folder")
storage.Name = "ReplicatedStorage"
local character_added = {}
local function client_part(expose_client)
	local remote = function(name)
		return {
			OnClientEvent = { Connect = function(_, f) heard[name] = function(...) f(wire_in(name, ...)) end end },
			FireServer = function() end,
		}
	end
	local folder = { WaitForChild = function(_, name) return remote(name) end }
	local me = {
		Name = "Ava",
		WaitForChild = function()
			return { root = gui, IsA = function(_, class) return class == "PlayerGui" end }
		end,
		FindFirstChild = function()
			return { root = gui, IsA = function(_, class) return class == "PlayerGui" end }
		end,
		GetMouse = function()
			return { Button1Down = { Connect = function() end }, Hit = CFrame.new() }
		end,
		CharacterAdded = { Connect = function(_, f) table.insert(character_added, f) end },
	}
	local game = {
		GetService = function(_, name)
			if name == "Players" then
				return { LocalPlayer = me }
			elseif name == "ReplicatedStorage" then
				return { root = storage, WaitForChild = function() return folder end }
			elseif name == "RunService" then
				-- A client's frame before it is drawn, which moves the clock
				-- its screens follow: here, the server's frame.
				return { RenderStepped = { Connect = function() end }, PreRender = real:GetService("RunService").Heartbeat }
			end
			return real:GetService(name)
		end,
	}
	local Instance = { new = function(class) return wrap(RealInstance.new(class)) end }
{{CLIENT}}
end

local failed = 0
local function check(what, ok)
	if not ok then
		failed += 1
	end
	print((if ok then "ok    " else "FAIL  ") .. what)
end
local function wait_for(cond, limit)
	local started = os.clock()
	while not cond() and os.clock() - started < limit do
		task.wait(0.2)
	end
	return cond()
end
local function unlocked(id)
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	local _, info = store:GetAsync("player_" .. id, options)
	return info == nil or info:GetMetadata().rivet_lock == nil
end
local function saved_of(id)
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	return store:GetAsync("player_" .. id, options)
end

-- Roblox's MarketplaceService, standing in: the test calls the game's
-- ProcessReceipt as Roblox would.
local market = setmetatable({}, {
	__newindex = function(t, k, v)
		rawset(t, k, v)
	end,
	__index = function(_, k)
		return real:GetService("MarketplaceService")[k]
	end,
})
local A = server()
A.services.MarketplaceService = market
local F
program(A.game, A.Instance, function(f) F = f end)

-- A test player with a body: a Model with a root and a Humanoid.
local function fighter(id, name, at, fresh)
	if fresh then
		store:RemoveAsync("player_" .. id)
	end
	local p = A.player(id, name)
	local body = RealInstance.new("Model")
	body.Name = name
	local root = RealInstance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Anchored = true
	root.CFrame = CFrame.new(at)
	root.Parent = body
	RealInstance.new("Humanoid").Parent = body
	body.PrimaryPart = root
	body.Parent = workspace
	p.Character = body
	A.join(p)
	return p, root, body
end
local function receipt(id, player, product)
	return market.ProcessReceipt({
		PurchaseId = id,
		PlayerId = player,
		ProductId = product or PACK,
		CurrencySpent = 25,
		PlaceIdWherePurchased = real.PlaceId,
	})
end

if PART == "two" then
	-- A new server: Roblox asks again for a purchase the last one gave.
	local ava = fighter(9801, "Ava", Vector3.new(0, 164, 0), false)
	check("Ava loads on a new server", wait_for(function() return F.saves[ava] ~= nil end, 40))
	local a = F.saves[ava]
	local coins = a.coins
	check("with the coin pack she bought", a.packs == 1)
	check("Roblox asking again for the same purchase is told it was given", receipt("rivet-test-1", 9801) == GRANTED)
	check("and gives nothing twice", a.coins == coins and a.packs == 1)
	check("a new purchase is given", receipt("rivet-test-2", 9801) == GRANTED and a.coins == coins + 250 and a.packs == 2)
	A.leave(ava)
	check("leaving saves and lets go", wait_for(function() return unlocked(9801) end, 20))
	local saved = saved_of(9801)
	check("the save holds both purchases", saved ~= nil and saved.packs == 2 and #saved.rivet_receipts == 2)
	store:RemoveAsync("player_9801")
	tidy()
	print(if failed == 0 then "all passed" else `{failed} failed`)
	return
end

local function round()
	local r = A.last("synced_round", false) or {}
	return {
		stage = r.stage,
		ends = r.ends,
		red_players = r.red_players,
		blue_players = r.blue_players,
		ready = r.ready,
		waiting = r.waiting,
		red_kills = A.last("synced_red_kills", false),
		blue_kills = A.last("synced_blue_kills", false),
	}
end

-- Seconds until the countdown or the match ends.
local function left()
	return (round().ends or 0) - workspace:GetServerTimeNow()
end

if PART == "three" then
	-- Many projectiles: twenty players, ten a side, fire every weapon at once
	-- for ten seconds, while the test counts the shots in flight and the
	-- server's frames.
	local slow = {}
	local logged = real:GetService("LogService").MessageOut:Connect(function(text)
		if string.find(text, "^slow: ") then
			table.insert(slow, text)
		end
	end)
	local kinds = { 0, 1, 2, 3 }
	local all = {}
	for i = 1, 20 do
		local p, root = fighter(9810 + i, "P" .. i, Vector3.new(i, 164, 0), true)
		table.insert(all, { p = p, root = root })
	end
	check("twenty players load", wait_for(function()
		for _, f in all do
			if F.saves[f.p] == nil then
				return false
			end
		end
		return true
	end, 40))
	for i, f in all do
		local save = F.saves[f.p]
		local kind = kinds[(i - 1) % 4 + 1]
		save.guns[kind] = 1
		save.weapon = kind
		A.fire("pick", f.p, if i % 2 == 0 then 1 else 0)
		A.fire("set_ready", f.p, true)
	end
	check("the match starts with ten a side", wait_for(function() return round().stage == 2 end, 10) and round().red_players == 10 and round().blue_players == 10)
	local most = 0
	local frames, longest, started = 0, 0, os.clock()
	local last = os.clock()
	local beat = real:GetService("RunService").Heartbeat:Connect(function()
		local now = os.clock()
		frames += 1
		longest = math.max(longest, now - last)
		last = now
	end)
	local seen_flew, seen_landed = 0, 0
	local ends = os.clock() + 10
	while os.clock() < ends do
		for i, f in all do
			local side = if i % 2 == 0 then -1 else 1
			local z = if i % 4 < 2 then 66 + (i % 5) * 3 else -66 - (i % 5) * 3
			f.root.CFrame = CFrame.new(side * -70, 3, z)
			A.fire("fire", f.p, Vector3.new(side * 140, 8, z))
		end
		task.wait(0.1)
		local flew, landed = 0, 0
		for _, r in A.remotes() do
			if r.Name == "shots_flew" then
				for _, sent in r.sent do
					flew += #sent[2]
				end
			elseif r.Name == "shots_landed" then
				for _, sent in r.sent do
					landed += #sent[2]
				end
			end
		end
		seen_flew, seen_landed = flew, landed
		most = math.max(most, flew - landed)
	end
	local seconds = os.clock() - started
	beat:Disconnect()
	logged:Disconnect()
	print(`{seen_flew} shots in 10 s, at most {most} in flight; {frames} frames in {string.format("%.1f", seconds)} s, the longest {string.format("%.1f", longest * 1000)} ms`)
	check("hundreds of shots fly, dozens at once", seen_flew >= 400 and most >= 40)
	check("the server keeps its frame rate", frames / seconds >= 55)
	check("and no handler is slow", #slow == 0)
	for _, text in slow do
		print(text)
	end
	for _, f in all do
		A.leave(f.p)
	end
	wait_for(function()
		for i = 1, 20 do
			if not unlocked(9810 + i) then
				return false
			end
		end
		return true
	end, 30)
	for i = 1, 20 do
		store:RemoveAsync("player_" .. (9810 + i))
	end
	tidy()
	print(if failed == 0 then "all passed" else `{failed} failed`)
	return
end
local function tagged(tag)
	return real:GetService("CollectionService"):GetTagged(tag)
end
local function of_side(tag, side)
	local out = {}
	for _, part in tagged(tag) do
		if part:GetAttribute("side") == side then
			table.insert(out, part)
		end
	end
	return out
end

check("the field, the cover, two bases and the lobby are built", workspace:FindFirstChild("Field") ~= nil and workspace:FindFirstChild("Lobby") ~= nil and #workspace:GetChildren() >= 20)
check("a beacon and two relays on each side, tagged, at full", #of_side("Beacon", "Red") == 1 and #of_side("Beacon", "Blue") == 1 and #of_side("Relay", "Red") == 2 and #of_side("Relay", "Blue") == 2 and workspace.BlueBeacon:GetAttribute("hp") == 1000)
local teams = real:GetService("Teams")
check("the Red and Blue teams are made", teams:FindFirstChild("Red") ~= nil and teams:FindFirstChild("Blue") ~= nil)
check("players respawn after 5 s", A.game:GetService("Players").RespawnTime == 5)

local ava, ava_root, ava_body = fighter(9801, "Ava", Vector3.new(0, 164, 0), true)
local bo, bo_root, bo_body = fighter(9802, "Bo", Vector3.new(4, 164, 0), true)
check("two fighters load", wait_for(function() return F.saves[ava] ~= nil and F.saves[bo] ~= nil end, 15))
local a, b = F.saves[ava], F.saves[bo]
check("each beacon glows", workspace.BlueBeacon:FindFirstChild("Core") ~= nil and workspace.BlueBeacon.Core.Transparency == 0)
check("with no coins, the Blaster and Dash", a.coins == 0 and a.guns[0] == 1 and a.weapon == 0 and a.ability == 0 and a.powers[0] == true)
local stats = ava.root:FindFirstChild("leaderstats")
check("the leaderboard shows wins and kills", stats ~= nil and stats:FindFirstChild("Wins") ~= nil and stats:FindFirstChild("Kills") ~= nil)
check("every screen hears who is here", wait_for(function() return round().waiting == 2 end, 2))

-- The shop.
A.fire("buy_weapon", ava, 1)
check("the Scatter costs 60, and 0 is short", a.guns[1] == nil and A.last("tell", ava) == "The Scatter: 60 coins, and you have 0")
a.coins = 1000
b.coins = 200
task.wait(1.1)
A.fire("buy_weapon", ava, 1)
check("with coins it is bought and held", a.guns[1] == 1 and a.weapon == 1 and a.coins == 940)
A.fire("buy_weapon", ava, 3)
A.fire("buy_weapon", ava, 3)
A.fire("buy_weapon", ava, 3)
check("the Mortar is bought, then raised twice", a.guns[3] == 3 and a.coins == 940 - 200 - 30 - 60)
task.wait(1.1)
A.fire("buy_ability", ava, 3)
A.fire("buy_ability", bo, 1)
check("abilities are bought and put on Q", a.ability == 3 and a.powers[3] == true and b.ability == 1 and b.coins == 120)
A.fire("hold", ava, 2)
check("a weapon not owned can't be held", a.weapon == 3 and A.last("tell", ava) == "Buy the Lance in the shop (B) first")
A.fire("hold", ava, 0)
check("one owned can", a.weapon == 0)
A.fire("fire", ava, Vector3.new(0, 0, 0))
check("nobody fires in the lobby", A.last("shots_flew", false) == nil)

-- The lobby: both pick Red, and both are ready.
A.fire("pick", ava, 0)
A.fire("pick", bo, 0)
check("each hears their pick", wait_for(function() return A.merged("Soldier", ava).pick == "Red" and A.merged("Soldier", bo).pick == "Red" end, 1))
check("the lobby counts the picks", wait_for(function() return round().stage == 1 and round().red_players == 2 end, 3))
A.fire("set_ready", ava, true)
A.fire("set_ready", bo, true)
check("everyone ready cuts the countdown to 3", wait_for(function() return round().ready == 2 and left() <= 3 end, 3))
check("the match starts", wait_for(function() return round().stage == 2 end, 6))
check("Ava is Red; Bo picked Red too but Red was ahead, so Bo is Blue", wait_for(function() return A.merged("Soldier", ava).side == "Red" and A.merged("Soldier", bo).side == "Blue" end, 1))
check("each joins Roblox's team", ava.Team ~= nil and ava.Team.Name == "Red" and bo.Team ~= nil and bo.Team.Name == "Blue")
check("and goes to its base", ava_root.Position.X < -90 and bo_root.Position.X > 90)
check("the clock runs from 4:00", left() > 230)

-- Pellets: the Scatter fires six at once.
local humanoid = bo_body:FindFirstChildOfClass("Humanoid")
A.fire("hold", ava, 1)
ava_root.CFrame = CFrame.new(30, 3, 20)
bo_root.CFrame = CFrame.new(45, 3, 20)
local fired_at = workspace:GetServerTimeNow()
A.fire("fire", ava, bo_root.Position)
wait_for(function() return A.last("shots_flew", false) ~= nil end, 1)
local flew = A.last("shots_flew", false)
check("a scatter shot sends six pellets to every client", flew ~= nil and #flew == 6 and flew[1].weapon == 1 and flew[1].side == 0)
check("pellets hit Bo up close", wait_for(function() return humanoid.Health < 100 end, 2) and humanoid.Health <= 100 - 8 * 4)
check("the client hears when the weapon charges", math.abs((A.merged("Soldier", ava).fire_ready or 0) - (fired_at + 0.9)) < 0.1)
check("pellets land and the clients hear it", wait_for(function() return A.last("shots_landed", false) ~= nil end, 2))
local before = humanoid.Health
A.fire("fire", ava, bo_root.Position)
task.wait(0.3)
check("a second shot before the Scatter charges does nothing", humanoid.Health == before)

-- Bo's shield stops Ava's shots.
humanoid.Health = 100
local shielded_at = workspace:GetServerTimeNow()
A.fire("use_ability", bo)
check("Bo's shield goes up", workspace:FindFirstChild("Shield") ~= nil)
check("and his client hears when it charges again", wait_for(function() return math.abs((A.merged("Soldier", bo).ability_ready or 0) - (shielded_at + 14)) < 0.1 end, 1))
A.fire("hold", ava, 0)
for _ = 1, 4 do
	A.fire("fire", ava, bo_root.Position)
	task.wait(0.4)
end
check("while it stands, no shot gets through", humanoid.Health == 100)
check("and it goes after 4 s", wait_for(function() return workspace:FindFirstChild("Shield") == nil end, 4))

-- Ava's turret fires at Bo by itself.
ava_root.CFrame = CFrame.new(30, 3, 20) * CFrame.Angles(0, math.rad(-90), 0)
A.fire("use_ability", ava)
check("Ava sets down a turret, tagged with her side", wait_for(function() return #of_side("Turret", "Red") == 1 end, 1))
check("the turret hits Bo", wait_for(function() return humanoid.Health < 100 end, 4))

-- Then Ava takes Bo down.
wait_for(function()
	A.fire("fire", ava, bo_root.Position)
	return humanoid.Health <= 0
end, 10)
check("Bo falls", humanoid.Health <= 0)
check("the kill is Red's and Ava's, with coins", wait_for(function() return round().red_kills == 1 end, 2) and a.kills == 1 and b.deaths == 1)
check("Ava hears it", A.last("tell", ava) == "You took down Bo: +5 coins")
local line = A.last("fell", false)
check("every client's feed hears who took down whom", line ~= nil and line.by == "Ava" and line.who == "Bo" and line.side == 0)
check("the board counts it", wait_for(function()
	local rows = A.last("synced_board", false)
	for _, row in rows or {} do
		if row.name == "Ava" and row.kills == 1 and row.hurt > 0 then
			return true
		end
	end
	return false
end, 2))

-- Bo comes back, and mends.
humanoid.Health = 40
bo_root.CFrame = CFrame.new(100, 3, 0)
A.fire("use_ability", bo)
check("a shield on cooldown does nothing", workspace:FindFirstChild("Shield") == nil)

-- Shells break the Blue relays, then the beacon, with half damage no more.
for _, t in tagged("Turret") do
	t:Destroy()
end
A.fire("hold", ava, 3)
ava_root.CFrame = CFrame.new(40, 3, 0)
local relays = of_side("Relay", "Blue")
local beacon = workspace.BlueBeacon
local start_hp = beacon:GetAttribute("hp")
for _, relay in relays do
	wait_for(function()
		A.fire("fire", ava, relay.Position)
		return relay:GetAttribute("hp") <= 0
	end, 20)
end
check("shells break both Blue relays", relays[1]:GetAttribute("hp") == 0 and relays[2]:GetAttribute("hp") == 0)
check("a broken relay goes dim", relays[1].Transparency > 0.5 and not relays[1].CanCollide)
beacon:SetAttribute("hp", 120)
local fell = wait_for(function()
	A.fire("fire", ava, beacon.Position)
	return round().stage == 3
end, 20)
check("shells break the Blue beacon and end the match", fell and beacon:GetAttribute("hp") == 0)
check("its glow goes out", beacon.Core.Transparency == 1)
local results = A.last("synced_results", false)
check("every client hears Red won, with Ava the best player", results ~= nil and results.winner == 0 and results.best == "Ava" and #results.rows == 2)
check("the win is paid and saved", a.wins == 1 and b.losses == 1 and stats.Wins.Value == 1)
check("Ava hears she won", string.find(A.last("tell", ava), "^Your beacon held. You win! %+40 coins$") ~= nil)
check("Bo gets 10 for losing", A.last("tell", bo) == "Blue lost this one +10 coins")
check("shots go when the match ends", wait_for(function() return #tagged("Turret") == 0 end, 2))
local sent = #(A.last("shots_flew", false) or {})
A.fire("fire", ava, Vector3.new(0, 0, 0))
check("and no new ones fly", #(A.last("shots_flew", false) or {}) == sent)
check("after the results, everyone goes back to the lobby", wait_for(function() return ava.Team == nil end, 14) and ava_root.Position.Y > 140)
check("on no side", ava.Team == nil and bo.Team == nil and round().stage ~= 2)

-- A purchase of the coin pack, as Roblox delivers it.
local coins = a.coins
check("a purchase of the coin pack is given", receipt("rivet-test-1", 9801) == GRANTED and a.coins == coins + 250 and a.packs == 1)
check("Ava hears thanks", A.last("tell", ava) == "Thank you! +250 coins")
check("Roblox asking again is told it was given, and nothing is given twice", receipt("rivet-test-1", 9801) == GRANTED and a.coins == coins + 250 and a.packs == 1)
local saved = saved_of(9801)
check("the purchase was saved before Roblox heard", saved ~= nil and saved.packs == 1 and saved.rivet_receipts ~= nil and saved.rivet_receipts[1] == "rivet-test-1")
check("a product the game doesn't sell waits", receipt("rivet-test-x", 9801, 42) == NOT_YET)
check("a purchase for a player not here waits", receipt("rivet-test-y", 9999) == NOT_YET)

-- The client's screens.
client_part(function() end)
local screen = gui:FindFirstChild("Beacons")
local shop = gui:FindFirstChild("Shop")
check("the client's screens are made", screen ~= nil and shop ~= nil)
local function find(pattern)
	for _, root in { screen, shop } do
		for _, d in root:GetDescendants() do
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and string.find(d.Text, pattern) then
				return d
			end
		end
	end
	return nil
end
check("it starts in the lobby", find("^Waiting for players$") ~= nil and find("^In the lobby$") ~= nil and find("^Pick a side$") ~= nil)
heard.synced_round({ stage = 1, ends = workspace:GetServerTimeNow() + 11.5, red_players = 2, blue_players = 1, ready = 1, waiting = 3 })
task.wait()
check("the lobby counts the picks and the ready", find("^Red  2$") ~= nil and find("^Blue  1$") ~= nil and find("^Starts in 0:12   1 of 3 ready$") ~= nil)
heard.Soldier({ pick = "Blue", ready = true })
check("your pick and ready show", find("^Ready!$") ~= nil)
heard.synced_round({ stage = 2, ends = workspace:GetServerTimeNow() + 74.5, red_players = 0, blue_players = 0, ready = 0, waiting = 0 })
heard.synced_red_kills(2)
heard.synced_blue_kills(1)
heard.Soldier({ side = "Red" })
check("the clock follows the match", find("^1:15$") ~= nil)
check("your side shows", find("^You are Red: break the other beacon$") ~= nil)
check("each beacon's bar reads its attributes", find("^Blue 0   relays down   1 kills$") ~= nil and find("^Red 1000   2 relays   2 kills$") ~= nil)
check("over each beacon, what is left of it", beacon:FindFirstChild("BillboardGui") ~= nil and beacon.BillboardGui.TextLabel.Text == "broken")
workspace.RedBeacon:SetAttribute("hp", 640)
task.wait()
check("the bar and the sign follow the attribute", find("^Red 640   2 relays   2 kills$") ~= nil and workspace.RedBeacon.BillboardGui.TextLabel.Text == "640 / 1000")
heard.Fighter({ coins = 45, wins = 3, guns = { Blaster = 2, Scatter = 1 }, powers = { Dash = true }, weapon = "Scatter", ability = "Dash" })
check("coins and wins follow the fighter", find("^45 coins    3 wins$") ~= nil)
check("what you hold, and the keys for the rest", find("^Scatter 1: click$") ~= nil and find("^1 Blaster   2 Scatter$") ~= nil and find("^Q: Dash$") ~= nil)
check("the shop shows prices and levels", find("^Shop: 45 coins$") ~= nil and find("^Level 3: 60$") ~= nil and find("^200$") ~= nil and find("^250 coins for Robux$") ~= nil)
heard.Soldier({ fire_ready = workspace:GetServerTimeNow() + 0.3, ability_ready = workspace:GetServerTimeNow() + 0.3 })
check("the weapon and ability show charging", find("^Q: Dash, charging$") ~= nil)
task.wait(0.5)
check("and ready again", find("^Q: Dash$") ~= nil)
heard.fell({ by = "Ava", who = "Bo", with = "Mortar", side = 0 })
check("the kill feed shows it", find("^Ava  %[Mortar%]  Bo$") ~= nil)
for _, f in character_added do
	local body = RealInstance.new("Model")
	local h = RealInstance.new("Humanoid")
	h.Parent = body
	local root = RealInstance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Parent = body
	f(body)
	h.Health = 30
end
task.wait(0.1)
check("health follows your Humanoid", find("^30$") ~= nil)
heard.synced_round({ stage = 3, ends = workspace:GetServerTimeNow(), red_players = 0, blue_players = 0, ready = 0, waiting = 0 })
heard.synced_blue_kills(4)
heard.synced_results({ winner = 1, best = "Bo", rows = { { name = "Bo", side = 1, kills = 4, deaths = 0, hurt = 300, broke = 900 } } })
check("the results show the winner and the best player", find("^Blue wins$") ~= nil and find("^Best player: Bo$") ~= nil)
check("and everyone's part", find("^Bo    4 / 0    300 hurt    900 broken$") ~= nil)
heard.synced_board({ { name = "Ava", side = 0, kills = 1, deaths = 2, hurt = 40, broke = 0 } })
check("the board (Tab) follows what the server sends", find("^Ava    1 / 2    40 hurt    0 broken$") ~= nil)
heard.tell("Thank you! +250 coins")
check("notes show", find("^Thank you! %+250 coins$") ~= nil)

A.leave(ava)
A.leave(bo)
check("leaving saves and lets go", wait_for(function() return unlocked(9801) and unlocked(9802) end, 20))
saved = saved_of(9801)
check("the save holds the win, the kill, the weapons and the purchase", saved ~= nil and saved.wins == 1 and saved.kills == 1 and saved.guns.Mortar == 3 and saved.packs == 1)
store:RemoveAsync("player_9802")
tidy()
print(if failed == 0 then "all passed" else `{failed} failed`)
