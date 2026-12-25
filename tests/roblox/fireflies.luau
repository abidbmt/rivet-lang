-- Game 19, Fireflies, on real Roblox: Ava's client builds its controls with
-- Roblox's own input actions, and its screen; she presses them through a
-- binding a script may fire, which Roblox turns into the same Pressed and
-- StateChanged a key, a trigger or a finger gives. Her client sends each
-- press alone, since the server hears presses and nothing more; the server
-- hears it as her swing or her jar, and her screen follows. What a cheat's
-- client adds to a press is ignored, and its presses past 60 a second are
-- dropped.
-- tests/roblox/run.py builds and runs it.
local real = game

{{SERVERS}}

local function tidy()
	for _, d in workspace:GetChildren() do
		if d.Name == "Meadow" or d.Name == "Firefly" or d.Name == "Ava" then
			d:Destroy()
		end
	end
end
tidy()

local function program(game, Instance, expose)
{{PROGRAM}}
end

local A = server()
program(A.game, A.Instance, function() end)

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
		task.wait(0.05)
	end
	return cond()
end

-- Ava, with a body on the meadow.
local ava = A.player(9901, "Ava")
local body = RealInstance.new("Model")
body.Name = "Ava"
RealInstance.new("Humanoid").Parent = body
local root = RealInstance.new("Part")
root.Name = "HumanoidRootPart"
root.Anchored = true
root.Position = Vector3.new(0, 3, 0)
root.Parent = body
body.Parent = workspace
ava.Character = body

-- Ava's client: what the server sends her reaches it a moment later, and
-- what it sends reaches the server as hers. Its screen goes in a Folder
-- standing in for the PlayerGui, and what it puts in ReplicatedStorage in
-- another.
local heard = {}
local gui = RealInstance.new("Folder")
gui.Name = "PlayerGui"
local storage = RealInstance.new("Folder")
storage.Name = "ReplicatedStorage"
local sent = 0
local last_sent = nil
local function client_part(expose_client)
	local remote = function(name)
		return {
			OnClientEvent = { Connect = function(_, f) heard[name] = f end },
			FireServer = function(_, ...)
				sent += 1
				last_sent = table.pack(name, ...)
				task.delay(0.02, A.fire_raw, name, ava, ...)
			end,
		}
	end
	local folder = { WaitForChild = function(_, name) return remote(name) end }
	local mine = { root = gui, IsA = function(_, class) return class == "PlayerGui" end }
	local me = {
		Name = "Ava",
		DisplayName = "Ava",
		WaitForChild = function() return mine end,
		FindFirstChild = function() return mine end,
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
A.on_fire = function(r, p, ...)
	if p == false or p == ava then
		local f = heard[r.Name]
		if f then
			task.delay(0.02, function(...)
				local ok, err = pcall(f, ...)
				if not ok then
					check(`Ava's client hears {r.Name}: {err}`, false)
				end
			end, ...)
		end
	end
end

client_part(function() end)
check("the meadow is built", workspace:FindFirstChild("Meadow") ~= nil)

-- Her controls: Roblox's own input actions, one context for what the server
-- hears and one for her screen alone.
local net = storage:FindFirstChild("Net")
local menu = storage:FindFirstChild("Menu")
check("her client makes an InputContext for each input struct", net ~= nil and net:IsA("InputContext") and menu ~= nil and menu:IsA("InputContext"))
local swing = net and net:FindFirstChild("swing")
local jar = net and net:FindFirstChild("jar")
local scores = menu and menu:FindFirstChild("scores")
check("an InputAction for each field, a button for each bool", swing ~= nil and jar ~= nil and scores ~= nil and swing.Type == Enum.InputActionType.Bool)
local function keys(action)
	local out = {}
	for _, b in action:GetChildren() do
		if b.Name == "Touch" then
			table.insert(out, "touch")
		else
			table.insert(out, b.KeyCode.Name)
		end
	end
	table.sort(out)
	return table.concat(out, " ")
end
check("swing: the mouse, the right trigger and a touch button", keys(swing) == "ButtonR2 MouseLeftButton touch")
check("jar: Q, Y and a touch button", keys(jar) == "ButtonY Q touch")
check("scores: B, X and a touch button", keys(scores) == "B ButtonX touch")

-- The touch buttons, shown only when the player plays by touch.
local touch = gui:FindFirstChild("Rivet touch")
local buttons = touch and touch:FindFirstChild("Buttons")
check("a touch button for each, with its text", buttons ~= nil and buttons:FindFirstChild("Swing") ~= nil and buttons:FindFirstChild("Jar") ~= nil and buttons:FindFirstChild("Scores") ~= nil)
check("each one is its binding's UIButton", buttons ~= nil and swing.Touch.UIButton == buttons.Swing and jar.Touch.UIButton == buttons.Jar)
local by_touch = real:GetService("UserInputService").PreferredInput == Enum.PreferredInput.Touch
print(`this server's PreferredInput is {real:GetService("UserInputService").PreferredInput.Name}, its ViewportDisplaySize {real:GetService("GuiService").ViewportDisplaySize.Name}`)
check("they show only to touch", touch ~= nil and touch.Enabled == by_touch)

-- Her screen, sized for the display and with hints for the device in hand.
local screen = gui:FindFirstChild("Fireflies")
check("her screen is made", screen ~= nil)
local scale = screen and screen:FindFirstChildOfClass("UIScale")
local size = real:GetService("GuiService").ViewportDisplaySize
local want = if size == Enum.DisplaySize.Small then 0.8 elseif size == Enum.DisplaySize.Large then 1.6 else 1
check(`its scale fits a {size.Name} display`, scale ~= nil and math.abs(scale.Scale - want) < 1e-6)
-- Each hint: its words, and beside them the key, drawn for the device in hand.
local hints = {}
for _, d in screen:GetDescendants() do
	if d:IsA("TextLabel") and (d.Text == "Swing the net" or d.Text == "Next jar" or d.Text == "Scores") then
		hints[d.Text] = d.Parent
	end
end
local function has_key(row)
	local key = row and row:FindFirstChildOfClass("Frame")
	return key ~= nil and (key:FindFirstChildWhichIsA("GuiObject") ~= nil) == not by_touch
end
check(
	"a key for each hint, unless she plays by touch",
	has_key(hints["Swing the net"]) and has_key(hints["Next jar"]) and has_key(hints["Scores"])
)
check("hints show unless she plays by touch", hints["Swing the net"].Parent.Visible == not by_touch)
-- Whether a label shows: it and every frame it is in are Visible.
local function shown(d)
	while d ~= screen do
		if d:IsA("GuiObject") and not d.Visible then
			return false
		end
		d = d.Parent
	end
	return true
end
local function find(pattern)
	for _, d in screen:GetDescendants() do
		if d:IsA("TextLabel") and string.find(d.Text, pattern) and shown(d) then
			return d
		end
	end
	return nil
end

-- A script fires a binding of its own, and Roblox fires the action's
-- Pressed and StateChanged, as a key would.
local function press(action)
	local b = action:FindFirstChild("Script")
	if b == nil then
		b = RealInstance.new("InputBinding")
		b.Name = "Script"
		b.Type = Enum.InputBindingType.Scriptable
		b.Parent = action
	end
	b:Fire(true)
	task.wait(0.1)
	b:Fire(false)
	task.wait(0.1)
end
local function row()
	local board = A.last("synced_board", false)
	return board and board[1]
end

A.join(ava)
check("Ava is on the board", wait_for(function() return row() ~= nil and row().name == "Ava" end, 3))
check("her screen shows her catch and jar", wait_for(function() return find("^0 caught, amber jar$") ~= nil end, 2))
check("fireflies come", wait_for(function() return workspace:FindFirstChild("Firefly") ~= nil end, 4))

-- Ava stands at a firefly and swings.
local function stand_at_fly()
	local fly = workspace:FindFirstChild("Firefly")
	root.Position = fly.Position
	return fly
end
local fly = stand_at_fly()
local before = sent
press(swing)
check("her client sends the press alone, with nothing in it", wait_for(function() return sent >= before + 1 end, 1) and sent == before + 1 and last_sent[1] == "input Net.swing" and last_sent.n == 1)
check("the server hears her swing: the firefly is caught", wait_for(function() return row().caught >= 1 end, 2) and fly.Parent == nil)
local caught = row().caught
check("her screen follows", wait_for(function() return find(`^{caught} caught`) ~= nil end, 2))
check("and says what she caught", wait_for(function() return find("^A %a+ one") ~= nil end, 1))

press(jar)
check("her jar goes from amber to green", wait_for(function() return row().jar == 1 end, 2))
check("on her screen too", wait_for(function() return find(" caught, green jar$") ~= nil end, 2))

-- What her screen alone hears: the board, opened and shut.
check("the board starts shut", find("^Caught this round$") == nil)
before = sent
press(scores)
check("scores opens the board", wait_for(function() return find("^Caught this round$") ~= nil and find("^Ava: %d+$") ~= nil end, 1))
check("without a word to the server", sent == before)
press(scores)
check("and shuts it", wait_for(function() return find("^Caught this round$") == nil end, 1))

-- What a cheat's client may send instead: values with a press, which are
-- ignored, and presses past 60 a second, which are dropped.
wait_for(function() return workspace:FindFirstChild("Firefly") ~= nil end, 3)
fly = stand_at_fly()
caught = row().caught
A.fire_raw("input Net.swing", ava, "yes", 1)
check("what a cheat adds to a press is ignored: it is one swing", wait_for(function() return row().caught > caught end, 2) and fly.Parent == nil)
task.wait(1.1)
local start = row().jar
for _ = 1, 62 do
	A.fire_raw("input Net.jar", ava)
end
task.wait(1.1)
local burst = row().jar
A.fire_raw("input Net.jar", ava)
check("presses past 60 a second are dropped", burst == start and wait_for(function() return row().jar == (start + 1) % 3 end, 2))
wait_for(function() return workspace:FindFirstChild("Firefly") ~= nil end, 3)
fly = stand_at_fly()
caught = row().caught
press(swing)
check("and a real swing still catches", wait_for(function() return row().caught > caught end, 2))

A.leave(ava)
check("she leaves the board as she leaves", wait_for(function() local b = A.last("synced_board", false) return b ~= nil and #b == 0 end, 2))
net:Destroy()
menu:Destroy()
tidy()
print(if failed == 0 then "all passed" else `{failed} failed`)
