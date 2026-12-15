-- What Roblox's own input actions do and cost, on a Roblox server: the facts stand-in-input.luau
-- copies, and the cost the stand-in cannot show. A Luau execution task has no player, so it drives
-- actions through Scriptable bindings and Fire, which Roblox documents for exactly that.
--   python3 tools/roblox-run.py research/bench/input-ias.luau
local function try(name: string, f: () -> string)
	local ok, result = pcall(f)
	print(`ias | {name} | {if ok then result else "error: " .. tostring(result)}`)
end

-- How fast this server runs Luau: the fixed loop input.luau times (input-merge.py says which speed).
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
	print(string.format("ias | a fixed loop | %.2f us", times[11] * 1e6))
end

local function action(parent: Instance?): (InputContext, InputAction)
	local context = Instance.new("InputContext")
	context.Parent = parent
	local act = Instance.new("InputAction")
	act.Parent = context
	return context, act
end

local function scriptable(act: InputAction): InputBinding
	local binding = Instance.new("InputBinding")
	binding.Type = Enum.InputBindingType.Scriptable
	binding.Parent = act
	return binding
end

try("two bindings on one action: a down, b down, a up", function()
	local _, act = action(workspace)
	local a = scriptable(act)
	local b = scriptable(act)
	local log = {}
	act.Pressed:Connect(function()
		table.insert(log, "Pressed")
	end)
	act.Released:Connect(function()
		table.insert(log, "Released")
	end)
	a:Fire(true)
	task.wait()
	b:Fire(true)
	task.wait()
	a:Fire(false)
	task.wait()
	return `state {act:GetState()}, events {table.concat(log, " ")}`
end)

try("a handler, right after Fire and after a wait", function()
	local _, act = action(workspace)
	local ran = false
	act.Pressed:Connect(function()
		ran = true
	end)
	act:Fire(true)
	local now = ran
	task.wait()
	return `{now}, then {ran}`
end)

try("a BindableEvent's handler, right after Fire and after a wait", function()
	local event = Instance.new("BindableEvent")
	local ran = false
	event.Event:Connect(function()
		ran = true
	end)
	event:Fire()
	local now = ran
	task.wait()
	return `{now}, then {ran}`
end)

try("presses with the context disabled", function()
	local context, act = action(workspace)
	local n = 0
	act.Pressed:Connect(function()
		n += 1
	end)
	context.Enabled = false
	act:Fire(true)
	task.wait()
	act:Fire(false)
	task.wait()
	return tostring(n)
end)

try("presses with the context outside the game", function()
	local _, act = action(nil)
	local n = 0
	act.Pressed:Connect(function()
		n += 1
	end)
	act:Fire(true)
	task.wait()
	act:Fire(false)
	task.wait()
	return tostring(n)
end)

try("an InputActionLabel and a UIButton binding, made on a server", function()
	local _, act = action(nil)
	local label = Instance.new("InputActionLabel")
	label.InputAction = act
	local button = Instance.new("TextButton")
	local binding = Instance.new("InputBinding")
	binding.UIButton = button
	binding.Parent = act
	return `{label.ClassName}, UIButton set: {binding.UIButton == button}`
end)

try("ContextActionService:BindAction on a server", function()
	local cas = game:GetService("ContextActionService")
	cas:BindAction("swing", function() end, false, Enum.KeyCode.Q)
	return "bound"
end)

try("UserInputService on a server", function()
	local uis = game:GetService("UserInputService")
	local connection = uis.InputBegan:Connect(function() end)
	local connected = connection.Connected
	connection:Disconnect()
	return `connects: {connected}, last input {uis:GetLastInputType()}, keyboard {uis.KeyboardEnabled}, mouse {uis.MouseEnabled}, preferred {uis.PreferredInput}`
end)

-- The cost of Fire, and how far apart the handlers run: 1,000 presses and releases, three rounds.
local _, act = action(workspace)
local first, last, n = 0, 0, 0
act.StateChanged:Connect(function()
	n += 1
	local t = os.clock()
	if n == 1 then
		first = t
	end
	last = t
end)
for round = 1, 3 do
	n = 0
	local t0 = os.clock()
	for i = 1, 1000 do
		act:Fire(i % 2 == 1)
	end
	local fire = os.clock() - t0
	task.wait()
	print(string.format("ias | cost, round %d | Fire %.3f us each; %d handlers, %.3f us apart", round, fire * 1e3, n, (last - first) / (n - 1) * 1e6))
end
