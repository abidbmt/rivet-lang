-- What Roblox gives as a 32-bit number, to its last bit: how far a ray, a ball and a box went, a weight, a scale, an angle,
-- a colour's hue, how a motion eases.
local function s(name, v)
	print(`{name} = {string.format("%.17g", v)}`)
end
local floor = Instance.new("Part")
floor.Size, floor.Anchored, floor.Position, floor.Parent = Vector3.new(400, 4, 400), true, Vector3.new(0, 1e3, 0), workspace
for number, way in { Vector3.new(0, -40, 0), Vector3.new(3, -40, 1), Vector3.new(0.1, -33, 0.7), Vector3.new(17, -50, -9), Vector3.new(0, -37, 0) } do
	local from = Vector3.new(0, 1e3 + 20, 0)
	s(`how far {number}: ray`, (workspace:Raycast(from, way) :: any).Distance)
	s(`how far {number}: ball`, (workspace:Spherecast(from, 2, way) :: any).Distance)
	s(`how far {number}: box`, (workspace:Blockcast(CFrame.new(from), Vector3.one, way) :: any).Distance)
end
floor:Destroy()
local p = Instance.new("Part")
p.Size, p.Anchored, p.Position, p.Parent = Vector3.new(1.1, 2.3, 3.7), true, Vector3.new(0.3, 1e3, 0.7), workspace
s("weight", p.Mass)
s("weight: GetMass", p:GetMass())
s("weight: of all", p.AssemblyMass)
p.CustomPhysicalProperties = PhysicalProperties.new(0.37, 0.3, 0.5, 1.1, 0.9)
s("weight: of other stuff", p.Mass)
s("stuff: Density", p.CustomPhysicalProperties.Density)
s("stuff: Friction", p.CurrentPhysicalProperties.Friction)
local q = p:Clone()
q.Position, q.Parent = Vector3.new(3.3, 1e3, 0.7), workspace
local m = Instance.new("Model")
p.Parent, q.Parent, m.Parent, m.PrimaryPart = m, m, workspace, p
for _, by in { 1.37, 0.1, 2.05 } do
	m:ScaleTo(by)
	s(`scale {by}`, m:GetScale())
end
local tween = game:GetService("TweenService")
for _, e in Enum.EasingStyle:GetEnumItems() do
	if e.Name ~= "Spring" and e.Name ~= "Bezier" then
		s(`eases {e.Name}`, tween:GetValue(0.37, e, Enum.EasingDirection.InOut))
	end
end
s("noise", math.noise(0.37, 1.2, 3.4))
local a, b = Vector3.new(1.1, 2.2, 3.3), Vector3.new(0.3, 0.7, 0.9)
s("Vector3: Magnitude", a.Magnitude)
s("Vector3: Dot", a:Dot(b))
s("Vector3: Angle", a:Angle(b))
local c, d = Vector2.new(1.1, 2.2), Vector2.new(0.3, 0.7)
s("Vector2: Magnitude", c.Magnitude)
s("Vector2: Dot", c:Dot(d))
s("Vector2: Cross", c:Cross(d))
s("Vector2: Angle", c:Angle(d))
local function each(name, ...)
	for i, v in { ... } do
		s(`{name} {i}`, v)
	end
end
each("ToHSV", Color3.new(0.1, 0.7, 0.3):ToHSV())
local cf = CFrame.fromEulerAnglesYXZ(0.3, 0.7, -0.2)
each("ToEulerAnglesYXZ", cf:ToEulerAnglesYXZ())
each("ToEulerAnglesXYZ", cf:ToEulerAnglesXYZ())
each("ToOrientation", cf:ToOrientation())
s("ToAxisAngle", select(2, cf:ToAxisAngle()))
s("AngleBetween", cf:AngleBetween(CFrame.identity))
local ray = Ray.new(Vector3.new(0.1, 0.2, 0.3), Vector3.new(1, 2, 3))
for number, at in { Vector3.new(3, 1, 2.2), Vector3.new(-3, -1, -2.2), Vector3.new(0.6, 1.2, 1.8), Vector3.new(0, 90, 0) } do
	s(`Ray {number}: Distance`, ray:Distance(at))
	print(`Ray {number}: ClosestPoint = {ray:ClosestPoint(at)}`)
	s(`Ray.Unit {number}: Distance`, ray.Unit:Distance(at))
end
for name, f in
	{
		["ClosestPoint without one"] = function()
			return (ray :: any):ClosestPoint()
		end,
		["ClosestPoint of a number"] = function()
			return (ray :: any):ClosestPoint(3)
		end,
		["Distance with a dot"] = function()
			return (ray :: any).Distance(3, Vector3.one)
		end,
		["Distance of nothing"] = function()
			return (ray :: any):Distance(nil)
		end,
		["Distance, small"] = function()
			return (ray :: any):distance(Vector3.one)
		end,
		["closestPoint, small"] = function()
			return (ray :: any):closestPoint(Vector3.one)
		end,
		["written"] = function()
			(ray :: any).Origin = Vector3.one
		end,
		["no such name"] = function()
			return (ray :: any).Way
		end,
	}
do
	local ok, v = pcall(f)
	print(`Ray: {name} = {if ok then v else `stops: {v}`}`)
end
print(`Ray: of no length = {Ray.new(Vector3.zero, Vector3.zero):ClosestPoint(Vector3.one)}`)
s("Ray: of no length, Distance", Ray.new(Vector3.zero, Vector3.zero):Distance(Vector3.one))
print(`Ray: as a text = {ray}`)
print(`Ray.Unit: as a text = {ray.Unit}`)
print(`Ray: as a text, large = {Ray.new(Vector3.new(1e9, -1e-9, 1e20), Vector3.new(0 / 0, math.huge, -0))}`)
print(`Ray: as a text, down = {Ray.new(Vector3.new(-math.huge, -0 / 0, 1e-40), Vector3.zero)}`)
