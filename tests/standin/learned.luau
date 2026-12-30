-- What the questions of others (`outside.py`) showed that we had wrong, asked of a real server in our own words: which way
-- round `CFrame:Lerp` goes between two turns half a turn apart, a light without a direction, the colours of `BodyColors`, a
-- hat with no attachment, what a screen in `StarterGui` tells, `Model:MoveTo` where it does something else than it says,
-- in which order `ScaleTo` tells of what it scaled, what is told when a property with two names is put back, rays far
-- outside, and which bodies Roblox sizes by itself.
local RunService = game:GetService("RunService")
local Storage = game:GetService("ReplicatedStorage")
-- One question and its answer, which stand on both sides of the first colon.
local function answer(...: string)
	local whole = table.concat({ ... }, " ")
	local at = string.find(whole, ": ", 1, true) :: number
	print(`{string.sub(whole, 1, at - 1)} = {string.sub(whole, at + 2)}`)
end
local function text(v): string
	if typeof(v) == "Vector3" then
		return string.format("%.3f %.3f %.3f", v.X + 0, v.Y + 0, v.Z + 0):gsub("%-0%.000", "0.000") :: string
	elseif typeof(v) == "CFrame" then
		local x, y, z = v:ToOrientation()
		return `{text(v.Position)} turned {text(Vector3.new(math.deg(x), math.deg(y), math.deg(z)))}`
	elseif typeof(v) == "Instance" then
		return v.Name
	end
	return tostring(v)
end
-- What isn't known here is said, and the rest goes on.
local function read(thing: any, name: string): string
	local ok, v = pcall(function()
		return text(thing[name])
	end)
	return if ok then v else `not known: {v}`
end
local function put(thing: any, name: string, v: any): string?
	local ok, no = pcall(function()
		thing[name] = v
	end)
	return if ok then nil else `not known: {no}`
end
local function steps(n: number)
	for _ = 1, n do
		RunService.Heartbeat:Wait()
	end
end
-- What is told of a thing, by its `Changed` and by the signals of single properties.
local function told(thing: Instance, names: { string }?)
	local list = {}
	thing.Changed:Connect(function(name)
		table.insert(list, name)
	end)
	for _, name in names or {} do
		thing:GetPropertyChangedSignal(name):Connect(function()
			table.insert(list, "." .. name)
		end)
	end
	return function(): string
		steps(2)
		local said = if #list == 0 then "nothing" else table.concat(list, " ")
		table.clear(list)
		return said
	end
end

-- Half a turn, from every eighth and from slanted ones.
do
	local axes = { x = Vector3.xAxis, y = Vector3.yAxis, z = Vector3.zAxis, slant = Vector3.new(1, 2, 2).Unit, down = Vector3.new(3, -4, 0).Unit }
	for _, name in { "x", "y", "z", "slant", "down" } do
		for step = -8, 8 do
			local from = CFrame.fromAxisAngle(axes[name], math.rad(step * 22.5))
			local to = CFrame.fromAxisAngle(axes[name], math.rad(step * 22.5 + 180))
			answer(`half a turn about {name} from {step * 22.5}: there {text(from:Lerp(to, 0.25).LookVector)}, up {text(from:Lerp(to, 0.25).UpVector)}, back {text(to:Lerp(from, 0.25).LookVector)}`)
		end
	end
	for n, d in { Vector3.new(1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(1, 0, 1), Vector3.new(1, 0, -3), Vector3.new(-2, 0, 1), Vector3.new(1, 1, 0), Vector3.new(1, -2, 3) } do
		local from, to = CFrame.lookAt(Vector3.zero, d), CFrame.lookAt(Vector3.zero, -d)
		answer(`turned round {n}: {text(from:Lerp(to, 0.5).LookVector)}, back {text(to:Lerp(from, 0.5).LookVector)}`)
		local over = from * CFrame.Angles(math.pi, 0, 0)
		answer(`turned over {n}: {text(from:Lerp(over, 0.5).LookVector)}, back {text(over:Lerp(from, 0.5).LookVector)}`)
		local rolled = from * CFrame.Angles(0, 0, math.pi)
		answer(`rolled {n}: {text(from:Lerp(rolled, 0.5).UpVector)}, back {text(rolled:Lerp(from, 0.5).UpVector)}`)
	end
	-- Which way about x, where each number is exact: a zero's own sign says so.
	local function way(from, to): string
		local up = (from:Inverse() * from:Lerp(to, 0.25)).UpVector.Z
		return if up > 0.1 then "+" elseif up < -0.1 then "-" else "neither"
	end
	for n, z in { { 0, 0 }, { 0, -0 }, { -0, 0 }, { -0, -0 } } do
		answer(`exactly half a turn about x, zeros {n}: {way(CFrame.identity, CFrame.new(0, 0, 0, 1, 0, 0, 0, -1, z[1], 0, z[2], -1))}`)
	end
	for _, off in { 1e-9, 1e-7, 1e-5, 1e-3 } do
		for _, e in { off, -off } do
			answer(`nearly half a turn about x, off by {e}: {way(CFrame.identity, CFrame.new(0, 0, 0, 1, 0, 0, 0, -1, -e, 0, e, -1))}`)
		end
	end
	for _, name in { "x", "y", "z" } do
		for step = -12, 12 do
			local from = CFrame.fromAxisAngle(axes[name], math.rad(step * 15))
			answer(`half a turn about x, from {step * 15} about {name}: {way(from, from * CFrame.new(0, 0, 0, 1, 0, 0, 0, -1, 0, 0, 0, -1))}`)
		end
	end
end

-- A light with next to no direction.
do
	local frame = Instance.new("ViewportFrame")
	answer("light at first:", text(frame.LightDirection))
	for _, v in {
		Vector3.zero, Vector3.new(0.001, 0, 0), Vector3.new(0.0031, 0, 0), Vector3.new(0, -0.0032, 0), Vector3.new(0.002, 0.002, 0),
		Vector3.new(0.003, 0.002, 0), Vector3.new(0.0018, 0.0018, 0.0018), Vector3.new(0.0019, 0.0019, 0.0019), Vector3.new(4, 5, 6),
	} do
		frame.LightDirection = Vector3.new(0, 1, 0)
		frame.LightDirection = v
		answer(`light {text(v * 1000)}:`, text(frame.LightDirection * 1000))
	end
	frame.LightDirection = Vector3.new(0, 1, 0)
	steps(2)
	local says = told(frame, { "LightDirection" })
	frame.LightDirection = Vector3.zero
	answer("light to none tells:", says())
	frame.LightDirection = Vector3.zero
	answer("light to none again tells:", says())
end

local RED, GREEN, BLUE = Color3.fromRGB(230, 20, 20), Color3.fromRGB(20, 200, 20), Color3.fromRGB(20, 20, 230)
local function colour(c: Color3): string
	return if c.R > 0.5 then "red" elseif c.G > 0.5 then "green" else "blue"
end
local LIMBS = {
	R6 = { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "HumanoidRootPart" },
	R15 = { "Head", "UpperTorso", "LowerTorso", "LeftHand", "RightFoot", "HumanoidRootPart" },
}
local function person(kind: string): Humanoid
	local h = Instance.new("Humanoid")
	h.RigType = (Enum.HumanoidRigType :: any)[kind]
	return h
end
local function limb(name: string, parent: Instance, class: string?): BasePart
	local p = Instance.new(class or "Part") :: BasePart
	p.Name, p.Anchored, p.Color, p.Size, p.Position = name, true, GREEN, Vector3.new(2, 1, 1), Vector3.new(0, 300, 0)
	p.Parent = parent
	return p
end
local function body(kind: string, class: string?): Instance
	local model = Instance.new(class or "Model")
	for _, name in LIMBS[kind] do
		limb(name, model)
	end
	person(kind).Parent = model
	return model
end

-- The colours of a body.
for _, kind in { "R6", "R15" } do
	local function colours(c: Color3): BodyColors
		local b = Instance.new("BodyColors")
		for _, name in { "HeadColor3", "TorsoColor3", "LeftArmColor3", "RightArmColor3", "LeftLegColor3", "RightLegColor3" } do
			(b :: any)[name] = c
		end
		return b
	end
	local function look(model: Instance): string
		local list = {}
		for _, p in model:GetChildren() do
			if p:IsA("BasePart") then
				table.insert(list, `{p.Name} {colour(p.Color)}`)
			end
		end
		return table.concat(list, ", ")
	end
	for _, class in { "Model", "Folder", "Part", "Tool", "WorldModel", "Actor" } do
		local model = body(kind, class)
		colours(RED).Parent = model
		answer(`{kind} colours in a {class}:`, look(model))
	end
	local torso = if kind == "R6" then "Torso" else "UpperTorso"
	local model = body(kind)
	limb("Head", model)
	limb(torso, model, "WedgePart")
	colours(RED).Parent = model
	answer(`{kind} two of a name:`, look(model))
	model = Instance.new("Model")
	Instance.new("Folder", model).Name = "Head"
	Instance.new("StringValue", model).Name = torso
	limb("Head", model)
	limb(torso, model)
	person(kind).Parent = model
	local b = colours(RED)
	b.Parent = model
	answer(`{kind} behind others of its name:`, look(model))
	model:FindFirstChildOfClass("Folder"):Destroy()
	b.HeadColor3 = BLUE
	answer(`{kind} once the folder is gone:`, look(model))
end

-- Colours that leave a body paint it once more, and those near an old one tell of one name alone.
for _, kind in { "R6", "R15" } do
	for _, how in { "taken out", "destroyed", "to another", "after the Humanoid" } do
		local model, other, b = body(kind), body(kind), Instance.new("BodyColors")
		b.HeadColor3, b.TorsoColor3 = RED, RED
		b.Parent = model
		local head = model:FindFirstChild("Head") :: Part
		head.Color = GREEN
		if how == "after the Humanoid" then
			(model:FindFirstChildOfClass("Humanoid") :: Humanoid).Parent = nil
		end
		if how == "destroyed" then
			b:Destroy()
		else
			b.Parent = if how == "to another" then other else nil
		end
		answer(`{kind} colours {how}:`, colour(head.Color), colour((other:FindFirstChild("Head") :: Part).Color))
	end
end
for _, by in { "HeadColor3", "HeadColor" } do
	for _, how in { "put back", "set" } do
		local b = Instance.new("BodyColors") :: any
		local first = b.HeadColor3
		b.HeadColor3 = Color3.fromRGB(252, 234, 141)
		steps(1)
		local says = told(b)
		if how == "put back" then
			b:ResetPropertyToDefault(by)
		else
			b[by] = if by == "HeadColor3" then first else BrickColor.new("Cool yellow")
		end
		answer(`a near colour {how} by {by}:`, says(), tostring(b.HeadColor), tostring(b.HeadColor3))
	end
end

-- What a turned attachment and a pivot tell of, also where they are set to what they are.
for _, by in { "Axis", "WorldAxis", "SecondaryAxis", "WorldSecondaryAxis", "Orientation", "WorldOrientation", "Position", "WorldPosition", "CFrame", "WorldCFrame" } do
	-- By `CFrame` as it is, it tells of those axes whose last digit moved: no question for a test.
	for _, how in if by == "CFrame" then { "put back", "set" } else { "put back", "set", "set as it is" } do
		local p = Instance.new("Part")
		p.Anchored, p.CFrame, p.Parent = true, CFrame.new(0, 900, 0) * CFrame.Angles(0, 0.5, 0), workspace
		local a = Instance.new("Attachment", p) :: any
		a.CFrame = CFrame.new(1, 2, 3) * CFrame.Angles(0.3, 1, 0.2)
		steps(1)
		local says = told(a)
		local did, why = pcall(function()
			if how == "put back" then
				a:ResetPropertyToDefault(by)
			elseif how == "set as it is" then
				a[by] = a[by]
			else
				a[by] = if string.find(by, "CFrame") then CFrame.new(3, 2, 1) * CFrame.Angles(0, 0.1, 0) elseif string.find(by, "Axis") then Vector3.zAxis else Vector3.new(10, 20, 30)
			end
		end)
		answer(`an attachment {how} by {by}:`, if did then says() else why)
		p:Destroy()
	end
end
for _, count in { 0, 1 } do
	for _, how in { "put back", "set", "set as it is", "PivotTo", "PivotTo as it is" } do
		local model = Instance.new("Model")
		if count == 1 then
			Instance.new("Part", model).Anchored = true
		end
		model.WorldPivot, model.Parent = CFrame.new(1, 900, 3), workspace
		steps(1)
		local says = told(model)
		if how == "put back" then
			model:ResetPropertyToDefault("WorldPivot" :: any)
		elseif how == "PivotTo" or how == "PivotTo as it is" then
			model:PivotTo(if how == "PivotTo" then CFrame.new(5, 905, 5) else model:GetPivot())
		else
			model.WorldPivot = if how == "set" then CFrame.new(5, 905, 5) else model.WorldPivot
		end
		answer(`a pivot {how}, {count} parts:`, says())
		model:Destroy()
	end
end

-- The pivot that nobody set, beside a first part with an offset of its own.
for _, set in { "never set", "set" } do
	for name, offset in { straight = CFrame.new(), offset = CFrame.new(0.7, -0.3, 1.1) * CFrame.Angles(0, 0.9, 0.1) } do
		local model = Instance.new("Model")
		local a, b = Instance.new("Part", model), Instance.new("Part", model)
		a.Anchored, a.Size, a.CFrame = true, Vector3.new(1, 2, 3), CFrame.new(1, 50, 3) * CFrame.Angles(0.3, 0.4, 0.5)
		b.Anchored, b.Size, b.CFrame = true, Vector3.new(4, 1, 1), CFrame.new(4, 52, 1) * CFrame.Angles(-0.4, 0.23, 0.6)
		if set == "set" then
			model.WorldPivot = CFrame.new(0, 50, 0) * CFrame.Angles(0, 0.2, 0)
		end
		model.PrimaryPart, a.PivotOffset = a, offset
		answer(`WorldPivot {set}, {name}:`, text(model.WorldPivot))
		answer(`GetPivot {set}, {name}:`, text(model:GetPivot()))
		answer(`GetBoundingBox {set}, {name}:`, text((model:GetBoundingBox())))
		model.PrimaryPart = nil
		answer(`WorldPivot {set}, {name}, without its first part:`, text(model.WorldPivot))
	end
end

-- Hats. One without an attachment that the body has too hangs on the head.
for _, kind in { "R6", "R15" } do
	local n = 0
	local function hat(class: string, point: CFrame?, own: string?): (Accoutrement, BasePart)
		n += 1
		local h, handle = Instance.new(class) :: any, Instance.new("Part")
		h.Name, handle.Name, handle.Size, handle.Anchored = `Hat{n}`, "Handle", Vector3.new(1, 0.5, 1.5), true
		if point ~= nil then
			h.AttachmentPoint = point
		end
		if own ~= nil then
			local a = Instance.new("Attachment")
			a.Name, a.Position, a.Parent = own, Vector3.new(0.25, 0, 0), handle
		end
		handle.Parent = h
		return h, handle
	end
	local function joints(model: Instance): string
		local list = {}
		for _, d in model:GetDescendants() do
			if d:IsA("JointInstance") then
				table.insert(list, `{d.ClassName} {d.Name} in {d.Parent.Name} from {text(d.Part0)} at {text(d.C0)} to {text(d.Part1)} at {text(d.C1)}`)
			elseif d:IsA("RigidConstraint") then
				local a, b = d.Attachment0, d.Attachment1
				table.insert(list, `{d.ClassName} {d.Name} in {d.Parent.Name} from {if a then a.Parent.Name .. "'s " .. a.Name else "nothing"} to {if b then b.Parent.Name .. "'s " .. b.Name else "nothing"}`)
			end
		end
		return if #list == 0 then "no joint" else table.concat(list, "; ")
	end
	local at = CFrame.new(0.5, 0.25, 0.125) * CFrame.Angles(0, math.rad(90), 0)
	for _, class in { "Accessory", "Hat" } do
		for _, case in { "plain", "with a point", "with an attachment of its own", "with one that the head has" } do
			for _, way in { "by ReplicatedStorage", "straight in", "put on", "put on in ReplicatedStorage" } do
				local h, handle = hat(class, if case == "with a point" then at else nil, if case == "with an attachment of its own" then "OddAttachment" elseif case == "with one that the head has" then "HatAttachment" else nil)
				local model = body(kind)
				local a = Instance.new("Attachment")
				a.Name, a.Position, a.Parent = "HatAttachment", Vector3.new(0, 0.5, 0), model:FindFirstChild("Head")
				local function say(stage: string)
					answer(`{kind} {class} {case}, {way}, {stage}: {joints(model)}, collides {handle.CanCollide}, {if handle:FindFirstChildOfClass("TouchTransmitter") then "waits for a touch" else "waits for none"}, {if handle:FindFirstChild("OriginalSize") then "measured" else "not measured"}`)
				end
				if way == "put on" then
					model.Parent = workspace
					h.Parent = model
				elseif way == "put on in ReplicatedStorage" then
					model.Parent = Storage
					h.Parent = model
					say("there")
					model.Parent = workspace
				else
					h.Parent = model
					say("in nothing")
					if way == "by ReplicatedStorage" then
						model.Parent = Storage
						say("in ReplicatedStorage")
					end
					model.Parent = workspace
				end
				say("in the Workspace")
				steps(1)
				say("a step on")
				local human = model:FindFirstChildOfClass("Humanoid")
				local function out()
					model.Parent = nil
					say("out with its body")
					model.Parent = workspace
					say("in with its body")
				end
				if way == "straight in" or way == "put on" then
					out()
				end
				human.Parent = nil
				say("without the Humanoid")
				human.Parent = model
				say("with it again")
				if way ~= "straight in" and way ~= "put on" then
					out()
					human.Parent = nil
					say("without the Humanoid then")
					human.Parent = model
				end
				h.Parent = workspace
				say("taken off")
				h.Parent = model
				say("put on again")
				if case == "with a point" then
					h.AttachmentPoint = CFrame.new(0, 1, 0)
					say("its point changed")
				end
				h.Parent = Storage
				say("taken off to ReplicatedStorage")
				h:Destroy()
				say("destroyed")
				model:Destroy()
			end
		end
	end
	local model, h = body(kind), hat("Accessory")
	model:FindFirstChild("Head"):Destroy()
	h.Parent = model
	model.Parent = workspace
	answer(`{kind} without a head:`, joints(model))
	limb("Head", model)
	answer(`{kind} the head comes later:`, joints(model))
	h.Parent = nil
	h.Parent = model
	answer(`{kind} put on after that:`, joints(model))
	model:FindFirstChildOfClass("Humanoid").Parent = nil
	answer(`{kind} without its Humanoid:`, joints(model))
	person(kind).Parent = model
	answer(`{kind} with another:`, joints(model))
	model:Destroy()
	model = body(kind)
	local first, second = hat("Accessory"), hat("Accessory")
	first.Parent, second.Parent = model, model
	model.Parent = workspace
	answer(`{kind} two hats:`, joints(model))
	first:Destroy()
	answer(`{kind} one of them gone:`, joints(model))
	local copy = model:Clone()
	answer(`{kind} a copy:`, joints(copy))
	copy.Parent = workspace
	answer(`{kind} the copy placed:`, joints(copy))
	copy:Destroy()
	model:Destroy()
	-- Not anchored it goes where it hangs.
	model = body(kind)
	model.Parent = workspace
	local loose, handle = hat("Accessory", at)
	handle.Anchored = false
	loose.Parent = model
	answer(`{kind} a loose one lies at:`, select(2, pcall(function()
		return text(handle.CFrame)
	end)))
	model:Destroy()
end

-- Two Humanoids in one body, and one of them leaves.
for _, kind in { "R6", "R15" } do
	for _, which in { "the first", "the second", "both" } do
		local model = body(kind)
		model.Parent = workspace
		local first, second = model:FindFirstChildOfClass("Humanoid") :: Humanoid, person(kind)
		second.Parent = model
		local hat, handle = Instance.new("Accessory"), Instance.new("Part")
		handle.Name, handle.Anchored, handle.Parent = "Handle", true, hat
		hat.Parent = model
		steps(1)
		local function joint(): string
			local head = model:FindFirstChild("Head") :: Part
			return if head:FindFirstChild("HeadWeld") then "a joint" else "no joint"
		end
		local before = joint()
		if which ~= "the second" then
			first.Parent = nil
		end
		if which ~= "the first" then
			second.Parent = nil
		end
		answer(`{kind} with two Humanoids, {which} gone:`, before, joint())
		model:Destroy()
	end
end

-- What a screen in `StarterGui` tells on the server.
do
	local starter = game:GetService("StarterGui")
	for _, case in { "ScreenGui", "ScrollingFrame", "Frame", "TextLabel", "UIListLayout", "CanvasGroup", "ImageButton" } do
		for _, order in { "before", "after" } do
			local gui = if case == "ScreenGui" then nil else Instance.new("ScreenGui", starter)
			local thing = Instance.new(case) :: any
			local parent = gui or starter
			if order == "after" then
				thing.Parent = parent
				steps(2)
			end
			local says = told(thing)
			if order == "before" then
				thing.Parent = parent
				answer(`{case} in StarterGui, heard before:`, says())
			end
			if case == "UIListLayout" then
				thing.Padding = UDim.new(0, 5)
			elseif case ~= "ScreenGui" then
				local noSize = put(thing, "Size", UDim2.fromOffset(123, 45))
				answer(`{case} in StarterGui, heard {order}, Size:`, noSize or says(), read(thing, "AbsoluteSize"))
				local noPosition = put(thing, "Position", UDim2.fromOffset(12, 34))
				answer(`{case} in StarterGui, heard {order}, Position:`, noPosition or says(), read(thing, "AbsolutePosition"))
				local noRotation = put(thing, "Rotation", 30)
				answer(`{case} in StarterGui, heard {order}, Rotation:`, noRotation or says(), read(thing, "AbsoluteRotation"))
			end
			if case == "ScrollingFrame" then
				local noCanvasSize = put(thing, "CanvasSize", UDim2.fromOffset(400, 500))
				answer(`{case} in StarterGui, heard {order}, CanvasSize:`, noCanvasSize or says(), read(thing, "AbsoluteCanvasSize"), read(thing, "AbsoluteWindowSize"))
			end
			thing:Destroy()
			if gui then
				gui:Destroy()
			end
		end
	end
end

-- `MoveTo` of a model that isn't in the world, and of one that a joint holds to something outside.
do
	local row = 0
	local function block(at: Vector3, parent: Instance?): Part
		local p = Instance.new("Part")
		p.Anchored, p.Size, p.Position, p.Parent = true, Vector3.one, at, parent
		return p
	end
	for _, where in { "nothing", "ReplicatedStorage", "the Workspace", "a WorldModel" } do
		for count = 1, 5 do
			row += 1
			local model, parts = Instance.new("Model"), {}
			for n = 1, count do
				parts[n] = block(Vector3.new(row * 20, 500, n * 4), model)
			end
			local world = Instance.new("WorldModel", workspace)
			model.Parent = if where == "nothing" then nil elseif where == "ReplicatedStorage" then Storage elseif where == "a WorldModel" then world else workspace
			local did, why = pcall(model.MoveTo, model, model:GetPivot().Position + Vector3.new(0, 7, 0))
			local list = {}
			for n, p in parts do
				list[n] = tostring(p.Position.Y - 500)
			end
			answer(`MoveTo in {where}, {count} parts:`, if did then table.concat(list, " ") else why)
			model:Destroy()
			world:Destroy()
		end
	end
	for _, class in { "WeldConstraint", "Weld", "Motor6D", "RigidConstraint", "NoCollisionConstraint" } do
		for _, how in { "MoveTo", "PivotTo", "TranslateBy" } do
			for _, to in { "outside", "inside" } do
				row += 1
				local model = Instance.new("Model")
				local one, two = block(Vector3.new(row * 20, 500, 0), model), block(Vector3.new(row * 20, 500, 4), model)
				local out = block(Vector3.new(row * 20, 500, 8), workspace)
				local other = if to == "outside" then out else two
				local joint = Instance.new(class) :: any
				if class == "RigidConstraint" then
					joint.Attachment0, joint.Attachment1 = Instance.new("Attachment", one), Instance.new("Attachment", other)
				else
					joint.Part0, joint.Part1 = one, other
					if class == "Weld" or class == "Motor6D" then
						joint.C0 = CFrame.new(0, 0, if to == "outside" then 8 else 4)
					end
				end
				joint.Parent = out
				model.Parent = workspace
				steps(1)
				local did, why = true, ""
				if how == "MoveTo" then
					did, why = pcall(model.MoveTo, model, model:GetPivot().Position + Vector3.new(0, 7, 0))
				elseif how == "PivotTo" then
					model:PivotTo(model:GetPivot() + Vector3.new(0, 7, 0))
				else
					model:TranslateBy(Vector3.new(0, 7, 0))
				end
				local moved = `moved {one.Position.Y - 500} {two.Position.Y - 500} {out.Position.Y - 500}`
				local kept = `enabled {joint.Enabled}, in {if joint.Parent == out then "its place" else tostring(joint.Parent)}, from {if joint:IsA("JointInstance") then tostring(joint.Part0) else ""}`
				answer(`{how} with a {class} to a part {to}:`, if did then `{kept}, {moved}, can go back {pcall(function() joint.Parent = out end)}` else why)
				model:Destroy()
				out:Destroy()
				joint:Destroy()
			end
		end
	end
end

-- The order in which `ScaleTo` tells.
do
	local ONE, TWO = Vector3.new(2, 3, 4), 5
	for _, case in {
		{ "AlignPosition", { MaxForce = TWO, MaxAxesForce = ONE, MaxVelocity = TWO } },
		{ "AlignOrientation", { MaxTorque = TWO, MaxAngularVelocity = TWO } },
		{ "LinearVelocity", { MaxForce = TWO, MaxPlanarAxesForce = Vector2.new(2, 3), MaxAxesForce = ONE, LineVelocity = TWO, PlaneVelocity = Vector2.new(2, 3), VectorVelocity = ONE } },
		{ "SpringConstraint", { Radius = TWO, Thickness = TWO, MaxLength = TWO, MinLength = 1, Damping = TWO, FreeLength = 3, MaxForce = TWO, Stiffness = TWO } },
		{ "TorsionSpringConstraint", { Radius = TWO, Damping = TWO, MaxTorque = TWO, Stiffness = TWO } },
		{ "RopeConstraint", { Thickness = TWO, Length = TWO, WinchForce = TWO, WinchSpeed = TWO, WinchTarget = TWO } },
		{ "RodConstraint", { Thickness = TWO, Length = TWO } },
		{ "BallSocketConstraint", { Radius = TWO, MaxFrictionTorque = TWO } },
		{ "HingeConstraint", { Radius = TWO, MotorMaxTorque = TWO, ServoMaxTorque = TWO } },
		{ "PrismaticConstraint", { Size = TWO, LowerLimit = 1, UpperLimit = TWO, MotorMaxForce = TWO, Velocity = TWO, ServoMaxForce = TWO, Speed = TWO, TargetPosition = TWO } },
		{ "CylindricalConstraint", { Size = TWO, LowerLimit = 1, UpperLimit = TWO, MotorMaxForce = TWO, Velocity = TWO, ServoMaxForce = TWO, Speed = TWO, TargetPosition = TWO, MotorMaxTorque = TWO, ServoMaxTorque = TWO } },
		{ "BodyVelocity", { Velocity = ONE, MaxForce = ONE, P = TWO } },
		{ "BodyPosition", { MaxForce = ONE, P = TWO, D = TWO, Position = ONE } },
		{ "BodyGyro", { MaxTorque = ONE, P = TWO, D = TWO } },
		{ "BodyThrust", { Location = ONE, Force = ONE } },
		{ "BodyForce", { Force = ONE } },
		{ "RocketPropulsion", { MaxSpeed = TWO, MaxThrust = TWO, ThrustP = TWO, ThrustD = 1, TurnP = TWO, TurnD = TWO, MaxTorque = ONE } },
		{ "DragDetector", { MaxActivationDistance = TWO, MinDragTranslation = -ONE, MaxDragTranslation = ONE, DragFrame = CFrame.new(1, 2, 3) } },
		{ "VectorForce", { Force = ONE } },
		{ "Torque", { Torque = ONE } },
		{ "LineForce", { MaxForce = TWO, Magnitude = TWO } },
		{ "ParticleEmitter", { Size = NumberSequence.new(2), Speed = NumberRange.new(3), Acceleration = ONE } },
		{ "Beam", { Width0 = TWO, Width1 = TWO, CurveSize0 = TWO, CurveSize1 = TWO, TextureLength = TWO } },
		{ "PointLight", { Range = TWO } },
		{ "SpecialMesh", { Scale = ONE, Offset = ONE } },
		{ "Sound", { RollOffMinDistance = TWO, RollOffMaxDistance = 50 } },
	} do
		local model, holder = Instance.new("Model"), Instance.new("Part")
		holder.Anchored, holder.Parent = true, model
		model.PrimaryPart, model.Parent = holder, workspace
		local thing = Instance.new(case[1]) :: any
		for name, v in case[2] do
			thing[name] = v
		end
		thing.Parent = holder
		steps(1)
		local says = told(thing)
		model:ScaleTo(2)
		answer(`ScaleTo tells of a {case[1]}:`, says())
		model:Destroy()
	end
end

-- Put back by one of two names.
for _, case in {
	{ "ImageLabel", "Image", "ImageContent", "rbxasset://textures/face.png" },
	{ "Decal", "Texture", "TextureContent", "rbxasset://textures/face.png" },
	{ "MeshPart", "TextureID", "TextureContent", "rbxasset://textures/face.png" },
	{ "SpecialMesh", "TextureId", "TextureContent", "rbxasset://textures/face.png" },
	{ "Trail", "Texture", "TextureContent", "rbxasset://textures/face.png" },
	{ "Tool", "TextureId", "TextureContent", "rbxasset://textures/face.png" },
	{ "Animation", "AnimationId", "AnimationContent", "rbxassetid://507766388" },
	{ "BodyColors", "HeadColor3", "HeadColor", RED },
	{ "Part", "Color", "BrickColor", RED },
	{ "TextLabel", "TextColor3", "TextColor", RED },
	{ "Frame", "BackgroundTransparency", "Transparency", 0.5 },
	{ "TextLabel", "TextSize", "FontSize", 30 },
	{ "Model", "WorldPivot", "WorldPivot", CFrame.new(1, 2, 3) },
	{ "Attachment", "CFrame", "Position", CFrame.new(1, 2, 3) * CFrame.Angles(0, 1, 0) },
} :: { any } do
	for n, by in if case[2] == case[3] then { case[2] } else { case[2], case[3] } do
		local whole, why = pcall(function()
			local thing = Instance.new(case[1]) :: any
			local made, before = pcall(function()
				thing[case[2]] = case[4]
				return thing:IsPropertyModified(case[2])
			end)
			steps(1)
			local says = told(thing, if case[2] == case[3] then { case[2] } else { case[2], case[3] })
			local did, no = pcall(thing.ResetPropertyToDefault, thing, by)
			answer(`{case[1]}.{case[2]} put back by {by}: {if made then before else "?"} {if did then "done" else no}, tells`, says(), thing:IsPropertyModified(case[2]))
		end)
		if not whole then
			answer(`{case[1]}.{case[2]} put back by {by}: {why}`)
		end
	end
end

-- Rays far outside.
do
	local rays = RaycastParams.new()
	for _, far in { 1e5, 1e6, 8e6, 16777216, 16777232, 16777728, 16781312, 2e7, 1e8 } do
		local p = Instance.new("Part")
		p.Anchored, p.Size, p.Position, p.Parent = true, Vector3.new(16, 16, 16), Vector3.new(far, 100, 0), workspace
		steps(1)
		answer(`{far} studs out it lies at: {p.Position.X}`)
		for name, meets in {
			ray = function() return workspace:Raycast(Vector3.new(far, 150, 0), Vector3.new(0, -100, 0), rays) end,
			ball = function() return workspace:Spherecast(Vector3.new(far, 150, 0), 1, Vector3.new(0, -100, 0), rays) end,
			box = function() return workspace:GetPartBoundsInBox(CFrame.new(far, 100, 0), Vector3.new(4, 4, 4))[1] end,
		} :: { [string]: () -> any } do
			local did, hit = pcall(meets)
			answer(`{far} studs out, a {name}:`, if not did then hit elseif hit then "meets it" else "misses it")
		end
		p:Destroy()
	end
	local p = Instance.new("Part")
	p.Anchored, p.Size, p.CFrame, p.Parent = true, Vector3.new(20, 2, 20), CFrame.new(0, 700, 0) * CFrame.Angles(0, 0, 0.3), workspace
	for _, size in { Vector3.new(1, 1, 1), Vector3.new(1, -1, 1), Vector3.new(-2, -2, -2), Vector3.new(0, 0, 0), Vector3.new(0, 1, 1) } do
		local did, hit = pcall(workspace.Blockcast, workspace, CFrame.new(0, 720, 0), size, Vector3.new(0, -100, 0), rays)
		answer(`a box of {text(size)}:`, if not did then hit elseif hit then `{math.round(hit.Distance * 100) / 100} at {text(hit.Position)}` else "nothing")
	end
	p:Destroy()
end

-- Which bodies Roblox sizes, and by which values.
do
	local function rig(kind: string, name: string?, v: number, class: string?): Model
		local model, h = Instance.new("Model"), person(kind)
		for _, part in LIMBS[kind] do
			limb(part, model)
		end
		if name then
			local value = Instance.new(class or "NumberValue") :: any
			value.Name, value.Value, value.Parent = name, v, h
		end
		h.Parent = model
		return model
	end
	for _, kind in { "R6", "R15" } do
		for _, name in { "BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale", "BodyTypeScale", "BodyProportionScale", "Other" } do
			for _, v in { 1, 2 } do
				local model = rig(kind, name, v)
				local torso = model:FindFirstChild(if kind == "R6" then "Torso" else "UpperTorso") :: Part
				local head = model:FindFirstChild("Head") :: Part
				local before = text(torso.Size)
				local did, why = pcall(function()
					model.Parent = workspace
				end)
				answer(`{kind} {name} {v}:`, if did then `torso {before}, in the Workspace {text(torso.Size)}, head {text(head.Size)}, kept {torso:FindFirstChild("OriginalSize") ~= nil}` else why)
				model:Destroy()
			end
		end
	end
	local model = rig("R15", "BodyHeightScale", 2)
	local h, torso = model:FindFirstChildOfClass("Humanoid"), model:FindFirstChild("UpperTorso") :: Part
	h.AutomaticScalingEnabled = false
	model.Parent = workspace
	answer("scaling off:", text(torso.Size))
	answer("switched on:", select(2, pcall(function()
		h.AutomaticScalingEnabled = true
		return text(torso.Size)
	end)))
	answer("another value:", select(2, pcall(function()
		(h:FindFirstChild("BodyHeightScale") :: NumberValue).Value = 3
		return text(torso.Size)
	end)))
	model:Destroy()
	model = rig("R15", "BodyHeightScale", 2, "IntValue")
	model.Parent = workspace
	answer("an IntValue:", text((model:FindFirstChild("UpperTorso") :: Part).Size))
	model:Destroy()
	model = rig("R15", "BodyHeightScale", 2)
	model.Parent = Storage
	answer("in ReplicatedStorage:", text((model:FindFirstChild("UpperTorso") :: Part).Size))
	model:Destroy()
end

-- What a description of a body keeps as children.
do
	local d = Instance.new("HumanoidDescription")
	answer("a new description has:", tostring(#d:GetChildren()))
	local function has(what: string)
		answer(what .. ":", select(2, pcall(function()
			local list = {}
			for n, k in d:GetChildren() do
				list[n] = k.ClassName
			end
			return `{#list} {table.concat(list, " ")}`
		end)))
	end
	d.Shirt = 5
	has("a description with a shirt has")
	d.WalkAnimation = 6
	has("and with a walk")
	d.HeadScale = 1.5
	has("and with a scale")
	d.Head = 5
	has("and with a head")
	d.HatAccessory = "11,12"
	has("and with two hats")
	d.TorsoColor = RED
	has("and with a colour")
	d.Face = 9
	has("and with a face")
end
