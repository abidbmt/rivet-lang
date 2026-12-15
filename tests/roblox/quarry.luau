-- Game 11, Quarry, played by two test players on real Roblox: the quarry is
-- built of tagged parts whose attributes every side reads, a rock holds the
-- gate in front of it as an Instance, a part tagged by hand as in Studio is
-- mined too, two players strike one rock and the strike
-- that breaks it takes the ore, a gate is paid toward and opens exactly at
-- its toll, ore sells at a cart's rate, a stop in a press's handler names
-- who pressed at what and the calls before it, and the client's billboards
-- follow the attributes.
-- tests/roblox/run.py builds and runs it.
local real = game
local store = real:GetService("DataStoreService"):GetDataStore("Miner")
local tags = real:GetService("CollectionService")

{{SERVERS}}

local function tidy()
	for _, d in workspace:GetChildren() do
		if d.Name == "Quarry" or d.Name == "Ava" or d.Name == "Bo" or d.Name == "Handmade" or d.Name == "Odd" then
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
local function rgb(c)
	return `{math.round(c.R * 255)},{math.round(c.G * 255)},{math.round(c.B * 255)}`
end
local COLORS = { Stone = "140,136,130", Copper = "200,110,60", Iron = "170,150,140", Silver = "210,220,235", Gold = "250,200,60", Crystal = "150,110,255" }
local TOUGH = { Stone = 3, Copper = 5, Iron = 8, Silver = 12, Gold = 18, Crystal = 30 }
-- An ore is its case's number in the server's own tables, its name in attributes and saves.
local ORE = { Stone = 0, Copper = 1, Iron = 2, Silver = 3, Gold = 4, Crystal = 5 }
local ZONE_ORES = { { Stone = true, Copper = true, Iron = true }, { Iron = true, Silver = true, Gold = true }, { Gold = true, Crystal = true } }

-- A test player with a body: a Model whose root stands at `at`.
local function miner(id, name, at)
	store:RemoveAsync("player_" .. id)
	local p = A.player(id, name)
	local body = RealInstance.new("Model")
	body.Name = name
	local root = RealInstance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Anchored = true
	root.CanCollide = false
	root.CFrame = CFrame.new(at)
	root.Parent = body
	RealInstance.new("Humanoid").Parent = body
	body.PrimaryPart = root
	body.Parent = workspace
	p.Character = body
	A.join(p)
	return p, root
end
local function rock_in(zone)
	for _, r in tags:GetTagged("Rock") do
		if r:GetAttribute("zone") == zone and r:GetAttribute("hits") > 0 and r.Parent and r.Parent.Name == "Quarry" then
			return r
		end
	end
	return nil
end
local function gate(label)
	for _, g in tags:GetTagged("Gate") do
		if g:GetAttribute("label") == label then
			return g
		end
	end
	return nil
end
local function cart(rate)
	for _, c in tags:GetTagged("Cart") do
		if c:GetAttribute("rate") == rate then
			return c
		end
	end
	return nil
end

-- The quarry, its parts tagged, their values in attributes.
local quarry = workspace:FindFirstChild("Quarry")
local rocks = tags:GetTagged("Rock")
check("the quarry is built: three floors, nine cliffs, two gates, 28 rocks and two carts", quarry ~= nil and #quarry:GetChildren() == 3 + 9 + 2 + 28 + 2 and #rocks == 28 and #tags:GetTagged("Gate") == 2 and #tags:GetTagged("Cart") == 2)
local right = true
for _, r in rocks do
	local ore, zone = r:GetAttribute("ore"), r:GetAttribute("zone")
	right = right and ZONE_ORES[zone] ~= nil and ZONE_ORES[zone][ore] == true and r:GetAttribute("hits") == TOUGH[ore]
end
check("each rock holds an ore of its zone, with its toughness in strikes, as attributes", right)
task.wait(0.2)
local painted = true
for _, r in rocks do
	painted = painted and rgb(r.Color) == COLORS[r:GetAttribute("ore")]
end
check("`on Rock.added` painted every rock its ore's color", painted)
local iron = gate("Iron Gate")
check("the gates hold their tolls", iron ~= nil and iron:GetAttribute("cost") == 300 and iron:GetAttribute("paid") == nil and gate("Crystal Gate"):GetAttribute("cost") == 1500)
local linked = true
for _, r in rocks do
	local behind = r:GetAttribute("behind")
	local want = ({ nil, iron, gate("Crystal Gate") })[r:GetAttribute("zone")]
	if want == nil then
		linked = linked and behind == nil
	else
		linked = linked and typeof(behind) == "InstanceHandle" and behind:Get() == want
	end
end
check("each rock past a gate holds that gate, as an Instance attribute", linked)

-- Parts tagged by hand, as in Studio's Tags and Attributes panes.
local hand = RealInstance.new("Part")
hand.Name = "Handmade"
hand.Anchored = true
hand.Position = Vector3.new(-60, 3, -40)
hand:SetAttribute("ore", "Gold")
hand.Parent = workspace
hand:AddTag("Rock")
local odd = RealInstance.new("Part")
odd.Name = "Odd"
odd.Anchored = true
odd.Position = Vector3.new(-60, 3, -50)
odd:SetAttribute("ore", 7)
odd:SetAttribute("hits", 2.5)
odd.Parent = workspace
odd:AddTag("Rock")
task.wait(0.3)
check("a part tagged Rock by hand is a Rock: painted gold, with the default 3 strikes", rgb(hand.Color) == COLORS.Gold and hand.Transparency == 0)
check("attributes of the wrong type read as the defaults: Stone, 3 strikes", rgb(odd.Color) == COLORS.Stone and odd.Transparency == 0)

local ava, ava_root = miner(9941, "Ava", Vector3.new(0, 4, -60))
local bo, bo_root = miner(9942, "Bo", Vector3.new(0, 4, -60))
check("two miners load", wait_for(function() return K.saves[ava] ~= nil and K.saves[bo] ~= nil end, 15))
local a, b = K.saves[ava], K.saves[bo]
check("with no coins, the first pick and an empty bag", a.coins == 0 and a.pick == 1 and next(a.bag) == nil and a.mined == 0)
local stats = ava.root:FindFirstChild("leaderstats")
check("the leaderboard shows coins and ore", stats ~= nil and stats:FindFirstChild("Coins") ~= nil and stats:FindFirstChild("Ore") ~= nil)

-- A swing of the pick, as a client sends it: a press of `Pick.swing` aimed
-- at a part, a rock, a gate or a cart.
local function swing(p, part)
	A.fire_raw("input Pick.swing", p, part.Position, part)
end

-- Striking.
local rock = rock_in(1)
swing(ava, rock)
check("a strike from afar is turned away", A.last("tell", ava) == "Walk up to the rock to mine it" and rock:GetAttribute("hits") == TOUGH[rock:GetAttribute("ore")])
ava_root.CFrame = CFrame.new(rock.Position + Vector3.new(0, 0, 4))
bo_root.CFrame = CFrame.new(rock.Position + Vector3.new(4, 0, 0))
task.wait(0.3)
local before = rock:GetAttribute("hits")
swing(ava, rock)
check("a strike takes one off the rock's attribute", rock:GetAttribute("hits") == before - 1)
-- Two players strike the rock's last strike at once: the first to arrive takes the ore.
rock:SetAttribute("hits", 1)
local ore = rock:GetAttribute("ore")
task.wait(0.3)
swing(bo, rock)
swing(ava, rock)
check("of two strikes at a rock's last, the first breaks it and takes the ore", b.bag[ORE[ore]] == 1 and a.bag[ORE[ore]] == nil and b.mined == 1 and a.mined == 0 and A.last("tell", bo) == `+1 {ore}`)
check("a broken rock shows as broken", rock:GetAttribute("hits") == 0 and rock.Transparency > 0.5 and not rock.CanCollide)
local broken = rock

-- The Iron Gate.
local deep = rock_in(2)
ava_root.CFrame = CFrame.new(deep.Position + Vector3.new(0, 0, 4))
task.wait(0.3)
swing(ava, deep)
check("a rock past a closed gate can't be mined, and the server names the gate it holds", A.last("tell", ava) == "That rock is past the Iron Gate" and deep:GetAttribute("hits") == TOUGH[deep:GetAttribute("ore")])
ava_root.CFrame = CFrame.new(iron.Position + Vector3.new(0, -2, -3))
bo_root.CFrame = CFrame.new(iron.Position + Vector3.new(3, -2, -3))
task.wait(0.3)
swing(ava, iron)
check("paying with no coins is turned away", A.last("tell", ava) == "You have no coins: sell your ore at a cart" and iron:GetAttribute("paid") == nil)
a.coins, b.coins = 100, 100
task.wait(0.3)
swing(ava, iron)
check("a click puts 25 coins toward the gate", a.coins == 75 and iron:GetAttribute("paid") == 25)
iron:SetAttribute("paid", 290)
task.wait(0.3)
swing(bo, iron)
swing(ava, iron)
check("the last 10 coins of the toll open it, and nobody pays past it", b.coins == 90 and a.coins == 75 and iron:GetAttribute("paid") == 300)
check("the gate swings open", not iron.CanCollide and iron.Transparency > 0.5)
check("everyone hears who opened it", A.last("opened", false) == "Bo")
ava_root.CFrame = CFrame.new(deep.Position + Vector3.new(0, 0, 4))
task.wait(0.3)
before = deep:GetAttribute("hits")
swing(ava, deep)
check("past the open gate, rocks can be mined", deep:GetAttribute("hits") == before - 1)

-- Selling.
a.bag = { [ORE.Stone] = 4, [ORE.Gold] = 1 }
task.wait(0.6)
swing(ava, cart(100))
check("selling far from a cart is turned away", A.last("tell", ava) == "Walk up to the cart to sell" and a.bag[ORE.Stone] == 4)
ava_root.CFrame = CFrame.new(cart(150).Position + Vector3.new(0, 0, 4))
task.wait(0.6)
swing(ava, cart(150))
check("the deep cart pays half again: 4 Stone and 1 Gold sell for 54", A.last("tell", ava) == "Sold 5 ore for 54 coins" and a.coins == 75 + 54 and next(a.bag) == nil)
check("the leaderboard shows the coins", stats.Coins.Value == a.coins)

-- A full bag, and a better pick.
a.bag = { [ORE.Stone] = 20 }
ava_root.CFrame = CFrame.new(deep.Position + Vector3.new(0, 0, 4))
task.wait(0.3)
swing(ava, deep)
check("a full bag mines no more", A.last("tell", ava) == "Your bag is full: sell your ore at a cart")
a.coins = 10
task.wait(0.6)
A.fire("buy_pick", ava)
check("the second pick costs 40", A.last("tell", ava) == "The next pick costs 40 coins" and a.pick == 1)
a.coins = 50
task.wait(0.6)
A.fire("buy_pick", ava)
check("with 50 coins it is bought", a.pick == 2 and a.coins == 10)

-- A stop inside a press's handler names who pressed, at what, and the calls
-- before it.
local cy = A.player(9943, "Cy")
cy.Character = { FindFirstChild = function() error("the body is gone") end }
K.saves[cy] = a
-- The error is the stop's first line; all of it is a warning just before.
local first, whole = nil, ""
local listening = real:GetService("LogService").MessageOut:Connect(function(m, kind)
	if kind == Enum.MessageType.MessageWarning and string.find(m, "sent by Cy (9943)", 1, true) then
		whole = m
	elseif kind == Enum.MessageType.MessageError and string.find(m, "the body is gone", 1, true) then
		first = string.match(m, "^(.-)\n    Stack Begin") or m
	end
end)
swing(cy, deep)
task.wait()
listening:Disconnect()
K.saves[cy] = nil
local message = whole
print(first)
print(message)
local pressed = "Pick.swing.Pressed%(at: Vector3%([^)]*%), part: Workspace%.Quarry%."
check("a stop in a press's handler is its first line alone", first ~= nil and string.find(first, "\n", 1, true) == nil and string.sub(message, 1, #first + 1) == first .. "\n")
check("a stop in a press's handler names its Rivet lines, who pressed and at what", string.find(message, "at digging%.rivet:%d+, in strike") ~= nil and string.find(message, "in the `on` at digging%.rivet:%d+, sent by Cy %(9943%): " .. pressed .. "Rock%)\n") ~= nil)
check("and the calls the server heard before it, oldest first", string.find(message, "the last calls the server heard, oldest first:\n", 1, true) ~= nil and string.find(message, "Bo %(9942%): " .. pressed .. "Iron Gate%), ") ~= nil and string.find(message, "Ava %(9941%): " .. pressed .. "Cart%), ") ~= nil and string.find(message, "Ava %(9941%): buy_pick%(%), [%d%.]+ s before\n") ~= nil)

-- The client's screen and billboards.
client_part(function() end)
local screen = gui:FindFirstChild("Quarry")
check("the client's screen is made", screen ~= nil)
local shown = texts(screen)
check("it starts at the defaults", has(shown, "^0 coins    Digger    pick 1$") ~= nil and has(shown, "^Bag 0 of 20, a strike takes 1$") ~= nil and has(shown, "^Better pick: 40$") ~= nil)
heard.Miner({ coins = 12345, pick = 3, mined = 120, bag = { Gold = 2, Stone = 3 } })
shown = texts(screen)
check("and follows the miner", has(shown, "^12%.3K coins    Prospector    pick 3$") ~= nil and has(shown, "^Bag 5 of 40, a strike takes 3$") ~= nil and has(shown, "^Better pick: 360$") ~= nil)
local function board(part)
	local b = part:FindFirstChildOfClass("BillboardGui")
	return b and texts(b)[1]
end
local other = rock_in(1)
local other_ore = other:GetAttribute("ore")
check("over each rock, its ore and strikes left", board(other) == `{other_ore}  {TOUGH[other_ore]}/{TOUGH[other_ore]}` and board(hand) == "Gold  3/18")
check("over a gate, its toll; over a cart, its rate", board(iron) == "Iron Gate: open" and board(gate("Crystal Gate")) == "Crystal Gate: 0 of 1500 coins" and board(cart(150)) == "Sell ore: 150%")
other:SetAttribute("hits", 2)
gate("Crystal Gate"):SetAttribute("paid", 75)
check("they follow the attributes the server sets", wait_for(function() return board(other) == `{other_ore}  2/{TOUGH[other_ore]}` and board(gate("Crystal Gate")) == "Crystal Gate: 75 of 1500 coins" end, 2))
check("a broken rock's billboard says so", board(broken) == "growing back")
local heart = rock_in(3)
local heart_ore = heart:GetAttribute("ore")
check("the client reads the gate a rock holds: a rock in the Heart names the Crystal Gate", board(heart) == `{heart_ore}, past the Crystal Gate`)

-- The Crystal Gate destroyed: the rocks that held it read nil, on the server and the client.
ava_root.CFrame = CFrame.new(heart.Position + Vector3.new(0, 0, 4))
task.wait(0.3)
swing(ava, heart)
check("a rock in the Heart can't be mined while its gate is shut", A.last("tell", ava) == "That rock is past the Crystal Gate")
gate("Crystal Gate"):Destroy()
task.wait(0.3)
before = heart:GetAttribute("hits")
swing(ava, heart)
check("once the gate is destroyed, the server reads the rock's gate as nil: it can be mined", heart:GetAttribute("hits") == before - 2 and typeof(heart:GetAttribute("behind")) == "InstanceHandle")
check("and so does the client: its label, set again by the strike, names no gate", wait_for(function() return board(heart) == `{heart_ore}  {before - 2}/{TOUGH[heart_ore]}` end, 2))

-- The broken rock grows back.
check("a broken rock grows back after 12 s, as a fresh rock of its zone", wait_for(function() return broken:GetAttribute("hits") > 0 end, 14) and broken.CanCollide and ZONE_ORES[1][broken:GetAttribute("ore")] and broken:GetAttribute("hits") == TOUGH[broken:GetAttribute("ore")])
check("and its billboard follows", wait_for(function() return board(broken) == `{broken:GetAttribute("ore")}  {broken:GetAttribute("hits")}/{broken:GetAttribute("hits")}` end, 2))

A.leave(ava)
A.leave(bo)
check("leaving saves and lets go", wait_for(function() return unlocked(9941) and unlocked(9942) end, 20))
local options = Instance.new("DataStoreGetOptions")
options.UseCache = false
local saved = store:GetAsync("player_9941", options)
check("the save holds the coins, the pick, the bag and the ore mined", saved ~= nil and saved.coins == 10 and saved.pick == 2 and saved.bag.Stone == 20)
store:RemoveAsync("player_9941")
store:RemoveAsync("player_9942")
tidy()
print(if failed == 0 then "all passed" else `{failed} failed`)
