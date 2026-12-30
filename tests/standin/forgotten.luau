-- What a server forgets: an Instance that no script holds any more, and that isn't in the world, is cleared away with the
-- rest of Luau's memory, and whoever only names it then has nil there. The questions make garbage until a mark is gone.
local function told(v: any): string
	return if typeof(v) == "Instance" then `{v.ClassName} {v.Name}` else tostring(v)
end
local function answer(name: string, f): string
	local r = table.pack(pcall(f))
	local out = {}
	for n = 2, r.n do
		table.insert(out, told(r[n]))
	end
	return `{name} = {if r[1] then "" else "stops: "}{table.concat(out, ", ")}`
end
local function ask(name: string, f)
	print(answer(name, f))
end
local function new(class: string, parent: any?, name: string?): any
	local i: any = Instance.new(class :: any)
	i.Name = name or i.Name
	i.Parent = parent
	return i
end

-- Fills memory until what nobody holds was cleared away several times over.
local function clear_away()
	for _ = 1, 3 do
		local mark: any = setmetatable({ {} }, { __mode = "v" })
		for _ = 1, 60 do
			local s
			for i = 1, 40000 do
				s = { i, i * 2, tostring(i) }
			end
			task.wait()
			if mark[1] == nil then
				break
			end
		end
	end
end
-- Makes something, asks at once, and asks again once memory was cleared. Memory may be cleared by chance between the two
-- first: then a mark that nobody holds is gone too, and it is made and asked again.
local waits: { () -> () } = {}
local function later(name: string, make: () -> () -> ...any)
	local ok, look: any, said: string
	repeat
		local mark: any = setmetatable({ {} }, { __mode = "v" })
		ok, look = pcall(make)
		if not ok then
			print(`{name} = can't be made: {look}`)
			return
		end
		said = answer(`{name}, at once`, look)
	until mark[1] ~= nil
	print(said)
	table.insert(waits, function()
		ask(`{name}, later`, look)
	end)
end

-- What names another thing, and whether it holds it: all that Roblox lets a script set.
for _, row in {
	{ "ObjectValue", "Value", "Part" }, { "Weld", "Part0", "Part" }, { "Weld", "Part1", "Part" }, { "Motor6D", "Part0", "Part" },
	{ "Motor6D", "Part1", "Part" }, { "WeldConstraint", "Part0", "Part" }, { "WeldConstraint", "Part1", "Part" },
	{ "NoCollisionConstraint", "Part0", "Part" }, { "NoCollisionConstraint", "Part1", "Part" }, { "Beam", "Attachment0", "Attachment" },
	{ "Beam", "Attachment1", "Attachment" }, { "Trail", "Attachment0", "Attachment" }, { "Trail", "Attachment1", "Attachment" },
	{ "AlignPosition", "Attachment0", "Attachment" }, { "HingeConstraint", "Attachment1", "Attachment" }, { "LineForce", "Attachment0", "Attachment" },
	{ "PathfindingLink", "Attachment0", "Attachment" }, { "PathfindingLink", "Attachment1", "Attachment" }, { "Highlight", "Adornee", "Part" },
	{ "BillboardGui", "Adornee", "Part" }, { "SurfaceGui", "Adornee", "Part" }, { "SelectionBox", "Adornee", "Part" },
	{ "SelectionSphere", "Adornee", "Part" }, { "SurfaceSelection", "Adornee", "Part" }, { "BoxHandleAdornment", "Adornee", "Part" },
	{ "SphereHandleAdornment", "Adornee", "Part" }, { "Handles", "Adornee", "Part" }, { "ArcHandles", "Adornee", "Part" },
	{ "ParabolaAdornment", "Adornee", "Part" }, { "SelectionPartLasso", "Part", "Part" }, { "Sound", "SoundGroup", "SoundGroup" },
	{ "AudioEmitter", "PositionInstance", "Part" }, { "AudioListener", "PositionInstance", "Part" },
	{ "CompressorSoundEffect", "SideChain", "SoundGroup" }, { "Camera", "CameraSubject", "Part" }, { "ViewportFrame", "CurrentCamera", "Camera" },
	{ "TextButton", "NextSelectionUp", "TextButton" }, { "TextButton", "NextSelectionDown", "TextButton" },
	{ "TextButton", "NextSelectionLeft", "TextButton" }, { "TextButton", "NextSelectionRight", "TextButton" },
	{ "TextButton", "SelectionImageObject", "Frame" }, { "TextButton", "HoverHapticEffect", "HapticEffect" },
	{ "TextButton", "PressHapticEffect", "HapticEffect" }, { "TextLabel", "RootLocalizationTable", "LocalizationTable" },
	{ "ScreenGui", "RootLocalizationTable", "LocalizationTable" }, { "ProximityPrompt", "RootLocalizationTable", "LocalizationTable" },
	{ "ControllerManager", "ActiveController", "GroundController" }, { "ControllerManager", "ClimbSensor", "ControllerPartSensor" },
	{ "ControllerManager", "GroundSensor", "ControllerPartSensor" }, { "ControllerManager", "RootPart", "Part" },
	{ "ControllerPartSensor", "SensedPart", "Part" }, { "DragDetector", "ReferenceInstance", "Part" }, { "UIDragDetector", "BoundingUI", "Frame" },
	{ "UIDragDetector", "ReferenceUIInstance", "Frame" }, { "FloorWire", "From", "Part" }, { "FloorWire", "To", "Part" },
	{ "Humanoid", "WalkToPart", "Part" }, { "IKControl", "ChainRoot", "Part" }, { "IKControl", "EndEffector", "Part" }, { "IKControl", "Pole", "Part" },
	{ "IKControl", "Target", "Part" }, { "InputActionLabel", "InputAction", "InputAction" }, { "InputBinding", "UIButton", "TextButton" },
	{ "InputBinding", "UIModifier", "TextButton" }, { "Wire", "SourceInstance", "AudioPlayer" }, { "Wire", "TargetInstance", "AudioDeviceOutput" },
	{ "RocketPropulsion", "Target", "Part" }, { "StyleDerive", "StyleSheet", "StyleSheet" }, { "StyleLink", "StyleSheet", "StyleSheet" },
	{ "TextChannelWindow", "Target", "TextChannel" }, { "Bone", "Parent", "Part" }, { "Animation", "Parent", "Folder" }, { "Part", "Parent", "Model" },
	{ "Attachment", "Parent", "Part" }, { "UICorner", "Parent", "Frame" }, { "Sound", "Parent", "Folder" }, { "Humanoid", "Parent", "Model" },
	{ "Script", "Parent", "Folder" }, { "Tool", "Parent", "Backpack" }, { "AccessoryDescription", "Instance", "Part" },
	{ "BodyPartDescription", "Instance", "Part" }, { "HumanoidRigDescription", "Root", "Part" }, { "DigitsRigDescription", "Index1", "Part" },
	{ "CustomEventReceiver", "Source", "Part" }, { "AudioWindSynthesizer", "PositionInstance", "Part" },
} do
	local class, key, of = row[1], row[2], row[3]
	later(`{class}.{key}`, function()
		local i = new(class)
		i[key] = new(of, nil, "named")
		return function()
			return i[key]
		end
	end)
end
for _, row in { { "ObjectValue", "Value", "Part" }, { "Weld", "Part0", "Part" }, { "Beam", "Attachment0", "Attachment" }, { "SurfaceGui", "Adornee", "Part" }, { "Highlight", "Adornee", "Part" } } do
	local class, key, of = row[1], row[2], row[3]
	for _, where in { "loose", "in the world" } do
		later(`{class}.{key} of one {where}`, function()
			local i = new(class, if where == "loose" then nil else workspace)
			i[key] = new(of, nil, "named")
			return function()
				return i[key]
			end
		end)
		later(`{class}.{key} of one {where}, held by a list`, function()
			local i = new(class, if where == "loose" then nil else workspace)
			local list = { new(of, nil, "named") }
			i[key] = list[1]
			return function()
				return i[key], #list
			end
		end)
		later(`{class}.{key} of one {where}, held by the world`, function()
			local i = new(class, if where == "loose" then nil else workspace)
			i[key] = new(of, workspace, "named")
			return function()
				return i[key]
			end
		end)
	end
end
for _, row in { { "GuiService", "SelectedObject", "TextButton" }, { "SoundService", "ListenerObject", "Part" }, { "Workspace", "CurrentCamera", "Camera" }, { "TextChatService", "ChatInputBarConfiguration", "TextChannel" } } do
	local service, key, of = row[1], row[2], row[3]
	later(`{service}.{key}`, function()
		local s: any = game:GetService(service :: any)
		if service == "TextChatService" then
			s, key = s:FindFirstChildOfClass("ChatInputBarConfiguration"), "TargetTextChannel"
		end
		s[key] = new(of, nil, "named")
		return function()
			return s[key]
		end
	end)
end

-- Families: a parent holds its children, no child holds its parent.
later("a grandchild's line", function()
	local c = new("Part", new("Model", new("Folder")))
	return function()
		return c.Parent, if c.Parent then c.Parent.Parent else nil, c:GetFullName(), c:FindFirstAncestorWhichIsA("Folder")
	end
end)
later("a child whose parent is held", function()
	local a = new("Folder")
	new("Part", new("Model", a))
	return function()
		return #a:GetChildren(), #a:GetDescendants(), a:FindFirstChild("Part", true)
	end
end)
later("a child held, and its brother", function()
	local a = new("Folder")
	local kept = new("Part", a, "kept")
	new("Part", a, "brother")
	return function()
		return kept.Parent, if kept.Parent then #kept.Parent:GetChildren() else nil
	end
end)
later("PrimaryPart in the model", function()
	local m = new("Model")
	m.PrimaryPart = new("Part", m)
	return function()
		return m.PrimaryPart, #m:GetChildren()
	end
end)
later("a destroyed thing's name", function()
	local v, p = new("ObjectValue"), new("Part", workspace, "gone")
	v.Value = p
	p:Destroy()
	return function()
		return v.Value
	end
end)
later("one taken out of the world", function()
	local v, p = new("ObjectValue"), new("Part", workspace, "taken")
	v.Value = p
	p.Parent = nil
	return function()
		return v.Value
	end
end)
later("a clone's name for its brother", function()
	local f = new("Folder")
	new("ObjectValue", f).Value = new("Part", f)
	local copy = f:Clone()
	return function()
		return copy:FindFirstChildOfClass("ObjectValue").Value
	end
end)
later("a child removed that a value names", function()
	local f = new("Folder")
	local v = new("ObjectValue", f)
	v.Value = new("Part", f)
	v.Value.Parent = nil
	return function()
		return v.Value, #f:GetChildren()
	end
end)

-- What else keeps one.
later("a Tween's thing", function()
	local t: any = game:GetService("TweenService"):Create(new("NumberValue"), TweenInfo.new(1), { Value = 1 })
	return function()
		return t.Instance
	end
end)
-- One that plays, and one that did: with whom does a tween or its thing stay?
for _, holds in { "the tween", "the thing", "both", "neither" } do
	for _, state in { "plays", "is over", "is paused", "is cancelled", "waits its delay" } do
		later(`a tween that {state}, held: {holds}`, function()
			local thing, told, ended = new("NumberValue"), 0, "not over"
			local long = if state == "is over" then 0.03 else 30
			local t: any = game:GetService("TweenService"):Create(thing, TweenInfo.new(long, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, if state == "waits its delay" then 30 else 0), { Value = 1 })
			thing.Changed:Connect(function()
				told += 1
			end)
			t.Completed:Connect(function(how: any)
				ended = how.Name
			end)
			t:Play()
			task.wait(0.1)
			if state == "is paused" then
				t:Pause()
			elseif state == "is cancelled" then
				t:Cancel()
			end
			task.wait(0.1)
			local keeps = { t = if holds == "the tween" or holds == "both" then t else nil, thing = if holds == "the thing" or holds == "both" then thing else nil }
			return function()
				local before = told
				task.wait(0.1)
				return if keeps.t then keeps.t.Instance else "?", if keeps.t then keeps.t.PlaybackState.Name else "?",
					if keeps.thing then keeps.thing.Value > 0 else "?", told > before, ended
			end
		end)
	end
end
later("a tween whose thing went before its end", function()
	local t: any, over = game:GetService("TweenService"):Create(new("NumberValue"), TweenInfo.new(8), { Value = 1 }), "not over"
	t.Completed:Connect(function(how: any)
		over = how.Name
	end)
	t:Play()
	local began, asked = os.clock(), false
	return function()
		if asked then
			task.wait(math.max(0, 8.5 - (os.clock() - began)))
		end
		asked = true
		return t.Instance, t.PlaybackState.Name, over
	end
end)
for _, call in { "Play", "Pause", "Cancel" } do
	later(`a tween whose thing went, then {call}`, function()
		local t: any = game:GetService("TweenService"):Create(new("NumberValue"), TweenInfo.new(0.05), { Value = 1 })
		local asked = false
		return function()
			if not asked then
				asked = true
				return t.PlaybackState.Name
			end
			t[call](t)
			local now = t.PlaybackState.Name
			task.wait(0.3)
			return now, t.PlaybackState.Name
		end
	end)
end
later("a thing that a script's own tween moves in the world", function()
	local part, told = new("Part", workspace), 0
	part.Changed:Connect(function()
		told += 1
	end)
	game:GetService("TweenService"):Create(part, TweenInfo.new(30), { Transparency = 1 }):Play()
	return function()
		local before = told
		task.wait(0.1)
		return told > before
	end
end)
later("a filter's thing", function()
	local r: any = RaycastParams.new()
	r.FilterDescendantsInstances = { new("Part") }
	return function()
		return #r.FilterDescendantsInstances
	end
end)
later("a tagged loose thing", function()
	game:GetService("CollectionService"):AddTag(new("Part"), "forgotten")
	return function()
		return #game:GetService("CollectionService"):GetTagged("forgotten")
	end
end)
local heard = 0
later("a value whose own handler names it", function()
	local v, named = new("ObjectValue"), new("Folder", nil, "names itself")
	named.ChildAdded:Connect(function()
		heard += 1
		return named.Name
	end)
	v.Value = named
	return function()
		return v.Value
	end
end)
later("a value whose own handler doesn't", function()
	local v, named = new("ObjectValue"), new("Folder", nil, "is heard")
	named.ChildAdded:Connect(function()
		heard += 1
	end)
	v.Value = named
	return function()
		return v.Value
	end
end)
later("a value that a held connection hears", function()
	local v, named = new("ObjectValue"), new("Folder", nil, "is heard")
	local c = named.ChildAdded:Connect(function()
		heard += 1
	end)
	v.Value = named
	return function()
		return v.Value, c.Connected
	end
end)
later("a value whose event is held", function()
	local v, named = new("ObjectValue"), new("Folder", nil, "has an event")
	local e = named.ChildAdded
	v.Value = named
	return function()
		return v.Value, tostring(e)
	end
end)
later("a value that a waiting thread names", function()
	local v, named = new("ObjectValue"), new("Folder", nil, "is waited for")
	v.Value = named
	task.spawn(function()
		task.wait(1000)
		heard += #named.Name
	end)
	return function()
		return v.Value
	end
end)
later("a value whose event a thread waits for", function()
	local v, named = new("ObjectValue"), new("Folder", nil, "is waited for")
	v.Value = named
	task.spawn(function()
		named.ChildAdded:Wait()
	end)
	return function()
		return v.Value
	end
end)
later("a value that Debris will take", function()
	local v, named = new("ObjectValue"), new("Folder", nil, "is to go")
	v.Value = named
	game:GetService("Debris"):AddItem(named, 1000)
	return function()
		return v.Value
	end
end)
later("an attribute of a thing named", function()
	local v = new("ObjectValue")
	v.Value = new("Folder")
	v.Value:SetAttribute("a", 5)
	return function()
		return if v.Value then v.Value:GetAttribute("a") else nil
	end
end)
later("a value that is told when it is forgotten", function()
	local v, said = new("ObjectValue"), 0
	v.Value = new("Folder")
	v:GetPropertyChangedSignal("Value"):Connect(function()
		said += 1
	end)
	return function()
		return v.Value, said
	end
end)
later("a child that is told when its parent goes", function()
	local child, said = new("Part", new("Folder")), 0
	child.AncestryChanged:Connect(function()
		said += 1
	end)
	return function()
		return child.Parent, said
	end
end)

-- Weak tables. A script's hold on a thing in the world is its own: the world keeps the thing, not the table's line.
for _, mode in { "k", "v", "kv" } do
	for _, where in { "loose", "in the world" } do
		later(`a weak table "{mode}", {where}`, function()
			local w: any = setmetatable({}, { __mode = mode })
			local i = new("Part", if where == "loose" then nil else workspace)
			if mode == "v" then
				w[1] = i
			elseif mode == "k" then
				w[i] = 1
			else
				w[i] = i
			end
			return function()
				return next(w) ~= nil
			end
		end)
	end
end
later("a weak table for one that a list holds", function()
	local i = new("Part", workspace)
	local w: any, list = setmetatable({ [i] = 1 }, { __mode = "k" }), { i }
	return function()
		return next(w) ~= nil, #list
	end
end)
later("a weak table for a service", function()
	local w: any = setmetatable({ [game:GetService("Lighting")] = 1 }, { __mode = "k" })
	return function()
		return next(w) ~= nil
	end
end)
later("a weak table for one whose handler names it", function()
	local i = new("Folder", workspace)
	i.ChildAdded:Connect(function()
		heard += #i.Name
	end)
	local w: any = setmetatable({ [i] = 1 }, { __mode = "k" })
	return function()
		return next(w) ~= nil
	end
end)
later("a weak table for one whose handler doesn't", function()
	local i = new("Folder", workspace)
	i.ChildAdded:Connect(function()
		heard += 1
	end)
	local w: any = setmetatable({ [i] = 1 }, { __mode = "k" })
	return function()
		return next(w) ~= nil
	end
end)
later("a table that isn't weak", function()
	local w: any = { [new("Part", nil, "strong")] = 1 }
	return function()
		return next(w)
	end
end)
later("an event of its own in a weak table", function()
	local e = new("BindableEvent")
	e.Event:Connect(function()
		heard += 1
	end)
	local w: any = setmetatable({ e }, { __mode = "v" })
	return function()
		return w[1] ~= nil
	end
end)
later("an event of its own whose handler names it", function()
	local e = new("BindableEvent")
	e.Event:Connect(function()
		heard += #e.Name
	end)
	local w: any = setmetatable({ e }, { __mode = "v" })
	return function()
		return w[1] ~= nil
	end
end)
-- One that takes nothing from around it is made once, and its own program holds it.
later("a function that takes nothing from around it", function()
	local w: any = setmetatable({ function() return 3 end }, { __mode = "v" })
	return function()
		return w[1] ~= nil
	end
end)
later("a function that takes something", function()
	local with = {}
	local w: any = setmetatable({ function() return with end }, { __mode = "v" })
	return function()
		return w[1] ~= nil
	end
end)

clear_away()
for _, look in waits do
	look()
end
