-- Whether a property was changed, how it is put back, and many parts moved at once.
for _, k in { "Size", "Anchored", "Name", "Parent", "ClassName", "Position", "CFrame", "Color", "BrickColor", "Material", "Mass", "Nope", "Touched", "Destroy", "size", "Orientation", "CollisionGroup", "Archivable", "BackSurface", "PivotOffset" } do
	ask(`{k} of a fresh part`, function() return Instance.new("Part"):IsPropertyModified(k) end)
	ask(`{k} put back`, function()
		local p = Instance.new("Part"); p.Size = V(1, 2, 3); p.Anchored = true; p.Name = "a"; p.Position = V(1, 1, 1); p.Color = Color3.new(1, 0, 0); p.CollisionGroup = "Default"; p.Archivable = false
		p.Parent = new("Folder")
		local heard = {}; p.Changed:Connect(function(x) table.insert(heard, x) end)
		local was = p:IsPropertyModified(k); p:ResetPropertyToDefault(k); task.wait()
		return was, (p :: any)[k], p:IsPropertyModified(k), table.concat(heard, " ")
	end)
end
ask("reset nothing", function() return (Instance.new("Part") :: any):ResetPropertyToDefault() end)
ask("changed nothing", function() return (Instance.new("Part") :: any):IsPropertyModified() end)
ask("changed 5", function() return (Instance.new("Part") :: any):IsPropertyModified(5) end)
ask("back by hand", function() local p = Instance.new("Part"); p.Anchored = true; p.Anchored = false; p.Size = V(1, 2, 3); p.Size = V(4, 1.2, 2); return p:IsPropertyModified("Anchored"), p:IsPropertyModified("Size") end)
for _, class in { "Sound", "Humanoid", "Frame", "TextLabel", "ParticleEmitter", "PointLight", "Model", "Folder", "NumberValue", "Attachment", "Weld" } do
	ask(`a fresh {class}`, function()
		local i, all = Instance.new(class) :: any, {}
		for _, k in { "Volume", "SoundId", "Health", "MaxHealth", "WalkSpeed", "BackgroundTransparency", "Size", "Position", "Text", "Font", "Rate", "Lifetime", "Range", "Brightness", "Value", "CFrame", "C0", "Enabled", "Name" } do
			local ok, v = pcall(function() return i:IsPropertyModified(k) end)
			if ok then table.insert(all, `{k}={v}`) end
		end
		return table.concat(all, " ")
	end)
end
local W = workspace :: any
for _, mode in { "none", "FireAllEvents", "FireCFrameChanged" } do
	local function move(parts, places) W:BulkMoveTo(parts, places, if mode == "none" then nil else Enum.BulkMoveMode[mode]) end
	ask(`many moved, {mode}`, function()
		local a, b = part(nil, nil, nil, "a"), part(nil, nil, nil, "b"); local kid = part(nil, nil, a, "kid"); local at = new("Attachment", a)
		local heard = {}
		for _, p in { a, b, kid } do
			p.Changed:Connect(function(k) table.insert(heard, p.Name .. "." .. k) end)
			for _, k in { "CFrame", "Position", "Orientation" } do p:GetPropertyChangedSignal(k):Connect(function() table.insert(heard, p.Name .. ":" .. k) end) end
		end
		move({ a, b }, { C(1, 3000, 0), C(2, 3000, 0) * A(0, 1, 0) }); task.wait()
		local first = table.concat(heard, " "); table.clear(heard)
		move({ a }, { C(1, 3000, 0) }); task.wait(); local same = table.concat(heard, " "); table.clear(heard)
		move({ a, a }, { C(5, 3000, 0), C(6, 3000, 0) }); task.wait()
		return first, same, table.concat(heard, " "), a.Position, kid.Position, at.WorldPosition
	end)
end
local function moves(name: string, f: (any, any, any) -> ()) ask(`many moved: {name}`, function() local a, b, m = part(nil, nil, nil, "a"), part(nil, nil, nil, "b"), new("Model", workspace); local ok, why = pcall(f, a, b, m); return ok, if ok then "" else (string.gsub(tostring(why), "^.-:%d+: ", "")), a.CFrame, b.Position end) end
moves("fewer places", function(a, b) W:BulkMoveTo({ a, b }, { C(1, 1, 1) }) end)
moves("more places", function(a) W:BulkMoveTo({ a }, { C(2, 1, 1), C(3, 1, 1) }) end)
moves("a model", function(a, _, m) W:BulkMoveTo({ a, m }, { C(4, 1, 1), C(3, 1, 1) }) end)
moves("a number", function(a) W:BulkMoveTo({ a, 5 }, { C(4, 1, 1), C(3, 1, 1) }) end)
moves("to a number", function(a, b) W:BulkMoveTo({ a, b }, { C(7, 1, 1), 5 }) end)
moves("to a vector", function(a) W:BulkMoveTo({ a }, { V(7, 1, 1) }) end)
moves("nothing", function() W:BulkMoveTo() end)
moves("nowhere", function(a) W:BulkMoveTo({ a }) end)
moves("none", function() W:BulkMoveTo({}, {}) end)
moves("a hole", function(a, b) W:BulkMoveTo({ a, nil, b }, { C(8, 1, 1), C(9, 1, 1), C(9, 2, 1) }) end)
moves("a hole in both", function(a, b) W:BulkMoveTo({ a, nil, b }, { C(8, 1, 1), nil, C(9, 2, 1) }) end)
moves("a hole in the places", function(a, b) W:BulkMoveTo({ a, b, a }, { C(8, 1, 1), nil, C(9, 2, 1) }) end)
moves("by the numbers 1 and 3", function(a, b) W:BulkMoveTo({ [1] = a, [3] = b }, { [1] = C(8, 1, 1), [3] = C(9, 2, 1) }) end)
moves("by the numbers 1 and 3, to two", function(a, b) W:BulkMoveTo({ [1] = a, [3] = b }, { C(8, 1, 1), C(9, 2, 1) }) end)
moves("mode by name", function(a) W:BulkMoveTo({ a }, { C(8, 2, 1) }, "FireAllEvents") end)
moves("mode x", function(a) W:BulkMoveTo({ a }, { C(8, 2, 1) }, "x") end)
moves("mode 5", function(a) W:BulkMoveTo({ a }, { C(8, 2, 1) }, 5) end)
moves("outside", function(a) a.Parent = nil; W:BulkMoveTo({ a }, { C(8, 2, 1) }) end)
moves("destroyed", function(a) a:Destroy(); W:BulkMoveTo({ a }, { C(8, 2, 1) }) end)
moves("bent", function(a) W:BulkMoveTo({ a }, { C(8, 2, 1, 2, 0, 0, 0, 1, 0, 0, 0, 1) }) end)
moves("by a WorldModel", function(a, _, m) (new("WorldModel", m) :: any):BulkMoveTo({ a }, { C(8, 2, 9) }) end)
do
	local P, C = part(), CFrame.new(1, 2, 3)
	for _, c in {
		{ "none"}, { "nil nil", nil, nil}, { "list nil", {}, nil}, { "nil list", nil, {}}, { "x y", "x", "y"}, { "inst inst", W, W}, { "x list", "x", {}}, { "list x", {}, "x"},
		{ "dict list", {a = P}, {}}, { "dict dict", {a = P}, {a = C}}, { "part, x", {P}, "x"}, { "1, x", {1}, "x"}, { "1, dict", {1}, {a = 1}}, { "1, none", {1}, {}}, { "part, none", {P}, {}},
		{ "none, frame", {}, {C}}, { "vector, none", {Vector3.one}, {}}, { "inst list", W, {}}, { "inst nil", W, nil}, { "nil inst", nil, W}, { "key list", Enum.KeyCode.A, {}}, { "list key", {}, Enum.KeyCode.A},
		{ "vec list", Vector3.one, {}}, { "list vec", {}, Vector3.one}, { "fn list", print, {}}, { "list fn", {}, print}, { "5 list", 5, {}}, { "list 5", {}, 5}, { "true list", true, {}}, { "frame list", C, {}}, { "list frame", {}, C},
		{ "xyz", "x", "y", "z"}, { "1 none z", {1}, {}, "z"}, { "part none z", {P}, {}, "z"}, { "part 5 z", {P}, {5}, "z"}, { "part x", {P}, { "x"}}, { "part key", {P}, {Enum.KeyCode.A}}, { "part inst", {P}, {W}}, { "part table", {P}, {{}}}, { "part fn", {P}, {print}}, { "part true", {P}, {true}},
		{ "mode .5", {P}, {C}, 0.5}, { "mode key", {P}, {C}, Enum.KeyCode.A}, { "mode inst", {P}, {C}, W}, { "mode 1", {P}, {C}, 1}, { "mode table", {P}, {C}, {}}, { "mode fn", {P}, {C}, print}, { "mode vec", {P}, {C}, Vector3.one},
		{ "1st 1", {1, P}, {C, C}}, { "2nd true", {P, true}, {C, C}}, { "2nd key", {P, Enum.KeyCode.A}, {C, C}}, { "2nd table", {P, {}}, {C, C}}, { "mixed", {P, a = P}, {C}}, { "folder", {P, W}, {C, 5}}, { "5 first", {P, W}, {5, C}},
	} :: any do
		ask(`moved by {c[1]}`, function()
			if c[1] == "none" then W:BulkMoveTo() elseif c[1] == "list nil" or c[1] == "inst nil" or c[1] == "nil nil" then W:BulkMoveTo(c[2], nil) else W:BulkMoveTo(c[2], c[3], c[4]) end
			return "done"
		end)
	end
end
