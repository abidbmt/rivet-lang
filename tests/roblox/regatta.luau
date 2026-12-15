-- Game 15, Regatta, played by a test player on real Roblox: the lake is
-- built, the player's screen is made, they pick a hull and fittings on it and
-- press Launch; the client packs the design, the server reads it back whole,
-- and the boat waits at the dock with its sail, oars, flag and lantern. A
-- cheat's design, sent as a table, is dropped.
local real = game
local store = real:GetService("DataStoreService"):GetDataStore("Captain")

{{SERVERS}}

local function tidy()
	for _, d in workspace:GetChildren() do
		if d.Name == "Lake" or d.Name == "Buoy" or d.Name == "Finish" or d.Name == "Gull" then
			d:Destroy()
		end
	end
end
tidy()

local function program(game, Instance, expose)
{{PROGRAM}}
end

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
	local started = os.clock()
	while not cond() and os.clock() - started < limit do
		task.wait(0.1)
	end
	return cond()
end

local lake = workspace:FindFirstChild("Lake")
local buoys = 0
for _, d in workspace:GetChildren() do
	if d.Name == "Buoy" then
		buoys += 1
	end
end
check("the lake is built: water, shore, dock and a spawn", lake ~= nil and lake:FindFirstChild("Water") ~= nil
	and lake:FindFirstChild("Dock") ~= nil and lake:FindFirstChildOfClass("SpawnLocation") ~= nil)
check("with buoys between eight lanes at both ends, and a finish line", buoys == 18 and workspace:FindFirstChild("Finish") ~= nil)

store:RemoveAsync("player_9931")
local ava = A.player(9931, "Ava")
A.join(ava)
check("Ava loads with 60 coins", wait_for(function() return K.saves[ava] ~= nil end, 15) and K.saves[ava].coins == 60)

-- Ava's client: a screen in a Folder standing in for the PlayerGui, its
-- buttons pressed by the check, and what it sends fired at the server.
local gui = RealInstance.new("Folder")
gui.Name = "PlayerGui"
local heard, presses = {}, {}
local function client_part(expose_client)
	local remote = function(name)
		return {
			OnClientEvent = { Connect = function(_, f) heard[name] = f end },
			FireServer = function(_, ...)
				A.fire_raw(name, ava, ...)
			end,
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
	local Instance = {
		new = function(class)
			local inst = RealInstance.new(class)
			if class == "TextButton" then
				return wrap(inst, { Activated = { Connect = function(_, f) presses[inst] = f end } })
			end
			return wrap(inst)
		end,
	}
{{CLIENT}}
end
client_part(function() end)

local screen = gui:FindFirstChild("Regatta")
check("the client's screen is made", screen ~= nil)
local function find(pattern)
	for _, d in screen:GetDescendants() do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and string.find(d.Text, pattern) then
			return d
		end
	end
	return nil
end
local function press(text)
	local button = find("^" .. text .. "$")
	if button == nil or presses[button] == nil then
		print(`  no button {text}`)
		return
	end
	presses[button]()
end
check("it starts as a bare sloop", find("^Sloop: bare$") ~= nil and find("^0 of 5 slots    20 coins") ~= nil)
heard.Captain({ coins = 60, races = 0, wins = 0 })
check("and shows the captain's coins", find("^60 coins    0 wins in 0 races$") ~= nil)

press("Raft 0")
press("Sail 2")
press("Oars 1")
press("Flag")
press("Lantern")
check("a raft holds three fittings: the fourth is turned away on the screen", find("^Raft: Sail 2, Oars 1, Flag$") ~= nil
	and find("^A Raft holds 3 fittings$") ~= nil)
press("Undo")
press("Lantern")
check("Undo takes the last one off", find("^Raft: Sail 2, Oars 1, Lantern$") ~= nil and find("^3 of 3 slots    33 coins") ~= nil)
press("Sloop 20")
press("Sail 3")
check("a sloop has room for more", find("^Sloop: Sail 2, Oars 1, Lantern, Sail 3$") ~= nil)
local name = nil
for _, d in screen:GetDescendants() do
	if d:IsA("TextBox") then
		name = d
	end
end
name.Text = "Gull"
press("Launch")
check("Launch sends the design; a sloop of 77 coins is too dear for 60", A.last("tell", ava) == "This boat costs 77 coins and you have 60")
K.saves[ava].coins = 200
task.wait(1.1)
press("Launch")
check("with 200 coins the dock takes it", A.last("tell", ava) == "Gull waits in lane 1, for 77 coins" and K.saves[ava].coins == 123)
local boat = workspace:FindFirstChild("Gull")
local parts = {}
if boat then
	for _, d in boat:GetChildren() do
		parts[d.Name] = (parts[d.Name] or 0) + 1
	end
end
check("the boat is built from the design: a hull, two masts and sails, a pair of oars, a lantern",
	boat ~= nil and parts.Hull == 1 and parts.Mast == 2 and parts.Sail == 2 and parts.Oar == 2 and parts.Lantern == 1)
check("in lane 1, at the start", boat ~= nil and math.abs(boat:GetPivot().Position.X + 38.5) < 0.01)

-- A cheat sends the design as a table, as Luau would have taken it.
task.wait(1.1)
local errors = 0
local listening = real:GetService("ScriptContext").Error:Connect(function()
	errors += 1
end)
A.fire_raw("launch", ava, { name = "Cheat", hull = 2, fittings = { { "Sail", 99 } } })
task.wait(1.1)
-- Three bytes: no name, a hull past the last, no fittings.
local bad = buffer.create(3)
buffer.writeu8(bad, 1, 5)
A.fire_raw("launch", ava, bad, nil)
task.wait(0.2)
check("a design sent as a table or a bad buffer is dropped, without an error", A.last("tell", ava) == "Gull waits in lane 1, for 77 coins"
	and workspace:FindFirstChild("Cheat") == nil and errors == 0)
listening:Disconnect()

-- The race's state reaches the screen as a case with values.
local stage = A.last("synced_stage", false)
check("the server tells every screen the stage", type(stage) == "table" and stage[1] == "Entries")
heard.synced_stage(wire_pack.synced_stage({ "Racing", 3, workspace:GetServerTimeNow() - 12.5, 1, 4 }))
task.wait()
check("and the screen shows it", find("^Gale%. Racing, 0:12: 1 of 4 home$") ~= nil)
heard.synced_stage(wire_pack.synced_stage({ "Finished", "Gull", 2 }))
check("down to the winner", find("^Gull wins!$") ~= nil)

A.leave(ava)
store:RemoveAsync("player_9931")
tidy()
print(if failed == 0 then "all passed" else `{failed} failed`)
