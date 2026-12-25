-- The same questions for Rivet's stand-in server and a real one: each line is
-- a question and its answer. `python3 tests/standin/check.py` runs it on both
-- and lists every answer that differs.
local out = {}
local function say(k, v)
	table.insert(out, k .. " = " .. tostring(v))
end
local function comps(c)
	local t = { c:GetComponents() }
	for i, x in t do
		t[i] = string.format("%.5f", x)
	end
	return table.concat(t, ",")
end
local function try(f)
	local ok, e = pcall(f)
	return if ok then "ok" else tostring(e)
end

local p = Instance.new("Part")
for _, k in { "Name", "Size", "Color", "Material", "Anchored", "CanCollide", "CanTouch", "CanQuery", "Transparency", "Shape", "CFrame", "Position", "Orientation", "Reflectance", "CastShadow", "Massless", "Locked", "BrickColor", "ClassName", "Parent", "Archivable" } do
	say("Part." .. k, p[k])
end
local h = Instance.new("Humanoid")
for _, k in { "Health", "MaxHealth", "WalkSpeed", "JumpPower", "JumpHeight", "UseJumpPower", "DisplayName", "RequiresNeck", "BreakJointsOnDeath", "HipHeight" } do
	say("Humanoid." .. k, h[k])
end
for _, c in { "IntValue", "NumberValue", "StringValue", "BoolValue", "ObjectValue" } do
	say(c .. ".Value", Instance.new(c).Value)
end
say("Model.PrimaryPart", Instance.new("Model").PrimaryPart)
say("SpawnLocation.Neutral", Instance.new("SpawnLocation").Neutral)
say("Team.TeamColor", Instance.new("Team").TeamColor)

-- Numbers as Roblox keeps them
p.Transparency = 0.3
say("Transparency 0.3", string.format("%.17g", p.Transparency))
local nv = Instance.new("NumberValue")
nv.Value = 0.3
say("NumberValue 0.3", string.format("%.17g", nv.Value))
p.Color = Color3.new(0.5, 0.5, 0.5)
say("Color 0.5 as bytes", p.Color.R * 255)
p.Color = Color3.new(0.502, 0.1, 0.9)
say("Color bytes", string.format("%d %d %d", p.Color.R * 255 + 0.5, p.Color.G * 255 + 0.5, p.Color.B * 255 + 0.5))
say("Color3.new(0.1).R", string.format("%.17g", Color3.new(0.1, 0, 0).R))
say("fromRGB(200).R", string.format("%.17g", Color3.fromRGB(200, 0, 0).R))
say("fromHSV", Color3.fromHSV(0.3, 0.5, 0.8))
say("Color3 ==", Color3.fromRGB(200, 40, 40) == Color3.fromRGB(200, 40, 40))
say("tostring Color3", Color3.new(0.5, 0.25, 1))
say("Vector3 0.1", string.format("%.17g", Vector3.new(0.1, 0, 0).X))
say("tostring Vector3", Vector3.new(1.5, -2, 3))
say("typeof Vector3", typeof(Vector3.new()))
p.Size = Vector3.new(0, 5, 2)
say("Size clamped", p.Size)

-- CFrames
say("CFrame.new 0.1", string.format("%.17g", CFrame.new(0.1, 0, 0).X))
say("Angles", comps(CFrame.Angles(0.3, 0.5, 0.7)))
say("fromOrientation", comps(CFrame.fromOrientation(0.3, 0.5, 0.7)))
say("lookAt", comps(CFrame.lookAt(Vector3.new(1, 2, 3), Vector3.new(4, 0, -2))))
say("fromAxisAngle", comps(CFrame.fromAxisAngle(Vector3.new(1, 1, 0), 0.8)))
local a = CFrame.new(1, 2, 3) * CFrame.Angles(0.3, 0.5, 0.7)
say("product", comps(a * CFrame.new(4, 5, 6) * CFrame.Angles(0.1, 0.2, 0.3)))
say("times vector", a * Vector3.new(1, 1, 1))
say("inverse", comps(a:Inverse()))
say("ToObjectSpace", comps(a:ToObjectSpace(CFrame.new(5, 5, 5))))
say("LookVector", a.LookVector)
say("RightVector", a.RightVector)
say("UpVector", a.UpVector)
say("plus vector", comps(a + Vector3.new(1, 0, 0)))
say("ToOrientation", string.format("%.5f %.5f %.5f", a:ToOrientation()))
say("ToEulerAnglesXYZ", string.format("%.5f %.5f %.5f", a:ToEulerAnglesXYZ()))
p.CFrame = a
say("Orientation", p.Orientation)
p.Position = Vector3.new(5, 6, 7)
say("CFrame after Position", comps(p.CFrame))
p.Orientation = Vector3.new(10, 20, 30)
say("CFrame after Orientation", comps(p.CFrame))
say("tostring CFrame", CFrame.new(1, 2, 3))
say("typeof CFrame", typeof(CFrame.new()))
say("CFrame ==", CFrame.new(1, 2, 3) == CFrame.new(1, 2, 3))

-- Other values
say("UDim2", UDim2.new(1, 2, 3, 4))
say("UDim2.fromScale", UDim2.fromScale(0.5, 1))
say("enum", tostring(Enum.Material.Neon) .. " " .. typeof(Enum.Material.Neon) .. " " .. Enum.Material.Neon.Value .. " " .. Enum.Material.Neon.Name .. " " .. tostring(Enum.Material.Neon.EnumType))
say("BrickColor.Red", BrickColor.Red().Name .. " " .. tostring(BrickColor.Red().Color))
say("BrickColor.Blue", BrickColor.Blue().Name .. " " .. tostring(BrickColor.Blue().Color))
say("NumberRange", NumberRange.new(2, 5).Max)

-- The tree
local f = Instance.new("Folder")
f.Name = "Box"
local kid = Instance.new("Part")
kid.Name = "Kid"
kid.Parent = f
say("tostring part", tostring(kid))
say("GetFullName", kid:GetFullName())
f.Parent = workspace
say("GetFullName in workspace", kid:GetFullName())
say("FindFirstChild", f:FindFirstChild("Kid"))
say("FindFirstChild missing", f:FindFirstChild("Nope"))
say("child by name", f.Kid)
say("IsA BasePart", kid:IsA("BasePart"))
say("IsA PVInstance", kid:IsA("PVInstance"))
say("IsA Model", kid:IsA("Model"))
say("IsDescendantOf", kid:IsDescendantOf(workspace))
say("bad member", try(function()
	return kid.Nope
end))
say("bad class", try(function()
	return Instance.new("Nope")
end))
say("Clone name", f:Clone():FindFirstChild("Kid"))
say("Clone parent", f:Clone().Parent)
kid:SetAttribute("Speed", 4)
say("attribute", kid:GetAttribute("Speed"))
say("attribute missing", kid:GetAttribute("Nope"))
say("attribute Instance", try(function()
	kid:SetAttribute("Bad", f)
end))
local handle = kid:GetAttribute("Bad")
say("attribute Instance typeof", typeof(handle))
say("attribute Instance Get", handle:Get() == f)
say("attribute Instance Wait", handle:Wait() == f)
say("attribute Instance same handle", kid:GetAttribute("Bad") == handle)
f:Destroy()
say("destroyed parent", kid.Parent)
say("attribute Instance destroyed Get", handle:Get() == f)
say("parent after destroy", try(function()
	kid.Parent = workspace
end))
say("WaitForChild timeout", workspace:WaitForChild("NeverHere", 0.2))

-- Deferred events
local order = {}
local g = Instance.new("Folder")
g.ChildAdded:Connect(function(c)
	table.insert(order, "added " .. c.Name)
end)
g:GetPropertyChangedSignal("Name"):Connect(function()
	table.insert(order, "renamed " .. g.Name)
end)
g:GetAttributeChangedSignal("Hp"):Connect(function()
	table.insert(order, "hp " .. tostring(g:GetAttribute("Hp")))
end)
local c = Instance.new("Folder")
c.Name = "kid"
c.Parent = g
g.Name = "G2"
g:SetAttribute("Hp", 5)
table.insert(order, "after")
task.wait()
say("event order", table.concat(order, "; "))
local v = Instance.new("IntValue")
local seen = {}
v.Changed:Connect(function(x)
	table.insert(seen, tostring(x))
end)
v.Value = 3
v.Value = 3
v.Value = 4
task.wait()
say("Changed values", table.concat(seen, ","))

-- Tags
local CS = game:GetService("CollectionService")
local t = Instance.new("Part")
CS:AddTag(t, "Zz")
say("tagged outside the game", #CS:GetTagged("Zz"))
local fired = 0
CS:GetInstanceAddedSignal("Zz"):Connect(function()
	fired += 1
end)
local removed = 0
CS:GetInstanceRemovedSignal("Zz"):Connect(function()
	removed += 1
end)
t.Parent = workspace
task.wait()
say("tagged in the game", #CS:GetTagged("Zz") .. " added " .. fired)
t:Destroy()
task.wait()
say("tagged after destroy", #CS:GetTagged("Zz") .. " removed " .. removed)
say("HasTag", t:HasTag("Zz"))

-- Humanoids
local hum = Instance.new("Humanoid")
hum:TakeDamage(30)
say("TakeDamage", hum.Health)
hum.Health = 500
say("Health over max", hum.Health)
hum.Health = -5
say("Health below 0", hum.Health)
hum.MaxHealth = 50
hum.Health = 80
say("Health over a new max", hum.Health)

-- Models and pivots
local m = Instance.new("Model")
local root = Instance.new("Part")
root.Anchored = true
root.CFrame = CFrame.new(1, 2, 3)
root.Parent = m
local other = Instance.new("Part")
other.Anchored = true
other.CFrame = CFrame.new(4, 2, 3)
other.Parent = m
m.PrimaryPart = root
m.Parent = workspace
m:PivotTo(CFrame.new(10, 0, 0) * CFrame.Angles(0, math.rad(90), 0))
say("pivot root", comps(root.CFrame))
say("pivot other", comps(other.CFrame))
say("GetPivot", comps(m:GetPivot()))

-- A model without a PrimaryPart: its middle until something moves it, and from then on wherever it was put.
local loose = Instance.new("Model")
say("the pivot of an empty model", comps(loose:GetPivot()))
local low, high = Instance.new("Part"), Instance.new("Part")
low.Size, high.Size = Vector3.new(2, 2, 2), Vector3.new(1, 4, 1)
low.CFrame = CFrame.new(10, 0, 0)
high.CFrame = CFrame.new(20, 10, 4) * CFrame.Angles(0, 0, math.rad(90))
low.Parent, high.Parent = loose, loose
say("the pivot of a loose model", comps(loose:GetPivot()))
low.CFrame = CFrame.new(0, 0, 0)
say("the pivot after a part went", comps(loose:GetPivot()))
loose:PivotTo(CFrame.new(100, 0, 0) * CFrame.Angles(0, math.rad(90), 0))
say("a part after the loose model went", comps(high.CFrame))
low.CFrame = CFrame.new(0, 50, 0)
say("the pivot after both", comps(loose:GetPivot()))
say("the pivot of a loose model's copy", comps(loose:Clone():GetPivot()))
local hinged = Instance.new("Part")
hinged.CFrame = CFrame.new(10, 5, 2)
say("a part's PivotOffset", comps(hinged.PivotOffset))
hinged.PivotOffset = CFrame.new(1, 0, -3) * CFrame.Angles(0, math.pi / 2, 0)
say("the pivot of a part with an offset", comps(hinged:GetPivot()))
hinged:PivotTo(CFrame.new(20, 5, 2) * CFrame.Angles(0, math.pi, 0))
say("a part put by its pivot", comps(hinged.CFrame))
local gate = Instance.new("Model")
hinged.Parent = gate
gate.PrimaryPart = hinged
say("the pivot of a model by its first part's offset", comps(gate:GetPivot()))
gate:PivotTo(CFrame.new(0, 1, 0))
say("a first part put by its model", comps(hinged.CFrame))

-- Data stores
local store = game:GetService("DataStoreService"):GetDataStore("rivet-standin-probe")
store:RemoveAsync("k")
local got, info = store:GetAsync("k")
say("missing key", tostring(got) .. " " .. tostring(info))
store:UpdateAsync("k", function()
	return { coins = 3 }, { 7 }, { lock = "x" }
end)
local value, key = store:GetAsync("k")
say("stored", value.coins .. " users " .. table.concat(key:GetUserIds(), ",") .. " lock " .. tostring(key:GetMetadata().lock))
store:UpdateAsync("k", function(old)
	old.coins += 1
	return old
end)
value, key = store:GetAsync("k")
say("value alone", value.coins .. " users " .. #key:GetUserIds() .. " lock " .. tostring(key:GetMetadata().lock))
local cancel = store:UpdateAsync("k", function()
	return nil
end)
say("cancelled", cancel)
store:RemoveAsync("k")

-- Sounds and animation tracks, as a server plays them
local snd = Instance.new("Sound")
for _, k in { "Volume", "Looped", "PlaybackSpeed", "RollOffMaxDistance", "RollOffMinDistance", "Playing", "IsPlaying", "TimePosition" } do
	say("Sound." .. k, snd[k])
end
snd.SoundId = "rbxasset://sounds/swordslash.wav"
snd.Parent = workspace
snd:Play()
say("Sound played", `{snd.Playing} {snd.IsPlaying}`)
snd:Stop()
say("Sound stopped", `{snd.Playing} {snd.IsPlaying}`)
snd.Playing = true
say("Sound Playing = true", `{snd.Playing} {snd.IsPlaying}`)
snd:Pause()
say("Sound paused", `{snd.Playing} {snd.IsPlaying}`)
snd:Resume()
say("Sound resumed", `{snd.Playing} {snd.IsPlaying}`)
-- How one goes on and ends, a running server says: no sound moves in a task (tests/cases/sound-ends.rivet).
snd:Play()
local sc = snd:Clone()
say("Sound clone", `{sc.Playing} {sc.SoundId}`)
snd:Destroy()
local rig = Instance.new("Model")
local hum = Instance.new("Humanoid")
hum.Parent = rig
say("Humanoid has an Animator", hum:FindFirstChildOfClass("Animator") ~= nil)
local animator = Instance.new("Animator")
animator.Parent = hum
rig.Parent = workspace
local anim = Instance.new("Animation")
anim.AnimationId = "rbxassetid://522635514"
local track = animator:LoadAnimation(anim)
for _, k in { "ClassName", "Name", "Parent", "IsPlaying", "Speed", "TimePosition", "WeightTarget" } do
	say("AnimationTrack." .. k, track[k])
end
say("AnimationTrack.Animation", track.Animation == anim)
track.Priority = Enum.AnimationPriority.Action4
say("AnimationTrack.Priority set", track.Priority)
track.Looped = true
say("AnimationTrack.Looped set", track.Looped)
local stopped = 0
track.Stopped:Connect(function()
	stopped += 1
end)
track:Play()
say("AnimationTrack played", track.IsPlaying)
track:Stop()
say("AnimationTrack stopped", `{track.IsPlaying} {stopped}`)
task.wait()
say("AnimationTrack.Stopped fired", stopped)
track:Stop()
task.wait()
say("AnimationTrack stopped again", stopped)
say("LoadAnimation twice", animator:LoadAnimation(anim) == track)
track:AdjustSpeed(2)
say("AdjustSpeed", track.Speed)
track:Play()
say("Play sets the speed", track.Speed)
rig:Destroy()

-- What a screen's Instances are before the game sets them
for _, c in { "Frame", "TextLabel", "TextButton", "TextBox", "ImageLabel", "ImageButton", "ScrollingFrame" } do
	local g = Instance.new(c)
	for _, k in { "Visible", "Position", "Size", "AnchorPoint", "BackgroundTransparency", "BackgroundColor3", "BorderSizePixel", "LayoutOrder", "ZIndex", "Rotation" } do
		say(c .. "." .. k, g[k])
	end
end
for _, c in { "TextLabel", "TextButton", "TextBox" } do
	local g = Instance.new(c)
	for _, k in { "Text", "TextColor3", "TextScaled", "TextSize", "TextTransparency", "TextStrokeTransparency", "TextWrapped", "RichText", "TextXAlignment", "TextYAlignment" } do
		say(c .. "." .. k, g[k])
	end
end
for _, c in { "ImageLabel", "ImageButton" } do
	local g = Instance.new(c)
	for _, k in { "Image", "ImageColor3", "ImageTransparency" } do
		say(c .. "." .. k, g[k])
	end
end
local sg = Instance.new("ScreenGui")
for _, k in { "Enabled", "ResetOnSpawn", "DisplayOrder", "IgnoreGuiInset" } do
	say("ScreenGui." .. k, sg[k])
end
say("UICorner.CornerRadius", Instance.new("UICorner").CornerRadius)
say("UIListLayout.Padding", Instance.new("UIListLayout").Padding)
say("UDim2 shown", UDim2.new(0.5, -230, 0, 12))
say("UDim shown", UDim.new(0, 8))
say("UDim2 shown, a 32-bit scale", UDim2.new(0.7, -12, 0.3, 0))
say("UDim shown, a 32-bit scale", UDim.new(0.1, 4))
say("UDim scale read", UDim.new(0.7, 0).Scale)

-- Raycast: the nearest part, its face, what's skipped.
local wallA = Instance.new("Part")
wallA.Name = "RayWall"
wallA.Anchored = true
wallA.Size = Vector3.new(1, 10, 10)
wallA.Position = Vector3.new(500, 5, 0)
wallA.Parent = workspace
local ghost = Instance.new("Part")
ghost.Name = "RayGhost"
ghost.Anchored = true
ghost.Size = Vector3.new(1, 10, 10)
ghost.Position = Vector3.new(495, 5, 0)
ghost.CanCollide = false
ghost.CanQuery = false
ghost.Parent = workspace
local ball = Instance.new("Part")
ball.Name = "RayBall"
ball.Shape = Enum.PartType.Ball
ball.Anchored = true
ball.Size = Vector3.new(4, 4, 4)
ball.Position = Vector3.new(490, 6.8, 1.8)
ball.Parent = workspace
local hit = workspace:Raycast(Vector3.new(480, 5, 0), Vector3.new(40, 0, 0))
say("Raycast hits", hit and `{hit.Instance.Name} {hit.Position} {hit.Normal} {hit.Distance}`)
say("Raycast misses the ball's corner", hit and hit.Instance ~= ball)
local params = RaycastParams.new()
say("RaycastParams.FilterType", params.FilterType)
params.ExcludeInstances = { wallA }
say("Raycast past what's left out", workspace:Raycast(Vector3.new(480, 5, 0), Vector3.new(40, 0, 0), params))
ghost.CanCollide = true
local solid = workspace:Raycast(Vector3.new(480, 5, 0), Vector3.new(40, 0, 0))
say("Raycast: CanQuery counts only where CanCollide is false", solid and solid.Instance.Name)
local inside = workspace:Raycast(Vector3.new(500, 5, 0), Vector3.new(40, 0, 0))
say("Raycast from inside a part", inside)
local round = workspace:Raycast(Vector3.new(480, 6.8, 1.8), Vector3.new(40, 0, 0))
say("Raycast meets a ball", round and `{round.Instance.Name} {round.Position}`)

-- Raycast at a cylinder: it lies along X, as thick as the smaller of its Y and Z.
local drum = Instance.new("Part")
drum.Name = "RayDrum"
drum.Shape = Enum.PartType.Cylinder
drum.Anchored = true
drum.Size = Vector3.new(10, 4, 6)
drum.Position = Vector3.new(700, 505, 0)
drum.Parent = workspace
local function drummed(o: Vector3, d: Vector3)
	local h = workspace:Raycast(drum.Position + o, d)
	if h == nil then
		return nil
	end
	local p, n = h.Position - drum.Position, h.Normal
	return string.format("%s at %.2f %.2f %.2f, out %.2f %.2f %.2f, %.2f away", h.Instance.Name, p.X + 0, p.Y + 0, p.Z + 0, n.X + 0, n.Y + 0, n.Z + 0, h.Distance)
end
say("Raycast at a cylinder, down", drummed(Vector3.new(0, 10, 0), Vector3.new(0, -20, 0)))
say("Raycast at a cylinder's wider side", drummed(Vector3.new(0, 0, 10), Vector3.new(0, 0, -20)))
say("Raycast at a cylinder's end", drummed(Vector3.new(20, 0, 0), Vector3.new(-40, 0, 0)))
say("Raycast past a cylinder's end, in its box's corner", drummed(Vector3.new(20, 1.5, 1.5), Vector3.new(-40, 0, 0)))
say("Raycast at an end, on its rim", drummed(Vector3.new(20, 2, 0), Vector3.new(-40, 0, 0)))
say("Raycast that only touches a cylinder's side", drummed(Vector3.new(0, 2, 10), Vector3.new(0, 0, -20)))
say("Raycast at a cylinder's rim from both sides", drummed(Vector3.new(7, 4, 0), Vector3.new(-4, -4, 0)))
say("Raycast from inside a cylinder", drummed(Vector3.zero, Vector3.new(0, 20, 0)))
say("Raycast that ends on a cylinder's side", drummed(Vector3.new(0, 10, 0), Vector3.new(0, -8, 0)))
drum.CFrame *= CFrame.Angles(0.4, -0.7, 1.1)
for k, from in { Vector3.new(12, 9, 4), Vector3.new(-8, 10, -11), Vector3.new(3, -14, 6), Vector3.new(-15, 2, 1), Vector3.new(2, 3, 13) } do
	say(`Raycast at a turned cylinder, {k}`, drummed(from, Vector3.new(0.7, 0.4, -0.5) - from * 1.5))
end

-- Raycast from inside a part, on its face, or ending on one
local cube = Instance.new("Part")
cube.Name = "RayCube"
cube.Anchored = true
cube.Size = Vector3.new(10, 10, 10)
cube.Position = Vector3.new(600, 205, 0)
cube.Parent = workspace
local below = Instance.new("Part")
below.Name = "RayBelow"
below.Anchored = true
below.Size = Vector3.new(80, 2, 80)
below.Position = Vector3.new(600, 190, 0)
below.Parent = workspace
local above = below:Clone()
above.Name = "RayAbove"
above.Position = Vector3.new(600, 230, 0)
above.Parent = workspace
local function cast(o: Vector3, d: Vector3)
	local h = workspace:Raycast(o, d)
	return h and `{h.Instance.Name} {h.Position} {h.Normal} {h.Distance}`
end
local function met(o: Vector3, d: Vector3)
	local h = workspace:Raycast(o, d)
	return h and h.Instance.Name
end
say("Raycast from inside a part, down", cast(Vector3.new(600, 205, 0), Vector3.new(0, -40, 0)))
say("Raycast from a part's top face, down", cast(Vector3.new(600, 210, 0), Vector3.new(0, -40, 0)))
say("Raycast from a part's bottom face, up", cast(Vector3.new(600, 200, 0), Vector3.new(0, 40, 0)))
say("Raycast from a part's side face, in", cast(Vector3.new(595, 205, 0), Vector3.new(40, 0, 0)))
say("Raycast from 1e-3 below a top face, down", cast(Vector3.new(600, 209.999, 0), Vector3.new(0, -40, 0)))
say("Raycast from 1e-3 above a top face, down", cast(Vector3.new(600, 210.001, 0), Vector3.new(0, -40, 0)))
say("Raycast along a part's side face", cast(Vector3.new(595, 212, 0), Vector3.new(0, -40, 0)))
say("Raycast that ends on a face", cast(Vector3.new(600, 220, 0), Vector3.new(0, -10, 0)))
say("Raycast that ends 1e-3 past a face", cast(Vector3.new(600, 220, 0), Vector3.new(0, -10.001, 0)))
local small = cube:Clone()
small.Name = "RaySmall"
small.Size = Vector3.new(4, 4, 4)
small.Parent = workspace
say("Raycast from inside two parts", cast(Vector3.new(600, 205, 0), Vector3.new(0, -40, 0)))
say("Raycast from inside one part at another", cast(Vector3.new(600, 209, 0), Vector3.new(0, -40, 0)))
small:Destroy()
cube.Size = Vector3.new(37.3, 7.7, 21.9)
cube.CFrame = CFrame.new(600, 205, 0) * CFrame.Angles(0, math.rad(30), 0)
local tops = 0
for x = -16, 16, 4 do
	for z = -10, 10, 4 do
		local top = (cube.CFrame * CFrame.new(x, cube.Size.Y / 2, z)).Position
		if met(top, Vector3.new(0, -40, 0)) == "RayCube" then
			tops += 1
		end
	end
end
say("Raycast from a turned part's top, as its CFrame finds it, meets it (of 54)", tops)
cube.Shape = Enum.PartType.Ball
cube.CFrame = CFrame.new(600, 205, 0)
cube.Size = Vector3.new(4, 4, 4)
say("Raycast from a ball's top, down", met(Vector3.new(600, 207, 0), Vector3.new(0, -40, 0)))
say("Raycast from inside a ball, down", met(Vector3.new(600, 205, 0), Vector3.new(0, -40, 0)))
say("Raycast from a ball's side, in", met(Vector3.new(598, 205, 0), Vector3.new(40, 0, 0)))
say("Raycast that ends on a ball", met(Vector3.new(600, 217, 0), Vector3.new(0, -10, 0)))
say("Raycast that ends 1e-3 past a ball", met(Vector3.new(600, 217, 0), Vector3.new(0, -10.001, 0)))
cube:Destroy()
below:Destroy()
above:Destroy()
wallA:Destroy()
ghost:Destroy()
ball:Destroy()

-- Spherecast and Blockcast: a ball and a box let along a line, and a box that
-- grows on the spot. A place is said where only one can be: at a corner or edge.
local slab = Instance.new("Part")
slab.Name = "CastSlab"
slab.Anchored = true
slab.Size = Vector3.new(40, 2, 40)
slab.CFrame = CFrame.new(700, 99, 0)
slab.Parent = workspace
local kerb = slab:Clone()
kerb.Name = "CastKerb"
kerb.Size = Vector3.new(40, 1, 6)
kerb.CFrame = CFrame.new(700, 100, -10)
kerb.Parent = workspace
local function near(v)
	return string.format("%.3f %.3f %.3f", v.X + 0, v.Y + 0, v.Z + 0):gsub("%-0%.000", "0.000")
end
local function told(h, place)
	return h and `{h.Instance.Name} {string.format("%.3f", h.Distance)} n {near(h.Normal)}{if place then " at " .. near(h.Position) else ""}`
end
local function sphere(x, y, z, r, d, place)
	return told(workspace:Spherecast(Vector3.new(x, y, z), r, d), place)
end
local DOWN = Vector3.new(0, -10, 0)
say("Spherecast down on a slab", sphere(700, 106, 5, 1.8, DOWN, true))
say("Spherecast down on an edge", sphere(700, 106, -6, 1.8, DOWN, true))
say("Spherecast level at an edge", sphere(700, 101.5, 5, 1.8, Vector3.new(0, 0, -20), true))
say("Spherecast that starts in it", sphere(700, 101, 5, 1.8, DOWN))
say("Spherecast that ends short", sphere(700, 106, 5, 1.8, Vector3.new(0, -4, 0)))
local HULL = Vector3.new(8, 3, 14)
local grow = RaycastParams.new()
say("RaycastParams.SizeGradient", grow.SizeGradient)
grow.SizeGradient = 9
local function box(frame, size, d, params, place)
	return told(workspace:Blockcast(frame, size, d, params), place)
end
local STILL = Vector3.new(0, -0.001, 0)
local function grown(frame, place)
	local h = workspace:Blockcast(frame, HULL * 0.1, STILL, grow)
	return h and `{h.Instance.Name} {string.format("%.4f", h.Distance / 0.001)} n {near(h.Normal)}{if place then " at " .. near(h.Position) else ""}`
end
say("Blockcast down on a slab", box(CFrame.new(700, 106, 5), Vector3.new(4, 2, 4), DOWN))
say("Blockcast ahead at a kerb", box(CFrame.new(700, 101.9, 5), HULL, Vector3.new(0, 0, -20)))
say("Blockcast that starts in it", box(CFrame.new(700, 101, 5), HULL, Vector3.new(0, 0, -20)))
say("Blockcast, turned, at its corner", box(CFrame.new(700, 101.4, 5) * CFrame.Angles(0, 0.3, 0), Vector3.new(4, 2, 6), Vector3.new(0, 0, -20)))
say("Blockcast that grows in free air", grown(CFrame.new(700, 104, 8)))
say("Blockcast that grows into a slab", grown(CFrame.new(700, 101.2, 10)))
say("Blockcast that grows into a slab, one corner down", grown(CFrame.new(700, 102.2, 10) * CFrame.Angles(0.2, 0, 0.3), true))
slab.CFrame = CFrame.new(700, 105, -20.5) * CFrame.Angles(math.rad(90), 0, 0)
say("Blockcast that grows into a wall", grown(CFrame.new(700, 104, -12.6)))
say("Blockcast that grows into a wall, turned", grown(CFrame.new(700, 104, -12) * CFrame.Angles(0, math.rad(20), 0.1), true))
slab:Destroy()
kerb:Destroy()

-- The server time moves within a frame: two reads with work between differ,
-- by under a millisecond, and no read goes back. Two reads with nothing between
-- them differ about one time in five, so the probe doesn't ask that.
local readA = workspace:GetServerTimeNow()
local work = 0
for i = 1, 100000 do
	work += i
end
local readB = workspace:GetServerTimeNow()
say("GetServerTimeNow moves within a frame", readB > readA)
local back = false
local last = workspace:GetServerTimeNow()
for _ = 1, 1000 do
	local t = workspace:GetServerTimeNow()
	back = back or t < last
	last = t
end
say("GetServerTimeNow never goes back", not back)
local c = workspace:GetServerTimeNow()
say("GetServerTimeNow moves under a millisecond", workspace:GetServerTimeNow() - c < 0.001)

-- A part's speed: an anchored part keeps the speed a game gives it, as a
-- conveyor's does, and moving it by code changes nothing of it.
local moving = Instance.new("Part")
say("Part.AssemblyLinearVelocity", moving.AssemblyLinearVelocity)
moving.AssemblyLinearVelocity = Vector3.new(3, 0, 4)
say("AssemblyLinearVelocity set out of the world", moving.AssemblyLinearVelocity)
moving.Anchored = true
moving.AssemblyLinearVelocity = Vector3.zero
moving.Parent = workspace
say("AssemblyLinearVelocity anchored", moving.AssemblyLinearVelocity)
moving.AssemblyLinearVelocity = Vector3.new(1200, 0, 0)
say("AssemblyLinearVelocity anchored, set", moving.AssemblyLinearVelocity)
moving.CFrame = CFrame.new(20, 500, 0)
say("AssemblyLinearVelocity after a move by code", moving.AssemblyLinearVelocity)
moving:Destroy()

-- Random:Shuffle: the list keeps its items, in place, and the rest of the table
-- stays; the same seed gives the same order; it draws once a place.
local deck = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, name = "deck" }
local dice = Random.new(7)
say("Shuffle gives back", select("#", dice:Shuffle(deck)))
local sorted = table.clone(deck)
sorted.name = nil
table.sort(sorted)
say("Shuffle keeps the items", table.concat(sorted, ","))
say("Shuffle keeps the rest of the table", deck.name)
local again = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 }
Random.new(7):Shuffle(again)
local same = true
for i = 1, 10 do
	same = same and again[i] == deck[i]
end
say("Shuffle from the same seed gives the same order", same)
local drawn = Random.new(5)
drawn:Shuffle({ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 })
local counted = Random.new(5)
for i = 10, 2, -1 do
	counted:NextInteger(1, i)
end
say("Shuffle of 10 draws as 9 NextIntegers", drawn:NextNumber() == counted:NextNumber())
local empty = {}
Random.new(1):Shuffle(empty)
say("Shuffle of an empty list", #empty)
say("Shuffle of a list with a hole", try(function()
	Random.new(1):Shuffle({ 1, nil, 3 })
end))

local function near(c)
	local parts = { c:GetComponents() }
	for i, n in parts do
		parts[i] = string.format("%.4f", n + 0.00000001)
	end
	return table.concat(parts, ", ")
end
local lerp_from = CFrame.new(1, 2, 3) * CFrame.Angles(0.3, 1.1, -0.4)
local lerp_to = CFrame.new(-4, 8, 0) * CFrame.Angles(-1.2, 2.9, 0.7)
for _, t in { 0, 0.25, 0.5, 1, 1.5 } do
	say(`CFrame:Lerp at {t}`, near(lerp_from:Lerp(lerp_to, t)))
end
say("CFrame:Lerp of a turn past half", near(CFrame.Angles(0, 3, 0):Lerp(CFrame.Angles(0, -3, 0), 0.25)))
say("CFrame:Lerp with no turn", near(lerp_from:Lerp(lerp_from + Vector3.new(0, 4, 0), 0.25)))

local starter = game:GetService("StarterPlayer")
for _, name in { "StarterPlayerScripts", "StarterCharacterScripts" } do
	local folder = starter:FindFirstChild(name)
	say(name .. ":Destroy()", try(function()
		folder:Destroy()
	end))
	say(name .. ".Parent set to nil", try(function()
		folder.Parent = nil
	end))
	say(name .. " still there", starter:FindFirstChild(name) == folder)
end

-- Which of an event's handlers runs first.
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local function handlers(name, signal, fire)
	local ran, held = {}, {}
	for i = 1, 3 do
		held[i] = signal:Connect(function()
			table.insert(ran, tostring(i))
		end)
	end
	fire()
	table.insert(ran, "then")
	task.wait()
	for _, c in held do
		c:Disconnect()
	end
	say("handlers of " .. name, table.concat(ran, " "))
end
local heard = Instance.new("Folder")
local worth = Instance.new("IntValue")
handlers("a property's changed signal", heard:GetPropertyChangedSignal("Name"), function()
	heard.Name = "a"
end)
handlers("Changed", heard.Changed, function()
	heard.Name = "b"
end)
handlers("an attribute's changed signal", heard:GetAttributeChangedSignal("Hp"), function()
	heard:SetAttribute("Hp", 1)
end)
handlers("AttributeChanged", heard.AttributeChanged, function()
	heard:SetAttribute("Hp", 2)
end)
handlers("ChildAdded", heard.ChildAdded, function()
	Instance.new("Folder").Parent = heard
end)
handlers("ChildRemoved", heard.ChildRemoved, function()
	heard:ClearAllChildren()
end)
handlers("AncestryChanged", heard.AncestryChanged, function()
	heard.Parent = workspace
end)
handlers("GetInstanceAddedSignal", CollectionService:GetInstanceAddedSignal("Probed"), function()
	heard:AddTag("Probed")
end)
handlers("IntValue.Changed", worth.Changed, function()
	worth.Value = 3
end)
handlers("Destroying", heard.Destroying, function()
	heard:Destroy()
end)
handlers("Heartbeat, a frame", RunService.Heartbeat, function() end)

local ran = {}
local function run(name)
	return function()
		table.insert(ran, name)
	end
end
worth.Changed:Connect(run("the first"))
task.spawn(function()
	worth.Changed:Wait()
	table.insert(ran, "a wait")
end)
worth.Changed:Once(run("a Once"))
worth.Changed:Connect(run("the last"))
worth.Value = 4
worth.Value = 5
task.wait()
say("handlers of two changes, one waiting, one Once", table.concat(ran, ", "))

ran = {}
local first, second, third
first = RunService.Heartbeat:Connect(function()
	table.insert(ran, "1")
end)
second = RunService.Heartbeat:Connect(function()
	table.insert(ran, "2 cuts 1")
	first:Disconnect()
	third = third or RunService.Heartbeat:Connect(run("3"))
end)
task.wait()
table.insert(ran, "the next frame")
task.wait()
second:Disconnect()
third:Disconnect()
say("handlers cut and added as a frame runs", table.concat(ran, ", "))

ran = {}
local beat = RunService.Heartbeat:Connect(run("Heartbeat"))
for i = 1, 3 do
	task.delay(0, run("delay " .. i))
	task.defer(run("defer " .. i))
end
task.wait()
beat:Disconnect()
task.wait()
say("a frame's own order", table.concat(ran, ", "))

print(table.concat(out, "\n"))
