-- Game 8, Beacons, played by two test players on real Roblox: a round starts,
-- they are split into Red and Blue and sent to their bases, the shop raises a
-- blaster, orbs fly, Red takes Blue down and breaks the Blue beacon, the win
-- is paid and saved, and both go back to the lobby. The client's screen is
-- made too, and follows the round and the fighter the server sends.
-- tests/roblox/run.py builds and runs it.
local real = game
local store = real:GetService("DataStoreService"):GetDataStore("Fighter")

{{SERVERS}}

local NAMES = { "Field", "Cover", "Base", "RedSpawn", "BlueSpawn", "RedBeacon", "BlueBeacon", "Lobby", "LobbySpawn", "Orb", "Fight", "Ava", "Bo" }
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

-- A player's client, whose remotes the test fires, with its screen put in a
-- Folder standing in for the PlayerGui.
local heard = {}
local gui = RealInstance.new("Folder")
gui.Name = "PlayerGui"
local function client_part(expose_client)
	local remote = function(name)
		return {
			OnClientEvent = { Connect = function(_, f) heard[name] = f end },
			FireServer = function() end,
		}
	end
	local folder = { WaitForChild = function(_, name) return remote(name) end }
	local me = {
		Name = "Ava",
		WaitForChild = function()
			return { root = gui, IsA = function(_, class) return class == "PlayerGui" end }
		end,
		GetMouse = function()
			return { Button1Down = { Connect = function() end }, Hit = CFrame.new() }
		end,
	}
	local game = {
		GetService = function(_, name)
			if name == "Players" then
				return { LocalPlayer = me }
			elseif name == "ReplicatedStorage" then
				return { WaitForChild = function() return folder end }
			end
			return real:GetService(name)
		end,
	}
	local Instance = { new = function(class) return wrap(RealInstance.new(class)) end }
{{CLIENT}}
end

local A = server()
local F
program(A.game, A.Instance, function(f) F = f end)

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
local function round()
	return A.last("show_round", false) or {}
end
local function unlocked(id)
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	local _, info = store:GetAsync("player_" .. id, options)
	return info == nil or info:GetMetadata().rivet_lock == nil
end

-- A test player with a body: a Model with a root and a Humanoid.
local function fighter(id, name, at)
	store:RemoveAsync("player_" .. id)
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

local ava, ava_root = fighter(9801, "Ava", Vector3.new(0, 124, 0))
local bo, bo_root, bo_body = fighter(9802, "Bo", Vector3.new(4, 124, 0))
check("two fighters load", wait_for(function() return F.saves[ava] ~= nil and F.saves[bo] ~= nil end, 15))
local a = F.saves[ava]
check("with no coins and the first blaster", a.coins == 0 and a.level == 1 and a.wins == 0)
local stats = ava.root:FindFirstChild("leaderstats")
check("the leaderboard shows wins and kills", stats ~= nil and stats:FindFirstChild("Wins") ~= nil and stats:FindFirstChild("Kills") ~= nil)
check("the field, two bases, two beacons and the lobby are built", workspace:FindFirstChild("RedBeacon") ~= nil and workspace:FindFirstChild("BlueBeacon") ~= nil and workspace:FindFirstChild("Lobby") ~= nil and #workspace:GetChildren() >= 14)
local teams = real:GetService("Teams")
check("the Red and Blue teams are made", teams:FindFirstChild("Red") ~= nil and teams:FindFirstChild("Blue") ~= nil)
check("a joining player hears the round", A.last("show_round", ava) ~= nil)

A.fire("buy", ava)
check("blaster 2 costs 30, and 0 is short", a.level == 1 and A.last("tell", ava) == "Blaster 2: 30 coins, and you have 0")
a.coins = 1000
task.wait(1.1)
for _ = 1, 6 do
	A.fire("buy", ava)
end
check("four buys at once go through, and @limit drops the rest", a.level == 5)
for _ = 1, 4 do
	task.wait(0.3)
	A.fire("buy", ava)
end
check("with 1000 coins it goes up to blaster 8", a.level == 8 and a.coins == 1000 - (30 + 45 + 67 + 100 + 150 + 225 + 337))
check("and no further", A.last("tell", ava) == "Your blaster is at its best")
A.fire("fire", ava, Vector3.new(0, 0, 0))
check("no orb before the round", workspace:FindFirstChild("Orb") == nil)

check("the round counts down once someone is here", wait_for(function() return round().stage == "Starting" and round().seconds > 0 end, 3))
check("the round starts after the countdown", wait_for(function() return round().stage == "Fighting" end, 15))
check("Ava is Red and Bo is Blue", A.last("show_side", ava) == "Red" and A.last("show_side", bo) == "Blue")
check("each joins Roblox's team", ava.Team ~= nil and ava.Team.Name == "Red" and bo.Team ~= nil and bo.Team.Name == "Blue")
check("and goes to its base", ava_root.Position.X < -70 and bo_root.Position.X > 70)
check("the clock runs from 150", round().seconds > 140 and round().red == 600 and round().blue == 600)

-- Q: Ava dashes the way she faces.
ava_root.CFrame = CFrame.new(20, 3, 0)
A.fire("dash", ava)
check("a dash takes Ava 22 studs the way she faces", (ava_root.Position - Vector3.new(20, 3, -22)).Magnitude < 0.01)
check("and charges for 3 s", A.last("dash_cooled", ava) == 3)
A.fire("dash", ava)
check("a second dash at once does nothing", (ava_root.Position - Vector3.new(20, 3, -22)).Magnitude < 0.01)

-- Ava walks up and fires at Bo until Bo falls.
ava_root.CFrame = CFrame.new(20, 3, 0)
bo_root.CFrame = CFrame.new(50, 3, 0)
local humanoid = bo_body:FindFirstChildOfClass("Humanoid")
A.fire("fire", ava, bo_root.Position)
check("an orb flies", workspace:FindFirstChild("Orb") ~= nil)
check("an orb hits Bo", wait_for(function() return humanoid.Health < 100 end, 3))
wait_for(function()
	A.fire("fire", ava, bo_root.Position)
	return humanoid.Health <= 0
end, 8)
check("three hits take Bo down", humanoid.Health <= 0)
check("the kill is Red's and Ava's, with coins", wait_for(function() return round().red_kills == 1 end, 2) and a.kills == 1 and a.coins == 1000 - 954 + 5)
check("Ava hears it", A.last("tell", ava) == "You took down Bo: +5 coins")

-- Then breaks the Blue beacon.
local sign = workspace.BlueBeacon.BillboardGui.TextLabel
ava_root.CFrame = CFrame.new(60, 3, 0)
local shots = 0
local fell = wait_for(function()
	A.fire("fire", ava, Vector3.new(104, 7, 0))
	shots += 1
	return round().stage == "Over"
end, 20)
check("orbs break the Blue beacon and end the round", fell and round().blue == 0)
check("the beacon's sign follows", sign.Text == "0 / 600")
check("Red wins", round().winner == "Red")
check("the win is paid and saved", a.wins == 1 and a.coins == 1000 - 954 + 5 + 40 and stats.Wins.Value == 1 and stats.Kills.Value == 1)
check("Ava hears she won", A.last("tell", ava) == "Your beacon held. You win! +40 coins")
check("Bo gets 10 for losing", F.saves[bo].coins == 10 and A.last("tell", bo) == "Blue lost this one +10 coins")
check("orbs go when the round ends", wait_for(function() return workspace:FindFirstChild("Orb") == nil end, 2))
A.fire("fire", ava, Vector3.new(0, 0, 0))
check("and no new ones fly", workspace:FindFirstChild("Orb") == nil)

check("after the result, everyone goes back to the lobby", wait_for(function() return ava.Team == nil end, 12) and ava_root.Position.Y > 100)

-- The client's screen.
client_part(function() end)
local screen = gui:FindFirstChild("Beacons")
check("the client's screen is made", screen ~= nil)
local function find(pattern)
	for _, d in screen:GetDescendants() do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and string.find(d.Text, pattern) then
			return d
		end
	end
	return nil
end
check("it waits for players first", find("^Waiting for players$") ~= nil and find("^In the lobby$") ~= nil)
heard.show_round({ stage = "Fighting", seconds = 75, red = 600, blue = 300, red_kills = 2, blue_kills = 1 })
check("the clock follows the round", find("^1:15$") ~= nil)
check("each beacon's bar and kills", find("^Blue  300    1 kills$") ~= nil and find("^Red  600    2 kills$") ~= nil)
heard.show_side("Red")
check("your side shows", find("^You are Red: break the other beacon$") ~= nil)
check("coins start at the defaults", find("^0 coins    0 wins$") ~= nil and find("^Blaster 2: 30$") ~= nil)
heard.Fighter({ coins = 45, level = 1, wins = 3, kills = 7 })
check("and follow the fighter", find("^45 coins    3 wins$") ~= nil)
heard.Fighter({ level = 8 })
check("the shop says the best blaster", find("^Best blaster$") ~= nil and find("^Blaster 8$") ~= nil)
heard.show_round({ stage = "Over", seconds = 0, red = 0, blue = 300, red_kills = 2, blue_kills = 4, winner = "Blue" })
check("the winner shows", find("^Blue wins!$") ~= nil)
heard.dash_cooled(0.5)
check("the dash button shows it charging", find("^Q: dash, charging$") ~= nil)
task.wait(0.7)
check("and ready again", find("^Q: dash$") ~= nil)

A.leave(ava)
A.leave(bo)
check("leaving saves and lets go", wait_for(function() return unlocked(9801) and unlocked(9802) end, 20))
local options = Instance.new("DataStoreGetOptions")
options.UseCache = false
local saved = store:GetAsync("player_9801", options)
check("the save holds the win, the kill and the blaster", saved ~= nil and saved.wins == 1 and saved.kills == 1 and saved.level == 8)
store:RemoveAsync("player_9801")
store:RemoveAsync("player_9802")
tidy()
print(if failed == 0 then "all passed" else `{failed} failed`)
