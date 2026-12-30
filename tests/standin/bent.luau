-- What each thing keeps of a frame that is stretched, bent, mirrored, flat or no number at all, and of the sign of a zero.
local function all(c: any): string
	local t = { c:GetComponents() }
	for i, n in t do t[i] = if n ~= n then "nan" elseif math.abs(n) < 1e-7 and n ~= 0 then "~0" else string.format("%.6g", n) end
	return table.concat(t, " ")
end
local turned = C(1, 2, 3) * A(0.3, 0.2, 0.1)
local shapes = {
	{ "flat", 0, 0, 0, 0, 0, 0, 0, 0, 0 }, { "no x", 0, 0, 1, 0, 1, 0, 0, 0, 0 }, { "no y", 1, 0, 0, 0, 0, 0, 0, 0, 1 }, { "no z", 1, 0, 0, 0, 1, 0, 0, 0, 0 },
	{ "x is y", 1, 1, 0, 0, 0, 0, 0, 0, 1 }, { "x is z", 1, 0, 1, 0, 1, 0, 0, 0, 0 }, { "y is z", 1, 0, 0, 0, 1, 1, 0, 0, 0 },
	{ "short x", 9e-5, 0, 0, 0, 1, 0, 0, 0, 1 }, { "short y", 1, 0, 0, 0, 9e-5, 0, 0, 0, 1 }, { "short z", 1, 0, 0, 0, 1, 0, 0, 0, 9e-5 }, { "a longer x", 1.1e-4, 0, 0, 0, 1, 0, 0, 0, 1 },
	{ "small", 0.01, 0, 0, 0, 0.01, 0, 0, 0, 0.01 }, { "tiny", 1e-20, 0, 0, 0, 1e-20, 0, 0, 0, 1e-20 }, { "huge", 1e20, 0, 0, 0, 1e20, 0, 0, 0, 1e20 },
	{ "mirrored", -1, 0, 0, 0, 1, 0, 0, 0, 1 }, { "mirrored z", 1, 0, 0, 0, 1, 0, 0, 0, -1 }, { "mirrored thrice", -1, 0, 0, 0, -1, 0, 0, 0, -1 }, { "mirrored and turned", 0.6, 0.8, 0, 0.8, -0.6, 0, 0, 0, 1 },
	{ "mirrored and stretched", -2, 0, 0, 0, 1, 0, 0, 0, 1 }, { "swapped", 0, 1, 0, 1, 0, 0, 0, 0, 1 }, { "zeros below 0", 1, -0, -0, -0, 1, -0, -0, -0, 1 }, { "one zero below 0", 1, 0, 0, 0, 1, 0, 0, -0, 1 },
	{ "a quarter with zeros below 0", 0, -0, 1, 0, 1, -0, -1, -0, 0 }, { "mirrored with zeros below 0", -1, -0, 0, 0, 1, 0, -0, 0, 1 }, { "nearly, with a zero below 0", 1, -0, 0, 0, 0.999999, 0, 0, 0, 1 },
	{ "slightly mirrored", -1, 1e-6, 0, 0, 1, 0, 0, 0, 1 }, { "bent", 1, 0.3, 0, 0, 1, 0.2, 0, 0, 1 }, { "bent and mirrored", 1, 0.3, 0, 0, 1, 0.2, 0, 0, -1 },
	{ "a little bent", 1, 2e-5, 0, 0, 1, 0, 0, 0, 1 }, { "hardly bent", 1, 4e-6, 0, 0, 1, 0, 0, 0, 1 }, { "least bent", 1, 4e-7, 0, 0, 1, 0, 0, 0, 1 },
} :: { any }
local keeps: { any } = {
	{ "an attachment", function(c) local a = new("Attachment", part(turned)); a.CFrame = turned; a.CFrame = c; return a.CFrame end },
	{ "a fresh attachment", function(c) local a = Instance.new("Attachment"); a.CFrame = c; return a.CFrame end },
	{ "an attachment in the world", function(c) local a = new("Attachment", part(turned)); a.CFrame = turned; a.WorldCFrame = c; return a.CFrame end },
	{ "a bone", function(c) local b = new("Bone", part(turned)); b.CFrame = turned; b.CFrame = c; return b.CFrame end },
	{ "a part", function(c) local p = part(turned); p.CFrame = c; return p.CFrame end },
	{ "a part nowhere", function(c) local p = Instance.new("Part"); p.CFrame = c; return p.CFrame end },
	{ "a part by its pivot", function(c) local p = part(turned); p:PivotTo(c); return p.CFrame end },
	{ "a part with others", function(c) local p = part(turned); workspace:BulkMoveTo({ p }, { c }, Enum.BulkMoveMode.FireCFrameChanged); return p.CFrame end },
	{ "a model by its pivot", function(c) local m = Instance.new("Model"); local p = part(turned, nil, m); p.Position = V(5, 5, 5); m.Parent = workspace; m:PivotTo(c); local got = p.CFrame; m:Destroy(); return got end },
	{ "a model's own pivot", function(c) local m = Instance.new("Model"); m.WorldPivot = c; return m.WorldPivot end },
	{ "a part's pivot", function(c) local p = part(turned); p.PivotOffset = c; return p.PivotOffset end },
	{ "a weld", function(c) local w = Instance.new("Weld"); w.C0 = turned; w.C0 = c; return w.C0 end },
	{ "a motor", function(c) local w = Instance.new("Motor6D"); w.C1 = turned; w.C1 = c; return w.C1 end },
	{ "a tool", function(c) local t = Instance.new("Tool"); t.Grip = turned; t.Grip = c; return t.Grip end },
	{ "a value", function(c) local v = Instance.new("CFrameValue"); v.Value = c; return v.Value end },
	{ "an attribute", function(c) local v = Instance.new("Folder"); v:SetAttribute("a", c); return v:GetAttribute("a") end },
	{ "a turner", function(c) local v = Instance.new("AlignOrientation"); v.CFrame = c; return v.CFrame end },
}
for _, keep in keeps do
	for _, s in shapes do
		ask(`{keep[1]}, {s[1]}`, function() return all(keep[2](C(7, 8, 9, table.unpack(s, 2)))) end)
	end
end
for _, way in { "Position", "Orientation", "Rotation" } do
	for _, v in { V(-0, 1, 2), V(-0, -0, -0), V(0, -0, 0), V(0, 90, 0), V(0, 180, 0), V(-90, 0, 0), V(360, 0, -360), V(0, 0, 90) } do
		ask(`a part's {way}, {v.X} {v.Y} {v.Z}`, function() local p = part(C()); (p :: any)[way] = v; return all(p.CFrame), X((p :: any)[way].X) end)
		ask(`an attachment's {way}, {v.X} {v.Y} {v.Z}`, function() local p = new("Attachment", part(C())); (p :: any)[way] = v; return all(p.CFrame), X((p :: any)[way].X) end)
	end
end
-- The same again, but for the sign of a zero.
local first = { Vector3 = function(v) return v.X end, Vector2 = function(v) return v.X end, Color3 = function(v) return v.R end, UDim2 = function(v) return v.X.Scale end, UDim = function(v) return v.Scale end, CFrame = function(v) return v.X end, NumberRange = function(v) return v.Min end, Rect = function(v) return v.Min.X end, number = function(v) return v end }
for _, case in {
	{ "NumberValue", "Value", function(z) return z end }, { "Vector3Value", "Value", function(z) return V(z, 1, 2) end }, { "CFrameValue", "Value", function(z) return C(z, 1, 2) end }, { "Color3Value", "Value", function(z) return Color3.new(z, 1, 0) end },
	{ "Part", "Position", function(z) return V(z, 1, 2) end }, { "Part", "Transparency", function(z) return z end }, { "Part", "Color", function(z) return Color3.new(z, 1, 0) end }, { "Part", "AssemblyLinearVelocity", function(z) return V(z, 1, 2) end },
	{ "Frame", "Rotation", function(z) return z end }, { "Frame", "Position", function(z) return UDim2.new(z, 1, 0, 2) end }, { "Frame", "AnchorPoint", function(z) return Vector2.new(z, 1) end }, { "UICorner", "CornerRadius", function(z) return UDim.new(z, 1) end },
	{ "ParticleEmitter", "Speed", function(z) return NumberRange.new(z, 1) end }, { "ImageLabel", "SliceCenter", function(z) return Rect.new(z, 1, 2, 2) end }, { "Attachment", "Position", function(z) return V(z, 1, 2) end }, { "Weld", "C0", function(z) return C(z, 1, 2) end },
	{ "Sound", "Volume", function(z) return z end }, { "PointLight", "Range", function(z) return z end }, { "Camera", "CFrame", function(z) return C(z, 1, 2) end },
} :: { any } do
	for _, order in { { 0, -0 }, { -0, 0 } } do
		ask(`{case[1]}.{case[2]}, {X(order[1])} then {X(order[2])}`, function()
			local i = Instance.new(case[1]) :: any
			local read = first[typeof(i[case[2]])]
			i[case[2]] = case[3](order[1]); local a = X(read(i[case[2]]))
			local fired = 0; i.Changed:Connect(function() fired += 1 end)
			i[case[2]] = case[3](order[2]); task.wait()
			return a, X(read(i[case[2]])), fired
		end)
		ask(`an attribute {typeof(case[3](0))} for {case[1]}.{case[2]}, {X(order[1])} then {X(order[2])}`, function()
			local i = Instance.new("Folder"); i:SetAttribute("a", case[3](order[1])); local v = i:GetAttribute("a") :: any
			local fired = 0; i.AttributeChanged:Connect(function() fired += 1 end)
			i:SetAttribute("a", case[3](order[2])); task.wait()
			local w = i:GetAttribute("a") :: any
			return X(first[typeof(v)](v)), X(first[typeof(w)](w)), fired
		end)
	end
end
-- What is heard of joints that go, and of a side that is turned on.
ask("joints taken out", function()
	local f = new("Folder", workspace); local a, b, c = part(V(0, 3000, 0), nil, f, "a"), part(V(0, 3004, 0), nil, f, "b"), part(V(0, 3008, 0), nil, f, "c")
	local heard = {}
	for n, two in { { a, b }, { b, c }, { a, c }, { a, nil :: any } } do
		local w = Instance.new("Weld"); w.Name = "w" .. n; w.Part0, w.Part1 = two[1], two[2]; w.Parent = f
		w.AncestryChanged:Connect(function(_, p) table.insert(heard, `{w.Name}>{p}`) end)
	end
	local gone = {}
	local watch = game.DescendantRemoving:Connect(function(d) if d:IsA("Weld") then table.insert(gone, d.Name) end end)
	workspace:UnjoinFromOutsiders({ a, b }); task.wait(); watch:Disconnect()
	local left = {}; for _, w in f:GetChildren() do if w:IsA("Weld") then table.insert(left, w.Name) end end
	table.sort(heard); table.sort(gone)
	return table.concat(heard, " "), table.concat(gone, " "), table.concat(left, " ")
end)
for _, class in { "BoxHandleAdornment", "SphereHandleAdornment", "LineHandleAdornment" } do
	ask(`{class} on both sides`, function()
		local i, heard = Instance.new(class) :: any, {}
		i:GetPropertyChangedSignal("DoubleSided"):Connect(function() table.insert(heard, "it") end)
		i.Changed:Connect(function(k) table.insert(heard, k) end)
		i.DoubleSided = true; i.DoubleSided = true; task.wait()
		return i.DoubleSided, table.concat(heard, " ")
	end)
	ask(`{class} on both sides, after it was put back`, function()
		local i, heard = Instance.new(class) :: any, {}
		pcall(function() i.DoubleSided = nil end); i.DoubleSided = true; i:ResetPropertyToDefault("DoubleSided")
		i.Changed:Connect(function(k) table.insert(heard, k) end)
		i.DoubleSided = true; i.DoubleSided = true; task.wait()
		return i.DoubleSided, table.concat(heard, " ")
	end)
end
ask("a method read twice", function()
	local v, c, w, e = V(1, 2, 3) :: any, C() :: any, Vector2.new() :: any, Instance.new("Part") :: any
	return v.Dot == v.Dot, c.Lerp == c.Lerp, w.Lerp == w.Lerp, e.Destroy == e.Destroy, e.Touched == e.Touched, e.Touched.Connect == e.Touched.Connect
end)
