do -- uses
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`uses: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local kinds: any = { { "int", 5 }, { "half", 1.5 }, { "word", "x" }, { "digits", "5" }, { "true", true }, { "false", false }, { "empty", {} }, { "list", { 1 } }, { "dict", { a = 1 } }, { "v3", V(1, 2, 3) }, { "cf", C(1, 2, 3) }, { "color", Color3.new(1, 0, 0) }, { "enum", Enum.Material.Wood }, { "enums", Enum.Material }, { "inst", workspace }, { "fn", function() end }, { "udim2", UDim2.new() }, { "udim", UDim.new() }, { "v2", Vector2.new() }, { "brick", BrickColor.new("Bright red") }, { "buffer", buffer.create(1) }, { "thread", coroutine.create(function() end) }, { "proxy", newproxy(true) }, { "rayp", RaycastParams.new() }, { "overp", OverlapParams.new() }, { "random", Random.new(1) }, { "tweeninfo", TweenInfo.new() }, { "nseq", NumberSequence.new(1) }, { "signal", workspace.ChildAdded }, { "conn", workspace.ChildAdded:Connect(function() end) }, { "vector", vector.create(1, 2, 3) }, { "rect", Rect.new() }, { "font", Font.new("rbxasset://fonts/families/Arial.json") }, { "date", DateTime.now() }, { "nil", nil } }
local PS = game:GetService("PhysicsService"); local HS = game:GetService("HttpService")
local function rig() local m = new("Model", workspace, "Rig"); local h = new("Part", m, "HumanoidRootPart"); h.Anchored = true; new("Part", m, "Head"); return m, new("Humanoid", m) end
local uses: any = {
	{ "string FindFirstChild", function(x) return workspace:FindFirstChild(x) end },
	{ "string IsA", function(x) return workspace:IsA(x) end },
	{ "string GetAttribute", function(x) return workspace:GetAttribute(x) end },
	{ "string HasTag", function(x) return workspace:HasTag(x) end },
	{ "string GetTagged", function(x) return #CS:GetTagged(x) end },
	{ "string IsRegistered", function(x) return PS:IsCollisionGroupRegistered(x) end },
	{ "string GetService", function(x) return game:GetService(x) end },
	{ "bool FindFirstChild", function(x) return workspace:FindFirstChild("nope", x) end },
	{ "bool GUID", function(x) return #HS:GenerateGUID(x) end },
	{ "bool GetState", function(x) local m, h = rig(); h:SetStateEnabled(Enum.HumanoidStateType.Climbing, x); local r = h:GetStateEnabled(Enum.HumanoidStateType.Climbing); m:Destroy(); return r end },
	{ "v3 MoveTo", function(x) local m, h = rig(); m:Destroy(); h:MoveTo(x) end },
	{ "v3 ModelMoveTo", function(x) local m = new("Model"); m:MoveTo(x) end },
	{ "v3 TranslateBy", function(x) local m = new("Model"); m:TranslateBy(x) end },
	{ "v3 Raycast", function(x) return workspace:Raycast(x, V(0, 0.01, 0)) end },
	{ "v3 Raycast2", function(x) return workspace:Raycast(V(0, 900, 0), x) end },
	{ "cf PivotTo", function(x) local m = new("Model"); m:PivotTo(x) end },
	{ "cf Box", function(x) return #workspace:GetPartBoundsInBox(x, V(0.1, 0.1, 0.1)) end },
	{ "params Raycast", function(x) return workspace:Raycast(V(0, 900, 0), V(0, 1, 0), x) end },
	{ "params Box", function(x) return #workspace:GetPartBoundsInBox(C(0, 900, 0), V(1, 1, 1), x) end },
	{ "inst IsDescendantOf", function(x) return workspace:IsDescendantOf(x) end },
	{ "inst IsAncestorOf", function(x) return workspace:IsAncestorOf(x) end },
	{ "inst HasTag", function(x) return CS:HasTag(x, "a") end },
	{ "inst Accessory", function(x) local m, h = rig(); m:Destroy(); h:AddAccessory(x) end },
	{ "inst MoveTo2", function(x) local m, h = rig(); h:MoveTo(V(), x); m:Destroy() end },
	{ "number TakeDamage", function(x) local m, h = rig(); h:TakeDamage(x); local r = h.Health; m:Destroy(); return r end },
	{ "number ScaleTo", function(x) local m = new("Model"); m:ScaleTo(x); return m:GetScale() end },
	{ "number AddItem", function(x) Debris:AddItem(new("Folder"), x) end },
	{ "number Radius", function(x) return #workspace:GetPartBoundsInRadius(V(0, 900, 0), x) end },
	{ "goals Create", function(x) return TS:Create(new("Part"), TweenInfo.new(), x) ~= nil end },
	{ "info Create", function(x) return TS:Create(new("Part"), x, {}) ~= nil end },
	{ "inst Create", function(x) return TS:Create(x, TweenInfo.new(), {}) ~= nil end },
	{ "variant SetAttribute", function(x) local f = new("Folder"); f:SetAttribute("a", x); return typeof(f:GetAttribute("a")) end },
	{ "variant JSONEncode", function(x) return HS:JSONEncode(x) end },
	{ "string JSONDecode", function(x) return HS:JSONDecode(x) end },
	{ "Register", function(x) if x ~= 5 and x ~= "x" and x ~= "5" then PS:RegisterCollisionGroup(x) end end },
	{ "function Bind", function(x) if type(x) ~= "function" then game:BindToClose(x) end end },
	{ "function Connect", function(x) workspace.ChildRemoved:Connect(x) end },
	{ "filter ray", function(x) local p = RaycastParams.new(); p.FilterDescendantsInstances = x; return #p.FilterDescendantsInstances end },
	{ "filter add", function(x) local p = RaycastParams.new(); p:AddToFilter(x); return #p.FilterDescendantsInstances end },
	{ "filter over", function(x) local p = OverlapParams.new(); p:AddToFilter(x); return #p.FilterDescendantsInstances end },
}
for _, u in uses do for _, k in kinds do ask(`{u[1]} {k[1]}`, function() return u[2](k[2]) end) end end
end
do -- names
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`names: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
for _, n in { 0.1, 1/3, 1e14, 1e15, 1e16, 1e17, 1e20, 1e21, 1e22, 1e100, -0, 0, 1e-4, 1e-5, 1e-7, 1.5e-10, math.huge, -math.huge, 0/0, 123456789.123, 16777217, 2^53, 2^63, -2.5, 100.25, 1e6, 1234567.891, 5e-324, 0.30000000000000004 } do
	ask(`service {X(n)}`, function() return game:GetService(n :: any) end)
	ask(`name {X(n)}`, function() local f = Instance.new("Folder") :: any; f.Name = n; return f.Name, f.Name == tostring(n) end)
	ask(`tag {X(n)}`, function() local f = Instance.new("Folder") :: any; f:AddTag(n); return f:GetTags()[1] end)
	ask(`attr {X(n)}`, function() local f = Instance.new("StringValue") :: any; f.Value = n; return f.Value end)
end
for _, n in { "x", "y", "abc", "Name", "Part", "Size", "Folder", "a", "z", "Nope", "Players2", "Foo", "foo", "PVInstance", "players", "workspace", "Workspace", "Enum.Material.Wood", "Wood", "Material", "Service", "MyService", "DataService", "Net", "Default", "Humanoid", "value", "Value", "", " ", "Work space", "test", "Test", "Model", "Terrain", "part", "table", "function", "thread", "userdata", "nil" } do
	ask(`svc {n}`, function() return game:GetService(n :: any) end)
	ask(`find {n}`, function() return game:FindService(n :: any) end)
end
for k, v in { inst = workspace, fn = function() end, th = coroutine.create(function() end), px = newproxy(true), enum = Enum.Material.Wood, enums = Enum.Material, sig = workspace.ChildAdded, rand = Random.new(1), part = part(nil, nil, nil, "Zed") } :: any do
	ask(`asname {k}`, function() local f = Instance.new("Folder") :: any; f:AddTag(v); return f:GetTags()[1] end)
	ask(`setname {k}`, function() local f = Instance.new("Folder") :: any; f.Name = v; return f.Name end)
	ask(`isname {k}`, function() return workspace:IsA(v) end)
end
ask("missing int", function() return (Instance.new("Model") :: any):BreakJoints(5) end)
ask("tuple extra", function() return workspace:FindFirstChild("a", false, 5, 6) end)
end
do -- casts
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`casts: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local PS = game:GetService("PhysicsService"); local HS = game:GetService("HttpService")
local w: any = workspace
ask("bool 0", function() local f = new("Folder"); local g = new("Folder", f); new("Part", g, "deep"); local r = { f:FindFirstChild("deep", 0) == nil, f:FindFirstChild("deep", 5) == nil, f:FindFirstChild("deep", 0.2) == nil, f:FindFirstChild("deep", -1) == nil, f:FindFirstChild("deep", 0/0) == nil } return unpack(r) end)
for _, s in { "5", " 5", "5 ", "0x10", "1e1", "+5", "-5", "5.5", ".5", "5.", "5a", "", "inf", "nan", "1_000", "true", "0b11", "5,5" } do
	ask(`float '{s}'`, function() local m = new("Model"); m:ScaleTo(s); return m:GetScale() end)
	ask(`double '{s}'`, function() local r = Random.new(1); return w:WaitForChild("Terrain", s) end)
end
local rs = game:GetService("RunService")
for _, n in { 1.5, -1.5, 2.9, "2.9", "2", true, 1e10, 0/0, 1/0, "x", {} } :: any do
	ask(`int {tostring(n):gsub("0x%x+", "")}`, function() return game:GetService("Players"):GetPlayerByUserId(n) end)
	ask(`int body {tostring(n):gsub("0x%x+", "")}`, function() local s = Instance.new("Seat"); local t: any = new("Part"); return t:GetConnectedParts(n) end)
	ask(`int name {tostring(n):gsub("0x%x+", "")}`, function() return w.CurrentCamera and #w.Terrain:GetMaterialColor(n) end)
end
ask("order ray", function() return w:Raycast(5) end)
ask("order ray2", function() return w:Raycast(nil, 5) end)
ask("order ray3", function() return w:Raycast(5, nil, 5) end)
ask("order ray4", function() return w:Raycast(V(), 5, 5) end)
ask("order sig", function() return w:GetPropertyChangedSignal() end)
ask("none isdesc", function() return w:IsDescendantOf() end)
ask("none anc", function() return w:IsAncestorOf() end)
ask("none cshas", function() return CS:HasTag() end)
ask("none cshas 2", function() return CS:HasTag(nil) end)
ask("none cshas 3", function() return CS:HasTag(nil, nil) end)
ask("none cs add nil", function() return CS:AddTag(nil, "x") end)
ask("none cs gettags nil", function() return CS:GetTags(nil) end)
ask("none cs gettags", function() return CS:GetTags() end)
ask("none debris", function() return Debris:AddItem() end)
ask("nil debris", function() return Debris:AddItem(nil) end)
ask("nil debris 5", function() return Debris:AddItem(5) end)
ask("nil create", function() return TS:Create(nil, TweenInfo.new(), {}) end)
ask("nil create play", function() TS:Create(nil, TweenInfo.new(), {}):Play() end)
ask("nil create goal", function() return TS:Create(nil, TweenInfo.new(), { Size = V() }) end)
ask("create str info", function() local t = TS:Create(part(), "x", { Transparency = 1 }); return t.TweenInfo end)
ask("create str info 5", function() local t = TS:Create(part(), "5", { Transparency = 1 }); return t.TweenInfo end)
ask("create str info full", function() local t = TS:Create(part(), "Time:3 DelayTime:0 RepeatCount:0 Reverses:False EasingDirection:Out EasingStyle:Quad", { Transparency = 1 }); return t.TweenInfo end)
ask("attr name num", function() local f = new("Folder"); f:SetAttribute(5, 1); f:SetAttribute(1.5, 2); return f:GetAttributes() end)
ask("attr name inst", function() local f = new("Folder"); f:SetAttribute(workspace, 1); return f:GetAttributes() end)
ask("sig num", function() return w:GetPropertyChangedSignal(5) end)
ask("wfc inst", function() return w:WaitForChild(workspace, 0.05) end)
ask("isa enum", function() return w:IsA(Enum.Material.Wood) end)
ask("whichisa", function() return w:FindFirstChildWhichIsA(5) end)
ask("whichisa rec", function() return w:FindFirstChildWhichIsA("Terrain", "x") end)
ask("instances list", function() local p = part(); return w:GetPartsInPart(p, 5) end)
ask("bulk", function() return w:BulkMoveTo({ 5 }, { C() }) end)
ask("bulk2", function() return w:BulkMoveTo(5, { C() }) end)
ask("bulk3", function() return w:BulkMoveTo({ part() }, 5) end)
ask("bulk4", function() return w:BulkMoveTo({ part() }, { 5 }) end)
ask("bulk5", function() return w:BulkMoveTo({ part() }, { C(), C() }) end)
ask("bulk6", function() return w:BulkMoveTo({ a = part() }, { C() }) end)
ask("bulk7", function() return w:BulkMoveTo({ part(), new("Folder") }, { C(), C() }, "x") end)
ask("bulk8", function() return w:BulkMoveTo({}, {}) end)
ask("enum arg", function() return w:Shapecast(5) end)
ask("color int", function() return w.Terrain:SetMaterialColor(Enum.Material.Grass, BrickColor.new("Bright red")) end)
ask("color v3", function() return w.Terrain:SetMaterialColor(Enum.Material.Grass, V(1, 0, 0)) end)
ask("material str", function() return w.Terrain:GetMaterialColor("Grass") end)
ask("material other enum", function() return w.Terrain:GetMaterialColor(Enum.PartType.Ball) end)
ask("fire remote nil", function() local r = Instance.new("RemoteEvent") :: any; r:FireClient() end)
ask("fire remote nil2", function() local r = Instance.new("RemoteEvent") :: any; r:FireClient(nil) end)
ask("fire remote 5", function() local r = Instance.new("RemoteEvent") :: any; r:FireClient(5) end)
ask("fire remote part", function() local r = Instance.new("RemoteEvent") :: any; r:FireClient(part()) end)
ask("pfc 5", function() return game:GetService("Players"):GetPlayerFromCharacter(5) end)
ask("pfc none", function() return (game:GetService("Players") :: any):GetPlayerFromCharacter() end)
ask("equip 5", function() local h = Instance.new("Humanoid") :: any; h:EquipTool(5) end)
ask("equip nil", function() local h = Instance.new("Humanoid") :: any; h:EquipTool(nil) end)
ask("equip part", function() local h = Instance.new("Humanoid") :: any; h:EquipTool(part()) end)
ask("loadanim 5", function() local h = Instance.new("Animator") :: any; h:LoadAnimation(5) end)
ask("loadanim nil", function() local h = Instance.new("Animator") :: any; h:LoadAnimation(nil) end)
ask("loadanim part", function() local h = Instance.new("Animator") :: any; h:LoadAnimation(part()) end)
ask("damage big", function() local h = Instance.new("Humanoid") :: any; h:TakeDamage("5") return h.Health end)
ask("array dict", function() return HS:JSONEncode({ [1] = 1, a = 2 }) end)
ask("teamsort", function() return w:GetPartBoundsInRadius(V(), "5", nil) end)
ask("params nil hole", function() return #w:GetPartBoundsInBox(C(0, 9000, 0), V(1, 1, 1), nil) end)
ask("blockcast", function() return w:Blockcast(V(), V(), V()) end)
ask("blockcast2", function() return w:Blockcast(C(), 5, V()) end)
ask("spherecast", function() return w:Spherecast(V(), "x", V()) end)
ask("fpo", function() return w:FindPartOnRay(5) end)
ask("clone args", function() return (new("Folder") :: any):Clone(5, 6) end)
ask("destroy dot", function() local f: any = new("Folder"); f.Destroy(5) end)
ask("destroy dot nil", function() local f: any = new("Folder"); f.Destroy() end)
ask("destroy other", function() local f: any = new("Folder"); f.GetPivot(f) end)
ask("raycast folder", function() local f: any = new("Folder"); w.Raycast(f, V(), V()) end)
ask("isa on tween", function() return w.PivotTo(new("Folder"), C()) end)
end
do -- orders
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`orders: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local w: any = workspace; local HS: any = game:GetService("HttpService")
ask("attr none", function() (new("Folder") :: any):SetAttribute("a") end)
ask("json none", function() return HS:JSONEncode() end)
ask("create nil nil", function() return TS:Create(nil, nil, {}) end)
ask("create part nil", function() return TS:Create(part(), nil, {}) end)
ask("create nil info nil", function() return TS:Create(nil, TweenInfo.new(), nil) end)
ask("create nil info none", function() return (TS :: any):Create(nil, TweenInfo.new()) end)
ask("cs hastag part nil", function() return CS:HasTag(part(), nil) end)
ask("cs hastag nil x", function() return CS:HasTag(nil, "x") end)
ask("cs addtag nil nil", function() return CS:AddTag(nil, nil) end)
ask("ffc nil true", function() return w:FindFirstChild(nil, true) end)
ask("box nil size", function() return w:GetPartBoundsInBox(C(), nil) end)
ask("box nil size params", function() return w:GetPartBoundsInBox(C(), nil, OverlapParams.new()) end)
ask("box nil nil", function() return w:GetPartBoundsInBox(nil, nil) end)
ask("ray a nil", function() return w:Raycast(V(), nil) end)
ask("moveto nil part", function() return (Instance.new("Humanoid") :: any):MoveTo(nil, part()) end)
for i, v in { 5, "x", "5", "5.7", 2.5, -3, true, {}, Color3.new(), 1e10, "" } :: any do
	ask(`emit {i}`, function() local e = Instance.new("ParticleEmitter") :: any; e:Emit(v) end)
	ask(`int64 {i}`, function() return (game:GetService("Players") :: any):GetPlayerByUserId(v) end)
	ask(`color {i}`, function() local t = w.Terrain; t:SetMaterialColor(Enum.Material.Grass, v) end)
	ask(`region {i}`, function() return #w:FindPartsInRegion3(v) end)
	ask(`v2 {i}`, function() return w.CurrentCamera:ViewportPointToRay(v) end)
	ask(`fn {i}`, function() return game:BindToClose(v) end)
	ask(`cont {i}`, function() return (game:GetService("InsertService") :: any):CreateMeshPartAsync(v, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic) end)
	ask(`arr {i}`, function() return (game:GetService("GroupService") :: any).GetGroupsAsync, (game:GetService("UserService") :: any):GetUserInfosByUserIdsAsync(v) end)
	ask(`prio {i}`, function() return (Instance.new("AnimationTrack") :: any):AdjustSpeed(v) end)
end
ask("arr dict", function() return (game:GetService("UserService") :: any):GetUserInfosByUserIdsAsync({ a = 1 }) end)
ask("arr mix", function() return (game:GetService("UserService") :: any):GetUserInfosByUserIdsAsync({ 1, a = 1 }) end)
ask("array hole", function() return w:BulkMoveTo({ part(), nil, part() } :: any, { C(), nil, C() } :: any) end)
ask("dict mix", function() return TS:Create(part(), TweenInfo.new(), { V(), Size = V() } :: any) end)
ask("dict num", function() return TS:Create(part(), TweenInfo.new(), { [5] = V() } :: any) end)
ask("dict 1", function() return TS:Create(part(), TweenInfo.new(), { [1] = V() } :: any) end)
ask("dict 1 2", function() return TS:Create(part(), TweenInfo.new(), { [2] = V(), Size = V() } :: any) end)
ask("meta tbl", function() return TS:Create(part(), TweenInfo.new(), setmetatable({}, { __index = { Size = V(1, 1, 1) } }) :: any) end)
ask("enum bool", function() return (w :: any).Terrain:GetMaterialColor(true) end)
ask("enum v", function() return (w :: any).Terrain:GetMaterialColor(Enum.Material) end)
ask("enum tbl", function() return (w :: any).Terrain:GetMaterialColor({}) end)
ask("enum num", function() return (w :: any).Terrain:GetMaterialColor(1280) end)
ask("enum numstr", function() return (w :: any).Terrain:GetMaterialColor("1280") end)
ask("enum fn", function() return (w :: any).Terrain:GetMaterialColor(function() end) end)
ask("enum inst", function() return (w :: any).Terrain:GetMaterialColor(workspace) end)
end
do -- indexes
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`indexes: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
for _, n in { 1, 1.5, 0.1, 1/3, -0, 1e15, 1e20, 1e21, 1/0, 0/0, 123456789.123 } do
	ask(`index {X(n)}`, function() local f = new("Folder"); local a = new("Folder", f, tostring(n)); local b = new("Folder", f, string.format("%.20g", n)); local g = (f :: any)[n]; return if g == a then "tostring" else "20g", if f:FindFirstChild(n :: any) == a then "tostring" elseif f:FindFirstChild(n :: any) == b then "20g" else nil end)
end
ask("index miss", function() return (new("Folder", workspace, "F") :: any)[1.5] end)
ask("index miss 2", function() return (new("Folder", workspace, "F") :: any)[0.1] end)
ask("set miss", function() (new("Folder", workspace, "F") :: any)[1] = 5 end)
ask("index bool", function() return (new("Folder", workspace, "F") :: any)[true] end)
ask("index v3", function() return (V(1, 2, 3) :: any)[1] end)
ask("index cf", function() return (C(1, 2, 3) :: any)[1] end)
ask("index col", function() return (Color3.new() :: any)[1] end)
ask("index ud", function() return (UDim2.new() :: any)[1] end)
ask("index enum", function() return (Enum.Material :: any)[1] end)
ask("index item", function() return (Enum.Material.Wood :: any)[1] end)
ask("index sig", function() return (workspace.ChildAdded :: any)[1] end)
ask("index bool v3", function() return (V(1, 2, 3) :: any)[true] end)
ask("index nil v3", function() return (V(1, 2, 3) :: any)[nil] end)
ask("index nil inst", function() return (workspace :: any)[nil] end)
ask("index game", function() return (game :: any)[1] end)
ask("set v3", function() (C(1, 2, 3) :: any)[1] = 5 end)
ask("index ray", function() return (RaycastParams.new() :: any)[1] end)
ask("index ti", function() return (TweenInfo.new() :: any)[1] end)
ask("index brick", function() return (BrickColor.new("Bright red") :: any)[1] end)
ask("ancestor", function() local f = new("Folder", workspace, "4"); local p = new("Part", f); return p:FindFirstAncestor(4 :: any) end)
for _, k in { "Size", "Name", "Anchored", "Color", "CFrame", "Parent", "Nope", "ClassName", "BrickColor", "Material", "Position", "Transparency", "Shape" } do ask(`tween prop {k}`, function() TS:Create(part(), TweenInfo.new(1), { [k] = 1 } :: any) end) end
for _, k in { "Size", "Name", "Anchored", "Color", "CFrame", "Parent", "Transparency" } do ask(`tween prop str {k}`, function() TS:Create(part(), TweenInfo.new(1), { [k] = "x" } :: any) end); ask(`tween prop inst {k}`, function() TS:Create(part(), TweenInfo.new(1), { [k] = workspace } :: any) end); ask(`tween prop tbl {k}`, function() TS:Create(part(), TweenInfo.new(1), { [k] = {} } :: any) end); ask(`tween prop cf {k}`, function() TS:Create(part(), TweenInfo.new(1), { [k] = C() } :: any) end) end
ask("inst new nil", function() return Instance.new(nil :: any) end)
ask("inst new none", function() return (Instance :: any).new() end)
ask("inst new 5", function() return Instance.new(5 :: any) end)
ask("inst new tbl", function() return Instance.new({} :: any) end)
ask("inst new part 5", function() return Instance.new("Part", 5 :: any) end)
ask("inst new inst", function() return Instance.new(workspace :: any) end)
ask("fmt inst", function() return string.format("%s", workspace :: any) end)
ask("fmt v3", function() return string.format("%s", V(1, 2, 3) :: any) end)
ask("fmt tbl", function() return string.format("%s", {} :: any) end)
ask("fmt true", function() return string.format("%s", true :: any) end)
ask("fmt nil", function() return string.format("%s", nil :: any) end)
ask("fmt d inst", function() return string.format("%d", workspace :: any) end)
ask("fmt star", function() return string.format("%*", workspace :: any) end)
ask("concat inst", function() return table.concat({ "a", workspace } :: any) end)
ask("concat v3", function() return table.concat({ "a", V() } :: any) end)
ask("concat true", function() return table.concat({ "a", true } :: any) end)
ask("concat cf", function() return table.concat({ "a", C() } :: any) end)
ask("dot inst", function() return ("a" :: any) .. (workspace :: any) end)
ask("dot v3", function() return ("a" :: any) .. (V() :: any) end)
ask("len inst", function() return #(workspace :: any) end)
ask("cancel nil", function() task.cancel(nil :: any) end)
ask("cancel none", function() (task :: any).cancel() end)
ask("cancel 5", function() task.cancel(5 :: any) end)
ask("spawn nil", function() task.spawn(nil :: any) end)
ask("spawn 5", function() task.spawn(5 :: any) end)
ask("defer nil", function() task.defer(nil :: any) end)
ask("delay nil", function() task.delay(1, nil :: any) end)
ask("delay x", function() task.delay("x" :: any, print) end)
ask("wait x", function() return task.wait("x" :: any) end)
ask("wait inst", function() return task.wait(workspace :: any) end)
ask("ensure strings", function() return tostring(workspace), tostring(V(1, 2, 3)), tostring(Enum.Material.Wood) end)
end
