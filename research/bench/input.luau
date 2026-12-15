--!stand-in stand-in-players.luau stand-in-input.luau
-- Pain 41: the input libraries in the collection, each on game 19's controls, beside Rivet's
-- `input struct`. Three actions, each on a keyboard or mouse, a gamepad and a touch button:
--   swing:  MouseLeftButton, ButtonR2, a "Swing" button; the server hears each press
--   jar:    Q, ButtonY, a "Jar" button; the server hears each press
--   scores: B, ButtonX, a "Scores" button; the client's board opens and shuts
-- with a hint beside each that shows the key for the device in hand, and the touch buttons shown
-- only while the player plays by touch. Each library's version is a file in input/, written the
-- way its README writes it; the server that hears swing and jar is input/server.luau, the same
-- for each but Rivet, whose input.rivet holds its own. Built and run by research/bench/input.sh,
-- one library a run.
local ONLY = ... or __only
local ROUNDS = 300
local Game = Packages.Game

-- What compiled roblox-ts finds in ReplicatedStorage, and the packages a Luau game requires there.
-- On Roblox a run keeps only what its library loads, so a Luau library's run has no roblox-ts.
for _, name in { "rbxts_include", "node_modules" } do
	local folder = Packages:FindFirstChild(name)
	if folder then
		rivet_bench.adopt(name, folder)
	end
end
rivet_bench.adopt("Packages", Packages)

-- Each library: its server and its client, by the module names in Game.
local versions = {
	["nothing"] = { "server", "nothing" },
	["by hand, UserInputService"] = { "server", "uis" },
	["by hand, ContextActionService"] = { "server", "cas" },
	["by hand, input actions"] = { "server", "ias" },
	["Inputter"] = { "server", "inputter" },
	["spark"] = { "server", "spark" },
	["OmrezKeyBind"] = { "server", "omrezkeybind" },
	["axis"] = { "server", "axis" },
	["RbxUtil Input"] = { "server", "rbxutil" },
	["Praxis Input"] = { "server", "praxis" },
	["InputContextHandler"] = { "server", "inputcontexthandler" },
	["combo"] = { "server", "combo" },
	["Nevermore input key maps"] = { "server", "nevermore" },
	["mechanism"] = { "server", "mechanism" },
	["GameJoy"] = { "server", "gamejoy" },
	["clack"] = { "server", "clack" },
	["input-actions"] = { "server", "input-actions" },
	["Rivet input struct"] = { "rivet-server", "rivet-client" },
}
local version = versions[ONLY] or error(`input.luau: no library {ONLY}`)

-- How fast this machine runs Luau: a fixed loop, the middle of 21. Roblox's servers come in at
-- least two speeds, about two times apart, and input.sh keeps the runs on the faster.
do
	local times = {}
	for round = 1, 21 do
		local t0 = os.clock()
		local list = table.create(2000)
		for i = 1, 2000 do
			list[i] = i * 2
		end
		local sum = 0
		for i = 1, 2000 do
			sum += list[i]
		end
		times[round] = os.clock() - t0
	end
	table.sort(times)
	print(string.format("server | %s | a fixed loop | %.2f us", ONLY, times[11] * 1e6))
end

-- The player whose client this is.
local me = rivet_bench.local_player("Ada", 1)

-- The server starts, then the player's client, each as a script runs.
local server = require(Game[version[1]])
local swings = server.swings or server.swung
local jars = server.jars or server.jarred
rivet_bench.client_side = true
local t0 = os.clock()
local client = require(Game[version[2]])
rivet_bench.drain()
local setup = os.clock() - t0
local showing = client.showing or client.shown

-- A key goes down, a frame passes, it goes up, and a frame passes: a library that reads input
-- each frame sees it held for one.
local function press(key: EnumItem)
	rivet_bench.key(key, true)
	rivet_bench.frame()
	rivet_bench.key(key, false)
	rivet_bench.frame()
end

-- Where a GuiObject is drawn: it and every ancestor visible, and its ScreenGui on.
local function drawn(object: Instance): boolean
	local at: Instance? = object
	while at ~= nil do
		if at:IsA("GuiObject") and not (at :: GuiObject).Visible then
			return false
		elseif at:IsA("ScreenGui") and not (at :: ScreenGui).Enabled then
			return false
		end
		at = at.Parent
	end
	return true
end
-- The touch button that reads `text`, anywhere under the player's PlayerGui.
local function button(text: string): GuiButton?
	for _, d in me.PlayerGui:GetDescendants() do
		if d:IsA("GuiButton") and (d :: any).Text == text then
			return d :: GuiButton
		end
	end
	return nil
end
local function probe(name: string, result: string)
	print(`probe | {ONLY} | {name} | {result}`)
end

-- What each control does, on each device.
local function heard(f: () -> (), count: () -> number): string
	local before = count()
	f()
	local n = count() - before
	return if n == 1 then "heard" elseif n == 0 then "not heard" else `heard {n} times`
end
probe("swing, mouse", heard(function()
	press(Enum.KeyCode.MouseLeftButton)
end, swings))
probe("swing, gamepad", heard(function()
	press(Enum.KeyCode.ButtonR2)
end, swings))
probe("jar, keyboard", heard(function()
	press(Enum.KeyCode.Q)
end, jars))
probe("jar, gamepad", heard(function()
	press(Enum.KeyCode.ButtonY)
end, jars))
local was = showing()
press(Enum.KeyCode.B)
local opened = showing() ~= was
press(Enum.KeyCode.ButtonX)
local shut = showing() == was
probe("scores, keyboard then gamepad", if opened and shut then "opened, then shut" else `opened {opened}, shut {shut}`)
-- Typing in chat: the keys reach UserInputService processed.
rivet_bench.typing = true
probe("Q typed in chat", heard(function()
	press(Enum.KeyCode.Q)
end, jars))
rivet_bench.typing = false
-- The hint beside swing, on a gamepad, then on a keyboard: what the version's hint reads, or
-- Roblox's own InputActionLabel, which draws the key for the device in hand by itself.
local function hint(): string
	if client.hint then
		return client.hint()
	end
	for _, d in me.PlayerGui:GetDescendants() do
		if d.ClassName == "InputActionLabel" and d.InputAction ~= nil and string.lower(d.InputAction.Name) == "swing" then
			return "InputActionLabel"
		end
	end
	return "none"
end
press(Enum.KeyCode.ButtonR2)
local pad = hint()
press(Enum.KeyCode.MouseLeftButton)
probe("swing's hint, gamepad then mouse", `{pad}, then {hint()}`)
-- The touch buttons: drawn while the player plays by touch, and not while they don't; a tap on
-- Swing is heard, off Roblox only, where a button's events can be fired.
local swing_button = button("Swing")
if swing_button == nil then
	probe("touch buttons", "none made")
else
	local on_keyboard = drawn(swing_button)
	if __standin then
		probe("swing, a tap on its button", heard(function()
			rivet_bench.tap(swing_button, true)
			rivet_bench.frame()
			rivet_bench.tap(swing_button, false)
			rivet_bench.frame()
		end, swings))
	else
		rivet_bench.use_device("Touch")
		rivet_bench.frame()
	end
	probe("touch buttons", `drawn on touch: {drawn(swing_button)}, on a keyboard: {on_keyboard}`)
	press(Enum.KeyCode.MouseLeftButton)
end
probe("touch buttons ContextActionService made", tostring(rivet_bench.cas_buttons))

-- What a client sends for one swing.
rivet_bench.weigh_from_now(true)
press(Enum.KeyCode.MouseLeftButton)
print(`sends | {ONLY} | a swing | {rivet_bench.cast.calls} sends, {rivet_bench.cast.bytes} bytes`)
rivet_bench.weigh_from_now(false)

-- Timed: a swing with the mouse, a jar on the gamepad, a key bound to nothing (typing H), and a
-- frame with no input, ROUNDS times in turn, the middle time of each. A press holds two frames.
local times = { swing = {}, jar = {}, unbound = {}, frame = {} }
local start_swings = swings()
for round = 1, ROUNDS + 20 do
	for _, step in { "swing", "jar", "unbound", "frame" } do
		local t0 = os.clock()
		if step == "swing" then
			press(Enum.KeyCode.MouseLeftButton)
		elseif step == "jar" then
			press(Enum.KeyCode.ButtonY)
		elseif step == "unbound" then
			press(Enum.KeyCode.H)
		else
			rivet_bench.frame()
		end
		local t = os.clock() - t0
		if round > 20 then
			table.insert(times[step], t)
		end
	end
	-- Roblox lets a player send 60 a second (Rivet's check and input/server.luau's): a second passes.
	if round % 10 == 0 then
		rivet_bench.pass(1)
	end
end
for _, step in { "swing", "jar", "unbound", "frame" } do
	local list = times[step]
	table.sort(list)
	print(string.format("time | %s | %s | %.2f us", ONLY, step, list[math.ceil(#list / 2)] * 1e6))
end
print(`time | {ONLY} | swings heard | {swings() - start_swings} of {ROUNDS + 20}`)
print(string.format("time | %s | setup, once | %.0f us", ONLY, setup * 1e6))
