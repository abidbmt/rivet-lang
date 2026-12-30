do -- What a game seldom does and Roblox has a rule for: groups, wires, handles, lists of a cast, JSON's and events' depth,
-- sizes and angles at their ends, services that stay where they are. Mended on 2026-12-30, after r-engine's questions
-- (`outside.py`) showed that the stand-in answered otherwise.
local Http, Physics, Sounds = game:GetService("HttpService"), game:GetService("PhysicsService"), game:GetService("SoundService")
local function deep(n: number): any local t: any = {}; for _ = 2, n do t = { t } end; return t end
local function groups(of: any) local r = {}; for _, g in of:GetRegisteredCollisionGroups() do table.insert(r, `{g.name}={g.mask}`) end; return table.concat(r, " ") end

ask("groups shared", function() (workspace :: any):RegisterCollisionGroup("EdgeA"); Physics:RegisterCollisionGroup("EdgeB"); Physics:CollisionGroupSetCollidable("EdgeA", "EdgeB", false); return groups(workspace), groups(Physics), (workspace :: any):CollisionGroupsAreCollidable("EdgeB", "EdgeA") end)
ask("groups renamed", function() local p = part(); p.CollisionGroup = "EdgeA"; Physics:RenameCollisionGroup("EdgeA", "EdgeC"); return groups(Physics), p.CollisionGroup end)
ask("groups renamed onto one", function() Physics:RenameCollisionGroup("EdgeC", "EdgeB"); return groups(Physics) end)
ask("groups place taken again", function() Physics:UnregisterCollisionGroup("EdgeC"); Physics:RegisterCollisionGroup("EdgeD"); return groups(Physics) end)
for _, name in { "Default", "", string.rep("x", 101) } do
	ask(`groups name {#name}`, function() Physics:RegisterCollisionGroup(name) end)
	ask(`groups gone {#name}`, function() Physics:UnregisterCollisionGroup(name) end)
end
ask("groups many", function() for n = 1, 40 do Physics:RegisterCollisionGroup(`Edge{n}`) end end)
ask("groups many left", function() local n = #Physics:GetRegisteredCollisionGroups(); for _, g in Physics:GetRegisteredCollisionGroups() do if g.name ~= "Default" then Physics:UnregisterCollisionGroup(g.name) end end; return n, groups(Physics) end)
ask("group name long", function() local p = part(); p.CollisionGroup = string.rep("x", 130); return #p.CollisionGroup end)

ask("wire", function()
	local f = new("Folder", workspace); local a, b, w = new("AudioPlayer", f), new("AudioEmitter", f), new("Wire", f); local r = { w.Connected }
	w.SourceInstance = a; table.insert(r, w.Connected); w.TargetInstance = b; table.insert(r, w.Connected)
	w.TargetName = "Nowhere"; table.insert(r, w.Connected); w.TargetName = "Input"; table.insert(r, w.Connected); w.SourceInstance = nil; table.insert(r, w.Connected)
	return table.unpack(r)
end)
for _, class in { "AudioEmitter", "AudioListener" } do
	ask(`curve {class}`, function() local e = new(class); e:SetDistanceAttenuation({ [0] = 2, [10] = 0.5, [-3] = 0.25 }); local t = e:GetDistanceAttenuation(); return t[0] ~= nil, t[10] end)
	ask(`curve key {class}`, function() new(class):SetDistanceAttenuation({ x = 1 } :: any) end)
	ask(`curve value {class}`, function() new(class):SetDistanceAttenuation({ [1] = true } :: any) end)
	ask(`curve list {class}`, function() local e = new(class); e:SetDistanceAttenuation({ 1, 0.5, 0 }); return e:GetDistanceAttenuation() end)
	ask(`curve many {class}`, function() local t = {}; for n = 1, 401 do t[n] = 0 end; new(class):SetDistanceAttenuation(t) end)
	ask(`curve angle {class}`, function() local e = new(class); e:SetAngleAttenuation({ [500] = 1 }); return e:GetAngleAttenuation()[180] end)
end
ask("listens nowhere", function() Sounds:SetListener(Enum.ListenerType.ObjectPosition, new("Folder", workspace)) end)
ask("sound events", function() local s = new("Sound", workspace); return log(function(say) for _, k in { "Played", "Paused", "Resumed", "Stopped" } do s[k]:Connect(function() say(k) end) end; s:Stop(); s:Play(); s:Pause(); s:Resume(); s:Stop(); s:Stop() end) end)
ask("sound events alone", function() local s = new("Sound"); return log(function(say) for _, k in { "Played", "Paused", "Resumed", "Stopped" } do s[k]:Connect(function() say(k) end) end; s:Play(); s:Pause(); s:Resume(); s:Stop() end), s.Playing, s.IsPlaying end)

local Handle = (InstanceHandle :: any)
ask("handle", function() local f = new("Folder", workspace); local h = Handle.new(f); return typeof(h), tostring(h), h:Get() == f, h == Handle.new(f), h:Wait(1) == f end)
ask("handle of nothing", function() local h = Handle.new(nil); return tostring(h), h:Get() end)
ask("handle bad", function() return Handle.new("x") end)
ask("handle member", function() return Handle.new(workspace).Name end)
ask("handle member set", function() Handle.new(workspace).Name = "x" end)
ask("handle number", function() return Handle.new(workspace)[1] end)
ask("handle waits none", function() return Handle.new(workspace):Wait(0) end)
ask("handle attribute", function() local f, g = new("Folder", workspace), new("Folder", workspace, "G"); f:SetAttribute("Of", g); local h = f:GetAttribute("Of"); return typeof(h), h:Get() == g end)

ask("excluded under included", function()
	local f = new("Folder", workspace); local a = part(V(0, 3000, 0), nil, f, "A"); local b = part(V(0, 2990, 0), nil, a, "B"); part(V(0, 2980, 0), nil, b, "C")
	local p: any = RaycastParams.new(); local r = {}
	for _, w in { { { f }, { a } }, { { a }, { f } }, { { f, b }, { a } }, { { b }, { a } }, { {}, { a } } } do
		p.IncludeInstances, p.ExcludeInstances = w[1], w[2]; local hit = workspace:Raycast(V(0, 3010, 0), V(0, -100, 0), p); table.insert(r, if hit then hit.Instance.Name else "none")
	end
	return table.unpack(r)
end)
for _, w in { 0, 0.05, 0.0501, 0.051, -1 } do ask(`tolerance {w}`, function() local p: any = OverlapParams.new(); p.Tolerance = w; return p.Tolerance end) end

for _, n in { 300, 301 } do ask(`json deep {n}`, function() return #Http:JSONEncode(deep(n)) end) end
for _, n in { 400, 401, 402, 1023, 1024, 1025 } do ask(`json read deep {n}`, function() return typeof(Http:JSONDecode(string.rep("[", n) .. string.rep("]", n))) end) end
ask("json small", function() return Http:JSONEncode({ 1e-310, -0.0, 5e-324 }) end)
ask("json vertical", function() return Http:JSONEncode("a\11b\1") end)
for _, n in { 299, 300 } do ask(`event deep {n}`, function() local e = new("BindableEvent"); return log(function(say) e.Event:Connect(function(t: any) local m = 0; while type(t) == "table" do m += 1; t = t[1] end; say(m) end); e:Fire(deep(n)) end) end) end

for _, s in { V(-4, 2, 2), V(1.9, 2, 2), V(1.5, 3, 2), V(2, 1.5, 2), V(4, 4, 2), V(600, 3, 2) } do ask(`truss {s}`, function() local t = new("TrussPart"); t.Size = s; return t.Size end) end
ask("weights", function() local p = (PhysicalProperties :: any).new(1, 1, 0.5, 250, -20, 4); return p.FrictionWeight, p.ElasticityWeight, p.AcousticAbsorption end)
ask("camera nowhere", function() local c: any = new("Camera"); c.CFrame = C(1, 2, 3); c.CFrame = C(1 / 0, 2, 3); return c.CFrame end)
ask("camera flat", function() local c: any = new("Camera"); c.ProjectionType = Enum.ProjectionType.Orthographic; return c.ProjectionType end)
ask("camera size", function() local r = {}; local was = workspace.CurrentCamera; for _, how in { "nil", "gone" } do if how == "nil" then workspace.CurrentCamera = nil :: any else local c = new("Camera", workspace); workspace.CurrentCamera = c; task.wait(); c:Destroy() end; for _ = 1, 3 do task.wait() end; table.insert(r, `{(workspace.CurrentCamera :: any).ViewportSize}`) end; return table.unpack(r) end)
ask("axis too short", function() local a: any = new("Attachment"); a.Axis = V(0, 0, 0); a.Axis = V(0, 1e-9, 0); return a.Axis, a.SecondaryAxis end)
ask("axis along the other", function() local a: any = new("Attachment"); a.Axis = V(0, 1, 0); return a.Axis, a.SecondaryAxis end)
ask("motor nearly there", function() local m: any = new("Motor6D"); m.DesiredAngle = 0.0005; local a = m.DesiredAngle; m.DesiredAngle = 0.01; return a, m.DesiredAngle end)
ask("quarter turn", function() local r = {}; for _, d in { 0, 1e-4, 3e-4, 5e-4, 1e-3 } do local x, y, z = A(0.3, math.pi / 2 - d, 0.2):ToEulerAnglesXYZ(); table.insert(r, `{num(x)} {num(y)} {num(z)}`) end; return table.unpack(r) end)
ask("too small", function() local tiny = tonumber("1e-310") :: number; return tiny * 3 == 0, tiny > 0, tiny + tiny == 0, Vector3.new(1e-39, 1, 0).X == 0 end)

ask("palette part", function() return BrickColor.palette(3.7).Number, Enum.NormalId:FromValue(1.5) end)
ask("font none", function() return Font.fromName("") end)
ask("endless text", function() return tostring(Vector2.new(1 / 0, -1 / 0)), tostring(V(1 / 0, 0, -1 / 0)) end)
ask("moment", function() return DateTime.fromUnixTimestampMillis(-1).UnixTimestamp, DateTime.fromUnixTimestampMillis(-1999).UnixTimestamp end)
ask("moment none", function() return DateTime.fromUnixTimestamp(0 / 0) end)
ask("object that is none", function() return Content.fromObject(nil :: any) end)
ask("content none", function() return Content.fromUri("").SourceType end)
for _, name in { "Lighting", "TweenService", "SoundService", "StarterPlayer" } do ask(`stays {name}`, function() (game:GetService(name) :: any).Parent = workspace end) end
for _, k in { "Origin", "Tags", "Attributes", "size" } do ask(`hidden {k}`, function() return part():GetPropertyChangedSignal(k) end) end
for _, class in { "StarterPlayerScripts", "StarterCharacterScripts" } do ask(`clone {class}`, function() return (game:GetService("StarterPlayer") :: any)[class]:Clone() end) end
ask("made wrong first", function() return (Instance :: any).new("Quatsch", 5) end)
ask("humanoid words", function() local h: any = new("Humanoid"); local r = {}; for _, w in { "false", "True", "x" } do local ok = pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Swimming, w) end); table.insert(r, `{ok} {h:GetStateEnabled(Enum.HumanoidStateType.Swimming)}`) end; return table.unpack(r) end)
ask("mesh taken", function() local a, b = new("MeshPart"), new("MeshPart"); a.TextureID = "rbxassetid://789"; b:ApplyMesh(a); return b.TextureID, b.TextureContent.Uri end)
ask("debris many", function() local all = {}; for n = 1, 1003 do all[n] = new("Folder", workspace); Debris:AddItem(all[n], 60) end; task.wait(0.1); local left, first = 0, nil; for n, f in all do if f.Parent then left += 1; first = first or n end end; for _, f in all do f:Destroy() end; return left, first end)
end
