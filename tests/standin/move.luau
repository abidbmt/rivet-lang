-- What `Humanoid:Move` makes of a direction, and when it takes one. By the camera the last digit is ours, so two of those are left out.
local m = Instance.new("Model", workspace)
local h = Instance.new("Humanoid", m)
local r = Instance.new("Part") r.Name = "HumanoidRootPart" r.Anchored = true r.Parent = m
local n = Instance.new("Humanoid")
local function show(v) return string.format("%.9g %.9g %.9g", v.X, v.Y, v.Z) end
local function go(what, who, v, rel)
	local ok, why = pcall(function() who:Move(v, rel) end)
	print(what, ok and show(who.MoveDirection) or why)
end
for _, one in { { "in the world", h }, { "nowhere", n } } do
	local what, who = one[1], one[2]
	go(what .. " one long", who, Vector3.new(1, 0, 0))
	go(what .. " two long", who, Vector3.new(2, 0, 0))
	go(what .. " half", who, Vector3.new(0.5, 0, 0))
	go(what .. " a little", who, Vector3.new(0.01, 0, 0))
	go(what .. " slanted", who, Vector3.new(1, 0, 1))
	go(what .. " up", who, Vector3.new(0, 1, 0))
	go(what .. " up and on", who, Vector3.new(0.5, 0.5, 0))
	go(what .. " long and up", who, Vector3.new(3, 4, 5))
	go(what .. " none", who, Vector3.zero)
	go(what .. " nan", who, Vector3.new(0 / 0, 0, 0))
	go(what .. " endless", who, Vector3.new(math.huge, 0, 0))
	go(what .. " zero again", who, Vector3.zero)
	go(what .. " by the camera", who, Vector3.new(0, 0, -1), true)
	workspace.CurrentCamera.CFrame = CFrame.lookAt(Vector3.new(0, 510, 0), Vector3.new(10, 510, 0))
	go(what .. " by the camera that looks along x", who, Vector3.new(0, 0, -1), true)
	workspace.CurrentCamera.CFrame = CFrame.lookAt(Vector3.new(0, 510, 0), Vector3.new(10, 500, 0))
	go(what .. " by the camera that looks down", who, Vector3.new(0, 0, -1), true)
end
h:Move(Vector3.new(0.6, 0, 0.2)) task.wait() task.wait() print("later", show(h.MoveDirection))
h:Move(Vector3.new(0, 0, -1), true) task.wait() workspace.CurrentCamera.CFrame = CFrame.new() task.wait() print("later by camera", show(h.MoveDirection))

-- Where, and with which parts.
for _, where in { "world", "nowhere", "storage" } do
	for _, with in { "root", "no root", "root and torso", "root called otherwise" } do
		local m = Instance.new("Model", if where == "world" then workspace elseif where == "storage" then game:GetService("ServerStorage") else nil)
		local h = Instance.new("Humanoid", m)
		if with ~= "no root" then
			local r = Instance.new("Part") r.Name = if with == "root called otherwise" then "Body" else "HumanoidRootPart" r.Anchored = true r.Parent = m
			if with == "root and torso" then local t = r:Clone() t.Name = "Torso" t.Parent = m end
		end
		h:Move(Vector3.new(0, 0, -1))
		print(where, with, show(h.MoveDirection)) task.wait() print(show(h.MoveDirection))
		m.Parent = if where == "world" then nil else workspace print("moved", show(h.MoveDirection))
		h.Health = 0 h:Move(Vector3.new(1, 0, 0)) print("dead", show(h.MoveDirection))
	end
end
local bare = Instance.new("Humanoid", workspace) bare:Move(Vector3.new(0, 0, -1)) print("bare", show(bare.MoveDirection))
