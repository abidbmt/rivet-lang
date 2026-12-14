--!optimize 2
-- Written by Rivet from lifetimes.rivet at -O1. Edit the Rivet file, not this one.
local RunService = game:GetService("RunService")
local rivet_owned = setmetatable({}, { __mode = "k" })
local function rivet_until<T>(item: T, owner: Instance): T
	local bag = rivet_owned[owner]
	if bag == nil then
		bag = { connections = {}, threads = setmetatable({}, { __mode = "k" }) }
		rivet_owned[owner] = bag
		owner.Destroying:Connect(function()
			rivet_owned[owner] = nil
			for _, connection in bag.connections do
				connection:Disconnect()
			end
			for thread in bag.threads do
				if not pcall(task.cancel, thread) then
					task.defer(task.cancel, thread)
				end
			end
		end)
	end
	if type(item) == "thread" then
		bag.threads[item] = true
	else
		table.insert(bag.connections, item)
	end
	return item
end
local function countdown(from)
	for i = 0, from - 1 do
		print(`{from - i}`)
		task.wait(1)
	end
end
local function round(number)
	local arena = Instance.new("Folder")
	arena.Name = `Round {number}`
	arena.Parent = workspace
	local frames = 0
	rivet_until(RunService.Heartbeat:Connect(function(dt)
		frames += 1
	end), arena)
	rivet_until(task.delay(30, function()
		print("too late")
	end), arena)
	task.spawn(rivet_until(coroutine.create(function()
		while true do
			task.wait(0.5)
			print("ticking")
		end
	end), arena))
	countdown(3)
	arena:Destroy()
	print(`round {number} took {frames} frames`)
end
task.spawn(function()
	for n = 1, 2 do
		round(n)
	end
end)
print("started")
return nil
