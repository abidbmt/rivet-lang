-- Game 10, Harbor, played by two test players on real Roblox: the harbor is
-- built, floats are cast and reeled, a fish gets away, the bucket is sold at
-- the stall with a tenth to the chest, a rod is bought, the market moves, a
-- stop inside a press's handler names its Rivet lines, the player and the
-- press, and the client's screen follows.
-- tests/roblox/run.py builds and runs it.
local real = game
local store = real:GetService("DataStoreService"):GetDataStore("Angler")
-- The warnings, where a stop's lines after its first go on Roblox, and the
-- errors, where its first line goes.
local warnings, errors = {}, {}
local listening = real:GetService("LogService").MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageWarning then
		table.insert(warnings, message)
	elseif kind == Enum.MessageType.MessageError then
		table.insert(errors, message)
	end
end)

{{SERVERS}}

local function tidy()
	for _, d in workspace:GetChildren() do
		if d.Name == "Harbor" or d.Name == "Float" or d.Name == "Splash" or d.Name == "Ava" or d.Name == "Bo" then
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
local sent = {}
local gui = RealInstance.new("Folder")
gui.Name = "PlayerGui"
-- Where the client's input actions go, as they would in ReplicatedStorage.
local storage = RealInstance.new("Folder")
storage.Name = "ReplicatedStorage"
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
		GetMouse = function() return nil end,
	}
	local game = {
		GetService = function(_, name)
			if name == "Players" then
				return { LocalPlayer = me }
			elseif name == "ReplicatedStorage" then
				return { root = storage, WaitForChild = function() return folder end }
			end
			return real:GetService(name)
		end,
	}
	local Instance = { new = function(class) return wrap(RealInstance.new(class)) end }
{{CLIENT}}
end

local started = os.clock()
local A = server()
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
	local t = os.clock()
	while not cond() and os.clock() - t < limit do
		task.wait(0.1)
	end
	return cond()
end
local function unlocked(id)
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	local _, info = store:GetAsync("player_" .. id, options)
	return info == nil or info:GetMetadata().rivet_lock == nil
end
local function texts(root)
	local out = {}
	for _, d in root:GetDescendants() do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			table.insert(out, d.Text)
		end
	end
	return out
end
local function has(list, pattern)
	for _, t in list do
		if string.find(t, pattern) then
			return t
		end
	end
	return nil
end

-- A test player with a body: a Model whose root stands at `at`.
local function angler(id, name, at)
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
	return p, root
end

local harbor = workspace:FindFirstChild("Harbor")
check("the harbor is built: sea, beach, pier, 16 lamps on posts, the stall and the chest", harbor ~= nil and harbor:FindFirstChild("Sea") ~= nil and harbor:FindFirstChild("Pier") ~= nil and #harbor:GetChildren() == 4 + 32 + 5 + 1)
check("at dusk", math.abs(real:GetService("Lighting").ClockTime - 17.6) < 0.01)
local board = harbor:FindFirstChild("Board")
local prices = texts(board)
local wanted = has(prices, "wanted!")
check("the board lists seven fish, one of them wanted", #prices == 8 and wanted ~= nil and has(prices, "^Moonfish   %d+") ~= nil)
local chest = harbor:FindFirstChild("Chest")
check("the chest starts empty", has(texts(chest), "^Harbor chest: 0 coins$") ~= nil)

local ava, ava_root = angler(9911, "Ava", Vector3.new(0, 6, -70))
local bo = angler(9912, "Bo", Vector3.new(0, 6, -60))
check("two anglers load", wait_for(function() return K.saves[ava] ~= nil and K.saves[bo] ~= nil end, 15))
local a = K.saves[ava]
check("with no coins, the first rod and an empty bucket", a.coins == 0 and a.rod == 1 and #a.bucket == 0 and a.landed == 0)
local stats = ava.root:FindFirstChild("leaderstats")
check("the leaderboard shows coins and fish", stats ~= nil and stats:FindFirstChild("Coins") ~= nil and stats:FindFirstChild("Fish") ~= nil)

-- Casting: a press of `Fishing.cast`, sent as a client sends it, with where
-- the player aimed.
local function cast(p, at, part)
	A.fire_raw("input Fishing.cast", p, at, part)
end
cast(ava, Vector3.new(0, 0.5, 20))
check("a cast onto the beach is turned away", A.last("tell", ava) == "Click the sea to cast" and workspace:FindFirstChild("Float") == nil)
task.wait(0.3)
cast(ava, Vector3.new(110, 0.5, -165))
check("so is one too far away", A.last("tell", ava) == "That is too far to cast: walk out along the pier")
task.wait(0.3)
cast(ava, Vector3.new(12, 0.5, -90))
local float = workspace:FindFirstChild("Float")
check("a cast into the sea puts a float on the water", float ~= nil and math.abs(float.Position.X - 12) < 0.01 and math.abs(float.Position.Y - 0.7) < 0.01)
task.wait(0.3)
cast(ava, Vector3.new(12, 0.5, -90))
check("clicking before it dips loses the fish", A.last("tell", ava) == "Too soon: wait for the float to dip" and float.Parent == nil and #a.bucket == 0)

-- A bite, reeled in time.
task.wait(0.3)
cast(ava, Vector3.new(-8, 0.5, -95))
float = workspace:FindFirstChild("Float")
local bit = wait_for(function() return float.Color.R > 0.9 and float.Color.G < 0.4 end, 8)
check("within a few seconds the float dips, red", bit and float.Position.Y < 0.5)
cast(ava, Vector3.new(0, 0, 0))
check("clicking then lands a fish into the bucket", #a.bucket == 1 and a.landed == 1 and float.Parent == nil)
local first = a.bucket[1]
check("it weighs what its kind weighs, and is counted in the journal and as the record", first.weight > 0 and a.caught[first.fish] == 1 and a.record ~= nil and a.record.fish == first.fish)
check("Ava hears what it was", string.find(A.last("tell", ava) or "", "^A [%d%.]+ kg %a+!$") ~= nil)
check("the leaderboard counts it", stats.Fish.Value == 1)

-- A bite let go.
task.wait(0.3)
cast(ava, Vector3.new(-8, 0.5, -95))
check("a fish not reeled in gets away", wait_for(function() return A.last("tell", ava) == "It got away. Click as soon as the float dips" end, 10) and workspace:FindFirstChild("Float") == nil and #a.bucket == 1)

-- Selling.
A.fire("sell", ava)
check("selling far from the stall is turned away", A.last("tell", ava) == "Walk to the market stall on the beach to sell" and #a.bucket == 1)
a.bucket = { first, { fish = 2, weight = 5 }, { fish = 4, weight = 40 } }
ava_root.CFrame = CFrame.new(-34, 3, 22)
task.wait(0.6)
A.fire("sell", ava)
local tell = A.last("tell", ava) or ""
local sold, kept, cut = string.match(tell, "^Sold (%d+) fish for (%d+) coins, and (%d+) to the harbor chest$")
check("at the stall the bucket sells, a tenth to the chest", sold == "3" and #a.bucket == 0 and a.coins == tonumber(kept) and tonumber(cut) == (a.coins + tonumber(cut)) * 10 // 100)
check("the chest shows it", has(texts(chest), `^Harbor chest: {cut} coins$`) ~= nil)
check("and the leaderboard the coins", stats.Coins.Value == a.coins)

-- A better rod.
a.coins = 10
task.wait(0.6)
A.fire("buy_rod", ava)
check("a rod costs 60 at first", A.last("tell", ava) == "The next rod costs 60 coins" and a.rod == 1)
a.coins = 100
task.wait(0.6)
A.fire("buy_rod", ava)
check("with 100 coins the rod is bought", a.rod == 2 and a.coins == 40)

-- A full bucket.
local full = {}
for i = 1, 10 do
	full[i] = { fish = 0, weight = 0.2 }
end
a.bucket = full
ava_root.CFrame = CFrame.new(0, 6, -70)
task.wait(0.3)
cast(ava, Vector3.new(12, 0.5, -90))
check("a full bucket casts no more", A.last("tell", ava) == "Your bucket is full: sell at the market stall" and workspace:FindFirstChild("Float") == nil)

-- A stop inside a press's handler names its Rivet lines, the player and the
-- press: Ava's body breaks for one cast.
local body = ava.Character
ava.Character = { FindFirstChild = function() error("the body is gone") end }
cast(ava, Vector3.new(12, 0.5, -90), harbor:FindFirstChild("Sea"))
ava.Character = body
task.wait()
-- The error is the stop's first line, which the Error Report counts by; all
-- of it is the warning just before.
local stopped, whole = nil, ""
for _, e in errors do
	if string.find(e, "the body is gone", 1, true) then
		stopped = string.match(e, "^(.-)\n    Stack Begin") or e
	end
end
for _, w in warnings do
	if stopped ~= nil and string.sub(w, 1, #stopped + 1) == stopped .. "\n" then
		whole = w
	end
end
print(whole)
local press = "Ava (9911): Fishing.cast.Pressed(at: Vector3(12, 0.5, -90), part: Workspace.Harbor.Sea)"
check("a stop in a press's handler is its first line alone", stopped ~= nil and string.find(stopped, "\n", 1, true) == nil)
check("and all of it, before, names its Rivet lines, the player and the press", string.find(whole, "\n  at fishing%.rivet:%d+\n") ~= nil and string.find(whole, "\n  in the `on` at fishing%.rivet:%d+, sent by ") ~= nil and string.find(whole, `sent by {press}\n`, 1, true) ~= nil)
check("and the press among the last calls the server heard", string.find(whole, "\n  the last calls the server heard, oldest first:\n", 1, true) ~= nil and string.find(whole, `\n    {press}, 0.0 s before`, 1, true) ~= nil)

-- The client's screen.
client_part(function() end)
local screen = gui:FindFirstChild("Harbor")
check("the client's screen is made", screen ~= nil)
local shown = texts(screen)
check("it starts at the defaults", has(shown, "^0 coins    Deckhand    rod 1$") ~= nil and has(shown, "^Bucket 0 of 8, heaviest nothing yet%. Best ever: none yet$") ~= nil and has(shown, "^Journal: 0 of 7$") ~= nil and has(shown, "^Better rod: 60$") ~= nil)
heard.Angler({ coins = 12345, rod = 5, landed = 20, bucket = { { fish = "Cod", weight = 3 }, { fish = "Tuna", weight = 41.5 } }, caught = { Cod = 4, Tuna = 1 }, record = { fish = "Moonfish", weight = 2.5 } })
shown = texts(screen)
check("and follows the angler", has(shown, "^12%.3K coins    Angler    rod 5$") ~= nil and has(shown, "^Bucket 2 of 16, heaviest 41%.5 kg Tuna%. Best ever: 2%.5 kg Moonfish$") ~= nil and has(shown, "^Best rod$") ~= nil)
check("the journal shows what was found", has(shown, "^Journal: 2 of 7$") ~= nil and has(shown, "^Cod   4$") ~= nil and has(shown, "^Tuna   1$") ~= nil and has(shown, "^%?%?%?$") ~= nil)
heard.tell("A 3 kg Cod!")
check("what the server tells shows", has(texts(screen), "^A 3 kg Cod!$") ~= nil)

-- The market moves every 30 seconds, and wants another fish.
check("the market moves and wants another fish", wait_for(function() return has(texts(board), "wanted!") ~= wanted end, 40 - (os.clock() - started)))

A.leave(ava)
A.leave(bo)
check("leaving saves and lets go", wait_for(function() return unlocked(9911) and unlocked(9912) end, 20))
local options = Instance.new("DataStoreGetOptions")
options.UseCache = false
local saved = store:GetAsync("player_9911", options)
check("the save holds the coins, the rod, the bucket and the journal", saved ~= nil and saved.coins == 40 and saved.rod == 2 and #saved.bucket == 10 and saved.landed == 1 and saved.record ~= nil)
store:RemoveAsync("player_9911")
store:RemoveAsync("player_9912")
tidy()
listening:Disconnect()
print(if failed == 0 then "all passed" else `{failed} failed`)
