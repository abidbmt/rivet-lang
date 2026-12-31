-- What only a player's side of a running game can say, asked by itself: README.md says how. Each question says lines of
-- `key: answer`. The same file runs in the real app and on our own test player's side.
local Players, Replicated, Run = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService")
local Gui, Text, Input = game:GetService("GuiService"), game:GetService("TextService"), game:GetService("UserInputService")
local me = Players.LocalPlayer
local began = os.clock()
local first = { loaded = game:IsLoaded(), character = me.Character ~= nil, camera = workspace.CurrentCamera ~= nil, gui = me:FindFirstChildOfClass("PlayerGui") ~= nil, things = #workspace:GetDescendants(), home = Replicated:FindFirstChild("Asked") ~= nil, world = workspace:FindFirstChild("AskedWorld") ~= nil }
local home: any = Replicated:WaitForChild("Asked")
local go = S.go or home:WaitForChild("Go")
local names: any, faces: any, tell: any, falling: any = ...
local lines: { string } = {}
local function say(key: string, answer: any)
	table.insert(lines, `{key}: {if type(answer) == "string" then answer else shown(answer)}`)
end
local function near(seconds: number): string
	return string.format("%.1f", seconds)
end
-- How often each came, the most common first.
local function most(counts: { [string]: number }, top: number?): string
	local all = {}
	for what, n in counts do
		table.insert(all, { what = what, n = n })
	end
	table.sort(all, function(a, b)
		return if a.n == b.n then a.what < b.what else a.n > b.n
	end)
	local out = {}
	for i = 1, math.min(#all, top or 4) do
		out[i] = `{all[i].n} x {all[i].what}`
	end
	return table.concat(out, " ; ")
end
local function share(sorted: { number }, of: number): number
	return sorted[math.clamp(math.ceil(#sorted * of), 1, #sorted)]
end

local asks: { { name: string, ask: () -> (), most: number } } = {}
local function ask(name: string, f: () -> (), most_: number?)
	table.insert(asks, { name = name, ask = f, most = most_ or 150 })
end

-- What came when, from the first line of this program on.
local came, heard_early = {}, {}
local function when(what: string)
	table.insert(came, `{near(os.clock() - began)} {what}`)
end
if not game:IsLoaded() then
	game.Loaded:Once(function()
		when(`Loaded, {if me.Character then "with" else "without"} a character`)
	end)
end
local function follow(c: Model, why: string)
	when(`{why}: Character {if me.Character == c then "set" else "not set"}, Parent {if c.Parent then c.Parent.Name else "nil"}, root {c:FindFirstChild("HumanoidRootPart") ~= nil}, humanoid {c:FindFirstChildOfClass("Humanoid") ~= nil}, head {c:FindFirstChild("Head") ~= nil}`)
end
if me.Character then
	follow(me.Character, "a character is there")
end
me.CharacterAdded:Connect(function(c)
	follow(c, "CharacterAdded")
end)
me.CharacterRemoving:Connect(function(c)
	follow(c, "CharacterRemoving")
end)
me.CharacterAppearanceLoaded:Connect(function(c)
	follow(c, "CharacterAppearanceLoaded")
end)

ask("begins", function()
	local parts = {}
	for k, v in first do
		table.insert(parts, `{k} {tostring(v)}`)
	end
	table.sort(parts)
	say("in the first line of a program", table.concat(parts, ", "))
	-- What isn't there yet is looked for, once a frame.
	local want = { "At50", "At300", "At700", "At1500", "At4000", "Deep" }
	local seen, start = {}, os.clock()
	while os.clock() - start < 8 do
		local world = workspace:FindFirstChild("AskedWorld")
		for _, name in want do
			if world and not seen[name] and world:FindFirstChild(name) then
				seen[name] = near(os.clock() - began)
			end
		end
		task.wait()
	end
	for _, name in want do
		say(`streaming, {name} came after`, seen[name] or "never, in this time")
	end
	pcall(function()
		say("streaming on", tostring(workspace.StreamingEnabled))
	end)
	say("things in the Workspace", if #workspace:GetDescendants() > first.things then "more than at first" else "as many as at first")
	for i, line in came do
		say(`what came, {i}`, line)
	end
end)

ask("early", function()
	local early = home:WaitForChild("Early")
	local out = {}
	for i = 1, 3 do
		early.OnClientEvent:Connect(function(n)
			table.insert(out, `h{i} {n}`)
		end)
	end
	table.insert(out, "connected")
	task.wait(0.5)
	early.OnClientEvent:Connect(function(n)
		table.insert(out, `late {n}`)
	end)
	task.wait(0.5)
	say("three calls from before, three handlers and a late one", table.concat(out, ", "))
end)

ask("frame", function()
	local order, now, on = {}, {}, true
	local function mark(what: string)
		return function()
			if on then
				table.insert(now, what)
			end
		end
	end
	local ticks = home:WaitForChild("Ticks")
	local kept = {
		Run.PreRender:Connect(mark("PreRender")), Run.RenderStepped:Connect(mark("RenderStepped")), Run.PreAnimation:Connect(mark("PreAnimation")),
		Run.PreSimulation:Connect(mark("PreSimulation")), Run.Stepped:Connect(mark("Stepped")), Run.PostSimulation:Connect(mark("PostSimulation")),
		Run.Heartbeat:Connect(mark("Heartbeat")), ticks.OnClientEvent:Connect(mark("remote")),
	}
	Run:BindToRenderStep("AskedFirst", 0, mark("bound 0"))
	Run:BindToRenderStep("AskedCamera", 201, mark("bound 201"))
	Run:BindToRenderStep("AskedLast", 2001, mark("bound 2001"))
	task.spawn(function()
		while on do
			task.wait()
			mark("task.wait")()
		end
	end)
	task.spawn(function()
		while on do
			Run.Heartbeat:Wait()
			mark("Heartbeat:Wait")()
			task.defer(mark("defer from Heartbeat"))
		end
	end)
	Run.PreRender:Connect(function()
		if on then
			task.defer(mark("defer from PreRender"))
			task.delay(0, mark("delay 0 from PreRender"))
		end
	end)
	task.spawn(function()
		go:InvokeServer("ticks", 150)
	end)
	-- A frame is what lies between two of the lowest bound steps.
	local counts, without = {}, {}
	for i = 1, 200 do
		Run.PostSimulation:Wait()
		local whole = now
		now = {}
		local with, plain = {}, {}
		for _, what in whole do
			table.insert(with, what)
			if what ~= "remote" then
				table.insert(plain, what)
			end
		end
		if i > 5 then
			local key = table.concat(with, " > ")
			if table.find(with, "remote") then
				counts[key] = (counts[key] or 0) + 1
			end
			key = table.concat(plain, " > ")
			without[key] = (without[key] or 0) + 1
		end
	end
	on = false
	for _, one in kept do
		one:Disconnect()
	end
	for _, name in { "AskedFirst", "AskedCamera", "AskedLast" } do
		Run:UnbindFromRenderStep(name)
	end
	say("a frame, cut at PostSimulation", most(without, 3))
	say("a frame in which a remote came", most(counts, 3))
	_ = order
end)

ask("handlers", function()
	local function order(name: string, signal: RBXScriptSignal, cause: (() -> ())?)
		local got, kept = {}, {}
		for i = 1, 4 do
			local f = function()
				if #got < 4 then
					table.insert(got, i)
				end
			end
			kept[i] = if i == 3 then signal:Once(f) else signal:Connect(f)
		end
		if cause then
			cause()
		end
		local start = os.clock()
		while #got < 4 and os.clock() - start < 2 do
			task.wait()
		end
		for _, one in kept do
			one:Disconnect()
		end
		say(`handlers 1 to 4 (3 is a Once) of {name}`, table.concat(got, " "))
	end
	for _, name in { "PreRender", "RenderStepped", "PreAnimation", "PreSimulation", "Stepped", "PostSimulation", "Heartbeat" } do
		order(name, (Run :: any)[name])
	end
	order("OnClientEvent", home.Race.OnClientEvent, function()
		task.spawn(go.InvokeServer, go, "race", "property first", 1)
	end)
	local b = Instance.new("BindableEvent")
	order("BindableEvent", b.Event, function()
		b:Fire()
	end)
	local v = Instance.new("IntValue")
	order("IntValue.Changed", v.Changed, function()
		v.Value += 1
	end)
	order("a property's signal", v:GetPropertyChangedSignal("Value"), function()
		v.Value += 1
	end)
	order("AttributeChanged", v.AttributeChanged, function()
		v:SetAttribute("A", 1)
	end)
	order("ChildAdded", v.ChildAdded, function()
		made("Folder", "F", v)
	end)
	local camera: any = workspace.CurrentCamera
	order("the camera's CFrame", camera:GetPropertyChangedSignal("CFrame"), function()
		camera.CFrame *= CFrame.new(0, 0.01, 0)
	end)
end)

ask("races", function()
	local race, raced = home.Race, home.Raced
	for _, way in { "property first", "event first", "attribute first", "a new thing first" } do
		local counts = {}
		local one = race.OnClientEvent:Connect(function(i, new)
			local now = if way == "attribute first" then raced:GetAttribute("Now") else raced.Value
			local what = if way == "a new thing first"
				then `the thing itself {typeof(new)}, by its name {home:FindFirstChild(`New{i}`) ~= nil}`
				elseif now == i then "the change is there"
				elseif type(now) == "number" and now < i then "the change isn't there yet"
				else "a later change is there"
			counts[what] = (counts[what] or 0) + 1
		end)
		go:InvokeServer("race", way, 60)
		task.wait(0.5)
		one:Disconnect()
		say(way, most(counts))
	end
end)

ask("delays", function()
	local late, per, last, bunch, order_ok, expected = {}, {}, 0, 0, true, 1
	local one = home.Ticks.OnClientEvent:Connect(function(i, sent)
		table.insert(late, (workspace:GetServerTimeNow() - sent) * 1000)
		if i ~= expected then
			order_ok = false
		end
		expected = i + 1
		local now = os.clock()
		if now - last < 0.001 then
			bunch += 1
		else
			per[`{bunch}`] = (per[`{bunch}`] or 0) + 1
			bunch = 1
		end
		last = now
	end)
	go:InvokeServer("ticks", 300)
	task.wait(0.5)
	one:Disconnect()
	table.sort(late)
	say("one way in ms, 5 25 50 75 95 of 100", if #late > 0 then string.format("%.0f %.0f %.0f %.0f %.0f", share(late, 0.05), share(late, 0.25), share(late, 0.5), share(late, 0.75), share(late, 0.95)) else "none came")
	say("calls that came in one go", most(per))
	say("came in order", tostring(order_ok))
	local both, off = {}, {}
	for _ = 1, 40 do
		local t, server_now = os.clock(), workspace:GetServerTimeNow()
		local _, theirs = go:InvokeServer("back", server_now)
		local took = os.clock() - t
		table.insert(both, took * 1000)
		table.insert(off, (theirs - (server_now + took / 2)) * 1000)
	end
	table.sort(both)
	table.sort(off)
	say("there and back in ms, 5 50 95 of 100", string.format("%.0f %.0f %.0f", share(both, 0.05), share(both, 0.5), share(both, 0.95)))
	say("GetNetworkPing in ms", string.format("%.0f", me:GetNetworkPing() * 1000))
	say("the server's clock beside this side's, in ms, middle", string.format("%.0f", share(off, 0.5)))
end)

-- Values that a call carries, by a name. The server makes its own of the same.
local loop = {}
loop.me = loop
local function values(): { [string]: () -> any }
	local mine = made("Folder", "OnlyHere", nil)
	local gone = made("Folder", "Destroyed", Replicated)
	gone:Destroy()
	return {
		["a hole"] = function() return { 1, nil, 3 } end,
		["a list from 0"] = function() return { [0] = "a", "b" } end,
		["a list from 2"] = function() return { [2] = "b", [3] = "c" } end,
		["mixed keys"] = function() return { "a", x = 1 } end,
		["keys 1.5"] = function() return { [1.5] = "a" } end,
		["keys true"] = function() return { [true] = "a" } end,
		["keys Vector3"] = function() return { [Vector3.one] = "a" } end,
		["keys Instance"] = function() return { [workspace] = "a" } end,
		["keys \"1\""] = function() return { ["1"] = "a" } end,
		["keys EnumItem"] = function() return { [Enum.Font.Code] = "a" } end,
		["a metatable"] = function() return setmetatable({ a = 1 }, { __index = { b = 2 } }) end,
		["a table in itself"] = function() return loop end,
		["an empty table"] = function() return {} end,
		["a frozen table"] = function() return table.freeze({ 1 }) end,
		["twenty deep"] = function() return (function()
			local top = {}
			local at = top
			for _ = 1, 20 do
				at.n = {}
				at = at.n
			end
			return top
		end)() end,
		["a function"] = function() return print end,
		["a thread"] = function() return coroutine.create(print) end,
		["a table with a function"] = function() return { a = 1, f = print } end,
		["an Instance only here"] = function() return mine end,
		["a destroyed Instance"] = function() return gone end,
		["an Instance both have"] = function() return workspace end,
		["nan"] = function() return 0 / 0 end,
		["inf"] = function() return math.huge end,
		["-0"] = function() return -0 end,
		["2^53 + 2"] = function() return 2 ^ 53 + 2 end,
		["1e-320"] = function() return 1e-320 end,
		["0.1"] = function() return 0.1 end,
		["1e300"] = function() return 1e300 end,
		["-1"] = function() return -1 end,
		["2^31"] = function() return 2 ^ 31 end,
		["a string with \\0"] = function() return "a\0b" end,
		["bytes that are no UTF-8"] = function() return "\255\254a" end,
		["an empty string"] = function() return "" end,
		["a string of 5000"] = function() return string.rep("x", 5000) end,
		["a buffer"] = function() return buffer.fromstring("ab\0c") end,
		["Vector3"] = function() return Vector3.new(0.1, 1e10, -0) end,
		["Vector3int16"] = function() return Vector3int16.new(1, -2, 3) end,
		["Vector2"] = function() return Vector2.new(0.1, 2) end,
		["Vector2int16"] = function() return Vector2int16.new(1, 2) end,
		["a turned CFrame"] = function() return CFrame.new(1, 2, 3) * CFrame.Angles(0.3, 0.2, 0.1) end,
		["a skewed CFrame"] = function() return CFrame.new(1, 2, 3, 2, 0, 0, 0, 1, 0, 0, 0, 1) end,
		["a leaning CFrame"] = function() return CFrame.new(1, 2, 3, 1, 1, 0, 0, 1, 0, 0, 0, 1) end,
		["a CFrame of 1e18"] = function() return CFrame.fromMatrix(Vector3.zero, Vector3.new(1e18, 1e18, 0), Vector3.yAxis, Vector3.zAxis) end,
		["a mirrored CFrame"] = function() return CFrame.new(1, 2, 3, -1, 0, 0, 0, 1, 0, 0, 0, 1) end,
		["CFrame of nan"] = function() return CFrame.new(0 / 0, 0, 0) end,
		["Color3 over 1"] = function() return Color3.new(2, -1, 0.3) end,
		["Color3"] = function() return Color3.new(0.1, 0.2, 0.3) end,
		["BrickColor"] = function() return BrickColor.new("Bright red") end,
		["UDim"] = function() return UDim.new(0.1, 3) end,
		["UDim2"] = function() return UDim2.new(0.1, 3, 0.2, -4) end,
		["Rect"] = function() return Rect.new(1, 2, 3, 4) end,
		["Ray"] = function() return Ray.new(Vector3.zero, Vector3.new(0, 2, 0)) end,
		["Region3"] = function() return Region3.new(Vector3.zero, Vector3.one) end,
		["Region3int16"] = function() return Region3int16.new(Vector3int16.new(0, 0, 0), Vector3int16.new(1, 1, 1)) end,
		["NumberRange"] = function() return NumberRange.new(0.1, 2) end,
		["NumberSequence"] = function() return NumberSequence.new(0.1, 1) end,
		["ColorSequence"] = function() return ColorSequence.new(Color3.new(0.1, 0, 0), Color3.new(1, 1, 1)) end,
		["PhysicalProperties"] = function() return PhysicalProperties.new(0.7, 0.3, 0.5) end,
		["Font"] = function() return Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Italic) end,
		["DateTime"] = function() return DateTime.fromUnixTimestampMillis(1234567) end,
		["TweenInfo"] = function() return TweenInfo.new(2, Enum.EasingStyle.Sine) end,
		["RaycastParams"] = function() return RaycastParams.new() end,
		["OverlapParams"] = function() return OverlapParams.new() end,
		["Random"] = function() return Random.new(1) end,
		["Axes"] = function() return Axes.new(Enum.Axis.X) end,
		["Faces"] = function() return Faces.new(Enum.NormalId.Top) end,
		["PathWaypoint"] = function() return PathWaypoint.new(Vector3.one, Enum.PathWaypointAction.Jump) end,
		["EnumItem"] = function() return Enum.Font.Code end,
		["Enum"] = function() return Enum.Font end,
		["FloatCurveKey"] = function() return FloatCurveKey.new(1, 2, Enum.KeyInterpolationMode.Linear) end,
		["true"] = function() return true end,
		["DockWidgetPluginGuiInfo"] = function() return (pcall(function() return DockWidgetPluginGuiInfo.new() end)) end,
		["a connection"] = function() return Run.Heartbeat:Connect(function() end) end,
		["a signal"] = function() return Run.Heartbeat end,
		["SharedTable"] = function() return SharedTable.new({ a = 1 }) end,
	}
end

ask("values", function()
	local all = {}
	for name in values() do
		table.insert(all, name)
	end
	table.sort(all)
	local mine = values()
	for _, name in all do
		local can, value = pcall(mine[name])
		if not can then
			say(`{name} can't be made`, value)
			continue
		end
		local ok, there = pcall(go.InvokeServer, go, "took", value)
		say(`{name}, sent`, if ok then there else `! {there}`)
		if ok then
			local back, again = pcall(go.InvokeServer, go, "echo", value)
			say(`{name}, and back`, if back then shown(again) else `! {again}`)
		end
	end
	say("three with a nil between", go:InvokeServer("took", 1, nil, 3))
	say("a nil at the end", go:InvokeServer("took", 1, nil))
	say("nothing", go:InvokeServer("took"))
	say("the same table twice", (function()
		local t = { 1 }
		local a, b = go:InvokeServer("echo", t, t)
		return `the same one back: {a == b}`
	end)())
end)

ask("stops", function()
	for _, how in { "a string", "level 0", "a table", "nil", "an index", "waits", "nothing" } do
		local ok, why = pcall(go.InvokeServer, go, "stops", how)
		say(`a server's handler that stops: {how}`, `{ok}, {typeof(why)}: {shown(why)}`)
	end
	home.Ask.OnClientInvoke = function(how)
		if how == "a string" then
			error("no such door")
		elseif how == "a table" then
			error({ code = 7 })
		elseif how == "a function" then
			return print
		elseif how == "two" then
			return 1, nil, 3
		end
		return nil
	end
	for _, how in { "a string", "a table", "a function", "two", "nothing" } do
		say(`this side's handler: {how}`, go:InvokeServer("asks", how))
	end
end)

ask("things", function()
	go:InvokeServer("things")
	local stage = workspace:WaitForChild("Stage")
	local gone, moves, mine = stage:WaitForChild("Gone"), stage:WaitForChild("Moves"), stage:WaitForChild("Mine")
	local inside = gone:WaitForChild("Inside")
	inside:WaitForChild("Deepest")
	local heard = {}
	local function hear(name: string, signal: RBXScriptSignal, of: Instance?): RBXScriptConnection
		return signal:Connect(function(what)
			table.insert(heard, `{name}{if typeof(what) == "Instance" and what ~= of then ` {what.Name}` else ""} ({if of and of.Parent then `in {of.Parent.Name}` elseif of then "no parent" else ""})`)
		end)
	end
	local kept = {
		hear("Gone.Destroying", gone.Destroying, gone), hear("Gone.AncestryChanged", gone.AncestryChanged, gone), hear("Gone.ChildRemoved", gone.ChildRemoved, gone),
		hear("Inside.Destroying", inside.Destroying, inside), hear("Inside.AncestryChanged", inside.AncestryChanged, inside),
		hear("Stage.ChildRemoved", stage.ChildRemoved, nil), hear("Stage.DescendantRemoving", stage.DescendantRemoving, nil),
	}
	go:InvokeServer("takes", "destroy")
	task.wait(1)
	say("the server destroys a model", table.concat(heard, ", "))
	say("its handlers are still connected", `Gone {kept[1].Connected}, Inside {kept[4].Connected}, Stage {kept[6].Connected}`)
	say("its child is still in it", `{inside.Parent == gone}, Destroy again {pcall(gone.Destroy, gone)}, Parent can be set {pcall(function()
		(gone :: any).Parent = workspace
	end)}`)
	heard = {}
	local more = { hear("Moves.Destroying", moves.Destroying, moves), hear("Moves.AncestryChanged", moves.AncestryChanged, moves) }
	moves:SetAttribute("OnlyHere", 1)
	moves.Transparency = 0.5
	go:InvokeServer("takes", "away")
	task.wait(1)
	say("the server puts a part into ServerStorage", `{table.concat(heard, ", ")}. Parent {shown(moves.Parent)}, still connected {more[1].Connected}`)
	go:InvokeServer("takes", "back")
	local again = stage:WaitForChild("Moves", 5)
	say("and back", if again then `the same one: {again == moves}, what this side had set: {shown(again:GetAttribute("OnlyHere"))}, {again.Transparency}` else "it never came")
	heard = {}
	local now = again or moves
	more = { hear("Moves.AncestryChanged", now.AncestryChanged, now), hear("Stage.ChildRemoved", stage.ChildRemoved, nil) }
	go:InvokeServer("takes", "other")
	task.wait(1)
	say("the server puts it into another folder", `{table.concat(heard, ", ")}. Parent {shown(now.Parent)}`)
	heard = {}
	local value = mine:GetPropertyChangedSignal("Value"):Connect(function()
		table.insert(heard, tostring(mine.Value))
	end)
	mine.Value = 5
	go:InvokeServer("takes", "same")
	task.wait(0.5)
	say("this side set 5, the server set the 1 it had", mine.Value)
	go:InvokeServer("takes", "changes")
	task.wait(0.5)
	say("then the server set 2", mine.Value)
	mine.Value = 5
	go:InvokeServer("takes", "there and back")
	task.wait(0.5)
	say("this side set 5 again, the server went to 9 and back to 2 in one frame", mine.Value)
	heard = {}
	go:InvokeServer("takes", "many")
	task.wait(0.5)
	say("the server set 10 to 20 in one frame", table.concat(heard, " "))
	value:Disconnect()
end)

ask("screen", function()
	local camera: any = workspace.CurrentCamera
	local top, bottom = Gui:GetGuiInset()
	say("ViewportSize", tostring(camera.ViewportSize))
	say("GetGuiInset", `{top} {bottom}`)
	for _, name in { "TopbarInset", "ViewportDisplaySize", "PreferredTextSize", "PreferredTransparency", "ReducedMotionEnabled", "MenuIsOpen", "AutoSelectGuiEnabled", "GuiNavigationEnabled", "TouchControlsEnabled" } do
		local ok, v = pcall(function()
			return (Gui :: any)[name]
		end)
		say(`GuiService.{name}`, if ok then shown(v) else "! no")
	end
	for _, inset in Enum.ScreenInsets:GetEnumItems() do
		local g = made("ScreenGui", "Inset", me.PlayerGui)
		g.ScreenInsets = inset
		local f = made("Frame", "All", g)
		f.Size = UDim2.fromScale(1, 1)
		task.wait()
		say(`ScreenInsets {inset.Name}`, `{g.AbsolutePosition} {g.AbsoluteSize}, a whole Frame {f.AbsolutePosition} {f.AbsoluteSize}`)
		g:Destroy()
	end
	for _, name in { "KeyboardEnabled", "MouseEnabled", "TouchEnabled", "GamepadEnabled", "VREnabled", "AccelerometerEnabled", "GyroscopeEnabled", "MouseBehavior", "MouseDeltaSensitivity", "MouseIconEnabled", "PreferredInput" } do
		local ok, v = pcall(function()
			return (Input :: any)[name]
		end)
		say(`UserInputService.{name}`, if ok then shown(v) else "! no")
	end
	say("the keys' names", (function()
		local out = {}
		for _, key in { "Space", "Return", "Tab", "LeftShift", "LeftControl", "Escape", "Up", "Q", "Z", "Y", "One", "KeypadOne", "Minus", "Quote", "Semicolon", "F1", "ButtonA", "ButtonX", "DPadUp" } do
			local ok, v = pcall(Input.GetStringForKeyCode, Input, (Enum.KeyCode :: any)[key])
			table.insert(out, `{key} {if ok then shown(v) else "!"}`)
		end
		return table.concat(out, ", ")
	end)())
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		task.wait(1)
		local from = root.CFrame:ToObjectSpace(camera.CFrame)
		local x, y, z = from:ToOrientation()
		say("the camera behind a man at rest", string.format("%.2f %.2f %.2f, turned %.1f %.1f %.1f", from.X, from.Y, from.Z, math.deg(x), math.deg(y), math.deg(z)))
		say("its type, field of view, subject", `{camera.CameraType.Name}, {camera.FieldOfView}, {shown(camera.CameraSubject)}`)
	end
end)

ask("turns", function()
	-- Half a turn between two CFrames: which way round?
	local luck, out = Random.new(7), {}
	for i = 1, 24 do
		local axis = if i <= 6 then ({ Vector3.xAxis, Vector3.yAxis, Vector3.zAxis, -Vector3.xAxis, -Vector3.yAxis, -Vector3.zAxis })[i] else luck:NextUnitVector()
		local a = if i % 2 == 0 then CFrame.identity else CFrame.fromAxisAngle(luck:NextUnitVector(), luck:NextNumber(0, 6))
		local b = a * CFrame.fromAxisAngle(axis, math.pi)
		local m = a:ToObjectSpace(a:Lerp(b, 0.25))
		local by, turn = m:ToAxisAngle()
		out[i] = string.format("%.3f %.3f %.3f by %.4f", by.X, by.Y, by.Z, turn)
		say(`half a turn about {string.format("%.3f %.3f %.3f", axis.X, axis.Y, axis.Z)}, a quarter of the way`, out[i])
	end
end)

ask("classes", function()
	-- New Instances of each class, read on both sides. Only what differs is told.
	local alike, other = 0, 0
	for class, props in names.classes do
		local ok, one = pcall(Instance.new, class)
		local theirs, why = go:InvokeServer("new", class, props)
		if not ok or theirs == nil then
			if ok ~= (theirs ~= nil) then
				say(`{class} can be made`, `here {ok}, on the server {theirs ~= nil} {why or one}`)
			end
			continue
		end
		local mine = S.read(one, props)
		for _, name in props do
			if mine[name] == theirs[name] then
				alike += 1
			else
				other += 1
				say(`{class}.{name}`, `here {mine[name]}, on the server {theirs[name]}`)
			end
		end
	end
	say("properties of new things that are the same on both sides", alike)
	for _, of in names.services do
		local here: any = if of.name == "LocalPlayer" then me elseif of.name == "Humanoid" then me.Character and me.Character:FindFirstChildOfClass("Humanoid") elseif of.name == "Camera" then workspace.CurrentCamera else game:GetService(of.name)
		local mine = S.read(here, of.props)
		local theirs = if of.name == "Camera" then {} else go:InvokeServer("service", of.name, of.props)
		for _, name in of.props do
			say(`{of.name}.{name}`, if mine[name] == theirs[name] then mine[name] else `here {mine[name]}, on the server {theirs[name] or "not asked"}`)
		end
	end
end)

ask("falls", function()
	-- A part that this side made itself, and one of the server's that this side moves.
	local function watch(part: any, name: string, seconds: number)
		local rows, start = {}, nil
		local kept = {}
		for _, signal in { "PreSimulation", "PostSimulation", "Heartbeat" } do
			table.insert(kept, (Run :: any)[signal]:Connect(function(a)
				start = start or os.clock()
				table.insert(rows, string.format("%s %.6f %.6f %.6f %.6f", string.sub(signal, 1, 4), a, os.clock() - start, part.Position.Y, part.AssemblyLinearVelocity.Y))
			end))
		end
		task.wait(seconds)
		for _, one in kept do
			one:Disconnect()
		end
		say(`{name}, by event: seconds given, seconds since, height, speed`, table.concat(rows, " | "))
	end
	local mine = made("Part", "Mine", nil)
	mine.Size, mine.CanCollide, mine.Position = Vector3.new(2, 2, 2), false, Vector3.new(20, 400, 40)
	mine.Parent = workspace
	watch(mine, "a part of this side", 1.5)
	mine:Destroy()
	local ball = made("Part", "Ball", nil)
	ball.Size, ball.Shape, ball.CanCollide, ball.Position = Vector3.new(2, 2, 2), Enum.PartType.Ball, false, Vector3.new(20, 400, 40)
	ball.Anchored = true
	ball.Parent = workspace
	task.wait(0.5)
	ball.AssemblyLinearVelocity = Vector3.new(0, 50, 0)
	ball.Anchored = false
	ball.AssemblyLinearVelocity = Vector3.new(0, 50, 0)
	watch(ball, "a ball that was held, then thrown up at 50", 1.5)
	ball:Destroy()
	local part, ok, why = go:InvokeServer("falls", 400)
	say("the server gave this side a part to move", `{ok} {why or ""}, it came as {shown(part)}`)
	local given = part or workspace.Stage:WaitForChild("Falls", 3)
	if given then
		watch(given, "the server's part, moved by this side", 1)
	end
	say("gravity", workspace.Gravity)
end)

ask("walks", function()
	local c: any = me.Character
	local human, root = c:FindFirstChildOfClass("Humanoid"), c.HumanoidRootPart
	local own, frames, start = {}, 0, os.clock()
	task.spawn(function()
		task.wait(0.5)
		human:MoveTo(root.Position + Vector3.new(0, 0, 60))
	end)
	local one = Run.Heartbeat:Connect(function()
		frames += 1
		table.insert(own, { workspace:GetServerTimeNow(), root.Position.Z })
	end)
	local steps, changed, rows = go:InvokeServer("walked", 3)
	one:Disconnect()
	human:MoveTo(root.Position)
	say("frames here, steps there, places there, signals there", `{frames} {steps} {#rows} {changed}`)
	-- For each place that the server saw: when was it so here?
	local late = {}
	for _, row in rows do
		for i = 2, #own do
			if own[i][2] >= row[4] and own[i - 1][2] < row[4] then
				local part = (row[4] - own[i - 1][2]) / (own[i][2] - own[i - 1][2])
				table.insert(late, (row[1] - (own[i - 1][1] + part * (own[i][1] - own[i - 1][1]))) * 1000)
				break
			end
		end
	end
	table.sort(late)
	say("the server sees a walking man so many ms later, 5 50 95 of 100", if #late > 0 then string.format("%.0f %.0f %.0f", share(late, 0.05), share(late, 0.5), share(late, 0.95)) else "no place met")
	local gaps = {}
	for i = 2, #rows do
		local gap = string.format("%.0f", (rows[i][1] - rows[i - 1][1]) * 60)
		gaps[gap] = (gaps[gap] or 0) + 1
	end
	say("steps from one of his places to the next, on the server", most(gaps))
	say("walking for", near(os.clock() - start))
end)

ask("pages", function()
	local g = made("ScreenGui", "Pages", me.PlayerGui)
	local all = made("Frame", "All", g)
	all.Size, all.ClipsDescendants = UDim2.fromOffset(300, 200), true
	local layout = made("UIPageLayout", "Layout", all)
	layout.SortOrder, layout.TweenTime = Enum.SortOrder.LayoutOrder, 0.4
	for i = 1, 3 do
		local page = made("Frame", `Page{i}`, all)
		page.Size, page.LayoutOrder = UDim2.fromScale(1, 1), i
	end
	task.wait(0.5)
	local heard, start = {}, os.clock()
	for _, name in { "PageEnter", "PageLeave", "Stopped" } do
		(layout :: any)[name]:Connect(function(page)
			table.insert(heard, `{near(os.clock() - start)} {name} {page and page.Name}, CurrentPage {layout.CurrentPage and layout.CurrentPage.Name}`)
		end)
	end
	layout:Next()
	table.insert(heard, "after Next")
	task.wait(1)
	layout:JumpTo((all :: any).Page1)
	task.wait(0.1)
	layout:JumpToIndex(2)
	task.wait(1)
	say("Next, then to the first and at once to the third", table.concat(heard, ", "))
	g:Destroy()
end)

ask("prompts", function()
	local heard = {}
	local service = game:GetService("ProximityPromptService")
	for _, name in { "PromptShown", "PromptHidden", "PromptTriggered", "PromptButtonHoldBegan", "PromptButtonHoldEnded" } do
		(service :: any)[name]:Connect(function(prompt)
			table.insert(heard, `{name} {prompt.Parent and prompt.Parent.Name}`)
		end)
	end
	go:InvokeServer("prompts")
	task.wait(1.5)
	say("one near, one behind a wall, one far", table.concat(heard, ", "))
	heard = {}
	local stage = workspace:WaitForChild("Stage")
	for _, name in { "Near", "Walled", "Far" } do
		local part = stage:WaitForChild(name, 3)
		local prompt: any = part and part:FindFirstChild("Prompt")
		if not prompt then
			say(`{name}, held by a program`, "it never came")
			continue
		end
		prompt:InputHoldBegin()
		task.wait(0.2)
		prompt:InputHoldEnd()
		task.wait(0.5)
		prompt:InputHoldBegin()
		task.wait(0.9)
		prompt:InputHoldEnd()
		task.wait(0.5)
		say(`{name}, held by a program for 0.2 and for 0.9 seconds`, `here {table.concat(heard, ", ")}. On the server {table.concat(go:InvokeServer("pressed"), ", ")}`)
		heard = {}
	end
	for _, name in { "Near", "Walled", "Far", "Wall" } do
		local one = stage:FindFirstChild(name)
		if one then
			one:Destroy()
		end
	end
end)

ask("sound", function()
	local player = made("AudioPlayer", "Sound", workspace)
	player.Asset = names.sound
	local start, out = os.clock(), {}
	while not player.IsReady and os.clock() - start < 10 do
		task.wait()
	end
	say("ready", `{player.IsReady}, as long as {string.format("%.3f", player.TimeLength)}`)
	local function at(what: string)
		table.insert(out, `{what}: {string.format("%.2f", player.TimePosition)} {player.IsPlaying}`)
	end
	player.Ended:Connect(function()
		at("Ended")
	end)
	player:Play()
	at("at once after Play")
	task.wait(0.3)
	at("0.3 s later")
	player:Stop()
	at("at once after Stop")
	task.wait(0.2)
	at("0.2 s later")
	player:Play()
	task.wait(0.2)
	at("0.2 s after Play again")
	player:Stop()
	player.TimePosition = 0
	local ok, when_ = pcall(function()
		return player:Play(workspace:GetServerTimeNow() + 0.5)
	end)
	say("Play(at) gives back", `{ok} {typeof(when_)} {if type(when_) == "number" then string.format("%.2f after now", when_ - workspace:GetServerTimeNow()) else shown(when_)}`)
	at("at once after Play(in 0.5 s)")
	task.wait(0.3)
	at("0.3 s later")
	task.wait(0.4)
	at("0.7 s later")
	player.TimePosition = math.max(player.TimeLength - 0.3, 0)
	task.wait(1)
	at("a second after it was put 0.3 s before its end")
	say("an AudioPlayer", table.concat(out, ", "))
	player:Destroy()
end)

ask("letters", function()
	-- How wide each letter is in each weight and slant that the test server doesn't know, and in all others for as long
	-- as there is time. In whole pixels at three sizes, the letters from 32 to 126.
	local start, running, faults = os.clock(), 0, {}
	local out = {}
	for _, face in faces do
		if os.clock() - start > 100 then
			say("not reached", face.name)
			break
		end
		local font = Font.new(face.family, (Enum.FontWeight :: any)[face.weight], (Enum.FontStyle :: any)[face.style])
		for _, size in { 100, 61, 37 } do
			local row = table.create(95, "?")
			out[`{face.name} {size}`] = row
			for i = 32, 126 do
				while running >= 300 do
					task.wait()
				end
				running += 1
				task.spawn(function()
					local p = Instance.new("GetTextBoundsParams")
					p.Text, p.Font, p.Size, p.Width = string.char(i), font, size, 1e6
					local ok, b = pcall(Text.GetTextBoundsAsync, Text, p)
					row[i - 31] = if ok then tostring(b.X) else "!"
					if not ok then
						faults[tostring(b)] = (faults[tostring(b)] or 0) + 1
					elseif i == 77 then
						out[`{face.name} {size} line`] = { tostring(b.Y) }
					end
					running -= 1
				end)
			end
		end
	end
	while running > 0 and os.clock() - start < 115 do
		task.wait()
	end
	local all = {}
	for name in out do
		table.insert(all, name)
	end
	table.sort(all)
	for _, name in all do
		say(name, table.concat(out[name], " "))
	end
	say("faults", most(faults))
	say("seconds", near(os.clock() - start))
end)

-- What a key and the mouse do. Whoever sits there is told each step by a line in the log and on the screen, and has 20
-- seconds for it. `keys.txt` has the same steps for a program that presses.
ask("keys", function()
	local Actions = game:GetService("ContextActionService")
	local g = made("ScreenGui", "Keys", me.PlayerGui)
	local heard, start = {}, os.clock()
	local function hear(what: string)
		table.insert(heard, `{string.format("%.3f", os.clock() - start)} {what}`)
	end
	local kept = {}
	local function on(name: string, signal: RBXScriptSignal, more: ((...any) -> string)?)
		table.insert(kept, signal:Connect(function(...)
			hear(`{name}{if more then ` {more(...)}` else ""}`)
		end))
	end
	-- A step: what is to be done, how one sees that it was, and how long to listen on.
	local function step(name: string, what: string, over: () -> boolean, after: number?)
		table.clear(heard)
		start = os.clock()
		print(`ASKED KEY {name}`)
		if tell then
			tell(what)
		end
		while not over() and os.clock() - start < 20 do
			task.wait()
		end
		local came_ = over()
		task.wait(after or 0.6)
		say(what, if came_ then table.concat(heard, ", ") else `nobody did it. {table.concat(heard, ", ")}`)
	end
	local function had(what: string, times: number?): () -> boolean
		return function()
			local n = 0
			for _, line in heard do
				if string.find(line, what, 1, true) then
					n += 1
				end
			end
			return n >= (times or 1)
		end
	end
	local function of(input: InputObject, taken: boolean): string
		local key = if input.KeyCode ~= Enum.KeyCode.Unknown then input.KeyCode.Name else input.UserInputType.Name
		return `{key} {input.UserInputState.Name} taken {taken}, down {if input.KeyCode ~= Enum.KeyCode.Unknown then Input:IsKeyDown(input.KeyCode) else "-"}`
	end
	on("InputBegan", Input.InputBegan, of)
	on("InputBegan of the second who listens", Input.InputBegan, of)
	on("InputEnded", Input.InputEnded, of)
	on("WindowFocusReleased", Input.WindowFocusReleased)
	on("WindowFocused", Input.WindowFocused)
	on("MenuOpened", Gui.MenuOpened)
	on("MenuClosed", Gui.MenuClosed)
	local passes = Enum.ContextActionResult.Pass
	for i, name in { "First", "Second" } do
		Actions:BindAction(name, function(_, state, input)
			hear(`action {name} {state.Name} {input.KeyCode.Name}`)
			return if i == 2 then passes else Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.E)
	end
	local context = made("InputContext", "Context", me)
	local action = made("InputAction", "Uses", context)
	action.Type = Enum.InputActionType.Bool
	made("InputBinding", "ByE", action).KeyCode = Enum.KeyCode.E
	-- What it hears of a key that is held while the menu opens or the window goes.
	made("InputBinding", "ByG", action).KeyCode = Enum.KeyCode.G
	on("InputAction Pressed", action.Pressed)
	on("InputAction Released", action.Released)
	on("InputAction StateChanged", action.StateChanged, tostring)

	step("e", "press E for a tenth of a second", had("InputEnded E"))
	if #heard == 0 then
		say("the rest", "not asked: nobody presses")
		return
	end
	step("e e", "press E twice, 30 ms each, 30 ms between", had("InputEnded E", 2))
	Actions:UnbindAction("Second")
	Actions:UnbindAction("First")
	step("q", "press Q for a tenth of a second", had("InputEnded Q"))

	-- Whether the app sees the mouse move at all, before anything is pressed.
	local seen = Input.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			hear(`moved to {input.Position.X} {input.Position.Y}, by {input.Delta.X} {input.Delta.Y}, the mouse is at {Input:GetMouseLocation()}`)
		end
	end)
	step("nudge", "move the mouse by three dots and back, then to a third and to two thirds of the screen", had("moved to"), 1)
	seen:Disconnect()

	-- Buttons and what lies over them.
	local button = made("TextButton", "Button", g)
	button.AnchorPoint, button.Position, button.Size, button.Text = Vector2.one / 2, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(300, 120), "HERE"
	for _, name in { "MouseEnter", "MouseLeave", "MouseButton1Down", "MouseButton1Up", "MouseButton1Click", "MouseButton2Click" } do
		on(name, button[name])
	end
	on("Activated", button.Activated, function(input, clicks)
		return `{input.UserInputType.Name} {input.UserInputState.Name} {clicks}`
	end)
	on("the button's InputBegan", button.InputBegan, function(input)
		return `{input.UserInputType.Name} {input.UserInputState.Name}`
	end)
	on("the button's InputEnded", button.InputEnded, function(input)
		return `{input.UserInputType.Name} {input.UserInputState.Name}`
	end)
	step("click", "move the mouse from the lower right corner to the middle of the screen, then click left for a tenth of a second", had("Activated"))
	step("click click", "click left twice, 50 ms each, 100 ms between", had("Activated", 2))
	for _, one in { { "clicks b", "250 ms between" }, { "clicks c", "350 ms between" }, { "clicks d", "450 ms between" }, { "clicks e", "550 ms between" }, { "clicks moved", "100 ms between, and 12 dots moved in between" }, { "clicks of three", "a third one, 100 ms between each" } } do
		step(one[1], `click left again and again, 50 ms each, {one[2]}`, had("Activated", if one[1] == "clicks of three" then 3 else 2), 1.2)
	end
	step("press and leave", "press left and hold, move 400 dots to the left, let go, move back", had("MouseEnter"))
	button:Destroy()

	-- The wheel over a list, and past its end.
	local list = made("ScrollingFrame", "List", g)
	list.AnchorPoint, list.Position, list.Size, list.CanvasSize = Vector2.one / 2, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(400, 400), UDim2.fromOffset(0, 1000)
	on("CanvasPosition", list:GetPropertyChangedSignal("CanvasPosition"), function()
		return string.format("%.3f", list.CanvasPosition.Y)
	end)
	on("InputChanged", Input.InputChanged, function(input, taken)
		return `{input.UserInputType.Name} {input.Position.Z} taken {taken}`
	end)
	step("wheel", "turn the wheel one notch towards you", had("CanvasPosition"), 1.5)
	step("wheel wheel", "turn the wheel three notches towards you, 50 ms between", had("CanvasPosition"), 1.5)
	list:Destroy()

	-- A key is held while the menu opens.
	step("hold g, escape", "hold G down, half a second later press Escape, half a second later let G go, then Escape again", had("MenuClosed"), 1)
	say("is G down for the game after that", Input:IsKeyDown(Enum.KeyCode.G))
	step("hold g, tab away", "hold G down, half a second later bring another window to the front, half a second later let G go, then bring the app back", had("WindowFocused"), 1)
	say("is G down for the game after that, too", Input:IsKeyDown(Enum.KeyCode.G))

	-- Writing.
	local box = made("TextBox", "Box", g)
	box.Size, box.Position, box.Text, box.ClearTextOnFocus = UDim2.fromOffset(400, 60), UDim2.fromScale(0.3, 0.6), "", false
	on("Focused", box.Focused)
	on("FocusLost", box.FocusLost, function(enter, input)
		return `enter {enter}, {if input then input.KeyCode.Name else "nothing"}, text {box.Text}`
	end)
	on("Text", box:GetPropertyChangedSignal("Text"), function()
		return `{box.Text}, cursor {box.CursorPosition}`
	end)
	on("CursorPosition", box:GetPropertyChangedSignal("CursorPosition"), function()
		return tostring(box.CursorPosition)
	end)
	on("ReturnPressedFromOnScreenKeyboard", box.ReturnPressedFromOnScreenKeyboard)
	task.wait(0.2)
	box:CaptureFocus()
	hear("after CaptureFocus")
	step("write", "write aB1, a space, then Backspace, then the left arrow, then x, then Return", had("FocusLost"))

	-- The camera, turned by the right button.
	for _, one in kept do
		one:Disconnect()
	end
	kept = {}
	local moved, camera = Vector2.zero, workspace.CurrentCamera :: Camera
	on("right button", Input.InputEnded, of)
	table.insert(kept, Input.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			moved += Vector2.new(input.Delta.X, input.Delta.Y)
		end
	end))
	local x, y = camera.CFrame:ToOrientation()
	step("turn", "hold the right button, move 200 dots to the right in 20 steps of 10 ms, let go", had("MouseButton2"))
	local x2, y2 = camera.CFrame:ToOrientation()
	say("the camera turned by", string.format("%.4f %.4f degrees for %.1f %.1f dots, MouseDeltaSensitivity %.3f", math.deg(x2 - x), math.deg(y2 - y), moved.X, moved.Y, Input.MouseDeltaSensitivity))

	-- The mouse again, now that the window was gone for a moment.
	on("InputBegan", Input.InputBegan, of)
	local again = made("TextButton", "Again", g)
	again.AnchorPoint, again.Position, again.Size, again.Text = Vector2.one / 2, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(300, 120), "HERE"
	on("Activated", again.Activated)
	step("click", "after the window was away: move the mouse to the middle of the screen, then click left", had("Activated"))
	again:Destroy()

	-- A jump and a walk by the keys.
	local c: any = me.Character
	local human, root = c:FindFirstChildOfClass("Humanoid"), c.HumanoidRootPart
	local rows = {}
	on("StateChanged", human.StateChanged, function(from, to)
		return `{from.Name} > {to.Name}`
	end)
	on("Jumping", human.Jumping, tostring)
	on("FreeFalling", human.FreeFalling, tostring)
	table.insert(kept, Run.PostSimulation:Connect(function()
		table.insert(rows, string.format("%.4f %.4f %.4f %.4f", os.clock() - start, root.Position.Y, root.AssemblyLinearVelocity.Y, Vector2.new(root.AssemblyLinearVelocity.X, root.AssemblyLinearVelocity.Z).Magnitude))
	end))
	step("space", "press Space for a tenth of a second", had("> Landed"), 1)
	say("a jump: seconds, height, speed up, speed along", table.concat(rows, " | "))
	table.clear(rows)
	step("w", "hold W for a second", had("InputBegan W"), 2)
	say("a walk: seconds, height, speed up, speed along", table.concat(rows, " | "))
	for _, one in kept do
		one:Disconnect()
	end
	g:Destroy()
	context:Destroy()
end, 600)

ask("free fall", function()
	falling(say)
end)

ask("lists", function()
	-- Lists of every kind, most of them too large for their frame: where does each thing lie?
	local luck = Random.new(26)
	local g = made("ScreenGui", "Lists", me.PlayerGui)
	g.IgnoreGuiInset = true
	local function one_of(of: any): any
		local items = of:GetEnumItems()
		return items[luck:NextInteger(1, #items)]
	end
	local function side(): UDim
		local how = luck:NextInteger(1, 4)
		return if how == 1 then UDim.new(0, luck:NextInteger(0, 90)) elseif how == 2 then UDim.new(luck:NextNumber(0, 0.8), 0) elseif how == 3 then UDim.new(1 / luck:NextInteger(2, 7), luck:NextInteger(-9, 9)) else UDim.new(luck:NextInteger(0, 1), luck:NextInteger(0, 60))
	end
	for i = 1, 300 do
		local all = made("Frame", "All", g)
		all.Size, all.Position = UDim2.fromOffset(luck:NextInteger(40, 420), luck:NextInteger(40, 420)), UDim2.new(luck:NextNumber(0, 0.3), luck:NextInteger(0, 50), luck:NextNumber(0, 0.3), luck:NextInteger(0, 50))
		if luck:NextInteger(1, 4) == 1 then
			local pad = made("UIPadding", "Pad", all)
			pad.PaddingLeft, pad.PaddingTop, pad.PaddingRight, pad.PaddingBottom = side(), side(), side(), side()
		end
		local list = made("UIListLayout", "List", all)
		list.FillDirection, list.HorizontalAlignment, list.VerticalAlignment = one_of(Enum.FillDirection), one_of(Enum.HorizontalAlignment), one_of(Enum.VerticalAlignment)
		list.SortOrder, list.Padding = Enum.SortOrder.LayoutOrder, if luck:NextInteger(1, 2) == 1 then UDim.new() else side()
		if luck:NextInteger(1, 3) == 1 then
			list.Wraps = true
		end
		if luck:NextInteger(1, 3) == 1 then
			list.HorizontalFlex, list.VerticalFlex, list.ItemLineAlignment = one_of(Enum.UIFlexAlignment), one_of(Enum.UIFlexAlignment), one_of(Enum.ItemLineAlignment)
		end
		local things = {}
		for k = 1, luck:NextInteger(1, 6) do
			local thing = made("Frame", `Thing{k}`, all)
			thing.LayoutOrder, thing.Size, thing.AnchorPoint = k, UDim2.new(side(), side()), Vector2.new(luck:NextInteger(0, 2) / 2, 0)
			things[k] = thing
		end
		task.wait()
		local out = { `{all.AbsolutePosition.X} {all.AbsolutePosition.Y} {all.AbsoluteSize.X} {all.AbsoluteSize.Y}, content {list.AbsoluteContentSize.X} {list.AbsoluteContentSize.Y}` }
		for _, thing in things do
			local at, size = thing.AbsolutePosition, thing.AbsoluteSize
			table.insert(out, string.format("%.9g %.9g %.9g %.9g", at.X, at.Y, size.X, size.Y))
		end
		say(`list {i}`, table.concat(out, " | "))
		all:Destroy()
	end
	g:Destroy()
end)

ask("threads", function()
	-- What the log and `ScriptContext.Error` tell on this side, and how `coroutine.finally` runs under the scheduler.
	local told, stopped = {}, {}
	local kept = {
		game:GetService("LogService").MessageOut:Connect(function(text, kind)
			table.insert(told, `{kind.Name}[{text}]`)
		end),
		game:GetService("ScriptContext").Error:Connect(function(text, trace)
			table.insert(stopped, `{text} \{{string.gsub(trace, "\n", "/")}\}`)
		end),
	}
	local function heard(what: string)
		task.wait(0.2)
		say(what, `the log {table.concat(told, " ")}, Error {table.concat(stopped, " ")}`)
		table.clear(told)
		table.clear(stopped)
	end
	heard("before")
	warn("w", 1, nil)
	print("p\twith tab")
	heard("a print straight after a warn")
	local function second()
		local function inner()
			error("text two", 2)
		end
		inner()
		print("never")
	end
	task.spawn(second)
	heard("error at level 2")
	spawn(5 :: any)
	heard("spawn of a number")
	delay(0, coroutine.create(print) :: any)
	heard("delay of a thread")
	local order = {}
	local function finally(name: string, body: () -> ()): thread
		local co = coroutine.create(body)
		local ok, why = pcall((coroutine :: any).finally, co, function(...)
			table.insert(order, `{name} finally {select("#", ...)} {coroutine.running() == co} {tostring((...))}`)
		end)
		table.insert(order, `{name} set {ok} {why}`)
		return co
	end
	for name, body in {
		["a thread that ends"] = function() end,
		["one that stops"] = function()
			error("oops", 0)
		end,
		["one that waits"] = function()
			task.wait()
			table.insert(order, "it goes on")
		end,
	} do
		table.clear(order)
		task.spawn(finally(name, body))
		table.insert(order, "after spawn")
		task.wait(0.1)
		say(`finally, {name}`, table.concat(order, ", "))
	end
	heard("what the log heard of them")
	local function f() end
	for name, fs in { ["two functions"] = { f, function() end }, ["one function twice"] = { f, f }, ["one"] = { f } } do
		for i, one in fs do
			Run:BindToRenderStep("AskedTwice", 100 + i, one)
		end
		Run:UnbindFromRenderStep("AskedTwice")
		heard(`{name} bound by one name, and taken away`)
	end
	Run:UnbindFromRenderStep("AskedNever")
	heard("one taken away that was never bound")
	for _, one in kept do
		one:Disconnect()
	end
end)

ask("pictures", function()
	local rows = {}
	for i = 1, 300 do
		rows[i] = Run.PreRender:Wait() * 1000
	end
	table.sort(rows)
	say("ms from picture to picture, 5 50 95 of 100", string.format("%.2f %.2f %.2f", share(rows, 0.05), share(rows, 0.5), share(rows, 0.95)))
	say("version", version())
end)

ask("welds", function()
	-- What hangs together, on this side: things that the server moves, and things that this side moves.
	local function place(p: BasePart): string
		return string.format("%.3f %.3f %.3f", p.Position.X, p.Position.Y, p.Position.Z)
	end
	local function all_of(car: any): string
		return `body {place(car.Body)}, wheel {place(car.Wheel)}, door {place(car.Door)}, arm {place(car.Arm)}`
	end
	go:InvokeServer("weld", "build")
	local car: any = workspace:WaitForChild("Stage"):WaitForChild("Car")
	for _, name in { "Body", "Wheel", "Door", "Arm" } do
		car:WaitForChild(name)
	end
	car.Body:WaitForChild("Holds")
	car.Body:WaitForChild("Swings")
	car.Body:WaitForChild("Constraint")
	task.wait(0.5)
	say("as it came", all_of(car))
	say("the same assembly", `{car.Wheel.AssemblyRootPart}, {car.Door.AssemblyRootPart}, {car.Arm.AssemblyRootPart}, {#car.Body:GetConnectedParts(true)} connected, mass {string.format("%.3f", car.Body.AssemblyMass)}`)

	-- The server moves the body, a few times. In which picture does each part move here, and what tells it?
	local rows, heard = {}, {}
	local kept = {}
	for _, name in { "Body", "Wheel", "Door", "Arm" } do
		for _, property in { "CFrame", "Position" } do
			table.insert(kept, car[name]:GetPropertyChangedSignal(property):Connect(function()
				table.insert(heard, `{name}.{property}`)
			end))
		end
		table.insert(kept, car[name].Changed:Connect(function(property)
			table.insert(heard, `{name} Changed {property}`)
		end))
	end
	local last, frame = all_of(car), 0
	for _, when_ in { "PreRender", "PreSimulation", "PostSimulation", "Heartbeat" } do
		table.insert(kept, (Run :: any)[when_]:Connect(function()
			if when_ == "PreRender" then
				frame += 1
			end
			local now = all_of(car)
			if now ~= last then
				last = now
				table.insert(rows, `{when_} {now}`)
			end
		end))
	end
	for _, how in { "body CFrame", "body turned", "pivot", "wheel moved", "door C0", "arm Transform", "body PivotTo and back", "BulkMoveTo" } do
		table.clear(rows)
		table.clear(heard)
		local there = go:InvokeServer("weld", how)
		task.wait(0.6)
		say(`the server: {how}`, table.concat(rows, " | "))
		say(`the server: {how}, told here`, table.concat(heard, ", "))
		say(`the server: {how}, there`, there)
	end

	-- This side moves it.
	local function mine(what: string, f: () -> ())
		table.clear(rows)
		table.clear(heard)
		local ok, why = pcall(f)
		say(`this side: {what}, at once`, if ok then all_of(car) else `! {why}`)
		task.wait()
		say(`this side: {what}, a frame later`, all_of(car))
		task.wait(0.4)
		say(`this side: {what}, later`, all_of(car))
		say(`this side: {what}, told`, table.concat(heard, ", "))
		say(`this side: {what}, there`, go:InvokeServer("weld", "where"))
	end
	mine("Body.CFrame", function()
		car.Body.CFrame += Vector3.new(0, 3, 0)
	end)
	mine("Wheel.CFrame", function()
		car.Wheel.CFrame += Vector3.new(0, 0, 2)
	end)
	mine("Door.Position", function()
		car.Door.Position += Vector3.new(1, 0, 0)
	end)
	mine("Holds.C0", function()
		car.Body.Holds.C0 *= CFrame.new(0, 1, 0)
	end)
	mine("Swings.Transform", function()
		car.Body.Swings.Transform = CFrame.new(0, 0, 1)
	end)
	mine("car:PivotTo", function()
		car:PivotTo(car:GetPivot() + Vector3.new(5, 0, 0))
	end)
	mine("BulkMoveTo", function()
		workspace:BulkMoveTo({ car.Body }, { car.Body.CFrame + Vector3.new(0, 1, 0) })
	end)
	table.clear(rows)
	go:InvokeServer("weld", "body CFrame")
	task.wait(0.6)
	say("then the server moves the body again", table.concat(rows, " | "))
	mine("the constraint off", function()
		car.Body.Constraint.Enabled = false
	end)
	mine("Body.CFrame with the constraint off", function()
		car.Body.CFrame += Vector3.new(0, 0, 4)
	end)
	mine("Holds destroyed", function()
		car.Body.Holds:Destroy()
	end)
	for _, one in kept do
		one:Disconnect()
	end

	-- Things only this side has.
	local folder = made("Folder", "Mine", workspace)
	local function part(name: string, at: Vector3, anchored: boolean): any
		local one = made("Part", name, nil)
		one.Size, one.Position, one.Anchored, one.CanCollide = Vector3.one, at, anchored, false
		one.Parent = folder
		return one
	end
	local base, hangs = part("Base", Vector3.new(0, 60, 40), true), part("Hangs", Vector3.new(2, 60, 40), false)
	local weld = made("WeldConstraint", "Weld", nil)
	weld.Part0, weld.Part1, weld.Parent = base, hangs, base
	say("made here, at once", `{place(base)}, {place(hangs)}, active {weld.Active}, root {hangs.AssemblyRootPart}`)
	base.Position += Vector3.new(0, 5, 0)
	say("made here and moved, at once", `{place(base)}, {place(hangs)}`)
	base.CFrame *= CFrame.Angles(0, math.pi / 2, 0)
	say("and turned, at once", `{place(base)}, {place(hangs)}`)
	task.wait(0.2)
	say("and later", `{place(base)}, {place(hangs)}`)
	hangs.Anchored = true
	base.Position += Vector3.new(0, 5, 0)
	say("both anchored, the base moved", `{place(base)}, {place(hangs)}`)
	hangs.Anchored = false
	base:Destroy()
	say("the base destroyed", `{place(hangs)}, root {hangs.AssemblyRootPart}`)
	hangs:Destroy()

	-- What this side fastens to its own body, while it walks: how far off is it in each part of a frame?
	local root: any = (me.Character :: any).HumanoidRootPart
	for _, kind in { "WeldConstraint", "Weld", "Motor6D", "RigidConstraint" } do
		local hat = part("Hat", root.Position + Vector3.new(0, 3, 0), false)
		hat.CFrame, hat.Massless = root.CFrame * CFrame.new(0, 3, 0), true
		local joint: any
		if kind == "RigidConstraint" then
			local a, b = made("Attachment", "A", root), made("Attachment", "B", hat)
			a.Position = Vector3.new(0, 3, 0)
			joint = made("RigidConstraint", "Joint", nil)
			joint.Attachment0, joint.Attachment1 = a, b
		else
			joint = made(kind, "Joint", nil)
			joint.Part0, joint.Part1 = root, hat
			if kind ~= "WeldConstraint" then
				joint.C0 = CFrame.new(0, 3, 0)
			end
		end
		joint.Parent = hat
		local off, n, on = {}, 0, {}
		for _, when_ in { "PreRender", "PreAnimation", "PreSimulation", "PostSimulation", "Heartbeat" } do
			table.insert(on, (Run :: any)[when_]:Connect(function()
				n += 1
				local far = (root.CFrame:ToObjectSpace(hat.CFrame).Position - Vector3.new(0, 3, 0)).Magnitude
				off[when_] = math.max(off[when_] or 0, far)
			end))
		end
		local human = (me.Character :: any):FindFirstChildOfClass("Humanoid")
		local start = os.clock()
		while os.clock() - start < 1.2 do
			human:Move(Vector3.new(if os.clock() - start < 0.6 then 1 else -1, 0, 0))
			task.wait()
		end
		human:Move(Vector3.zero)
		for _, one in on do
			one:Disconnect()
		end
		local out = {}
		for when_, far in off do
			table.insert(out, string.format("%s %.4f", when_, far))
		end
		table.sort(out)
		say(`a hat of this side held by a {kind}, farthest off while walking`, table.concat(out, ", "))
		local before = hat.Position
		root.CFrame += Vector3.new(0, 2, 0)
		say(`{kind}: the body is put 2 higher, at once the hat is`, string.format("%.3f higher", hat.Position.Y - before.Y))
		say(`{kind}: does the body fall as before`, `mass {string.format("%.3f", root.AssemblyMass)}, root {hat.AssemblyRootPart}`)
		hat:Destroy()
		task.wait(0.8)
	end
	folder:Destroy()
end)

ask("comes", function()
	-- With streaming on: what the server makes near and far, when it is here, and what goes away again.
	local at = (me.Character :: any).HumanoidRootPart.Position
	say("the place streams", `{workspace.StreamingEnabled}, {pcall(function()
		return (workspace :: any).StreamingMinRadius, (workspace :: any).StreamingTargetRadius
	end)}`)
	local stage = workspace:WaitForChild("Stage")
	local began_ = os.clock()
	local seen = {}
	local connection = stage.ChildAdded:Connect(function(child)
		table.insert(seen, `{child.Name} {near(os.clock() - began_)} s with {#child:GetDescendants()} in it`)
	end)
	go:InvokeServer("comes", at)
	task.wait(6)
	say("made at once by the server, here after", table.concat(seen, ", "))
	table.clear(seen)
	local gone = {}
	local leaves = stage.ChildRemoved:Connect(function(child)
		table.insert(gone, `{child.Name} {near(os.clock() - began_)} s, Parent {shown(child.Parent)}`)
	end)
	began_ = os.clock()
	go:InvokeServer("goes", at)
	task.wait(6)
	say("the server moved the near ones 6000 studs away: gone here", table.concat(gone, ", "))
	say("and what came", table.concat(seen, ", "))
	table.clear(seen)
	began_ = os.clock()
	local ok, why = pcall(function()
		me:RequestStreamAroundAsync(at + Vector3.new(6000, 0, 0), 5)
	end)
	task.wait(1)
	say("RequestStreamAroundAsync there", `{ok} {why or ""}, {table.concat(seen, ", ")}`)
	connection:Disconnect()
	leaves:Disconnect()
end)

ask("respawn", function()
	local g = made("ScreenGui", "Resets", me.PlayerGui)
	g.ResetOnSpawn = true
	local stays = made("ScreenGui", "Stays", me.PlayerGui)
	stays.ResetOnSpawn = false
	table.clear(came)
	began = os.clock()
	local theirs = go:InvokeServer("dies")
	task.wait(1)
	for i, line in came do
		say(`here, {i}`, line)
	end
	for i, line in theirs do
		say(`on the server, {i}`, line)
	end
	say("screens of this side after a death", `ResetOnSpawn {g.Parent ~= nil}, the other {stays.Parent ~= nil}`)
	table.clear(came)
	began = os.clock()
	say("LoadCharacterAsync", go:InvokeServer("spawns"))
	task.wait(1)
	for i, line in came do
		say(`LoadCharacterAsync here, {i}`, line)
	end
end)

return function(keep: (name: string, lines: { string }) -> (), only: { string }?)
	for i, one in asks do
		if only and not table.find(only, one.name) then
			continue
		end
		lines = {}
		if tell then
			tell(`{i} of {#asks}: {one.name}`)
		end
		local done = false
		local thread = task.spawn(function()
			local ok, why = xpcall(one.ask, function(why)
				return `{why}\n{debug.traceback()}`
			end)
			if not ok then
				table.insert(lines, `! it stopped: {why}`)
			end
			done = true
		end)
		local start = os.clock()
		while not done and os.clock() - start < one.most do
			task.wait()
		end
		if not done then
			table.insert(lines, "! it never ended")
			pcall(task.cancel, thread)
		end
		keep(one.name, lines)
	end
	-- For whoever leaves: calls until the last moment.
	Run.Heartbeat:Connect(function()
		home.Last:FireServer(os.clock())
	end)
end
