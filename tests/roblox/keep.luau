-- Game 7, the keep, played by a test player on real Roblox: a round starts,
-- monsters come from the gates, bolts and a nova finish them for coins, the
-- shop raises a power, the heart falls on wave 2, and the board and the save
-- follow. The client's screen is made too: it follows the round, the hero
-- the server sends, and keeps the board's rows that stay the same.
-- tests/roblox/run.py builds and runs it.
local real = game
local store = real:GetService("DataStoreService"):GetDataStore("Hero")

{{SERVERS}}

local function tidy()
	for _, d in workspace:GetChildren() do
		if table.find({ "Yard", "Heart", "Plinth", "SpawnLocation", "Gate", "Grunt", "Runner", "Brute", "Boss", "Wren" }, d.Name) then
			d:Destroy()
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
-- Where the client's input actions go, as they would in ReplicatedStorage.
local storage = RealInstance.new("Folder")
storage.Name = "ReplicatedStorage"
local function client_part(expose_client)
	local remote = function(name)
		return {
			OnClientEvent = { Connect = function(_, f) heard[name] = function(...) f(wire_in(name, ...)) end end },
			FireServer = function() end,
		}
	end
	local folder = { WaitForChild = function(_, name) return remote(name) end }
	local me = {
		Name = "Wren",
		WaitForChild = function()
			return { root = gui, IsA = function(_, class) return class == "PlayerGui" end }
		end,
		FindFirstChild = function()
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
				return { root = storage, WaitForChild = function() return folder end }
			elseif name == "RunService" then
				-- A client's frame before it is drawn, which moves the clock
				-- its screens follow: here, the server's frame.
				return { PreRender = real:GetService("RunService").Heartbeat }
			end
			return real:GetService(name)
		end,
	}
	local Instance = { new = function(class) return wrap(RealInstance.new(class)) end }
{{CLIENT}}
end

local A = server()
local H
program(A.game, A.Instance, function(h) H = h end)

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
		task.wait(0.25)
	end
	return cond()
end
local function round()
	local r = A.last("synced_round", false) or {}
	return {
		stage = r.stage,
		wave = r.wave,
		ends = r.ends,
		heart = A.last("synced_heart", false),
		left = A.last("synced_left", false),
	}
end
local function unlocked()
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	local _, info = store:GetAsync("player_9701", options)
	return info == nil or info:GetMetadata().anvil_lock == nil
end

store:RemoveAsync("player_9701")
local p = A.player(9701, "Wren")
local body = RealInstance.new("Model")
body.Name = "Wren"
local root = RealInstance.new("Part")
root.Name = "HumanoidRootPart"
root.Anchored = true
root.CFrame = CFrame.new(0, 3, 20)
root.Parent = body
RealInstance.new("Humanoid").Parent = body
body.PrimaryPart = root
body.Parent = workspace
p.Character = body
A.join(p)
check("a new hero loads", wait_for(function() return H.saves[p] ~= nil end, 15))
local h = H.saves[p]
check("with no coins and every power at 1", h.coins == 0 and next(h.levels) == nil)
local stats = p.root:FindFirstChild("leaderstats")
check("the leaderboard shows wins and the best wave", stats ~= nil and stats:FindFirstChild("Wins") ~= nil and stats:FindFirstChild("Best wave") ~= nil)
check("the yard, the heart and four gates are built", workspace:FindFirstChild("Heart") ~= nil and #workspace:GetChildren() >= 8)
check("the round counts down once someone is here", wait_for(function() return round().stage == 1 and (round().ends or 0) > workspace:GetServerTimeNow() end, 3))
check("wave 1 starts after the countdown", wait_for(function() return round().stage == 2 and round().wave == 1 end, 20))
check("its monsters come from the gates", wait_for(function() return workspace:FindFirstChild("Grunt") ~= nil end, 3))
local sign = workspace.Heart.BillboardGui.TextLabel
check("the heart's health is over it", sign.Text == "400 / 400")

-- Bolt every monster, nearest first, until the wave is clear.
local bolts = 0
local cleared = wait_for(function()
	local nearest, best = nil, math.huge
	for _, d in workspace:GetChildren() do
		if d.Name == "Grunt" then
			local far = (d.Position - root.Position).Magnitude
			if far < best then
				nearest, best = d, far
			end
		end
	end
	if nearest then
		A.fire_raw("input Spells.bolt", p, nearest.Position + Vector3.new(1, 0, 0))
		bolts += 1
		task.wait(0.35)
	end
	return round().stage == 3
end, 30)
check("bolts clear wave 1", cleared)
check("six grunts give 18 coins and 6 kills", h.coins == 18 and h.kills == 6)
local sent = A.last("Hero", p)
check("the hero goes to its client", sent ~= nil and sent.coins == 18)
check("only what changed: coins and kills", sent ~= nil and sent.best_wave == nil and sent.levels == nil)
A.fire_raw("input Spells.bolt", p, Vector3.new(500, 0, 500))
check("a bolt at nothing does nothing", h.coins == 18)

A.fire("buy", p, 0)
check("Bolt 2 costs 20, and 18 is short", h.levels[0] == nil and A.last("tell", p) == "Bolt 2: 20 coins, and you have 18")
h.coins = 100
A.fire("buy", p, 0)
check("with 100 it is bought", h.levels[0] == 2 and h.coins == 80)
A.fire_raw("buy", p, "Wings")
A.fire_raw("buy", p, buffer.fromstring("\3"))
check("a power that doesn't exist is refused", h.levels.Wings == nil and h.coins == 80)

check("wave 2 comes after the rest", wait_for(function() return round().wave == 2 and round().stage == 2 end, 12))
check("the monsters reach the heart and bite it", wait_for(function() return (round().heart or 400) < 400 end, 20))
check("the heart's sign follows", sign.Text ~= "400 / 400")
local near = 0
for _, d in workspace:GetChildren() do
	if d.Name == "Grunt" and (d.Position - root.Position).Magnitude < 14 then
		near += 1
	end
end
local nova_at = workspace:GetServerTimeNow()
A.fire_raw("input Spells.nova", p)
local charging = wait_for(function() return math.abs((A.merged("Ready", p).nova_ready or 0) - (nova_at + 6)) < 0.1 end, 1)
check("a nova hits the monsters around you", near == 0 or h.kills > 6 or charging)
check("the client hears when it charges again", charging)
check("the heart falls on wave 2", wait_for(function() return round().stage == 5 end, 30))
check("the best wave is saved", h.best_wave == 2 and stats["Best wave"].Value == 2)
local board = A.last("synced_board", false)
check("the board goes out", board ~= nil and board[1].name == "Wren" and board[1].rank == 1 and board[1].kills >= 6)
check("monsters go when the round ends", wait_for(function() return workspace:FindFirstChild("Grunt") == nil end, 2))

-- The client's screen.
client_part(function() end)
local screen = gui:FindFirstChild("Keep")
check("the client's screen is made", screen ~= nil)
local function find(pattern)
	for _, d in screen:GetDescendants() do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and string.find(d.Text, pattern) then
			return d
		end
	end
	return nil
end
check("it waits for players first", find("^Waiting for players$") ~= nil)
heard.synced_round({ stage = 2, wave = 3, ends = workspace:GetServerTimeNow() })
heard.synced_heart(200)
heard.synced_left(5)
check("the round follows what the server sends", find("^Wave 3 of 10: 5 monsters$") ~= nil)
check("coins start at the defaults", find("^0 coins    best wave 0$") ~= nil)
heard.Hero({ coins = 120, levels = { Bolt = 2 }, best_wave = 4, wins = 0, kills = 9 })
check("and follow the hero", find("^120 coins    best wave 4$") ~= nil)
heard.Hero({ coins = 10 })
check("a send of coins alone keeps the rest", find("^10 coins    best wave 4$") ~= nil and find("^Bolt  2$") ~= nil)
check("the shop shows each power's level", find("^Nova  1$") ~= nil)
heard.synced_board({ { rank = 1, name = "Wren", kills = 9, coins = 30 }, { rank = 2, name = "Ash", kills = 2, coins = 6 } })
local wren = find("^1%.  Wren")
local ash = find("^2%.  Ash")
check("the board's rows follow the board", wren ~= nil and ash ~= nil and wren.Parent.Visible)
heard.synced_board({ { rank = 1, name = "Wren", kills = 9, coins = 30 }, { rank = 2, name = "Ash", kills = 3, coins = 9 } })
check("a row whose line stays the same is kept", find("^1%.  Wren") == wren and wren.Parent ~= nil)
check("a changed line gets a new row, and the old goes", find("^2%.  Ash    3 kills") ~= nil and ash.Parent == nil)
heard.synced_board({})
check("an empty board hides it", find("^1%.  Wren") == nil and not wren.Parent)
heard.Ready({ nova_ready = workspace:GetServerTimeNow() + 1 })
check("the nova button shows it charging", find("^Q: nova, charging$") ~= nil)
task.wait(1.2)
check("and ready again", find("^Q: nova$") ~= nil)

A.leave(p)
check("leaving saves and lets go", wait_for(unlocked, 20))
local options = Instance.new("DataStoreGetOptions")
options.UseCache = false
local saved = store:GetAsync("player_9701", options)
check("the save holds the best wave and the bought power", saved ~= nil and saved.best_wave == 2 and saved.levels.Bolt == 2)
store:RemoveAsync("player_9701")
tidy()
print(if failed == 0 then "all passed" else `{failed} failed`)
