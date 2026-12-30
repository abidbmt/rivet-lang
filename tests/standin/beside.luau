-- A child that comes in the same moment as the end of a `WaitForChild`.
local Run = game:GetService("RunService")
for _, D in { 3.5 / 60, 0.05 } do
	for _, how in { "delay before", "delay after", "deferred", "Heartbeat", "Heartbeat deferred", "next frame" } do
		task.wait()
		local p = Instance.new("Folder")
		local function add() Instance.new("Folder", p).Name = "Child" end
		local got = "waits"
		local function wait() task.spawn(function() local c = p:WaitForChild("Child", D) got = c and "Child" or "nil" end) end
		if how == "delay before" then task.delay(D, add) end
		wait()
		if how == "delay after" then task.delay(D, add)
		elseif how == "deferred" then task.delay(D, function() task.defer(add) end)
		elseif how == "Heartbeat" then task.delay(D, function() Run.Heartbeat:Once(add) end)
		elseif how == "Heartbeat deferred" then task.delay(D, function() Run.Heartbeat:Once(function() task.defer(add) end) end)
		elseif how == "next frame" then task.delay(D, function() task.wait() add() end) end
		task.wait(D + 0.1)
		print(D, how, got)
	end
end
do
	local parent = Instance.new("Folder"); parent.Parent = workspace
	local frames = 0
	local c = game:GetService("RunService").Heartbeat:Connect(function() frames += 1 end)
	for _, from in { "task.wait", "Heartbeat", "defer" } do
		for _, long in { 1e-9, 0.001, 1 / 60 - 0.003, 1 / 60 + 0.003 } do
			local done = false
			local function go()
				local began = frames
				parent:WaitForChild("Never", long)
				local ended = frames
				print("tiny", from, string.format("%.4f", long), ended - began)
				done = true
			end
			if from == "task.wait" then task.delay(0, go) elseif from == "defer" then task.delay(0, function() task.defer(go) end)
			else game:GetService("RunService").Heartbeat:Once(go) end
			while not done do task.wait() end
		end
	end
	c:Disconnect()
end
