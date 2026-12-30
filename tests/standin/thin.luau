-- How thin a part may be and still be met: for rays, balls, blocks and bounds no side counts as less than 0.05 (2026-12-30).
local at = Vector3.new(0, 100, 0)
local function made(shape: string, size: Vector3, turn: CFrame)
	local p: any = Instance.new("Part"); p.Shape = (Enum.PartType :: any)[shape]
	p.Anchored = true; p.Size = size; p.CFrame = CFrame.new(at) * turn; p.Parent = workspace
	return p
end
local function n(x: number) return (string.gsub(string.format("%.2f", x), "^%-(0%.00)$", "%1")) end
local function v(x: Vector3) return `{n(x.X)},{n(x.Y)},{n(x.Z)}` end
local function hit(r: any) return if r then `{v(r.Position - at)} {v(r.Normal)} {n(r.Distance)}` else "nothing" end
local T = CFrame.identity
local function all(name: string, p: any)
	for _, d in { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } do
		for _, s in { 1, -1 } do
			local from = at - d * 5 * s + Vector3.new(0.003, 0.002, 0.004) * (Vector3.one - d)
			print(name, "ray", v(d * s), hit(workspace:Raycast(from, d * 10 * s)))
		end
		if p.Shape ~= Enum.PartType.Cylinder then print(name, "ball", v(d), hit(workspace:Spherecast(at - d * 5, 0.5, d * 10))) end
		if p.Shape == Enum.PartType.Block then print(name, "block", v(d), hit(workspace:Blockcast(CFrame.new(at - d * 5), Vector3.new(0.5, 0.5, 0.5), d * 10))) end
	end
	for _, off in { 0.015, 0.0235, 0.027, 0.035 } do
		local r = {}
		for _, d in { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } do
			local c = at + d * off
			table.insert(r, #workspace:GetPartBoundsInRadius(c, 0.001) .. "" .. #workspace:GetPartBoundsInBox(CFrame.new(c), Vector3.one * 0.05))
		end
		print(name, "bounds", off, table.concat(r, " "))
	end
	local r = {}
	for _, d in { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } do
		for _, off in { 0.024, 0.0265, 0.045, 0.055 } do -- What asks is thin itself.
			table.insert(r, #workspace:GetPartBoundsInBox(CFrame.new(at + d * off), Vector3.one * 0.002))
			table.insert(r, #workspace:GetPartBoundsInRadius(at + d * off, 0.02))
		end
	end
	print(name, "asked by something thin", table.concat(r, " "))
	-- The way a thin block looks is a few thousandths off there, so only how far it went.
	if p.Shape == Enum.PartType.Block then print(name, "thin block", n(workspace:Blockcast(CFrame.new(at - Vector3.zAxis * 5), Vector3.new(0.01, 0.01, 0.01), Vector3.zAxis * 10).Distance)) end
	if p.Shape ~= Enum.PartType.Cylinder then print(name, "thin ball", hit(workspace:Spherecast(at - Vector3.zAxis * 5, 0.06, Vector3.zAxis * 10))) end
	p:Destroy()
end
for _, shape in { "Block", "Ball", "Cylinder" } do
	for _, t in { 0.001, 0.02, 0.049, 0.05, 0.06 } do
		all(`{shape} {t}`, made(shape, if shape == "Ball" then Vector3.one * t else Vector3.new(t, 0.03, 0.04), T))
	end
	if shape == "Block" then
		all(`{shape} flat x`, made(shape, Vector3.new(0.02, 4, 4), T))
		all(`{shape} flat y`, made(shape, Vector3.new(4, 0.02, 4), T))
		all(`{shape} flat z`, made(shape, Vector3.new(4, 4, 0.02), T))
		all(`{shape} turned`, made(shape, Vector3.new(4, 0.02, 4), CFrame.Angles(0.3, 0.5, 0.7)))
	end
end
