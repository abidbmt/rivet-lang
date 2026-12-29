-- What Roblox works out itself: where a part is said five ways, how a model without a first part lies, what one property does to another, asked of Rivet's stand-in server and of a real one: `python3 tests/standin/check.py` asks both.
-- Roblox's answers of 0.751 are beside this file. Of these the stand-in may also say that it doesn't know (README.md).
-- An answer on a line of its own, with no line breaks in it and no addresses.
local put = print
local function print(k: string, ...)
	local t = table.pack(...)
	for i = 1, t.n do
		t[i] = string.gsub(string.gsub(tostring(t[i]), "\n", " / "), "0x%x+", "0x")
	end
	put(if t.n == 0 then k else `{if string.sub(k, -1) == "=" then k else k .. " ="} {table.concat(t, " ")}`)
end
do
local out = {}
local function show(v)
	if type(v) == "number" then return string.format("%.9g", v) elseif typeof(v) == "Instance" then return v.Name
	elseif typeof(v) == "Vector3" then local t = { v.X, v.Y, v.Z }; for i, n in t do t[i] = string.format("%.3g", if math.abs(n) < 1e-5 then 0 else n) :: any end; return table.concat(t, ", ")
	elseif typeof(v) == "Color3" then return string.format("%.6g, %.6g, %.6g", v.R, v.G, v.B)
	elseif typeof(v) == "CFrame" then local t = { v:GetComponents() }; for i, n in t do t[i] = string.format("%.3g", if math.abs(n) < 1e-5 then 0 else n) end; return table.concat(t, ",") end
	return tostring(v)
end
local function ask(k, f)
	local r = table.pack(pcall(f)); local t = {}
	for i = 2, r.n do t[i - 1] = show(r[i]) end
	table.insert(out, `{k} = {if r[1] then "" else "stops: "}{table.concat(t, " | ")}`)
end
local turned = { CFrame.Angles(0.3, 0.7, -1.1), CFrame.Angles(0, 2, 0), CFrame.Angles(3, 0, 0), CFrame.Angles(0, math.pi / 2, 0), CFrame.Angles(math.pi / 2, 0, 0), CFrame.Angles(1, 1, 1), CFrame.Angles(-2, 0.5, 3) }
for k, c in turned do
	ask(`turned {k}`, function() local p = Instance.new("Part"); p.CFrame = c; return p.Rotation, p.Orientation end)
	ask(`turned back {k}`, function() local p = Instance.new("Part"); p.Position = Vector3.new(1, 2, 3); p.Rotation = Vector3.new(k * 17, 40 - k * 20, k * 31 - 90); return p.CFrame, p.Rotation, p.Orientation end)
	ask(`attachment turned {k}`, function() local p = Instance.new("Part"); p.CFrame = CFrame.new(5, 6, 7) * turned[8 - k]; local a = Instance.new("Attachment"); a.CFrame = CFrame.new(1, 2, 3) * c; a.Parent = p; return a.Orientation, a.Axis, a.SecondaryAxis, a.WorldOrientation, a.WorldAxis, a.WorldSecondaryAxis, a.WorldCFrame, a.Position, a.WorldPosition end)
	ask(`attachment set Orientation {k}`, function() local a = Instance.new("Attachment"); a.Position = Vector3.new(1, 2, 3); a.Orientation = Vector3.new(k * 17, 40 - k * 20, k * 31 - 90); return a.CFrame, a.Orientation end)
	ask(`attachment set Axis {k}`, function() local a = Instance.new("Attachment"); a.CFrame = CFrame.new(1, 2, 3) * turned[8 - k]; a.Axis = c * Vector3.new(1, 2, 0.5); return a.CFrame, a.Axis, a.SecondaryAxis end)
	ask(`attachment set SecondaryAxis {k}`, function() local a = Instance.new("Attachment"); a.CFrame = CFrame.new(1, 2, 3) * turned[8 - k]; a.SecondaryAxis = c * Vector3.new(1, 2, 0.5); return a.CFrame, a.Axis, a.SecondaryAxis end)
	ask(`attachment set World {k}`, function() local p = Instance.new("Part"); p.CFrame = CFrame.new(5, 6, 7) * turned[8 - k]; local a = Instance.new("Attachment"); a.Parent = p; a.WorldOrientation = Vector3.new(10, 20, 30); local one = a.CFrame; a.WorldCFrame = CFrame.new(1, 1, 1) * c; return one, a.CFrame, a.WorldCFrame end)
end
-- Mass
local shapes = {}
for _, s in Enum.PartType:GetEnumItems() do ask(`mass of {s.Name}`, function() local p = Instance.new("Part"); p.Shape = s; p.Size = Vector3.new(4, 3, 2); return p.Mass, p:GetMass(), p.AssemblyMass, p.Size end) end
for _, c in { "WedgePart", "CornerWedgePart", "TrussPart", "SpawnLocation", "Seat", "VehicleSeat", "MeshPart" } do ask(`mass of a {c}`, function() local p = Instance.new(c); p.Size = Vector3.new(4, 3, 2); return p.Mass, p.AssemblyMass end) end
local d = {}
for _, m in Enum.Material:GetEnumItems() do local ok, x = pcall(function() local p = Instance.new("Part"); p.Material = m; return p.CurrentPhysicalProperties.Density end); table.insert(d, `{m.Name}={if ok then string.format("%.17g", x) else "none"}`) end
table.insert(out, `densities = {table.concat(d, " ")}`)
ask("mass of ones own", function() local p = Instance.new("Part"); p.CustomPhysicalProperties = PhysicalProperties.new(3, 0.3, 0.5); return p.Mass, p.CurrentPhysicalProperties.Density end)
ask("mass massless", function() local p = Instance.new("Part"); p.Massless = true; local alone = p.AssemblyMass; p.Parent = workspace; return p.Mass, alone, p.AssemblyMass end)
ask("mass in the world", function() local p = Instance.new("Part"); p.Parent = workspace; local loose = p.AssemblyMass; p.Anchored = true; return loose, p.AssemblyMass, p.Mass end)
ask("mass in the store, anchored", function() local p = Instance.new("Part"); p.Anchored = true; p.Parent = game:GetService("ServerStorage"); return p.AssemblyMass, p:GetMass() end)
ask("mass welded", function() local p, q = Instance.new("Part"), Instance.new("Part"); p.Parent = workspace; q.Parent = workspace; q.CFrame = CFrame.new(10, 0, 0); local w = Instance.new("WeldConstraint"); w.Part0 = p; w.Part1 = q; w.Parent = p; return p.AssemblyMass, q.AssemblyMass, p.Mass end)
ask("mass of a union", function() local p = Instance.new("PartOperation" :: any); return p.Mass end)
-- Colours of a body, words, corners
ask("body colours", function() local b = Instance.new("BodyColors"); b.HeadColor3 = Color3.new(1, 0, 0); b.TorsoColor = BrickColor.new("Bright blue"); return b.HeadColor, b.TorsoColor3, b.LeftArmColor, b.LeftArmColor3 end)
ask("wrapped", function() local t = Instance.new("TextLabel"); local r = { t.TextWrapped }; t.TextScaled = true; table.insert(r, t.TextWrapped); t.TextWrapped = false; table.insert(r, t.TextWrapped); table.insert(r, t.TextScaled); t.TextScaled = true; t.TextScaled = false; table.insert(r, t.TextWrapped); t.TextWrapped = true; t.TextScaled = false; table.insert(r, t.TextWrapped); for i, v in r do r[i] = tostring(v) :: any end; return table.concat(r :: any, " ") end)
ask("corners", function() local c = Instance.new("UICorner") :: any; local r = { c.CornerRadius, c.TopLeftRadius }; c.TopLeftRadius = UDim.new(0, 3); table.insert(r, c.CornerRadius); table.insert(r, c.TopRightRadius); c.TopRightRadius = UDim.new(0, 5); table.insert(r, c.CornerRadius); c.CornerRadius = UDim.new(0, 2); table.insert(r, c.TopLeftRadius); table.insert(r, c.BottomRightRadius); for i, v in r do r[i] = tostring(v) end; return table.concat(r, " / ") end)
ask("scripts", function() local s = Instance.new("Script"); local r = { s.Enabled, s.Disabled }; s.Enabled = false; table.insert(r, s.Disabled); s.Disabled = false; table.insert(r, s.Enabled); for i, v in r do r[i] = tostring(v) :: any end; return table.concat(r :: any, " ") end)
ask("insets", function() local s = Instance.new("ScreenGui"); local r = {}; local function now() table.insert(r, `{s.IgnoreGuiInset} {s.ScreenInsets.Name}`) end; now(); s.IgnoreGuiInset = true; now(); s.IgnoreGuiInset = false; now(); for _, i in Enum.ScreenInsets:GetEnumItems() do s.ScreenInsets = i; now() end; s.IgnoreGuiInset = true; now(); return table.concat(r, " / ") end)
for _, f in { 1, 30, 65.5, 70, 70.00001, 90, 119.9, 120, 12.3 } do ask(`field of view {f}`, function() local c = Instance.new("Camera"); c.FieldOfView = f; return string.format("%.17g", c.FieldOfView), c.MaxAxisFieldOfView end) end
ask("pivot of a model", function() local m = Instance.new("Model"); local p = Instance.new("Part"); p.CFrame = CFrame.new(1, 2, 3) * CFrame.Angles(0, 1, 0); p.Parent = m; local one = m.WorldPivot; local two = m:GetPivot(); m.WorldPivot = CFrame.new(5, 5, 5); p.Position = Vector3.new(9, 9, 9); return one, two, m.WorldPivot, m:GetPivot() end)
ask("pivot of a model with a first", function() local m = Instance.new("Model"); local p = Instance.new("Part"); p.CFrame = CFrame.new(1, 2, 3) * CFrame.Angles(0, 1, 0); p.Parent = m; m.PrimaryPart = p; p.PivotOffset = CFrame.new(0, 1, 0); return m.WorldPivot, m:GetPivot() end)
-- What is told, in its order
local function heard(class, set, props, inside)
	return function()
		local i = Instance.new(class) :: any
		if inside then i.Anchored = true; i.Parent = workspace end
		task.wait(0.1)
		local t = {}
		i.Changed:Connect(function(n) table.insert(t, show(n)) end)
		for _, p in string.split(props, " ") do i:GetPropertyChangedSignal(p):Connect(function() table.insert(t, `<{p}>`) end) end
		set(i)
		task.wait(0.1)
		return table.concat(t, " ")
	end
end
local W = "CFrame Position Orientation Rotation AssemblyCenterOfMass ExtentsCFrame"
ask("order CFrame", heard("Part", function(p) p.CFrame = CFrame.new(1, 2, 3) * CFrame.Angles(0, 1, 0) end, W, true))
ask("order CFrame moved only", heard("Part", function(p) p.CFrame = CFrame.new(1, 2, 3) end, W, true))
ask("order Position", heard("Part", function(p) p.Position = Vector3.new(1, 2, 3) end, W, true))
ask("order Orientation", heard("Part", function(p) p.Orientation = Vector3.new(1, 2, 3) end, W, true))
ask("order Rotation", heard("Part", function(p) p.Rotation = Vector3.new(1, 2, 3) end, W, true))
ask("order CFrame outside", heard("Part", function(p) p.CFrame = CFrame.new(1, 2, 3) end, W))
ask("order PivotTo", heard("Part", function(p) p:PivotTo(CFrame.new(1, 2, 3)) end, W, true))
ask("order Size", heard("Part", function(p) p.Size = Vector3.new(1, 2, 3) end, "Size Mass AssemblyMass ExtentsSize", true))
ask("order Size outside", heard("Part", function(p) p.Size = Vector3.new(1, 2, 3) end, "Size Mass AssemblyMass ExtentsSize"))
ask("order Shape", heard("Part", function(p) p.Shape = Enum.PartType.Ball end, "Size Shape Mass AssemblyMass ExtentsSize", true))
ask("order Material", heard("Part", function(p) p.Material = Enum.Material.Wood end, "Material Mass AssemblyMass CurrentPhysicalProperties", true))
ask("order Color", heard("Part", function(p) p.Color = Color3.new(1, 0, 0) end, "Color BrickColor"))
ask("order BrickColor", heard("Part", function(p) p.BrickColor = BrickColor.new("Really red") end, "Color BrickColor"))
ask("order Anchored", heard("Part", function(p) p.Anchored = false end, "Anchored AssemblyMass AssemblyCenterOfMass", true))
ask("order Anchored outside", heard("Part", function(p) p.Anchored = true end, "Anchored AssemblyMass AssemblyCenterOfMass"))
ask("order Velocity", heard("Part", function(p) p.AssemblyLinearVelocity = Vector3.new(0, 1, 0) end, "AssemblyLinearVelocity Velocity", true))
ask("order SoundId", heard("Sound", function(p) p.SoundId = "rbxassetid://1" end, "SoundId AudioContent"))
ask("order Playing", heard("Sound", function(p) p.Playing = true end, "Playing IsPlaying IsPaused"))
ask("order Image", heard("ImageLabel", function(p) p.Image = "rbxassetid://1" end, "Image ImageContent"))
ask("order ImageContent", heard("ImageLabel", function(p) p.ImageContent = Content.fromUri("rbxassetid://1") end, "Image ImageContent"))
ask("order TextScaled", heard("TextLabel", function(p) p.TextScaled = true end, "TextScaled TextWrapped TextFits"))
ask("order TextScaled wrapped", heard("TextLabel", function(p) p.TextWrapped = true; task.wait(0.1); p.TextScaled = true; task.wait(0.1); p.TextWrapped = false end, "TextScaled TextWrapped"))
ask("order Font", heard("TextLabel", function(p) p.Font = Enum.Font.Arial end, "Font FontFace"))
ask("order FontFace", heard("TextLabel", function(p) p.FontFace = Font.new("rbxasset://fonts/families/Arial.json") end, "Font FontFace"))
ask("order Text", heard("TextLabel", function(p) p.Text = "a" end, "Text ContentText TextBounds"))
ask("order inset", heard("ScreenGui", function(p) p.IgnoreGuiInset = true end, "IgnoreGuiInset ScreenInsets"))
ask("order ScreenInsets", heard("ScreenGui", function(p) p.ScreenInsets = Enum.ScreenInsets.None end, "IgnoreGuiInset ScreenInsets"))
local AT = "CFrame Position Orientation Axis SecondaryAxis WorldCFrame WorldPosition WorldOrientation WorldAxis WorldSecondaryAxis"
ask("order attachment CFrame", heard("Attachment", function(p) p.CFrame = CFrame.new(1, 2, 3) * CFrame.Angles(0, 1, 0) end, AT))
ask("order attachment CFrame all", heard("Attachment", function(p) p.CFrame = CFrame.new(1, 2, 3) * CFrame.Angles(1, 1, 1) end, AT))
ask("order attachment Position", heard("Attachment", function(p) p.Position = Vector3.new(1, 2, 3) end, AT))
ask("order attachment WorldPosition", heard("Attachment", function(p) p.WorldPosition = Vector3.new(1, 2, 3) end, AT))
ask("order corner", heard("UICorner", function(p) p.CornerRadius = UDim.new(0, 1) end, "CornerRadius TopLeftRadius TopRightRadius BottomLeftRadius BottomRightRadius"))
ask("order Enabled", heard("Script", function(p) p.Enabled = false end, "Enabled Disabled"))
ask("order Health", heard("Humanoid", function(p) p.MaxHealth = 5 end, "Health MaxHealth"))
ask("order FieldOfView", heard("Camera", function(p) p.FieldOfView = 5 end, "FieldOfView MaxAxisFieldOfView DiagonalFieldOfView"))
ask("order camera CFrame", heard("Camera", function(p) p.CFrame = CFrame.new(1, 2, 3) end, "CFrame Focus"))
ask("order Value", heard("DoubleConstrainedValue", function(p) p.Value = 0.5 end, "Value ConstrainedValue"))
ask("order Texture", heard("Decal", function(p) p.Texture = "rbxassetid://1" end, "Texture TextureContent ColorMap ColorMapContent"))
ask("order MeshId", heard("SpecialMesh", function(p) p.MeshId = "rbxassetid://1" end, "MeshId MeshContent MeshType"))
ask("order pivot", heard("Model", function(p) p.WorldPivot = CFrame.new(1, 2, 3) end, "WorldPivot PrimaryPart"))
print(table.concat(out, "\n"))
end
do
local out = {}
local function show(v)
	if type(v) == "number" then return string.format("%.9g", v) elseif typeof(v) == "Instance" then return v.Name
	elseif typeof(v) == "Vector3" then return string.format("%.5g, %.5g, %.5g", v.X, v.Y, v.Z)
	elseif typeof(v) == "CFrame" then local t = { v:GetComponents() }; for i, n in t do t[i] = string.format("%.4g", if math.abs(n) < 1e-5 then 0 else n) end; return table.concat(t, ",") end
	return tostring(v)
end
local function ask(k, f)
	local r = table.pack(pcall(f)); local t = {}
	for i = 2, r.n do t[i - 1] = show(r[i]) end
	table.insert(out, `{k} = {if r[1] then "" else "stops: "}{table.concat(t, " | ")}`)
end
local T = CFrame.Angles(0.3, 1, 0.2)
local function model(...)
	local m = Instance.new("Model")
	for i, at in { ... } do local p = Instance.new("Part"); p.Name = `p{i}`; p.Anchored = true; p.Size = Vector3.new(4, 2, i * 2); p.CFrame = at; p.Parent = m end
	return m :: any
end
local function box(m) local c, s = m:GetBoundingBox(); return m:GetPivot(), m.WorldPivot, c, s, m:GetExtentsSize() end
ask("one turned", function() return box(model(CFrame.new(1, 2, 3) * T)) end)
ask("two turned alike", function() return box(model(CFrame.new(1, 2, 3) * T, CFrame.new(11, 2, 3) * T)) end)
ask("two, the first turned", function() return box(model(CFrame.new(1, 2, 3) * T, CFrame.new(11, 2, 3))) end)
ask("two, the second turned", function() return box(model(CFrame.new(1, 2, 3), CFrame.new(11, 2, 3) * T)) end)
ask("two, first part turned", function() local m = model(CFrame.new(1, 2, 3), CFrame.new(11, 2, 3) * T); m.PrimaryPart = m.p2; return box(m) end)
ask("two, first part with a pivot of its own", function() local m = model(CFrame.new(1, 2, 3), CFrame.new(11, 2, 3) * T); m.PrimaryPart = m.p2; m.p2.PivotOffset = CFrame.new(1, 1, 1); return box(m) end)
ask("one turned, put elsewhere", function() local m = model(CFrame.new(1, 2, 3) * T); m:PivotTo(CFrame.new(5, 5, 5)); return m.p1.CFrame, m:GetPivot() end)
ask("two turned, put elsewhere", function() local m = model(CFrame.new(1, 2, 3) * T, CFrame.new(11, 2, 3)); m:PivotTo(CFrame.new(5, 5, 5)); return m.p1.CFrame, m.p2.CFrame, m:GetPivot() end)
ask("one turned, twice as large", function() local m = model(CFrame.new(1, 2, 3) * T); m:ScaleTo(2); return m.p1.CFrame, m.p1.Size, m:GetPivot() end)
ask("one in a folder, turned", function() local m = model(CFrame.new(1, 2, 3) * T); local f = Instance.new("Folder"); f.Parent = m; m.p1.Parent = f; return m:GetPivot() end)
ask("a model in a model, turned", function() local m = model(CFrame.new(1, 2, 3) * T); local o = Instance.new("Model") :: any; m.Parent = o; return o:GetPivot() end)
ask("one turned, then one more", function() local m = model(CFrame.new(1, 2, 3) * T); local a = m:GetPivot(); local p = Instance.new("Part"); p.CFrame = CFrame.new(20, 0, 0); p.Parent = m; return a, m:GetPivot() end)
ask("one turned, then it moves", function() local m = model(CFrame.new(1, 2, 3) * T); local a = m:GetPivot(); m.p1.Position = Vector3.new(9, 9, 9); return a, m:GetPivot() end)
ask("a ball and a cylinder", function() local m = model(CFrame.new(1, 2, 3) * T, CFrame.new(11, 2, 3)); m.p1.Shape = Enum.PartType.Ball; m.p2.Shape = Enum.PartType.Cylinder; return box(m) end)
ask("nothing in it", function() return box(model()) end)
ask("a model of a place", function() local m = model(CFrame.new(1, 2, 3) * T); m.WorldPivot = CFrame.new(1, 1, 1); m.PrimaryPart = m.p1; local a = m:GetPivot(); m.PrimaryPart = nil; return a, m:GetPivot(), m.WorldPivot end)
-- Services
for _, s in { "Players", "Lighting", "ReplicatedFirst", "ReplicatedStorage", "ServerScriptService", "ServerStorage", "StarterGui", "StarterPack", "StarterPlayer", "Teams", "SoundService", "CollectionService", "RunService", "TweenService", "Debris", "HttpService", "TextChatService", "MarketplaceService" } do
	ask(`service {s}`, function()
		local i = game:GetService(s :: any) :: any
		local _, a = pcall(function() i.Parent = nil end); local _, b = pcall(function() i.Parent = workspace end); local _, c = pcall(function() i:Destroy() end); local _, d = pcall(function() return i:Clone() end); local _, e = pcall(function() i.Name = "x" end)
		local n = i.Name; pcall(function() i.Name = s end)
		return a, b, c, d, e, n
	end)
end
ask("the game", function() local _, a = pcall(function() (game :: any).Parent = workspace end); local _, b = pcall(function() game:Destroy() end); local _, c = pcall(function() return game:Clone() end); return a, b, c, game.Name, game.Parent end)
ask("the players' scripts", function() local i = game:GetService("StarterPlayer").StarterPlayerScripts :: any; local _, a = pcall(function() i.Parent = workspace end); local _, b = pcall(function() i:Destroy() end); local _, c = pcall(function() i.Name = "x" end); local n = i.Name; pcall(function() i.Name = "StarterPlayerScripts" end); return a, b, c, n end)
ask("the players' scripts cleared", function() local _, a = pcall(function() game:GetService("StarterPlayer"):ClearAllChildren() end); return a end)
-- A sound, a track of numbers, names
ask("copies", function() local a = Instance.new("Part"); a.Archivable = false; local b = Instance.new("Model"); a.Parent = b; return a:Clone(), #b:Clone():GetChildren() end)
ask("speed outside", function() local p = Instance.new("Part"); p.AssemblyLinearVelocity = Vector3.new(1, 2, 3); local a = p.AssemblyLinearVelocity; p.Anchored = true; p.AssemblyLinearVelocity = Vector3.new(1, 2, 3); local b = p.AssemblyLinearVelocity; p.Parent = workspace; local c = p.AssemblyLinearVelocity; p.AssemblyLinearVelocity = Vector3.new(1, 2, 3); return a, b, c, p.AssemblyLinearVelocity, p.AssemblyAngularVelocity end)
ask("centres", function() local t = {}; for _, s in { "Block", "Ball", "Cylinder", "Wedge", "CornerWedge" } do local p = Instance.new("Part"); p.Shape = (Enum.PartType :: any)[s]; p.Size = Vector3.new(4, 3, 2); p.CFrame = CFrame.new(1, 2, 3) * T; table.insert(t, show(p.CenterOfMass)); table.insert(t, show(p.AssemblyCenterOfMass)); p.Anchored = true; p.Parent = workspace; table.insert(t, show(p.AssemblyCenterOfMass)) end; return table.concat(t, " / ") end)
ask("a truss", function() local p = Instance.new("TrussPart"); p.Size = Vector3.new(4, 3, 2); local a = p.Size; p.Size = Vector3.new(1, 9, 1); local b = p.Size; p.Size = Vector3.new(9, 1, 1); return a, b, p.Size end)
ask("a ball's size", function() local p = Instance.new("Part"); p.Shape = Enum.PartType.Ball; p.Size = Vector3.new(4, 3, 2); local a = p.Size; p.Size = Vector3.new(1, 1, 5); return a, p.Size, p.ExtentsSize end)
ask("surfaces", function() local p = Instance.new("Part") :: any; return p.TopSurface, p.BottomSurface, p.FrontSurface end)
ask("joints", function() local a, b = Instance.new("Part"), Instance.new("Part"); local w = Instance.new("Weld"); w.Part0 = a; w.Part1 = b; w.Parent = a; b.CFrame = CFrame.new(5, 5, 5); return a.Position, b.Position, #a:GetJoints(), #a:GetConnectedParts() end)
ask("joints in the world", function() local a, b = Instance.new("Part"), Instance.new("Part"); a.Anchored = true; a.Parent = workspace; b.Parent = workspace; local w = Instance.new("Weld"); w.Part0 = a; w.Part1 = b; w.C0 = CFrame.new(0, 3, 0); w.Parent = a; local x = b.Position; b.CFrame = CFrame.new(5, 5, 5); return x, a.Position, b.Position, #a:GetJoints(), #a:GetConnectedParts(true), b.AssemblyRootPart == a end)
ask("joints in the world, the first moves", function() local a, b = Instance.new("Part"), Instance.new("Part"); a.Anchored = true; a.Parent = workspace; b.Parent = workspace; b.CFrame = CFrame.new(0, 5, 0); local w = Instance.new("WeldConstraint"); w.Part0 = a; w.Part1 = b; w.Parent = a; a.CFrame = CFrame.new(10, 0, 0); local x = b.Position; a.Position = Vector3.new(20, 0, 0); return x, a.Position, b.Position, b.AssemblyMass end)
print(table.concat(out, "\n"))
end
do
local out = {}
local function say(k, c) local t = { c:GetComponents() }; for i, n in t do t[i] = string.format("%.4g", if math.abs(n) < 1e-5 then 0 else n) end; table.insert(out, `{k} = {table.concat(t, ",")}`) end
local A, B, C = CFrame.Angles(0.3, 1, 0.2), CFrame.Angles(0, 0.5, 0), CFrame.Angles(0, math.pi / 2, 0)
local I = CFrame.identity
local NAMES = { [A] = "A", [B] = "B", [C] = "C", [I] = "I" }
local function which(c) local r = c.Rotation; for k, n in NAMES do if r:FuzzyEq(k, 1e-4) then return n end end; return tostring(r) end
local function model(list, f)
	local m = Instance.new("Model")
	for i, row in list do local p = Instance.new("Part"); p.Name = `p{i}`; p.Anchored = true; p.Size = row[2] or Vector3.new(4, 2, 2); p.CFrame = CFrame.new(i * 10, 0, 0) * row[1]; if f then f(p, i) end; p.Parent = m end
	return m :: any
end
local function ask(k, list, f) table.insert(out, `{k} = {which(model(list, f):GetPivot())}`) end
local big = Vector3.new(9, 9, 9)
ask("A B", { { A }, { B } }); ask("B A", { { B }, { A } }); ask("A B, B big", { { A }, { B, big } }); ask("A big, B", { { A, big }, { B } }); ask("I A B", { { I }, { A }, { B } }); ask("I B A", { { I }, { B }, { A } }); ask("A I B", { { A }, { I }, { B } })
ask("I I A", { { I }, { I }, { A } }); ask("A I I", { { A }, { I }, { I } }); ask("I A I", { { I }, { A }, { I } }); ask("A A B", { { A }, { A }, { B } }); ask("A B B", { { A }, { B }, { B } }); ask("B A A", { { B }, { A }, { A } }); ask("A B A", { { A }, { B }, { A } })
ask("I C", { { I }, { C } }); ask("C I", { { C }, { I } }); ask("C A", { { C }, { A } }); ask("A C", { { A }, { C } }); ask("C B A", { { C }, { B }, { A } }); ask("A B C", { { A }, { B }, { C } }); ask("A C B", { { A }, { C }, { B } }); ask("B C A", { { B }, { C }, { A } })
ask("five I one A last", { { I }, { I }, { I }, { I }, { I }, { A } }); ask("A then five I", { { A }, { I }, { I }, { I }, { I }, { I } })
ask("I big, A", { { I, big }, { A } }); ask("A, I big", { { A }, { I, big } })
ask("I heavy, A", { { I }, { A } }, function(p, i) if i == 1 then p.Material = Enum.Material.Metal end end)
ask("I loose, A anchored", { { I }, { A } }, function(p, i) p.Anchored = i == 2 end); ask("A loose, I anchored", { { A }, { I } }, function(p, i) p.Anchored = i == 2 end)
ask("both loose A B", { { A }, { B } }, function(p) p.Anchored = false end); ask("both loose B A", { { B }, { A } }, function(p) p.Anchored = false end)
ask("made first B, parented last", { { A }, { B } }, function() end)
local function put(k, f) table.insert(out, `{k} = {which(f())}`) end
put("A, then B put first", function() local m = Instance.new("Model"); local a, b = Instance.new("Part"), Instance.new("Part"); a.CFrame = A; b.CFrame = B; b.Parent = m; a.Parent = m; return m:GetPivot() end)
put("made A B, put B A, moved apart", function() local m = Instance.new("Model"); local a, b = Instance.new("Part"), Instance.new("Part"); a.CFrame = CFrame.new(50, 0, 0) * A; b.CFrame = B; b.Parent = m; a.Parent = m; return m:GetPivot() end)
put("B nearer the start", function() local m = Instance.new("Model"); local a, b = Instance.new("Part"), Instance.new("Part"); a.CFrame = CFrame.new(50, 0, 0) * A; b.CFrame = CFrame.new(1, 0, 0) * B; a.Parent = m; b.Parent = m; return m:GetPivot() end)
put("in a folder A, then B", function() local m = Instance.new("Model"); local f = Instance.new("Folder"); local a, b = Instance.new("Part"), Instance.new("Part"); a.CFrame = A; b.CFrame = B; f.Parent = m; a.Parent = f; b.Parent = m; return m:GetPivot() end)
put("B, in a folder A", function() local m = Instance.new("Model"); local f = Instance.new("Folder"); local a, b = Instance.new("Part"), Instance.new("Part"); a.CFrame = A; b.CFrame = B; b.Parent = m; f.Parent = m; a.Parent = f; return m:GetPivot() end)
put("in the world A B", function() local m = model({ { A }, { B } }); m.Parent = workspace; return m:GetPivot() end)
put("in the world B A", function() local m = model({ { B }, { A } }); m.Parent = workspace; return m:GetPivot() end)
put("in the world I A", function() local m = model({ { I }, { A } }); m.Parent = workspace; return m:GetPivot() end)
put("in the world A I", function() local m = model({ { A }, { I } }); m.Parent = workspace; return m:GetPivot() end)
put("A B, A goes", function() local m = model({ { A }, { B } }); m.p1.Parent = nil; return m:GetPivot() end)
put("A B, asked, then B turned to C", function() local m = model({ { A }, { B } }); m:GetPivot(); m.p1.CFrame = C; return m:GetPivot() end)
put("the first of the model is a model with a first part", function() local m = model({ { A }, { B } }); m.PrimaryPart = m.p2; local o = Instance.new("Model"); m.Parent = o; return o:GetPivot() end)
put("two models A, B", function() local o = Instance.new("Model"); local a, b = model({ { A } }), model({ { B } }); a.Parent = o; b.Parent = o; return o:GetPivot() end)
put("two models B, A", function() local o = Instance.new("Model"); local a, b = model({ { A } }), model({ { B } }); b.Parent = o; a.Parent = o; return o:GetPivot() end)
put("a mesh part A, part B", function() local o = Instance.new("Model"); local a = Instance.new("MeshPart"); a.CFrame = A; a.Parent = o; local b = Instance.new("Part"); b.CFrame = B; b.Parent = o; return o:GetPivot() end)
for n = 1, 8 do
	local r = Random.new(n); local list = {}; local rots = {}
	for k = 1, 5 do local c = CFrame.Angles(r:NextNumber() * 3, r:NextNumber() * 3, r:NextNumber() * 3); list[k] = { c, Vector3.new(r:NextNumber(1, 9), r:NextNumber(1, 9), r:NextNumber(1, 9)) } end
	local got = model(list):GetPivot().Rotation; local found = "none"
	for k, row in list do if got:FuzzyEq(row[1], 1e-4) then found = `{k}` end end
	table.insert(out, `random {n} = {found}`)
end
print(table.concat(out, "\n"))
end
do
local out = {}
local function picks(name, f)
	local t = {}
	for n = 1, 400 do
		local r = Random.new(n); local m = Instance.new("Model"); local list = {}
		for k = 1, r:NextInteger(2, 6) do local c, s = f(r); local p = Instance.new("Part"); p.Anchored = true; p.Size = s; p.CFrame = c; p.Parent = m; list[k] = p.CFrame end
		local got = m:GetPivot().Rotation; local found = {}
		for k, c in list do if got:FuzzyEq(c.Rotation, 1e-5) then table.insert(found, k) end end
		t[n] = if #found == 0 then "0" else table.concat(found, "+"); m:Destroy()
	end
	table.insert(out, `{name} = {table.concat(t, " ")}`)
end
local function any(r) return CFrame.new(r:NextNumber() * 99, r:NextNumber() * 99, r:NextNumber() * 99) * CFrame.Angles(r:NextNumber() * 3, r:NextNumber() * 3, r:NextNumber() * 3) end
picks("any", function(r) return any(r), Vector3.new(r:NextNumber(1, 9), r:NextNumber(1, 9), r:NextNumber(1, 9)) end)
picks("flat", function(r) return CFrame.new(r:NextNumber() * 99, 0, 0) * CFrame.Angles(0, r:NextNumber() * 3, 0), Vector3.new(r:NextNumber(1, 9), r:NextNumber(1, 9), r:NextNumber(1, 9)) end)
picks("square", function(r) return CFrame.Angles(0, r:NextInteger(0, 3) * math.pi / 2, 0), Vector3.new(r:NextInteger(1, 3), r:NextInteger(1, 3), r:NextInteger(1, 3)) end)
picks("degrees", function(r) return CFrame.Angles(0, math.rad(r:NextInteger(0, 3) * 90), math.rad(r:NextInteger(0, 1) * 90)), Vector3.new(r:NextInteger(1, 2), 1, r:NextInteger(1, 2)) end)
print(table.concat(out, "\n"))
end
do
local r = Random.new(3)
local p, a = Instance.new("Part"), Instance.new("Attachment")
-- An attachment keeps its turn in radians, whose last digits this server doesn't have.
local function near(n) n = math.round(n * 100) / 100 + 0; return if n == -180 then 180 else n end
local function line(name, c)
	p.CFrame = c; a.CFrame = c
	local x, y, z = c:ToOrientation()
	local ex, ey, ez = c:ToEulerAnglesXYZ()
	local o, q = p.Orientation, a.Orientation
	local n = { c:GetComponents() }
	local out = {}
	for _, v in { n[4], n[5], n[6], n[7], n[8], n[9], n[10], n[11], n[12], x, y, z, o.X, o.Y, o.Z, near(q.X), near(q.Y), near(q.Z), ex, ey, ez } do table.insert(out, string.format("%.17g", v)) end
	print(name .. " = " .. table.concat(out, " "))
end
for k = 1, 60 do line(`turned at random {k}`, CFrame.fromOrientation(r:NextNumber(-1.5, 1.5), r:NextNumber(-3.1, 3.1), r:NextNumber(-3.1, 3.1))) end
for k, v in { { 0, 0, 0 }, { 90, 0, 0 }, { -90, 0, 0 }, { 0, 90, 0 }, { 0, 180, 0 }, { 0, -180, 0 }, { 0, 0, 180 }, { 45, 45, 45 }, { 90, 45, 0 }, { 90, 0, 45 }, { -90, 30, 20 }, { 180, 0, 0 }, { 180, 180, 0 }, { 30, 90, 0 }, { 0, 30, 90 }, { 89.99, 10, 20 }, { 1e-3, 0, 0 }, { 34, 0, -28 }, { 0, 45, 0 }, { 0, 0, 90 }, { 180, 65, 180 } } do line(`degrees {k}`, CFrame.fromOrientation(math.rad(v[1]), math.rad(v[2]), math.rad(v[3]))) end
for k, v in { { 0, 0, 0 }, { 90, 0, 0 }, { 0, 180, 0 }, { 180, 0, 0 }, { 0, 90, 0 }, { 30, 90, 0 }, { 30, -90, 20 }, { 180, 65, 180 } } do line(`angles {k}`, CFrame.Angles(math.rad(v[1]), math.rad(v[2]), math.rad(v[3]))) end
end
do
local A, B, C = CFrame.Angles(0.3, 1, 0.2), CFrame.Angles(0, 0.5, 0), CFrame.Angles(0, math.pi / 2, 0)
local NAMES = { [A] = "A", [B] = "B", [C] = "C", [CFrame.identity] = "I" }
local function which(c) local r = c.Rotation; for k, n in NAMES do if r:FuzzyEq(k, 1e-3) then return n end end; return tostring(r) end
local S1, S2, S3 = Vector3.new(4, 2, 2), Vector3.new(5, 2, 2), Vector3.new(9, 9, 9)
local function part(m, c, size) local p = Instance.new("Part"); p.Anchored = true; p.Size = size or S1; p.CFrame = c; p.Parent = m; return p end
local function put(k, f) print(`{k} = {select(2, pcall(function() local m = Instance.new("Model"); return f(m) end))}`) end
for _, place in { "none", "world" } do
	local function mk() local m = Instance.new("Model"); if place == "world" then m.Parent = workspace end; return m end
	local function put(k, f) local m = mk(); local ok, v = pcall(f, m); print(`{place} {k} = {v}`); m:Destroy() end
	for _, asked in { false, true } do
		local a = if asked then "asked, " else ""
		local function ask(m) if asked then m:GetPivot() end end
		put(a .. "p1 A then C", function(m) local p, q = part(m, A), part(m, B); ask(m); p.CFrame = C; return which(m:GetPivot()) end)
		put(a .. "p2 grows", function(m) local p, q = part(m, A), part(m, B); ask(m); q.Size = S3; return which(m:GetPivot()) end)
		put(a .. "p1 shrinks", function(m) local p, q = part(m, A, S3), part(m, B); ask(m); p.Size = S1 / 2; return which(m:GetPivot()) end)
		put(a .. "p1 moves", function(m) local p, q = part(m, A), part(m, B); ask(m); p.CFrame = A + Vector3.new(5, 0, 0); return which(m:GetPivot()) end)
		put(a .. "a big one more", function(m) local p, q = part(m, A), part(m, B); ask(m); part(m, C, S3); return which(m:GetPivot()) end)
		put(a .. "a big one in a folder", function(m) local p, q = part(m, A), part(m, B); local f = Instance.new("Folder"); f.Parent = m; ask(m); part(f, C, S3); return which(m:GetPivot()) end)
		put(a .. "a small one more, p2 grown", function(m) local p, q = part(m, A), part(m, B); ask(m); q.Size = S3; part(m, C, S1 / 4); return which(m:GetPivot()) end)
		put(a .. "a small one goes, p2 grown", function(m) local p, q = part(m, A), part(m, B); local x = part(m, C, S1 / 4); ask(m); q.Size = S3; x.Parent = nil; return which(m:GetPivot()) end)
		put(a .. "p1 goes", function(m) local p, q = part(m, A), part(m, B); ask(m); p.Parent = nil; return which(m:GetPivot()) end)
		put(a .. "p1 destroyed", function(m) local p, q = part(m, A), part(m, B); ask(m); p:Destroy(); return which(m:GetPivot()) end)
		put(a .. "p2 grows, moved", function(m) local p, q = part(m, A), part(m, B); ask(m); q.Size = S3; m:PivotTo(m:GetPivot() + Vector3.new(1, 0, 0)); return which(m:GetPivot()) end)
		put(a .. "p2 grows, by the box", function(m) local p, q = part(m, A), part(m, B); ask(m); q.Size = S3; return which((m:GetBoundingBox())) end)
		put(a .. "p2 grows, WorldPivot", function(m) local p, q = part(m, A), part(m, B); ask(m); q.Size = S3; return which(m.WorldPivot) end)
		put(a .. "p2 grows, cloned", function(m) local p, q = part(m, A), part(m, B); ask(m); q.Size = S3; return which(m:Clone():GetPivot()) end)
		put(a .. "p2 grows, a frame", function(m) local p, q = part(m, A), part(m, B); ask(m); q.Size = S3; task.wait(); return which(m:GetPivot()) end)
		put(a .. "p2 grows, name set", function(m) local p, q = part(m, A), part(m, B); ask(m); q.Size = S3; m.Name = "x"; q.Name = "y"; q.Color = Color3.new(1, 0, 0); return which(m:GetPivot()) end)
		put(a .. "p2 grows, put elsewhere", function(m) local p, q = part(m, A), part(m, B); ask(m); q.Size = S3; m.Parent = nil; m.Parent = workspace; return which(m:GetPivot()) end)
		put(a .. "p2 grows, a primary and none", function(m) local p, q = part(m, A), part(m, B); ask(m); q.Size = S3; m.PrimaryPart = p; m.PrimaryPart = nil; return which(m:GetPivot()) end)
		put(a .. "p1 A then C, the place", function(m) local p, q = part(m, A), part(m, B + Vector3.new(10, 0, 0)); if asked then m:GetPivot() end; p.CFrame = C + Vector3.new(4, 0, 0); local at = m:GetPivot().Position; return string.format("%.4f %.4f %.4f", at.X, at.Y, at.Z + 0.00001) end)
	end
	put("asked by the box, p2 grows", function(m) local p, q = part(m, A), part(m, B); m:GetBoundingBox(); q.Size = S3; return which(m:GetPivot()) end)
	put("asked by the size, p2 grows", function(m) local p, q = part(m, A), part(m, B); m:GetExtentsSize(); q.Size = S3; return which(m:GetPivot()) end)
	put("asked by WorldPivot, p2 grows", function(m) local p, q = part(m, A), part(m, B); local _ = m.WorldPivot; q.Size = S3; return which(m:GetPivot()) end)
	put("model in a model, inner asked", function(m) local n = Instance.new("Model"); n.Parent = m; local p, q = part(n, A), part(n, B); n:GetPivot(); q.Size = S3; return which(m:GetPivot()) .. which(n:GetPivot()) end)
	put("model in a model, outer asked", function(m) local n = Instance.new("Model"); n.Parent = m; local p, q = part(n, A), part(n, B); m:GetPivot(); q.Size = S3; return which(m:GetPivot()) .. which(n:GetPivot()) end)
end
end
do
local function p(f) local ok, e = pcall(f); return if ok then "ok" else tostring(e) end
local m = Instance.new("Model"); local out = Instance.new("Part")
print("outside =", p(function() m.PrimaryPart = out end), m.PrimaryPart)
task.wait(); print("outside later =", m.PrimaryPart)
out.Parent = m; print("inside =", m.PrimaryPart); m.PrimaryPart = out; out.Parent = workspace; print("left =", m.PrimaryPart)
task.wait(); print("left later =", m.PrimaryPart)
out.Parent = m; m.PrimaryPart = out; out:Destroy(); print("destroyed =", m.PrimaryPart)
local seat = Instance.new("VehicleSeat")
seat.Throttle = 1; print("throttle =", seat.Throttle, seat.ThrottleFloat); seat.ThrottleFloat = 0.4; print("float =", seat.Throttle, seat.ThrottleFloat); seat.ThrottleFloat = 0.6; print("float 0.6 =", seat.Throttle, seat.ThrottleFloat)
seat.ThrottleFloat = -0.6; print("float -0.6 =", seat.Throttle, seat.ThrottleFloat); seat.Steer = -1; print("steer =", seat.Steer, seat.SteerFloat); seat.SteerFloat = 0.5; print("steer 0.5 =", seat.Steer, seat.SteerFloat); seat.SteerFloat = 1.5; print("steer 1.5 =", seat.Steer, seat.SteerFloat)
seat.Throttle = 5; print("throttle 5 =", seat.Throttle, seat.ThrottleFloat)
local b = Instance.new("InputBinding"); print("binding =", b.PressedThreshold, b.ReleasedThreshold); b.PressedThreshold = 0.1; print("pressed 0.1 =", b.PressedThreshold, b.ReleasedThreshold); b.ReleasedThreshold = 0.4; print("released 0.4 =", b.PressedThreshold, b.ReleasedThreshold); b.PressedThreshold = 0.9; print("pressed 0.9 =", b.PressedThreshold, b.ReleasedThreshold)
end
do
local b = Instance.new("InputBinding"); b.ReleasedThreshold = 7; print("7 =", b.ReleasedThreshold); b.PressedThreshold = 0.9;  print("7, 0.9 =", b.ReleasedThreshold); b.PressedThreshold = 1; print("7, 1 =", b.ReleasedThreshold); b.ReleasedThreshold = -7; print("-7 =", b.ReleasedThreshold)
end
do
local b = Instance.new("TextBox")
local function s() return `{b.CursorPosition} {b.SelectionStart}` end
print("odd, a box =", b.Text, s()); b.CursorPosition = 100; b.SelectionStart = 100; print("odd, 100 =", s())
b.Text = "abc"; print("odd, abc =", s()); b.CursorPosition = 100; print("odd, 100 again =", s()); b.CursorPosition = 3; b.SelectionStart = 2; b.Text = "abcdef"; print("odd, longer =", s()); b.Text = "a"; print("odd, a =", s()); b.Text = "abcdef"; print("odd, longer again =", s())
b.CursorPosition = -5; print("odd, -5 =", s()); b.CursorPosition = 0; print("odd, 0 =", s()); b.CursorPosition = -1; b.SelectionStart = -1; b.Text = "ü"; b.CursorPosition = 9; print("odd, two bytes =", s())
local v = Instance.new("LinearVelocity") :: any
local function l() return `{v.VelocityConstraintMode.Name} {v.ForceLimitMode.Name}` end
print("odd, a velocity =", l()); v.ForceLimitMode = "PerAxis"; print("odd, per axis =", l()); v.VelocityConstraintMode = "Line"; print("odd, line =", l()); print("odd, per axis on a line =", pcall(function() v.ForceLimitMode = "PerAxis" end), l())
v.VelocityConstraintMode = "Plane"; print("odd, plane =", l()); print("odd, per axis on a plane =", pcall(function() v.ForceLimitMode = "PerAxis" end), l()); v.VelocityConstraintMode = "Vector"; print("odd, vector =", l())
local m = Instance.new("Model"); local out = Instance.new("Part"); local inside = Instance.new("Part", m); inside.Position = Vector3.new(1, 2, 3); out.Position = Vector3.new(7, 7, 7)
m.PrimaryPart = out; print("odd, outside =", m.PrimaryPart, m:GetPivot().Position, m.WorldPivot.Position, m.PrimaryPart)
m.PrimaryPart = out; m:PivotTo(CFrame.new(5, 5, 5)); print("odd, moved =", m.PrimaryPart, inside.Position, out.Position)
m.PrimaryPart = out; m.WorldPivot = CFrame.new(1, 1, 1); print("odd, pivot =", m.PrimaryPart, inside.Position, out.Position)
m.PrimaryPart = out; m.Name = "x"; print("odd, name =", m.PrimaryPart); m.LevelOfDetail = Enum.ModelLevelOfDetail.StreamingMesh; print("odd, detail =", m.PrimaryPart)
m.PrimaryPart = out; Instance.new("Part", m); print("odd, one more =", m.PrimaryPart); m.PrimaryPart = out; m.Parent = game:GetService("ServerStorage"); print("odd, in world =", m.PrimaryPart)
m.PrimaryPart = out; m.Parent = nil; out.Parent = game:GetService("ReplicatedStorage"); print("odd, the part moves =", m.PrimaryPart); m.PrimaryPart = out; m:GetExtentsSize(); print("odd, size =", m.PrimaryPart); m:GetBoundingBox(); print("odd, box =", m.PrimaryPart); print("odd, clone =", m:Clone().PrimaryPart, m.PrimaryPart)
end
do
for _, class in { "TextLabel", "TextButton", "TextBox" } do
	local function s(l) return `{l.TextScaled} {l.TextWrapped}` end
	local l = (Instance.new(class) :: any) :: TextLabel
	local a = s(l)
	l.TextScaled = true; a ..= " | on " .. s(l)
	l.TextWrapped = false; a ..= " | wrap off " .. s(l)
	l.TextWrapped = true; a ..= " | wrap on " .. s(l)
	l.TextScaled = false; a ..= " | off " .. s(l)
	l.TextWrapped = false; a ..= " | wrap off " .. s(l)
	l.TextScaled = true; a ..= " | on " .. s(l)
	l.TextScaled = false; a ..= " | off " .. s(l)
	l.TextWrapped = true; l.TextScaled = true; l.TextScaled = false; a ..= " | wrap on, on, off " .. s(l)
	l.TextWrapped = false; l.TextScaled = true; l.TextScaled = true; a ..= " | twice " .. s(l)
	print(class .. " = " .. a)
	local m = (Instance.new(class) :: any) :: TextLabel
	local heard = {}
	m.Changed:Connect(function(k) table.insert(heard, k .. ":" .. tostring((m :: any)[k])) end)
	m.TextScaled = true; table.insert(heard, "/"); m.TextWrapped = false; table.insert(heard, "/"); m.TextScaled = false; table.insert(heard, "/"); m.TextWrapped = true
	task.wait()
	print(class .. " heard = " .. table.concat(heard, " "))
end
print("local =", game:GetService("Players").LocalPlayer)
print("mass =", Instance.new("Part").AssemblyMass)
end
do
local P: any = PhysicalProperties
for k, v in { 1, "Wood", 512, "Hello", Enum.Material.Wood, Enum.PartType.Ball, true } do print(`physical of {k} =`, pcall(function() local p = P.new(v); return typeof(p), tostring(p), p.Density, p.Friction, p.AcousticAbsorption end)) end
print("nil part =", pcall(function() local p = Instance.new("Part"); p.CustomPhysicalProperties = P.new(1); return p.CustomPhysicalProperties end))
for k, v in { { 90, 0, 0 }, { -90, 0, 0 }, { 90, 45, 0 }, { 90, 0, 45 }, { -90, 30, 20 }, { 90, 180, 0 }, { 90, -30, 0 }, { -90, 0, 70 }, { -90, 0, -70 }, { 90, 0, -45 } } do
	print(`steep {k} =`, CFrame.fromOrientation(math.rad(v[1]), math.rad(v[2]), math.rad(v[3])):ToOrientation())
end
end
