-- Game 9, Lanterns, played by two test players on real Roblox: the meadow is
-- built, a wish TextService can't read comes back with the sparks, a wish it
-- reads flies as a lantern, the other player lights it, sparks are gathered
-- and hues bought. The client's screen is made too, and follows the keeper.
-- tests/roblox/run.py builds and runs it.
local real = game
local store = real:GetService("DataStoreService"):GetDataStore("Keeper")

{{SERVERS}}

local function tidy()
	for _, d in workspace:GetChildren() do
		if d.Name == "Meadow" or d.Name == "Lantern" or d.Name == "Ava" or d.Name == "Bo" then
			d:Destroy()
		end
	end
end
tidy()

-- TextService: the real one first, which can't read a test player's wish,
-- then a stand-in that reads it as written.
local real_text = real:GetService("TextService")
local reads = false
local text_service = {
	FilterStringAsync = function(_, text, id)
		if not reads then
			return real_text:FilterStringAsync(text, id)
		end
		return {
			GetNonChatStringForBroadcastAsync = function()
				return text
			end,
		}
	end,
}

local function program(game, Instance, expose)
{{PROGRAM}}
end

-- A player's client, whose remotes the test fires, with its screen put in a
-- Folder standing in for the PlayerGui.
local heard = {}
local sent = {}
local gui = RealInstance.new("Folder")
gui.Name = "PlayerGui"
local function client_part(expose_client)
	local remote = function(name)
		return {
			OnClientEvent = { Connect = function(_, f) heard[name] = function(...) f(wire_in(name, ...)) end end },
			FireServer = function(_, ...) table.insert(sent, { name, wire_out(name, ...) }) end,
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
-- What a script can't fire: a ClickDetector's click and a Part's touch.
local clicks = {}
local touches = {}
A.fakes_for = function(class, inst)
	if class == "ClickDetector" then
		return { MouseClick = { Connect = function(_, f) clicks[inst] = f end } }
	elseif class == "Part" then
		-- Roblox fires no touch on a part with CanTouch off.
		return { Touched = { Connect = function(_, f)
			touches[inst] = function(hit) if inst.CanTouch then f(hit) end end
		end } }
	end
	return nil
end
local game_get = A.game.GetService
A.game.GetService = function(self, name)
	if name == "TextService" then
		return text_service
	end
	return game_get(self, name)
end
local K
program(A.game, A.Instance, function(k) K = k end)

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

-- A test player with a body: a Model with a head and a Humanoid.
local function keeper(id, name, at)
	store:RemoveAsync("player_" .. id)
	local p = A.player(id, name)
	local body = RealInstance.new("Model")
	body.Name = name
	local head = RealInstance.new("Part")
	head.Name = "Head"
	head.Anchored = true
	head.CFrame = CFrame.new(at)
	head.Parent = body
	local root = RealInstance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Anchored = true
	root.CanCollide = false
	root.CFrame = CFrame.new(at - Vector3.new(0, 1.5, 0))
	root.Parent = body
	RealInstance.new("Humanoid").Parent = body
	body.PrimaryPart = head
	body.Parent = workspace
	p.Character = body
	A.join(p)
	return p, head
end

local meadow = workspace:FindFirstChild("Meadow")
local sparks = {}
if meadow then
	for _, d in meadow:GetChildren() do
		if d.Name == "Spark" then
			table.insert(sparks, d)
		end
	end
end
check("the meadow is built: grass, a lake, a dock, 8 lamps and 24 sparks", meadow ~= nil and meadow:FindFirstChild("Lake") ~= nil and meadow:FindFirstChild("Dock") ~= nil and #sparks == 24 and #meadow:GetChildren() == 3 + 16 + 24)
check("night falls", math.abs(real:GetService("Lighting").ClockTime - 20.5) < 0.01)

local ava, ava_head = keeper(9901, "Ava", Vector3.new(0, 4.5, 20))
local bo = keeper(9902, "Bo", Vector3.new(10, 4.5, 20))
check("two keepers load", wait_for(function() return K.saves[ava] ~= nil and K.saves[bo] ~= nil end, 15))
local a, b = K.saves[ava], K.saves[bo]
check("with 20 sparks and gold lanterns", a.sparks == 20 and a.hue == "Gold" and a.hues.Gold == true and a.released == 0)
local stats = ava.root:FindFirstChild("leaderstats")
check("the leaderboard shows lit and lanterns", stats ~= nil and stats:FindFirstChild("Lit") ~= nil and stats:FindFirstChild("Lanterns") ~= nil)

-- The rules turn wishes away before anything waits.
A.fire("release", ava, "   ")
check("an empty wish is turned away", A.last("tell", ava) == "Write a wish first" and a.sparks == 20)
A.fire("release", ava, string.rep("a", 61))
check("so is a long one", A.last("tell", ava) == "A wish fits in 60 letters")

-- Roblox's TextService can't read a test player's wish: an Err, not a stop.
task.wait(0.6)
A.fire("release", ava, "rain tomorrow")
check("a wish TextService can't read gives the sparks back", wait_for(function() return A.last("tell", ava) == "The wind took that wish before it could be read. Your sparks are back" end, 10) and a.sparks == 20)
check("and no lantern flies", workspace:FindFirstChild("Lantern") == nil)

-- With TextService reading it, the wish flies.
reads = true
task.wait(0.6)
A.fire("release", ava, "  rain tomorrow ")
check("a read wish flies as a lantern", wait_for(function() return workspace:FindFirstChild("Lantern") ~= nil end, 5))
local lantern = workspace:FindFirstChild("Lantern")
check("it costs 10 sparks and counts", a.sparks == 10 and a.released == 1 and stats.Lanterns.Value == 1)
check("Ava hears it", A.last("tell", ava) == "Your lantern is up. Others can click it to light it")
local labels = {}
for _, d in lantern:GetDescendants() do
	if d:IsA("TextLabel") then
		table.insert(labels, d.Text)
	end
end
check("it carries the wish, trimmed, and who sent it", labels[1] == "rain tomorrow" and labels[2] == "Ava")
local y = lantern.Position.Y
check("it starts above Ava's head", y > ava_head.Position.Y + 3 and y < ava_head.Position.Y + 10)
task.wait(1)
check("and climbs", lantern.Position.Y > y + 2)
A.fire("release", ava, "another")
check("the next waits for the last to lift off", A.last("tell", ava) == "Your last lantern is still lifting off")

-- Bo clicks Ava's lantern.
local click = clicks[lantern:FindFirstChildOfClass("ClickDetector")]
check("the lantern can be clicked", click ~= nil)
click(bo)
local glow = lantern:FindFirstChildOfClass("PointLight")
check("Bo lights it: brighter, +1 for Ava, +2 sparks for Bo", math.abs(glow.Brightness - 1.6) < 0.01 and a.lit == 1 and b.sparks == 22 and stats.Lit.Value == 1)
check("both hear it", A.last("tell", bo) == "You lit Ava's lantern: +2 sparks" and A.last("tell", ava) == "Bo lit your lantern")
click(bo)
check("not twice", A.last("tell", bo) == "You lit that one already" and a.lit == 1)
click(ava)
check("and nobody lights their own", A.last("tell", ava) == "That one is yours: the others light it" and a.lit == 1)

-- Ava walks into a spark.
local spark = sparks[1]
touches[spark](ava_head)
check("a spark gives one more", a.sparks == 11 and spark.Transparency == 1 and spark.CanTouch == false)
touches[spark](ava_head)
check("and is gone until it comes back", a.sparks == 11)
local stray = RealInstance.new("Part")
touches[sparks[2]](stray)
check("a part that is nobody's gathers nothing", a.sparks == 11 and sparks[2].Transparency == 0)
stray:Destroy()

-- The hue shop.
A.fire("pick_hue", ava, "Rose")
check("rose costs 20, and 11 is short", A.last("tell", ava) == "Rose lanterns cost 20 sparks" and a.hue == "Gold")
a.sparks = 100
task.wait(0.3)
A.fire("pick_hue", ava, "Rose")
check("with 100 it is bought and picked", a.hue == "Rose" and a.hues.Rose == true and a.sparks == 80 and A.last("tell", ava) == "Rose lanterns are yours")
task.wait(0.3)
A.fire("pick_hue", ava, "Sky")
check("sky opens after 5 lanterns", A.last("tell", ava) == "Sky lanterns open after 5 lanterns" and a.hue == "Rose")
task.wait(0.3)
A.fire("pick_hue", ava, "Gold")
check("an owned hue is free to pick again", a.hue == "Gold" and a.sparks == 80 and A.last("tell", ava) == "Your next lantern is Gold")
check("the spark comes back", wait_for(function() return spark.CanTouch == true and spark.Transparency == 0 end, 10))

-- The client's screen.
client_part(function() end)
local screen = gui:FindFirstChild("Lanterns")
check("the client's screen is made", screen ~= nil)
local function find(pattern)
	for _, d in screen:GetDescendants() do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and string.find(d.Text, pattern) then
			return d
		end
	end
	return nil
end
check("it starts at the defaults", find("^20 sparks    Ember: 0 lit$") ~= nil and find("^Gold %*$") ~= nil and find("^Rose: 20$") ~= nil and find("^Jade: 2 lanterns$") ~= nil)
heard.Keeper({ sparks = 64, lit = 12, released = 3, hues = { Gold = true, Jade = true }, hue = "Jade" })
check("and follows the keeper", find("^64 sparks    Beacon: 12 lit$") ~= nil and find("^Jade %*$") ~= nil and find("^Gold$") ~= nil and find("^Sky: 5 lanterns$") ~= nil)
local box
for _, d in screen:GetDescendants() do
	if d:IsA("TextBox") then
		box = d
	end
end
check("there is a box for the wish", box ~= nil and box.PlaceholderText == "Write a wish, up to 60 letters")
heard.tell("Bo lit your lantern")
check("what the server tells shows", find("^Bo lit your lantern$") ~= nil)

A.leave(ava)
A.leave(bo)
check("leaving saves and lets go", wait_for(function() return unlocked(9901) and unlocked(9902) end, 20))
local options = Instance.new("DataStoreGetOptions")
options.UseCache = false
local saved = store:GetAsync("player_9901", options)
check("the save holds the sparks, the hues and the light", saved ~= nil and saved.sparks == 80 and saved.lit == 1 and saved.released == 1 and saved.hue == "Gold" and saved.hues.Rose == true)
store:RemoveAsync("player_9901")
store:RemoveAsync("player_9902")
tidy()
print(if failed == 0 then "all passed" else `{failed} failed`)
