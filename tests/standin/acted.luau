-- What an action hears, in which order, when a script or a binding moves it: `Pressed`, `Released`, `StateChanged`.
local home = Instance.new("InputContext")
home.Parent = game:GetService("ReplicatedStorage")
local log = {}
local function note(...)
	local out = { ... }
	for i = 1, select("#", ...) do
		out[i] = tostring(out[i])
	end
	table.insert(log, table.concat(out, " "))
end
local function told(name: string)
	task.wait()
	task.wait()
	print(`{name} = {table.concat(log, ", ")}`)
	table.clear(log)
end
local function new(kind: Enum.InputActionType): any
	local action: any = Instance.new("InputAction")
	action.Name = kind.Name
	action.Type = kind
	action.Parent = home
	action.Pressed:Connect(function(...)
		note("Pressed", select("#", ...), ...)
	end)
	action.Released:Connect(function(...)
		note("Released", select("#", ...), ...)
	end)
	action.StateChanged:Connect(function(...)
		note("StateChanged", select("#", ...), ...)
	end)
	return action
end
local function fire(action: any, value: any)
	local name = `{action.Name} {value}`
	local ok, why = pcall(action.Fire, action, value)
	local now = action:GetState()
	told(`{name}, {if ok then "" else why .. ", "}now {now}`)
end
local kinds = Enum.InputActionType
local button = new(kinds.Bool)
for _, value: any in { true, true, false, false, 1, 0, nil, "x", Vector2.new(1, 0) } do
	fire(button, value)
end
button:Fire(true)
button:Fire(false)
button:Fire(true)
told("Bool, three at once")
button.Enabled = false
told(`Bool, off while it is held, now {button:GetState()}`)
fire(button, true)
button.Enabled = true
told(`Bool, on again, now {button:GetState()}`)
button:Fire(true)
told("Bool, held")
home.Enabled = false
told(`Bool, its context is off, now {button:GetState()}`)
fire(button, true)
home.Enabled = true
told(`Bool, its context is on, now {button:GetState()}`)
button:Fire(true)
told("Bool, held again")
button.Type = kinds.Direction1D
told(`Bool becomes a line, now {button:GetState()}`)
button.Type = kinds.Bool
told(`and a Bool again, now {button:GetState()}`)
button:Fire(true)
told("Bool, held once more")
button.Parent = nil
told(`Bool, out of its context, now {button:GetState()}`)
button.Parent = home
told(`Bool, back in it, now {button:GetState()}`)
local line = new(kinds.Direction1D)
for _, value: any in { 0.4, 0.4, 0.6, 1, -1, 5, 0, true, Vector2.new(1, 0) } do
	fire(line, value)
end
local flat = new(kinds.Direction2D)
for _, value: any in { Vector2.new(0.3, 0), Vector2.new(1, 0), Vector2.new(3, 4), Vector2.new(0, -1), Vector2.zero, 1, true } do
	fire(flat, value)
end
local round = new(kinds.Direction3D)
for _, value: any in { Vector3.new(0.3, 0, 0), Vector3.new(1, 2, 2), Vector3.zero, Vector2.zero } do
	fire(round, value)
end
local place = new(kinds.ViewportPosition)
for _, value: any in { Vector2.new(30, 40), Vector2.new(30, 40), Vector2.zero, true } do
	fire(place, value)
end
-- Fired by a script, it is told of with the other events, and not at once.
button:Fire(true)
note("called")
told("Bool, when it is told")
button:Fire(false)
told("Bool, let go")
-- What changes while nothing is held.
button.Type = kinds.Direction1D
told(`Bool at rest becomes a line, now {button:GetState()}`)
button.Type = kinds.Direction2D
told(`a line at rest becomes a plane, now {button:GetState()}`)
button:Fire(Vector2.new(1, 0))
told("a plane")
button.Type = kinds.Bool
told(`a plane that is held becomes a Bool, now {button:GetState()}`)
button.Enabled = false
told("off at rest")
button.Enabled = true
line:Fire(0.7)
told("a line, held")
line.Enabled = false
told(`a line, off while it is held, now {line:GetState()}`)
line.Enabled = true
told(`a line, on again, now {line:GetState()}`)
-- Where it is.
local function there(name: string, parent: any)
	button.Parent = parent
	task.wait()
	table.clear(log)
	button:Fire(true)
	told(`in {name}, now {button:GetState()}`)
	button:Fire(false)
	told(`in {name}, let go`)
end
there("nothing", nil)
there("a folder", Instance.new("Folder", game:GetService("ReplicatedStorage")))
there("the world", workspace)
local other = Instance.new("InputContext")
there("a context that is nowhere", other)
other.Parent = workspace
there("a context in the world", other)
other.Parent = game:GetService("ServerStorage")
there("a context in ServerStorage", other)
button.Parent = home
button:Fire(true)
told("held again")
home.Parent = nil
told(`its context leaves, now {button:GetState()}`)
home.Parent = game:GetService("ReplicatedStorage")
told(`its context comes back, now {button:GetState()}`)
button:Fire(true)
told("held again")
button:Destroy()
told(`destroyed, now {button:GetState()}`)
-- What a binding fires.
local bound = new(kinds.Bool)
local binding: any = Instance.new("InputBinding")
binding.Parent = bound
for _, value: any in { true, false, 1 } do
	local ok, why = pcall(binding.Fire, binding, value)
	told(`a binding fires {value}, {if ok then "" else why .. ", "}now {bound:GetState()}`)
end
binding.Type = Enum.InputBindingType.Scriptable
for _, value: any in { true, false, 1 } do
	local ok, why = pcall(binding.Fire, binding, value)
	told(`a Scriptable binding fires {value}, {if ok then "" else why .. ", "}now {bound:GetState()}`)
end
local input: any = game:GetService("UserInputService")
for _, how in Enum.KeyCodeStringFormat and (Enum :: any).KeyCodeStringFormat:GetEnumItems() or {} do
	print(`formats has = {how.Name}`)
end
-- Nothing at all, and where one lies.
print("nothing at all =", pcall(function()
	other:Fire()
end))
print("nil =", pcall(function()
	other:Fire(nil)
end))
print("nil from a binding =", pcall(function()
	binding:Fire(nil)
end))
local heard = {}
local function lies(name: string, make: () -> Instance?, go: ((any, any) -> ())?)
	local one: any = Instance.new("InputAction")
	local parent = make()
	one.Parent = parent
	one.StateChanged:Connect(function(v)
		table.insert(heard, `changed {v}`)
	end)
	one.Pressed:Connect(function()
		table.insert(heard, "pressed")
	end)
	one.Released:Connect(function()
		table.insert(heard, "released")
	end)
	one:Fire(true)
	task.wait()
	print(`{name}, fired = {one:GetState()} {table.concat(heard, ", ")}`)
	table.clear(heard)
	if go then
		go(one, parent)
		local at_once = one:GetState()
		task.wait()
		print(`{name}, then = {at_once} {one:GetState()} {table.concat(heard, ", ")}`)
		table.clear(heard)
	end
end
local function context(parent: Instance?): Instance
	local c = Instance.new("InputContext")
	c.Parent = parent
	return c
end
lies("a folder that is nowhere", function()
	return Instance.new("Folder")
end)
lies("a folder in a context that is nowhere", function()
	local f = Instance.new("Folder")
	f.Parent = context(nil)
	return f
end)
lies("a folder in a context", function()
	local f = Instance.new("Folder")
	f.Parent = context(home)
	return f
end)
lies("in another action", function()
	local a = Instance.new("InputAction")
	a.Parent = context(home)
	return a
end)
lies("the context moves within the game", function()
	return context(home)
end, function(_, c)
	c.Parent = workspace
end)
lies("the context comes into the game", function()
	return context(nil)
end, function(_, c)
	c.Parent = home
end)
lies("it goes into another context", function()
	return context(home)
end, function(one)
	one.Parent = context(home)
end)
lies("it goes into another folder", function()
	return home
end, function(one)
	one.Parent = workspace
end)
lies("what the context lies in moves", function()
	local f = Instance.new("Folder")
	f.Parent = home
	return context(f)
end, function(_, c)
	c.Parent.Parent = workspace
end)
lies("the context's order changes", function()
	return context(home)
end, function(_, c)
	c.Priority, c.Sink = 5, true
end)
-- What a binding does to its action as it comes and goes.
do
local function told(name: string)
	task.wait()
	print(`{name} tells = {table.concat(heard, ", ")}`)
	table.clear(heard)
end
local home = game:GetService("ReplicatedStorage")
local b: any = Instance.new("InputBinding")
b.Type = Enum.InputBindingType.Scriptable
local a: any = Instance.new("InputAction")
b.Parent = a
a.StateChanged:Connect(function(v)
	table.insert(heard, `changed {v}`)
end)

print("a binding, alone =", pcall(b.Fire, b, true), a:GetState())
told("alone")
print("alone, itself =", pcall(a.Fire, a, false), a:GetState())
told("alone, itself")
local c: any = Instance.new("InputContext")
a.Parent = c
print("into a context that is nowhere =", a:GetState())
told("into a context that is nowhere")
print("fired there =", pcall(b.Fire, b, true), a:GetState())
told("fired there")
c.Parent = home
print("the context comes in =", a:GetState())
told("the context comes in")
b:Fire(true)
print("fired =", a:GetState())
told("fired")
b.Parent = nil
print("the binding goes =", a:GetState())
told("the binding goes")
b.Parent = a
print("the binding comes =", a:GetState())
told("the binding comes")
print("fired again =", pcall(b.Fire, b, true), a:GetState())
told("fired again")
c.Enabled = false
print("off =", a:GetState())
told("off")
print("fired while off =", pcall(b.Fire, b, true), a:GetState())
told("fired while off")
print("itself while off =", pcall(a.Fire, a, true), a:GetState())
told("itself while off")
c.Enabled = true
print("on again =", a:GetState())
told("on again")
a.Enabled = false
print("fired while it is off =", pcall(b.Fire, b, true), a:GetState())
told("fired while it is off")
a.Enabled = true
print("it is on again =", a:GetState())
told("it is on again")
local f = Instance.new("Folder")
f.Parent = a
b.Parent = f
print("from a folder in it =", pcall(b.Fire, b, true), a:GetState())
told("from a folder in it")
local loose: any = Instance.new("InputBinding")
loose.Type = Enum.InputBindingType.Scriptable
print("in nothing =", pcall(loose.Fire, loose, true))
print("in nothing, wrong =", pcall(loose.Fire, loose, 5))
end
-- Each key's name is its item's, and the short one is given where it is another.
local names = 0
for _, code in Enum.KeyCode:GetEnumItems() do
	if input:GetStringForKeyCode(code) == code.Name then
		names += 1
	end
	local ok, short = pcall(input.GetStringForKeyCode, input, code, (Enum :: any).KeyCodeStringFormat.Abbreviated)
	if short ~= code.Name then
		print(`short: {code.Name} = {ok} {short}`)
	end
end
print("keys named as their items =", names, #Enum.KeyCode:GetEnumItems())
for _, kind in kinds:GetEnumItems() do
	local fresh: any = Instance.new("InputAction")
	fresh.Type = kind
	print(`a new one, {kind.Name} = {fresh:GetState()}`)
	fresh.Parent = home
	print(`a new one in its place, {kind.Name} = {fresh:GetState()}`)
end
home:Destroy()
