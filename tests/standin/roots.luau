-- The same as `fans.luau`, from events that fire themselves, begun where a script waits and where it hears a frame.
local Run = game:GetService("RunService")
local LIMIT = 6000
local function case(k, roots, handlers)
	local by, runs = {}, 0
	local e = Instance.new("BindableEvent")
	for _ = 1, handlers do
		e.Event:Connect(function(d)
			runs += 1
			by[d] = (by[d] or 0) + 1
			if runs < LIMIT then
				for _ = 1, k do e:Fire(d + 1) end
			end
		end)
	end
	for _ = 1, roots do e:Fire(1) end
	for _ = 1, 3 do task.wait() end
	return runs .. " " .. table.concat(by, ",")
end
for _, how in { "wait", "heartbeat", "both" } do
	for _, c in { { 2, 1, 1 }, { 2, 5, 1 }, { 2, 40, 1 }, { 2, 300, 1 }, { 1, 40, 2 }, { 3, 40, 1 }, { 4, 40, 1 } } do
		task.wait()
		if how == "heartbeat" then Run.Heartbeat:Wait() elseif how == "both" then Run.Heartbeat:Wait() task.wait() end
		print(how, c[1], c[2], c[3], case(c[1], c[2], c[3]))
	end
end
-- By threads, and by both.
local n = 0
local function f() n += 1 if n < 5000 then task.defer(f) task.defer(f) end end
task.defer(f) task.wait() task.wait() print("threads", n)
n = 0
local e = Instance.new("BindableEvent")
local function named() n += 1 if n < 5000 then e:Fire() task.defer(named) end end
e.Event:Connect(named) e:Fire() task.wait() task.wait() print("both", n)
n = 0
local function both2() n += 1 if n < 5000 then task.defer(both2) e:Fire()  end end
local e2 = e e = Instance.new("BindableEvent") e.Event:Connect(both2) e:Fire() task.wait() task.wait() print("threads first", n)
local v = Instance.new("NumberValue") local w = Instance.new("NumberValue") n = 0
v.Changed:Connect(function() n += 1 if n < 5000 then w.Value += 1 v.Value += 1 end end) w.Changed:Connect(function() n += 1 if n < 5000 then w.Value += 1 v.Value += 1 end end)
v.Value = 1 task.wait() task.wait() print("two values", n)
