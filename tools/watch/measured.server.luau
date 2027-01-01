-- What the server does meanwhile, and where `measured.client.luau`'s numbers are written down for `tools/app.py`.
local Stats = game:GetService("Stats")
local said = Instance.new("RemoteFunction")
said.Name = "Measured"
said.Parent = game:GetService("ReplicatedStorage")
local done = false
-- What no script can read, told by what it does: with `Workspace.NextGenerationReplication` on, a text in an attribute
-- holds 50 characters at most (platform/roblox.md).
local new_sender = not pcall(function()
	said:SetAttribute("Probe", string.rep("x", 51))
end)
said:SetAttribute("Probe", nil)
-- Whether the server runs what is marked `@native` as machine code: Roblox switches that off for weeks, and says so only in
-- its forum. The same loop with the mark and without it.
local function took(run: (number) -> number): number
	local best = math.huge
	for _ = 1, 5 do
		local began = os.clock()
		run(20000)
		best = math.min(best, os.clock() - began)
	end
	return best * 1000
end
local marked = took(@native function(n: number): number
	local x = 0
	for i = 1, n do
		x = (x * 1.0000001 + i % 7) * 0.5
	end
	return x
end)
local plain = took(function(n: number): number
	local x = 0
	for i = 1, n do
		x = (x * 1.0000001 + i % 7) * 0.5
	end
	return x
end)
local rows, loads, now = {}, {}, nil
game:GetService("RunService").Heartbeat:Connect(function(passed)
	if now then
		now.steps += 1
		now.step += passed * 1000
		now.worst = math.max(now.worst, passed * 1000)
		now.heartbeat += Stats.HeartbeatTime * 1000
		now.physics += Stats.PhysicsStepTime * 1000
		now.sends += Stats.DataSendKbps
		now.physics_sends += Stats.PhysicsSendKbps
	end
end)
-- Far more of a thing than the game has, for what belongs to the server.
local crates = Instance.new("Folder")
crates.Name, crates.Parent = "MoreCrates", workspace
local function more(what: string, count: number, at: CFrame)
	crates:ClearAllChildren()
	workspace:SetAttribute("Soldiers", if what == "soldiers" then count else nil)
	for i = 0, if what == "crates" then count - 1 else -1 do
		local crate = Instance.new("Part")
		crate.Size, crate.Material = Vector3.new(2, 2, 2), Enum.Material.WoodPlanks
		crate.Position = at.Position + Vector3.new(i % 10 * 2.5 - 12, 10 + i // 100 * 2.5, i // 10 % 10 * 2.5 - 12)
		crate.Parent = crates
	end
end
said.OnServerInvoke = function(_player, what, all)
	if what == "begin" then
		return done
	elseif what == "view" then
		now = { steps = 0, step = 0, worst = 0, heartbeat = 0, physics = 0, sends = 0, physics_sends = 0 }
		(if type(all) == "number" then rows else loads)[all] = now
		return
	elseif what == "over" then
		now = nil
		return
	elseif what == "more" then
		return more(all.what, all.count, all.at)
	end
	done = true
	for _, some in { rows, loads } do
		for _, row in some do
			for name, value in row do
				if name ~= "steps" and name ~= "worst" then
					row[name] = value / math.max(row.steps, 1)
				end
			end
		end
	end
	local server = { rows = rows, loads = loads, memory = Stats:GetTotalMemoryUsageMb(), instances = Stats.InstanceCount, new_sender = new_sender, marked = marked, plain = plain }
	pcall(function()
		(server :: any).streaming = workspace.StreamingEnabled
	end)
	all.server = server
	local ok, why = pcall(function()
		local text = game:GetService("HttpService"):JSONEncode(all)
		game:GetService("DataStoreService"):GetDataStore("measured in the app"):SetAsync(KEY, text)
	end)
	if not ok then
		warn(why)
	end
	return ok, server
end
