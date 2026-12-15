-- Game 6, the workshop, played by a test player on real Roblox: strike, hire,
-- sharpen, earn each second, see it on the board, and come back to what the
-- helpers made while away. The client's screen is made too, and follows what
-- the server sends. tests/roblox/run.py builds and runs it.
local real = game
local store = real:GetService("DataStoreService"):GetDataStore("Workshop")

{{SERVERS}}

for _, name in { "Floor", "Anvil", "SpawnLocation" } do
	local old = workspace:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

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

local A = server()
local W
program(A.game, A.Instance, function(w) W = w end)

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
-- A GUI's Color3 is kept as floats, not doubles.
local function same(a, b)
	return math.abs(a.R - b.R) < 0.003 and math.abs(a.G - b.G) < 0.003 and math.abs(a.B - b.B) < 0.003
end
local function unlocked()
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	local _, info = store:GetAsync("player_9601", options)
	return info == nil or info:GetMetadata().rivet_lock == nil
end

store:RemoveAsync("player_9601")
local p = A.player(9601, "Wren")
A.join(p)
check("a new workshop loads", wait_for(function() return W.saves[p] ~= nil end, 15))
local w = W.saves[p]
check("it starts with no gears and a blunt hammer", w.gears == 0 and w.hammer == 1)
local made = p.root:FindFirstChild("leaderstats") and p.root.leaderstats:FindFirstChild("Made")
check("the leaderboard shows what was made", made ~= nil and made.Value == 0)
local sign = workspace.Anvil.BillboardGui.TextLabel

for _ = 1, 10 do
	A.fire("strike", p)
end
check("a strike makes a gear", w.gears == 10 and w.made == 10)
check("the leaderboard follows it", made.Value == 10)
check("so does the sign over the anvil", sign.Text == "10 gears made here")
A.fire("hire", p, 0)
check("a helper costs 15", w.gears == 10 and A.last("tell", p) == "Apprentice: 15 gears, and you have 10")
for _ = 1, 5 do
	A.fire("strike", p)
end
A.fire("hire", p, 0)
check("and is hired with 15", w.gears == 0 and w.helpers[0] == 1)
A.fire_raw("hire", p, "Robot")
A.fire_raw("hire", p, buffer.fromstring("\9"))
check("a helper that doesn't exist is refused", w.helpers.Robot == nil)
for _ = 1, 20 do
	A.fire("strike", p)
end
check("more than 15 strikes a second are dropped", w.made <= 16)
task.wait(2.5)
check("a helper makes a gear each second", w.gears >= 2 and made.Value == w.made)
w.gears = 100
A.fire("sharpen", p)
check("sharpening costs 25 and adds one a strike", w.hammer == 2 and w.gears == 75)
task.wait(1.1)
A.fire("strike", p)
check("a strike now makes two", w.gears >= 77 and w.gears <= 79)

task.wait()
local sent = A.merged("Workshop", p)
check("its client is sent the workshop", sent.hammer == 2 and sent.helpers.Apprentice == 1)
local last = A.last("Workshop", p)
check("after the first send, only what changed", last ~= nil and last.hammer == nil and last.gears ~= nil)
check(
	"the board goes out every third second",
	wait_for(function()
		local board = A.last("synced_board", false)
		return board ~= nil and board[1].name == "Wren" and board[1].made > 0
	end, 4)
)

-- The client's screen.
local mine
client_part(function(m) mine = m end)
local screen = gui:FindFirstChild("Workshop")
check("the client's screen is made whole, then put in", screen ~= nil and #screen:GetChildren() == 4)
local function find(pattern)
	for _, d in screen:GetDescendants() do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and string.find(d.Text, pattern) then
			return d
		end
	end
	return nil
end
check("it shows the defaults before the server sends", find("^0 gears$") ~= nil and find("^Apprentice  x0$") ~= nil)
heard.Workshop({ gears = 40, made = 60, hammer = 2, helpers = { Apprentice = 1 }, seen = 0 })
check("the gear count follows what the server sends", find("^40 gears$") ~= nil and find("^0 gears$") == nil)
check("so does a shop row", find("^Apprentice  x1$") ~= nil and find("^Waterwheel  x0$") ~= nil)
local buy = find("^17$")
check("a buy button shows the next price", buy ~= nil)
check("and is green when you can pay", same(buy.BackgroundColor3, Color3.fromRGB(70, 160, 90)))
heard.Workshop({ gears = 5, made = 60, hammer = 2, helpers = { Apprentice = 1 }, seen = 0 })
check("and grey when you can't", same(buy.BackgroundColor3, Color3.fromRGB(90, 90, 96)))
check("the strike button follows the hammer", find("^Strike  %+2$") ~= nil)
check("the board starts empty", find("^Nobody has made a gear yet$") ~= nil)
heard.synced_board({ { name = "Wren", made = 99 }, { name = "Ash", made = 5 } })
check("its rows follow the board", find("^1%.  Wren    99$") ~= nil and find("^2%.  Ash    5$") ~= nil)
check("and the empty line goes", find("^Nobody has made a gear yet$") == nil)
heard.synced_board({ { name = "Ash", made = 120 } })
check("rows are made again, none twice", find("^1%.  Ash    120$") ~= nil and find("Wren") == nil)
heard.tell("Hired: Apprentice")
local note = find("^Hired: Apprentice$")
check("a note shows", note ~= nil and note.Visible)
task.wait(4.5)
check("and goes after 4 seconds", note.Text == "" and not note.Visible)

-- Away for two hours, with one apprentice: half speed, 3600 gears.
w.seen = os.time() - 7200
local before = w.gears
A.leave(p)
check("leaving saves and lets go", wait_for(unlocked, 20))
local q = A.player(9601, "Wren")
A.join(q)
check("coming back loads the same workshop", wait_for(function() return W.saves[q] ~= nil end, 30))
local back = W.saves[q]
check("helpers worked while you were away", back.gears >= before + 3600 and back.gears <= before + 3610)
check("and you are told", string.find(A.last("tell", q) or "", "your helpers made 36", 1, true) ~= nil)
A.leave(q)
wait_for(unlocked, 20)
store:RemoveAsync("player_9601")
for _, name in { "Floor", "Anvil", "SpawnLocation" } do
	local old = workspace:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end
print(if failed == 0 then "all passed" else `{failed} failed`)
