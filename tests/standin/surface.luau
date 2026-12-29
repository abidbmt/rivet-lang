-- How the ground lies between its cells: where rays and balls meet it, which way it faces there and what it is of, asked of Rivet's stand-in server and of a real one: `python3 tests/standin/check.py surface` asks both.
-- Roblox's answers of 0.751 are beside this file. Of these the stand-in may also say that it doesn't know (README.md), and the last digit of a number may be off by one.
local put = print
local function print(k: string, ...)
	local t = table.pack(...)
	for i = 1, t.n do
		t[i] = string.gsub(tostring(t[i]), "\n", " / ")
	end
	put(`{k} = {table.concat(t, " ")}`)
end
local ground: any = workspace.Terrain
ground:Clear()
local M = Enum.Material
local luck = Random.new(5)
local B = Vector3.new(4000, 1000, 2000)
local KINDS = string.split("Air Water Grass Slate Concrete Brick Sand WoodPlanks Rock Glacier Snow Sandstone Mud Basalt Ground CrackedLava Asphalt Cobblestone Ice LeafyGrass Salt Limestone Pavement", " ")

-- Lays cells at a place: `of(x, y, z)` says how much is in one and of which slot.
local function lay(at: Vector3, w: number, h: number, d: number, of: (number, number, number) -> (number, number), channels: boolean?)
	local kinds, full = {}, {}
	for x = 1, w do
		kinds[x], full[x] = {}, {}
		for y = 1, h do
			kinds[x][y], full[x][y] = {}, {}
			for z = 1, d do
				local much, slot = of(x, y, z)
				kinds[x][y][z], full[x][y][z] = if channels then slot else (M :: any)[KINDS[slot + 1]], much
			end
		end
	end
	local region = Region3.new(at, at + Vector3.new(w, h, d) * 4)
	if channels then
		ground:WriteVoxelChannels(region, 4, { SolidMaterialIndex = kinds, SolidOccupancy = full })
	else
		ground:WriteVoxels(region, 4, kinds, full)
	end
end
-- A flat floor two and a bit cells deep.
local function floor(at: Vector3, much: number, slot: number, channels: boolean?)
	lay(at, 5, 5, 5, function(_, y)
		return if y < 3 then 1 elseif y == 3 then much else 0, if y <= 3 then slot else 0
	end, channels)
end
local later = {}
local function ask(name: string, f: () -> ...any)
	table.insert(later, { name, f } :: any)
end
local function shown(v: Vector3, form: string): string
	return string.gsub(string.format(`{form} {form} {form}`, v.X, v.Y, v.Z), "%-(0%.0+)%f[^%d]", "%1")
end
local function down(at: Vector3, params: RaycastParams?): string
	local hit = workspace:Raycast(at, Vector3.new(0, -60, 0), params)
	return if hit then `{string.format("%.3f", hit.Position.Y - B.Y)} {hit.Material.Name} {hit.Instance.Name}` else "nothing"
end

-- What an amount becomes, written both ways.
for i, much in { 0.001, 0.0039, 0.004, 0.006, 0.01, 0.15, 0.25, 0.5, 0.75, 0.996, 0.999, 1 } do
	for way = 0, 1 do
		local at = B + Vector3.new(i * 60, 0, way * 60)
		floor(at, much, 2, way == 1)
		ask(`amount {much} {if way == 1 then "in channels" else "in voxels"}`, function()
			return down(at + Vector3.new(9, 40, 9))
		end)
	end
end
-- Each kind, half full, and what lies in steps, with other amounts.
for slot = 2, #KINDS - 1 do
	local at = B + Vector3.new(slot * 60, 0, 200)
	floor(at, 0.5, slot)
	ask(`half of {KINDS[slot + 1]}`, function()
		return down(at + Vector3.new(9.3, 40, 9.1)), down(at + Vector3.new(11.2, 40, 10.4))
	end)
end
for i, slot in { 4, 22, 5, 7 } do
	for k, much in { 32, 64, 65, 96, 128, 160, 192, 224, 255 } do
		local at = B + Vector3.new(k * 60, 0, 300 + i * 60)
		floor(at, much / 256, slot)
		ask(`{KINDS[slot + 1]} with {much}`, function()
			return down(at + Vector3.new(9.3, 40, 9.1))
		end)
	end
end

-- Heaps of one kind and of several, with rays and balls from all sides.
local N, H = 7, 6
local HEAPS = { { 2 }, { 2, 6 }, { 2, 6, 12, 14 }, { 4 }, { 22, 2 }, { 5, 2, 4 }, { 41, 40, 42 } }
ground:SetMaterialSlot(40, M.Sand, "", Color3.new(1, 0, 0))
ground:SetMaterialSlot(41, M.Grass, "", Color3.new(1, 0, 0))
ground:SetMaterialSlot(42, M.Grass, "", Color3.new(0, 1, 0))
for i, kinds in HEAPS do
	for flat = 0, 1 do
		local at = B + Vector3.new(i * 100, 0, 700 + flat * 100)
		local top = {}
		for x = 1, N do
			top[x] = {}
			for z = 1, N do
				top[x][z] = luck:NextInteger(1, 768) / 256
			end
		end
		lay(at, N, H, N, function(x, y, z)
			local much = if y < 3 then 1 elseif flat == 1 then (if y == 3 then 0.5 else 0) else math.clamp(top[x][z] - (y - 3), 0, 1)
			local slot = kinds[luck:NextInteger(1, #kinds)]
			return much, if much == 0 then 0 else slot
		end, i == #HEAPS)
		local name = `heap {i}{if flat == 1 then " flat" else ""}`
		for k = 1, if flat == 1 then 12 else 40 do
			local aim = Vector3.new(luck:NextNumber(9, 19), luck:NextNumber(6, 16), luck:NextNumber(9, 19))
			local way = if k % 2 == 0 then Vector3.new(luck:NextNumber(-0.2, 0.2), -1, luck:NextNumber(-0.2, 0.2)) else luck:NextUnitVector()
			local radius = ({ 0, 0, 0.5, 1.5, 3 })[luck:NextInteger(1, 5)]
			ask(`{name}, {if radius == 0 then "ray" else `ball of {radius}`} {k}`, function()
				local hit
				if radius == 0 then
					hit = workspace:Raycast(at + aim - way * 30, way * 60)
				else
					hit = workspace:Spherecast(at + aim - way * 30, radius, way * 60)
				end
				if hit == nil then
					return "nothing"
				end
				-- Where a ball touches an edge, it is only roughly the same.
				local form = if radius == 0 then "%.2f" else "%.1f"
				return string.format("%.2f", hit.Distance), shown(hit.Position - at, form), shown(hit.Normal, form), hit.Material.Name
			end)
		end
	end
end

-- Starting in the ground, touching it, and under it.
local here = B + Vector3.new(0, 0, 1000)
floor(here, 0.5, 2)
ask("a ray from inside, up", function()
	return workspace:Raycast(here + Vector3.new(9, 6, 9), Vector3.new(0, 20, 0))
end)
ask("a ray from inside, down", function()
	return workspace:Raycast(here + Vector3.new(9, 6, 9), Vector3.new(0, -20, 0))
end)
ask("a ray from below", function()
	local hit = workspace:Raycast(here + Vector3.new(9, -6, 9), Vector3.new(0, 20, 0))
	return hit and string.format("%.3f", hit.Position.Y - B.Y), hit and shown(hit.Normal, "%.2f")
end)
for _, high in { 14, 13.01, 12.99, 12.5, 11.5, 11 } do
	ask(`a ball of 1 from {high}, down`, function()
		local far = {}
		for i, x in { 9, 9.2, 10.2 } do
			local hit = workspace:Spherecast(here + Vector3.new(x, high, 9.3), 1, Vector3.new(0, -20, 0))
			far[i] = if hit then string.format("%.3f", hit.Distance) else "nothing"
		end
		return table.unpack(far)
	end)
	ask(`a ball of 1 from {high}, along`, function()
		local hit = workspace:Spherecast(here + Vector3.new(5, high, 9), 1, Vector3.new(6, 0, 0))
		return hit and string.format("%.3f", hit.Distance)
	end)
end
ask("a ray that ends on it", function()
	local top = workspace:Raycast(here + Vector3.new(9, 20, 9), Vector3.new(0, -20, 0))
	local long = top and top.Distance or 0
	return workspace:Raycast(here + Vector3.new(9, 20, 9), Vector3.new(0, -long + 0.01, 0)) == nil, workspace:Raycast(here + Vector3.new(9, 20, 9), Vector3.new(0, -long - 0.01, 0)) == nil
end)
ask("a box beside it", function()
	return workspace:Blockcast(CFrame.new(here + Vector3.new(9, 30, 9)), Vector3.new(2, 2, 2), Vector3.new(0, -16, 0))
end)
ask("a box onto it", function()
	local hit = workspace:Blockcast(CFrame.new(here + Vector3.new(9, 30, 9)), Vector3.new(2, 2, 2), Vector3.new(0, -26, 0))
	return hit and string.format("%.3f", hit.Distance)
end)

-- Who is asked for.
local part = Instance.new("Part")
part.Anchored, part.Size, part.Position, part.Parent = true, Vector3.new(2, 2, 2), here + Vector3.new(14, 13, 14), workspace
local below = part:Clone()
below.Position, below.Parent = here + Vector3.new(6, 8, 14), workspace
ask("a part on it", function()
	return down(here + Vector3.new(14, 40, 14))
end)
ask("a part in it", function()
	return down(here + Vector3.new(6, 40, 14))
end)
local function with(set: (RaycastParams) -> ()): RaycastParams
	local params = RaycastParams.new()
	set(params)
	return params
end
for name, params in {
	["without it"] = with(function(p) p.FilterDescendantsInstances = { ground } end),
	["only it"] = with(function(p) p.FilterType, p.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { ground } end),
	["what collides"] = with(function(p) p.RespectCanCollide = true end),
	["no water"] = with(function(p) p.IgnoreWater = true end),
} do
	ask(`{name}, on the part`, function()
		return down(here + Vector3.new(14, 40, 14), params)
	end)
	ask(`{name}, in it`, function()
		return down(here + Vector3.new(6, 40, 14), params)
	end)
end

-- What is laid over what, taken away, and what nobody can say here.
local over = B + Vector3.new(100, 0, 1000)
floor(over, 1, 2)
ground:FillRegion(Region3.new(over + Vector3.new(0, 12, 0), over + Vector3.new(20, 16, 12)), 4, M.Sand)
ask("a region over it", function()
	return down(over + Vector3.new(9, 40, 5)), down(over + Vector3.new(9, 40, 11)), down(over + Vector3.new(9, 40, 17))
end)
local out = B + Vector3.new(200, 0, 1000)
floor(out, 1, 2)
ground:FillRegion(Region3.new(out + Vector3.new(0, 4, 0), out + Vector3.new(20, 12, 20)), 4, M.Air)
ask("a region taken out", function()
	return down(out + Vector3.new(9, 40, 9))
end)
local wet = B + Vector3.new(300, 0, 1000)
floor(wet, 0.5, 2)
ground:FillRegion(Region3.new(wet + Vector3.new(0, 12, 0), wet + Vector3.new(20, 20, 20)), 4, M.Water)
ask("water over it", function()
	return down(wet + Vector3.new(9, 40, 9))
end)
ask("through water", function()
	return down(wet + Vector3.new(9, 40, 9), with(function(p) p.IgnoreWater = true end))
end)
local ball = B + Vector3.new(400, 0, 1000)
ground:FillBall(ball, 8, M.Grass)
ask("a ball of ground", function()
	return down(ball + Vector3.new(0.5, 40, 0.5))
end)
ask("beside a ball of ground", function()
	return down(ball + Vector3.new(30.5, 40, 0.5))
end)

-- Roblox puts the ground up for casts within half a second.
task.wait(1.5)
for _, one in later do
	local all = table.pack(pcall(one[2]))
	for i = 1, all.n do
		all[i] = tostring(all[i])
	end
	print(one[1], table.unpack(all, if all[1] == "true" then 2 else 1, all.n))
end
