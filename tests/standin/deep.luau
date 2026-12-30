-- What happens at the 80th step of something that sets itself off again: whoever fired goes on, and `task.defer` gives a thread
-- back that never runs. The log says it alone, with the event's whole name.
local function tell(what)
	for _ = 1, 3 do
		task.wait()
	end
	print(what)
end
local depth, last, after = 0, "none", 0
local function step()
	depth += 1
	local t = task.defer(step)
	last = typeof(t)
	after += 1
end
task.defer(step) tell("defer") print(depth, last, after)
depth, after = 0, 0
local function step2()
	depth += 1
	local ok, why = pcall(task.defer, step2)
	last = `{ok} {typeof(why)} {why}`
	after += 1
end
task.defer(step2) tell("defer in pcall") print(depth, last:gsub("0x%x+", "x"), after)
local v = Instance.new("NumberValue")
local n = 0
v.Changed:Connect(function() n += 1 v.Value += 1 end) v.Value = 1 tell("value") print(n)
n = 0
local p = Instance.new("Part")
p.Changed:Connect(function(k) n += 1 p.Name = "x" .. n end) p.Name = "x" tell("part") print(n)
n = 0
p = Instance.new("Part")
p:GetPropertyChangedSignal("Name"):Connect(function(k) n += 1 p.Name = "x" .. n end) p.Name = "x" tell("part's name") print(n)
n = 0
p = Instance.new("Part")
p.AttributeChanged:Connect(function(k) n += 1 p:SetAttribute("a", n) end) p:SetAttribute("a", 0) tell("attribute") print(n)
n = 0
p = Instance.new("Part")
p:GetAttributeChangedSignal("a"):Connect(function(k) n += 1 p:SetAttribute("a", n) end) p:SetAttribute("a", 0) tell("attribute's own") print(n)
n = 0
p = Instance.new("Folder")
p.ChildAdded:Connect(function(k) n += 1 Instance.new("Folder", p) end) Instance.new("Folder", p) tell("child") print(n)
n = 0
local e = Instance.new("BindableEvent")
local function again() n += 1 e:Fire() end
e.Event:Connect(again) e:Fire() tell("event") print(n)
n = 0
e = Instance.new("BindableEvent")
e.Event:Once(function() end)
local function waits() while n < 200 do e.Event:Wait() n += 1 e:Fire() end end
task.spawn(waits) e:Fire() tell("waits") print(n)
