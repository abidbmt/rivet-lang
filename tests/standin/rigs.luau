do -- limbs
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`limbs: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local SS = game:GetService("ServerStorage")
local R6 = { "HumanoidRootPart", "Torso", "Head", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }
local R15 = { "HumanoidRootPart", "UpperTorso", "LowerTorso", "Head", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" }
local function body(names: any?, hum: any?, class: any?): any
	local m = new(class or "Model", nil, "Rig")
	for _, n in names or R6 do local p = Instance.new("Part") :: any; p.Anchored = true; p.Name = n; p.Size = V(1, 1, 1); p.CanCollide = true; p.Position = V(0, 3000, 0); p.Parent = m end
	if hum ~= false then local h = new("Humanoid", m); if names == R15 then h.RigType = Enum.HumanoidRigType.R15 end end
	return m
end
local function cc(m: any) local s = ""; for _, p in m:GetChildren() do if p:IsA("BasePart") then s ..= if p.CanCollide then "1" else "0" end end; return s end
local function joint(m: any, name: string, a: any, b: any, where: any?) local j = new("Motor6D", where or a, name); j.Part0 = a; j.Part1 = b; return j end
local function tool(handle: any?): any local t = Instance.new("Tool") :: any; if handle ~= false then local h = Instance.new("Part") :: any; h.Name = "Handle"; h.Anchored = true; h.Parent = t end; return t end
local function kids(p: any) local t = {}; for _, k in p:GetChildren() do table.insert(t, k.ClassName .. ":" .. k.Name) end; return `[{table.concat(t, ",")}]` end
local function hat(name: any?): any local a = Instance.new("Accessory") :: any; local h = Instance.new("Part") :: any; h.Name = "Handle"; h.Anchored = true; h.Parent = a; local at = new("Attachment", h, name or "HatAttachment"); at.Position = V(0, -1, 0); return a end
local function done(m: any, ...) m:Destroy(); return ... end
ask("limb r15 all", function() local m = body(R15); m.Parent = workspace; return done(m, cc(m)) end)
ask("limb rigtype later", function() local m = body(R15); m.Humanoid.RigType = Enum.HumanoidRigType.R6; m.Parent = workspace; local a = cc(m); m.Humanoid.RigType = Enum.HumanoidRigType.R15; local b = cc(m); task.wait(0.05); return done(m, a, b, cc(m)) end)
for _, what in { "Folder", "Tool", "Part", "StringValue", "Script", "Animator", "Motor6D", "BodyColors", "Decal" } do ask(`limb again {what}`, function() local m = body(); m.Parent = workspace; m["Left Arm"].CanCollide = true; new(what, m); local a = cc(m); return done(m, a) end) end
ask("limb again deep", function() local m = body(); m.Parent = workspace; m["Left Arm"].CanCollide = true; new("Part", m.Torso); return done(m, cc(m)) end)
ask("limb again in hum", function() local m = body(); m.Parent = workspace; m["Left Arm"].CanCollide = true; new("Animator", m.Humanoid); return done(m, cc(m)) end)
ask("limb again removed", function() local m = body(); m.Parent = workspace; m["Left Arm"].CanCollide = true; m["Left Leg"]:Destroy(); return done(m, cc(m)) end)
ask("limb folder", function() local m = body(nil, nil, "Folder"); m.Parent = workspace; return done(m, cc(m)) end)
ask("limb tool class", function() local m = body(nil, nil, "Tool"); m.Parent = workspace; return done(m, cc(m)) end)
ask("limb nested model", function() local m = body(); local o = new("Model", nil); m.Parent = o; o.Parent = workspace; return done(o, cc(m)) end)
ask("limb in camera", function() local m = body(); m.Parent = workspace.CurrentCamera; return done(m, cc(m)) end)
ask("limb hum first", function() local m = body({}); m.Parent = workspace; for _, n in R6 do part(nil, nil, m, n) end; return done(m, cc(m)) end)
ask("limb dead", function() local m = body(); m.Humanoid.Health = 0; m.Parent = workspace; return done(m, cc(m)) end)
ask("limb two hums", function() local m = body(R15); new("Humanoid", m); m.Parent = workspace; return done(m, cc(m)) end)
ask("limb accessory", function() local m = body(); m.Parent = workspace; local a = hat(); a.Parent = m; return done(m, a.Handle.CanCollide, a.Handle.Massless, a.Handle.CanTouch, a.Handle.CanQuery) end)
ask("limb accessory storage", function() local m = body(); m.Parent = SS; local a = hat(); a.Parent = m; return done(m, a.Handle.CanCollide) end)
ask("limb accessory ws", function() local a = hat(); a.Parent = workspace; return done(a, a.Handle.CanCollide, kids(a.Handle)) end)
ask("limb tool ws", function() local a = tool(); a.Parent = workspace; return done(a, a.Handle.CanCollide, kids(a.Handle)) end)
ask("tool noshoulder", function() local m = body(); m.Parent = workspace; local t = tool(); t.Parent = m; return done(m, t.Handle.CanCollide, kids(t.Handle), kids(m["Right Arm"])) end)
ask("tool leave", function() local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); m.Parent = workspace; local t = tool(); t.Parent = m; local a, b = t.Handle.CanCollide, kids(t.Handle); t.Parent = workspace; return done(m, a, b, t.Handle.CanCollide, kids(t.Handle), done(t)) end)
ask("tool extra parts", function() local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); m.Parent = workspace; local t = tool(); local x = new("Part", t, "Blade"); t.Parent = m; return done(m, x.CanCollide, kids(x)) end)
ask("tool weld", function() local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); m.Parent = workspace; local t = tool(); t.Parent = m; local w = m["Right Arm"].RightGrip; return done(m, w.ClassName, w.Part0, w.Part1, w.C0, w.C1, w.Archivable) end)
ask("tool shoulder where", function() local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"], m); m.Parent = workspace; local t = tool(); t.Parent = m; return done(m, kids(m["Right Arm"])) end)
ask("tool shoulder name", function() local m = body(); joint(m, "Foo", m.Torso, m["Right Arm"]); m.Parent = workspace; local t = tool(); t.Parent = m; return done(m, kids(m["Right Arm"])) end)
ask("tool shoulder weld", function() local m = body(); local w = new("Weld", m.Torso, "Right Shoulder"); w.Part0 = m.Torso; w.Part1 = m["Right Arm"]; m.Parent = workspace; local t = tool(); t.Parent = m; return done(m, kids(m["Right Arm"])) end)
ask("tool shoulder no parts", function() local m = body(); new("Motor6D", m.Torso, "Right Shoulder"); m.Parent = workspace; local t = tool(); t.Parent = m; return done(m, kids(m["Right Arm"])) end)
ask("tool shoulder later", function() local m = body(); m.Parent = workspace; local t = tool(); t.Parent = m; local a = kids(m["Right Arm"]); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); local b = kids(m["Right Arm"]); task.wait(0.05); return done(m, a, b, kids(m["Right Arm"])) end)
ask("tool in ws rig", function() local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); m.Parent = SS; local t = tool(); t.Parent = m; local a = kids(m["Right Arm"]); m.Parent = workspace; local b = kids(m["Right Arm"]); m.Parent = SS; return done(m, a, b, kids(m["Right Arm"]), t.Handle.CanCollide) end)
ask("tool r15", function() local m = body(R15); joint(m, "RightShoulder", m.UpperTorso, m.RightUpperArm, m.RightUpperArm); joint(m, "RightElbow", m.RightUpperArm, m.RightLowerArm, m.RightLowerArm); joint(m, "RightWrist", m.RightLowerArm, m.RightHand, m.RightHand); local at = new("Attachment", m.RightHand, "RightGripAttachment"); at.Position = V(0, -0.15, 0); m.Parent = workspace; local t = tool(); t.Grip = C(1, 2, 3); t.Parent = m; local w = m.RightHand:FindFirstChild("RightGrip"); return done(m, kids(m.RightHand), w and w.Part0, w and w.Part1, w and w.C0, w and w.C1) end)
ask("tool r15 no att", function() local m = body(R15); joint(m, "RightWrist", m.RightLowerArm, m.RightHand, m.RightHand); m.Parent = workspace; local t = tool(); t.Parent = m; return done(m, kids(m.RightHand)) end)
ask("tool r15 no joint", function() local m = body(R15); new("Attachment", m.RightHand, "RightGripAttachment"); m.Parent = workspace; local t = tool(); t.Parent = m; return done(m, kids(m.RightHand)) end)
ask("tool handle position", function() local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); m.Parent = workspace; local t = tool(); t.Handle.Anchored = false; t.Parent = m; local a = t.Handle.Position; task.wait(0.05); return done(m, a, t.Handle.Position) end)
ask("tool norequire", function() local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); m.Parent = workspace; local t = tool(); t.RequiresHandle = false; t.Parent = m; return done(m, kids(m["Right Arm"])) end)
ask("tool handle removed", function() local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); m.Parent = workspace; local t = tool(); t.Parent = m; t.Handle:Destroy(); return done(m, kids(m["Right Arm"])) end)
ask("tool order", function() return log(function(say) local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); m.Parent = workspace; m["Right Arm"].ChildAdded:Connect(function(c) say("grip") end); m.ChildAdded:Connect(function(c) say("child") end); tool().Parent = m; say("end") end) end)
ask("tool events", function() return log(function(say) local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); m.Parent = workspace; local t = tool(); t.Equipped:Connect(function() say("equipped") end); t.Unequipped:Connect(function() say("unequipped") end); t.Parent = m; t.Parent = nil end) end)
ask("tool hum later", function() local m = body(nil, false); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); m.Parent = workspace; local t = tool(); t.Parent = m; new("Humanoid", m); return done(m, kids(m["Right Arm"])) end)
ask("tool rig destroyed", function() local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); m.Parent = workspace; local t = tool(); t.Parent = m; m.Humanoid:Destroy(); return done(m, kids(m["Right Arm"])) end)
local function head(m: any, name: any?) local at = new("Attachment", m.Head, name or "HatAttachment"); at.Position = V(0, 0.5, 0) end
ask("acc hum later", function() local m = body(nil, false); head(m); m.Parent = workspace; local a = hat(); a.Parent = m; local x = kids(a.Handle); new("Humanoid", m); return done(m, x, kids(a.Handle)) end)
ask("acc att later", function() local m = body(); m.Parent = workspace; local a = hat(); a.Parent = m; local x = kids(a.Handle); head(m); return done(m, x, kids(a.Handle)) end)
ask("acc limb", function() local m = body(); new("Attachment", m["Left Arm"], "LeftGripAttachment"); m.Parent = workspace; local a = hat("LeftGripAttachment"); a.Parent = m; local w = a.Handle:FindFirstChild("AccessoryWeld"); return done(m, w and w.Part1) end)
ask("acc other part", function() local m = body(); local p = part(nil, nil, m, "Foo"); new("Attachment", p, "HatAttachment"); m.Parent = workspace; local a = hat(); a.Parent = m; local w = a.Handle:FindFirstChild("AccessoryWeld"); return done(m, w and w.Part1) end)
ask("acc order", function() local m = body(); head(m); new("Attachment", m.Torso, "HatAttachment"); m.Parent = workspace; local a = hat(); a.Parent = m; local w = a.Handle:FindFirstChild("AccessoryWeld"); return done(m, w and w.Part1) end)
ask("acc clone", function() local m = body(); head(m); m.Parent = workspace; local a = hat(); a.Parent = m; local c = m:Clone(); local x = kids(c.Accessory.Handle); local w = c.Accessory.Handle:FindFirstChild("AccessoryWeld"); return done(m, x, w and w.Part1 == c.Head, done(c)) end)
ask("acc unparented", function() local m = body(); head(m); local a = hat(); a.Parent = m; return done(m, kids(a.Handle)) end)
ask("acc moves", function() local m = body(); head(m); m.Parent = workspace; local a = hat(); a.Handle.Anchored = false; a.Parent = m; local p = a.Handle.Position; task.wait(0.05); return done(m, p, a.Handle.Position) end)
ask("acc moves anchored", function() local m = body(); head(m); m.Parent = workspace; local a = hat(); a.Parent = m; local p = a.Handle.Position; task.wait(0.05); return done(m, p, a.Handle.Position) end)
ask("acc moves storage", function() local m = body(); head(m); m.Parent = SS; local a = hat(); a.Handle.Anchored = false; a.Parent = m; local p = a.Handle.Position; return done(m, p) end)
ask("acc touch in rig", function() local m = body(); head(m); m.Parent = workspace; local a = hat(); a.Parent = m; return done(m, kids(a.Handle)) end)
ask("acc leave", function() local m = body(); head(m); m.Parent = workspace; local a = hat(); a.Parent = m; a.Parent = workspace; return done(m, kids(a.Handle), a.Handle.CanCollide, done(a)) end)
ask("bc order later", function() local m = body(nil, false); local b = new("BodyColors", m); b.HeadColor3 = Color3.new(1, 0, 0); local x = m.Head.Color; new("Humanoid", m); return done(m, x, m.Head.Color) end)
ask("bc part later", function() local m = body({ "Head" }); local b = new("BodyColors", m); b.TorsoColor3 = Color3.new(1, 0, 0); local p = part(nil, nil, m, "Torso"); return done(m, p.Color) end)
ask("bc r15", function() local m = body(R15); local b = new("BodyColors", m); b.TorsoColor3 = Color3.new(1, 0, 0); b.LeftArmColor3 = Color3.new(0, 1, 0); b.RightLegColor3 = Color3.new(0, 0, 1); local o = {}; for _, p in m:GetChildren() do if p:IsA("BasePart") then table.insert(o, if p.Color == b.TorsoColor3 then "t" elseif p.Color == b.LeftArmColor3 then "a" elseif p.Color == b.RightLegColor3 then "l" elseif p.Color == Instance.new("Part").Color then "-" else "?") end end; return done(m, table.concat(o)) end)
ask("bc r15 names in r6", function() local m = body(R15); m.Humanoid.RigType = Enum.HumanoidRigType.R6; local b = new("BodyColors", m); b.TorsoColor3 = Color3.new(1, 0, 0); return done(m, m.UpperTorso.Color, m.Head.Color) end)
ask("bc leave", function() local m = body(); local b = new("BodyColors", m); b.HeadColor3 = Color3.new(1, 0, 0); b.Parent = nil; return done(m, m.Head.Color) end)
ask("bc event", function() return log(function(say) local m = body(); m.Head.Changed:Connect(function(k) say(k) end); local b = new("BodyColors", m); say("|"); b.HeadColor3 = Color3.new(1, 0, 0); say("|"); b.HeadColor = BrickColor.new("Bright blue"); m:Destroy() end) end)
ask("bc clone", function() local m = body(); local b = new("BodyColors", m); b.HeadColor3 = Color3.new(1, 0, 0); m.Head.Color = Color3.new(0, 1, 0); local c = m:Clone(); local x = c.Head.Color; c.Parent = workspace; return done(m, x, c.Head.Color, done(c)) end)
ask("bc mesh", function() local m = body({ "Torso" }); local p = Instance.new("WedgePart") :: any; p.Name = "Head"; p.Parent = m; local b = new("BodyColors", m); b.HeadColor3 = Color3.new(1, 0, 0); return done(m, p.Color) end)
ask("bc two", function() local m = body(); local b = new("BodyColors", m); b.HeadColor3 = Color3.new(1, 0, 0); local d = new("BodyColors", m); return done(m, m.Head.Color, d.HeadColor3) end)
ask("bc any place", function() local m = body(); local b = new("BodyColors", m); local a = m.Head.Color; m.Parent = SS; m.Head.Color = Color3.new(0, 1, 0); m.Parent = workspace; return done(m, a, m.Head.Color, b.HeadColor3) end)
end
do -- hands
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`hands: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local SS = game:GetService("ServerStorage")
local R6 = { "HumanoidRootPart", "Torso", "Head", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }
local R15 = { "HumanoidRootPart", "UpperTorso", "LowerTorso", "Head", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" }
local function body(names: any?, hum: any?, class: any?): any
	local m = new(class or "Model", nil, "Rig")
	for _, n in names or R6 do local p = Instance.new("Part") :: any; p.Anchored = true; p.Name = n; p.Size = V(1, 1, 1); p.CanCollide = true; p.Position = V(0, 3000, 0); p.Parent = m end
	if hum ~= false then local h = new("Humanoid", m); if names == R15 then h.RigType = Enum.HumanoidRigType.R15 end end
	return m
end
local function cc(m: any) local s = ""; for _, p in m:GetChildren() do if p:IsA("BasePart") then s ..= if p.CanCollide then "1" else "0" end end; return s end
local function joint(m: any, name: string, a: any, b: any, where: any?) local j = new("Motor6D", where or a, name); j.Part0 = a; j.Part1 = b; return j end
local function tool(handle: any?): any local t = Instance.new("Tool") :: any; if handle ~= false then local h = Instance.new("Part") :: any; h.Name = "Handle"; h.Anchored = true; h.Parent = t end; return t end
local function kids(p: any) local t = {}; for _, k in p:GetChildren() do table.insert(t, k.ClassName .. ":" .. k.Name) end; return `[{table.concat(t, ",")}]` end
local function hat(name: any?): any local a = Instance.new("Accessory") :: any; local h = Instance.new("Part") :: any; h.Name = "Handle"; h.Anchored = true; h.Parent = a; local at = new("Attachment", h, name or "HatAttachment"); at.Position = V(0, -1, 0); return a end
local function done(m: any, ...) m:Destroy(); return ... end
ask("tool r15 c0 no att", function() local m = body(R15); m.Parent = workspace; local t = tool(); t.Parent = m; local w = m.RightHand:FindFirstChild("RightGrip"); return done(m, w and w.C0) end)
ask("tool r6 att", function() local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); local at = new("Attachment", m["Right Arm"], "RightGripAttachment"); at.Position = V(0, -2, 0); m.Parent = workspace; local t = tool(); t.Parent = m; return done(m, m["Right Arm"].RightGrip.C0) end)
ask("tool from storage", function() local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); m.Parent = SS; local t = tool(); t.Parent = m; m.Parent = workspace; local a = kids(m["Right Arm"]); task.wait(0.1); return done(m, a, kids(m["Right Arm"])) end)
ask("tool from storage 2", function() local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); local t = tool(); t.Parent = m; m.Parent = SS; m.Parent = workspace; local a = kids(m["Right Arm"]); task.wait(0.1); return done(m, a, kids(m["Right Arm"])) end)
ask("tool from nil 2", function() local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); local t = tool(); t.Parent = m; m.Parent = workspace; m.Parent = nil; local a = kids(m["Right Arm"]); m.Parent = workspace; return done(m, a, kids(m["Right Arm"])) end)
ask("tool rig out", function() local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); m.Parent = workspace; local t = tool(); t.Parent = m; m.Parent = SS; local a = kids(m["Right Arm"]); m.Parent = workspace; return done(m, a, kids(m["Right Arm"])) end)
ask("tool clone", function() local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); m.Parent = workspace; local t = tool(); t.Parent = m; local c = m:Clone(); local a = kids(c["Right Arm"]); c.Parent = workspace; return done(m, a, kids(c["Right Arm"]), c["Right Arm"].RightGrip.Part1 == c.Tool.Handle, c.Tool.Handle.CanCollide, done(c)) end)
ask("tool into folder", function() local f = new("Folder", workspace); local t = tool(); t.Parent = f; return done(f, kids(t.Handle)) end)
ask("tool into part", function() local f = part(); local t = tool(); t.Parent = f; return done(f, kids(t.Handle)) end)
ask("tool handle deep", function() local t = tool(false); local f = new("Folder", t); local h = new("Part", f, "Handle"); t.Parent = workspace; return done(t, kids(h)) end)
ask("tool handle later ws", function() local t = tool(false); t.Parent = workspace; local h = new("Part", t, "Handle"); return done(t, kids(h)) end)
ask("tool handle renamed", function() local t = tool(false); t.Parent = workspace; local h = new("Part", t, "Blade"); h.Name = "Handle"; return done(t, kids(h)) end)
ask("tool handle cantouch", function() local t = tool(); t.Handle.CanTouch = false; t.Parent = workspace; return done(t, kids(t.Handle)) end)
ask("tool ws norequire", function() local t = tool(); t.RequiresHandle = false; t.Parent = workspace; return done(t, kids(t.Handle)) end)
ask("tool ws clone", function() local t = tool(); t.Parent = workspace; local c = t:Clone(); return done(t, kids(c.Handle), #t:GetDescendants()) end)
ask("tool ws childadded", function() return log(function(say) local t = tool(); t.Handle.ChildAdded:Connect(function(k) say(k.Name) end); t.DescendantAdded:Connect(function(k) say("d" .. k.Name) end); t.Parent = workspace; task.wait(); t:Destroy() end) end)
ask("tool ws destroy", function() local t = tool(); t.Parent = workspace; t.Handle.TouchInterest:Destroy(); return done(t, kids(t.Handle)) end)
ask("tool ws props", function() local t = tool(); t.Parent = workspace; local k = t.Handle.TouchInterest; return done(t, k.Archivable, k.ClassName, k:IsA("Instance"), tostring(k.Parent)) end)
ask("tool two handles", function() local t = tool(); local h = new("Part", t, "Handle"); t.Parent = workspace; return done(t, kids(t:GetChildren()[1]), kids(h)) end)
ask("hopper", function() local t = Instance.new("Hat") :: any; local h = new("Part", t, "Handle"); t.Parent = workspace; return done(t, kids(h)) end)
ask("acc no hum ws rig", function() local m = body(nil, false); m.Parent = workspace; local a = hat(); a.Parent = m; return done(m, kids(a.Handle)) end)
ask("acc size", function() local m = body(); m.Parent = workspace; local a = hat(); a.Parent = m; local o = a.Handle:FindFirstChild("OriginalSize"); return done(m, o and o.Value, o and o.Archivable) end)
ask("acc r15 size", function() local m = body(R15); m.Parent = workspace; local a = hat(); a.Parent = m; return done(m, kids(a.Handle)) end)
ask("acc storage kids", function() local m = body(); new("Attachment", m.Head, "HatAttachment"); m.Parent = SS; local a = hat(); a.Parent = m; local x = kids(a.Handle); m.Parent = workspace; return done(m, x, kids(a.Handle)) end)
ask("acc nil then ws", function() local m = body(); new("Attachment", m.Head, "HatAttachment"); local a = hat(); a.Parent = m; m.Parent = workspace; return done(m, kids(a.Handle)) end)
ask("acc ws then out", function() local m = body(); new("Attachment", m.Head, "HatAttachment"); m.Parent = workspace; local a = hat(); a.Parent = m; m.Parent = SS; return done(m, kids(a.Handle)) end)
ask("acc removed", function() local m = body(); new("Attachment", m.Head, "HatAttachment"); m.Parent = workspace; local a = hat(); a.Parent = m; a.Parent = nil; return done(m, kids(a.Handle)) end)
ask("acc wrap order", function() return log(function(say) local m = body(); new("Attachment", m.Head, "HatAttachment"); m.Parent = workspace; local a = hat(); a.Handle.ChildAdded:Connect(function(k) say(k.Name) end); m.ChildAdded:Connect(function(k) say("m" .. k.Name) end); a.Parent = m; task.wait(); m:Destroy() end) end)
ask("acc three atts", function() local m = body(); new("Attachment", m.Head, "FaceAttachment"); new("Attachment", m.Head, "HatAttachment"); m.Parent = workspace; local a = hat(); new("Attachment", a.Handle, "FaceAttachment"); a.Handle.HatAttachment.Position = V(1, 0, 0); a.Parent = m; return done(m, a.Handle.AccessoryWeld.C0) end)
ask("acc addaccessory", function() local m = body(); new("Attachment", m.Head, "HatAttachment"); m.Parent = workspace; local a = hat(); m.Humanoid:AddAccessory(a); return done(m, tostring(a.Parent), kids(a.Handle)) end)
ask("acc addaccessory nil", function() local m = body(); new("Attachment", m.Head, "HatAttachment"); local a = hat(); m.Humanoid:AddAccessory(a); return done(m, tostring(a.Parent), kids(a.Handle)) end)
ask("equip tool", function() local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); m.Parent = workspace; local t = tool(); m.Humanoid:EquipTool(t); local x = kids(m["Right Arm"]); m.Humanoid:UnequipTools(); return done(m, x, tostring(t.Parent), kids(m["Right Arm"])) end)
ask("equip two", function() local m = body(); joint(m, "Right Shoulder", m.Torso, m["Right Arm"]); m.Parent = workspace; local t, u = tool(), tool(); m.Humanoid:EquipTool(t); m.Humanoid:EquipTool(u); return done(m, tostring(t.Parent), tostring(u.Parent), kids(m["Right Arm"])) end)
ask("bc one paints", function() local m = body(); local b = new("BodyColors", m); m.Head.Color = Color3.new(0, 1, 0); b.TorsoColor3 = Color3.new(1, 0, 0); return done(m, m.Head.Color, m.Torso.Color) end)
ask("bc same", function() local m = body(); local b = new("BodyColors", m); m.Head.Color = Color3.new(0, 1, 0); b.HeadColor3 = b.HeadColor3; return done(m, m.Head.Color) end)
ask("bc clone order", function() local m = body(nil, false); local b = new("BodyColors", m); b.HeadColor3 = Color3.new(1, 0, 0); new("Humanoid", m); local c = m:Clone(); return done(m, m.Head.Color, c.Head.Color) end)
ask("bc defaults", function() local b = Instance.new("BodyColors") :: any; return b.HeadColor3, b.TorsoColor3, b.LeftArmColor3, b.RightArmColor3, b.LeftLegColor3, b.RightLegColor3 end)
ask("bc deep", function() local m = body(); local f = new("Folder", m); local b = new("BodyColors", f); b.HeadColor3 = Color3.new(1, 0, 0); return done(m, m.Head.Color) end)
ask("bc out", function() local m = body(); local b = new("BodyColors", m); b.Parent = nil; b.HeadColor3 = Color3.new(1, 0, 0); return done(m, m.Head.Color) end)
ask("bc part nested", function() local m = body({}); local f = new("Folder", m); local h = part(nil, nil, f, "Head"); local b = new("BodyColors", m); return done(m, h.Color) end)
ask("clothes", function() local m = body(); new("Shirt", m); new("Pants", m); m.Parent = workspace; task.wait(0.05); return done(m, kids(m), kids(m.Torso)) end)
ask("hum descr", function() local m = body(); m.Parent = workspace; task.wait(0.1); return done(m, kids(m), kids(m.Humanoid), kids(m.Head)) end)
ask("limb r15 names", function() local m = body(R15); m.Parent = workspace; for _, p in m:GetChildren() do if p:IsA("BasePart") then p.CanCollide = not p.CanCollide end end; new("Part", m, "zz"); return done(m, cc(m)) end)
ask("limb r6 names", function() local m = body(); m.Parent = workspace; for _, p in m:GetChildren() do if p:IsA("BasePart") then p.CanCollide = not p.CanCollide end end; new("Part", m, "zz"); return done(m, cc(m)) end)
ask("limb two named", function() local m = body({ "Torso", "Left Arm", "Left Arm" }); m.Parent = workspace; return done(m, cc(m)) end)
ask("limb outside", function() local m = body(); m.Parent = workspace; m.Parent = nil; m["Left Arm"].CanCollide = true; new("Part", m, "zz"); return done(m, cc(m)) end)
end
do -- colours
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`colours: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
ask("bc", function() local m = new("Model", workspace); local h = new("Part", m, "Head"); local t = new("Part", m, "Torso"); new("Humanoid", m); local l = {}; local b = new("BodyColors", m); table.insert(l, h.Color); b.HeadColor3 = Color3.new(1, 0, 0); table.insert(l, h.Color); b.HeadColor = BrickColor.new("Bright blue"); table.insert(l, h.Color); return l, b.HeadColor3 end)
ask("bc times", function() return log(function(say) local m = new("Model", workspace); local h = new("Part", m, "Head"); local t = new("Part", m, "Torso"); new("Humanoid", m); local b = new("BodyColors", m); task.wait(); t.Changed:Connect(function(k) say("t" .. k) end); h.Changed:Connect(function(k) say("h" .. k) end); b.HeadColor3 = Color3.new(1, 0, 0); task.wait(); say("|"); b.HeadColor3 = Color3.new(1, 0, 0); task.wait(); say("|"); t.Color = Color3.new(1, 1, 0); b.HeadColor3 = Color3.new(1, 0, 1); task.wait(); say(t.Color) end) end)
end
do -- arms
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`arms: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local SS = game:GetService("ServerStorage")
local R6 = { "HumanoidRootPart", "Torso", "Head", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }
local R15 = { "HumanoidRootPart", "UpperTorso", "LowerTorso", "Head", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" }
local function body(names: any?, hum: any?, class: any?): any
	local m = new(class or "Model", nil, "Rig")
	for _, n in names or R6 do local p = Instance.new("Part") :: any; p.Anchored = true; p.Name = n; p.Size = V(1, 1, 1); p.CanCollide = true; p.Position = V(0, 3000, 0); p.Parent = m end
	if hum ~= false then local h = new("Humanoid", m); if names == R15 then h.RigType = Enum.HumanoidRigType.R15 end end
	return m
end
local function cc(m: any) local s = ""; for _, p in m:GetChildren() do if p:IsA("BasePart") then s ..= if p.CanCollide then "1" else "0" end end; return s end
local function joint(m: any, name: string, a: any, b: any, where: any?) local j = new("Motor6D", where or a, name); j.Part0 = a; j.Part1 = b; return j end
local function tool(handle: any?): any local t = Instance.new("Tool") :: any; if handle ~= false then local h = Instance.new("Part") :: any; h.Name = "Handle"; h.Anchored = true; h.Parent = t end; return t end
local function kids(p: any) local t = {}; for _, k in p:GetChildren() do table.insert(t, k.ClassName .. ":" .. k.Name) end; return `[{table.concat(t, ",")}]` end
local function hat(name: any?): any local a = Instance.new("Accessory") :: any; local h = Instance.new("Part") :: any; h.Name = "Handle"; h.Anchored = true; h.Parent = a; local at = new("Attachment", h, name or "HatAttachment"); at.Position = V(0, -1, 0); return a end
local function done(m: any, ...) m:Destroy(); return ... end
local function at() local t = CS:GetAllTags(); table.sort(t); return table.concat(t, ",") end
ask("tgC", function() local c = CS:GetInstanceAddedSignal("tgC"):Connect(function(i) end) local m = Instance.new("Model") for i = 1, 3 do local f = new("Folder", m, "f" .. i) f:AddTag("tgC") end m:Clone().Parent = workspace task.wait(0.02) c:Disconnect(); local a = at(); workspace.Model:Destroy(); return a, at() end)
ask("tgR", function() local c = CS:GetInstanceAddedSignal("tgR"):Connect(function(i) end) local d = CS:GetInstanceRemovedSignal("tgR"):Connect(function(i) end) local p = part() p:AddTag("tgR") task.wait(0.02) p.Parent = SS task.wait(0.02) p:Destroy() task.wait(0.02) c:Disconnect() d:Disconnect(); return at() end)
ask("removed only", function() local d = CS:GetInstanceRemovedSignal("tgQ"):Connect(function(i) end); return at() end)
ask("quick", function() local c = CS:GetInstanceAddedSignal("tgV"):Connect(function(i) end); c:Disconnect(); local a = at(); local p = part(); p:AddTag("tgV"); p:Destroy(); return a, at() end)
ask("quick 2", function() local c = CS:GetInstanceAddedSignal("tgW"):Connect(function(i) end); local p = part(); p:AddTag("tgW"); c:Disconnect(); p:Destroy(); return at() end)
ask("quick 3", function() local c = CS:GetInstanceAddedSignal("tgX"):Connect(function(i) end); local p = part(); p:AddTag("tgX"); p:Destroy(); c:Disconnect(); return at() end)
ask("quick 4", function() local c = CS:GetInstanceAddedSignal("tgY"):Connect(function(i) end); local p = part(); p:AddTag("tgY"); c:Disconnect(); p:Destroy(); CS:GetInstanceAddedSignal("tgY"); return at() end)
for _, names in { { "RightHand" }, { "HumanoidRootPart", "RightHand" }, { "UpperTorso", "RightHand" }, { "UpperTorso", "LowerTorso", "RightHand" }, { "HumanoidRootPart", "UpperTorso", "RightHand" }, { "RightLowerArm", "RightHand" }, { "UpperTorso", "RightUpperArm", "RightLowerArm", "RightHand" }, { "HumanoidRootPart", "UpperTorso", "LowerTorso", "Head", "RightHand" }, { "Head", "RightHand" }, { "LowerTorso", "RightHand" } } do
	ask("hand " .. table.concat(names, " "), function() local m = body(names, false); local h = new("Humanoid", m); h.RigType = Enum.HumanoidRigType.R15; m.Parent = workspace; local t = tool(); t.Parent = m; task.wait(0.05); return done(m, m.RightHand:FindFirstChild("RightGrip") ~= nil) end)
end
ask("hand r15 body", function() local m = body(R15); m.Parent = workspace; local t = tool(); t.Parent = m; return done(m, m.RightHand:FindFirstChild("RightGrip") ~= nil) end)
ask("hand late rig", function() local m = body(R15, false); m.Parent = workspace; local h = new("Humanoid", m); h.RigType = Enum.HumanoidRigType.R15; local t = tool(); t.Parent = m; return done(m, m.RightHand:FindFirstChild("RightGrip") ~= nil) end)
ask("hand att only", function() local m = body({ "RightHand" }, false); new("Attachment", m.RightHand, "RightGripAttachment"); local h = new("Humanoid", m); h.RigType = Enum.HumanoidRigType.R15; m.Parent = workspace; local t = tool(); t.Parent = m; return done(m, m.RightHand:FindFirstChild("RightGrip") ~= nil) end)
end
