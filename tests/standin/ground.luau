-- The ground: a box in the world, what `Terrain` takes and what it refuses, asked of Rivet's stand-in server and of a real one: `python3 tests/standin/check.py` asks both.
-- Roblox's answers of 0.751 are beside this file. Of these the stand-in may also say that it doesn't know (README.md).
-- An answer on a line of its own, with no line breaks in it and no addresses.
local put = print
local function print(k: string, ...)
	local t = table.pack(...)
	for i = 1, t.n do
		t[i] = string.gsub(string.gsub(tostring(t[i]), "\n", " / "), "0x%x+", "0x")
	end
	put(if t.n == 0 then k else `{if string.sub(k, -1) == "=" then k else k .. " ="} {table.concat(t, " ")}`)
end
do
local function said(f) return (string.gsub(string.gsub(tostring((select(2, pcall(f)))), "0x%x+", "0x"), "\n", " / ")) end
local R: any = Region3
local a = R.new(Vector3.new(1, 2, 3), Vector3.new(4, 6, 8))
print("region =", tostring(a), typeof(a), type(a), a.CFrame, a.Size)
print("region turned round =", said(function() return R.new(Vector3.new(4, 6, 8), Vector3.new(1, 2, 3)).Size end), said(function() return R.new() end), said(function() return R.new(Vector3.one) end), said(function() return R.new(1, 2) end))
print("region grown =", said(function() return a:ExpandToGrid(4) end), said(function() return a:ExpandToGrid(4).Size end), said(function() return a:ExpandToGrid(1) end), said(function() return R.new(Vector3.new(-1, -4, -5), Vector3.new(0, 4, 5)):ExpandToGrid(4) end), said(function() return a:ExpandToGrid(0) end), said(function() return a:ExpandToGrid() end), said(function() return a:ExpandToGrid(2.5) end))
print("region same =", a == R.new(Vector3.new(1, 2, 3), Vector3.new(4, 6, 8)), said(function() return a.Hello end), said(function() return a + a end), said(function() return #a end), said(function() return a < a end))
local t: any = workspace.Terrain
print("extents =", said(function() return t.MaxExtents end))
print("one slot =", said(function() return t:GetMaterialSlot(40) end), pcall(function() return t:GetMaterialSlot(1) end))
print("slot set =", said(function() return t:SetMaterialSlot(40, Enum.Material.Mud, "Mud", Color3.new(1, 0.5, 0.2)) end), pcall(function() return t:GetMaterialSlot(40) end))
print("slot reset =", said(function() return t:ResetMaterialSlot(40) end), pcall(function() return t:GetMaterialSlot(40) end))
for _, n in { 0, 1, 22, 23, 39, 63, 64, 100, 255, 256, -1 } do print(`slot {n} =`, pcall(function() return t:GetMaterialSlot(n) end)); print(`slot {n} set =`, said(function() return t:SetMaterialSlot(n, Enum.Material.Mud, "", Color3.new(1, 1, 1)) end)) end
print("slot of no ground =", said(function() return t:SetMaterialSlot(40, Enum.Material.Neon, "", Color3.new(1, 1, 1)) end), said(function() return t:SetMaterialSlot(40, Enum.Material.Water, "", Color3.new(1, 1, 1)) end))
print("colour =", said(function() return t:GetMaterialColor(Enum.Material.Grass) end), said(function() t:SetMaterialColor(Enum.Material.Grass, Color3.new(1, 0.5, 0)); return t:GetMaterialColor(Enum.Material.Grass) end), said(function() return t:GetMaterialColor(Enum.Material.Neon) end), said(function() return t:GetMaterialColor(Enum.Material.Air) end))
for _, m in Enum.Material:GetEnumItems() do local ok, c = pcall(function() return t:GetMaterialColor(m) end); if ok and m ~= Enum.Material.Grass then print(`colour of {m.Name} =`, c) end end
local I = CFrame.new
print("cells =", t:CountCells())
print("block =", said(function() return t:FillBlock(I(0, 0, 0), Vector3.new(16, 16, 16), Enum.Material.Grass) end)); t:Clear()
print("block off =", said(function() return t:FillBlock(I(1, 0, 0), Vector3.new(16, 16, 16), Enum.Material.Grass) end)); t:Clear()
print("block of no ground =", said(function() return t:FillBlock(I(0, 0, 0), Vector3.new(16, 16, 16), Enum.Material.Neon) end)); t:Clear()
print("block small =", said(function() return t:FillBlock(I(2, 2, 2), Vector3.new(1, 1, 1), Enum.Material.Grass) end)); t:Clear()
print("ball =", said(function() return t:FillBall(Vector3.new(0, 0, 0), 8, Enum.Material.Grass) end)); t:Clear()
print("region filled =", said(function() return t:FillRegion(R.new(Vector3.zero, Vector3.one * 8), 4, Enum.Material.Grass) end)); t:Clear()
print("region off =", said(function() return t:FillRegion(R.new(Vector3.zero, Vector3.one * 7), 4, Enum.Material.Grass) end)); t:Clear()
print("region by 2 =", said(function() return t:FillRegion(R.new(Vector3.zero, Vector3.one * 8), 2, Enum.Material.Grass) end)); t:Clear()
local r = R.new(Vector3.zero, Vector3.new(4, 8, 4))
local G = Enum.Material.Grass
print("written =", said(function() return t:WriteVoxels(r, 4, { { { G }, { G } } }, { { { 1 }, { 0 } } }) end)); t:Clear()
print("written too few =", said(function() return t:WriteVoxels(r, 4, { { { G } } }, { { { 1 } } }) end)); t:Clear()
print("written too many =", said(function() return t:WriteVoxels(r, 4, { { { G }, { G }, { G } } }, { { { 1 }, { 1 }, { 1 } } }) end)); t:Clear()
print("written by 2 =", said(function() return t:WriteVoxels(r, 2, { { { G }, { G } } }, { { { 1 }, { 0 } } }) end))
print("written off =", said(function() return t:WriteVoxels(R.new(Vector3.one, Vector3.one * 5), 4, { { { G } } }, { { { 1 } } }) end))
print("channels =", said(function() return t:WriteVoxelChannels(r, 4, { SolidMaterial = { { { G }, { G } } }, SolidOccupancy = { { { 1 }, { 0.5 } } } }) end)); t:Clear()
print("channels by slot =", said(function() return t:WriteVoxelChannels(r, 4, { SolidMaterialIndex = { { { 40 }, { 40 } } }, SolidOccupancy = { { { 1 }, { 0.5 } } } }) end)); t:Clear()
print("channels unknown =", said(function() return t:WriteVoxelChannels(r, 4, { Hello = { { { G }, { G } } } }) end), said(function() return t:WriteVoxelChannels(r, 4, {}) end), said(function() return t:WriteVoxelChannels(r, 4, { SolidOccupancy = { { { 1 }, { 1 } } } }) end)); t:Clear()
print("channels too few =", said(function() return t:WriteVoxelChannels(r, 4, { SolidMaterial = { { { G } } }, SolidOccupancy = { { { 1 }, { 0.5 } } } }) end)); t:Clear()
end
do
local function said(f) return (string.gsub(string.gsub(tostring((select(2, pcall(f)))), "0x%x+", "0x"), "\n", " / ")) end
local R: any = Region3; local t: any = workspace.Terrain
local s = {}; for n = 0, 40 do local m, v, c = t:GetMaterialSlot(n); table.insert(s, if m then `{n}:{m.Name}` else "") end; print("slots =", table.concat(s, " "))
local G, A = Enum.Material.Grass, Enum.Material.Air
local r = R.new(Vector3.zero, Vector3.new(8, 8, 8))
local function cube(x, y, z, v) local o = {}; for i = 1, x do o[i] = {}; for j = 1, y do o[i][j] = table.create(z, v) end end; return o end
local function w(k, m, o, reg, res) print(`{k} =`, said(function() return t:WriteVoxels(reg or r, res or 4, m, o) end)); t:Clear() end
local function c(k, ch, reg, res) print(`{k} =`, said(function() return t:WriteVoxelChannels(reg or r, res or 4, ch) end)); t:Clear() end
w("w right", cube(2, 2, 2, G), cube(2, 2, 2, 1)); w("w x few", cube(1, 2, 2, G), cube(2, 2, 2, 1)); w("w y few", cube(2, 1, 2, G), cube(2, 2, 2, 1)); w("w z few", cube(2, 2, 1, G), cube(2, 2, 2, 1))
w("w occ x few", cube(2, 2, 2, G), cube(1, 2, 2, 1)); w("w occ y few", cube(2, 2, 2, G), cube(2, 1, 2, 1)); w("w occ z few", cube(2, 2, 2, G), cube(2, 2, 1, 1)); w("w x many", cube(3, 2, 2, G), cube(2, 2, 2, 1)); w("w nothing", {}, {}); w("w nil", nil, nil)
w("w kinds", cube(2, 2, 2, "Grass"), cube(2, 2, 2, 1)); w("w neon", cube(2, 2, 2, Enum.Material.Neon), cube(2, 2, 2, 1)); w("w air", cube(2, 2, 2, A), cube(2, 2, 2, 1)); w("w occ 0", cube(2, 2, 2, G), cube(2, 2, 2, 0)); w("w occ 5", cube(2, 2, 2, G), cube(2, 2, 2, 5)); w("w occ text", cube(2, 2, 2, G), cube(2, 2, 2, "a"))
w("w off", cube(2, 2, 2, G), cube(2, 2, 2, 1), R.new(Vector3.one, Vector3.one * 7)); w("w off, 3", cube(3, 3, 3, G), cube(3, 3, 3, 1), R.new(Vector3.one, Vector3.one * 9)); w("w turned round", cube(2, 2, 2, G), cube(2, 2, 2, 1), R.new(Vector3.one * 8, Vector3.zero)); w("w no size", {}, {}, R.new(Vector3.zero, Vector3.zero)); w("w res 0", {}, {}, r, 0); w("w res text", {}, {}, r, "4")
local function ch(m, o) return { SolidMaterial = m, SolidOccupancy = o } end
c("c right", ch(cube(2, 2, 2, G), cube(2, 2, 2, 1))); c("c x few", ch(cube(1, 2, 2, G), cube(2, 2, 2, 1))); c("c y few", ch(cube(2, 1, 2, G), cube(2, 2, 2, 1))); c("c z few", ch(cube(2, 2, 1, G), cube(2, 2, 2, 1))); c("c occ z few", ch(cube(2, 2, 2, G), cube(2, 2, 1, 1))); c("c x many", ch(cube(3, 2, 2, G), cube(2, 2, 2, 1))); c("c z many", ch(cube(2, 2, 3, G), cube(2, 2, 2, 1))); c("c y many", ch(cube(2, 3, 2, G), cube(2, 2, 2, 1)))
c("c only kinds", { SolidMaterial = cube(2, 2, 2, G) }); c("c only occ", { SolidOccupancy = cube(2, 2, 2, 1) }); c("c liquid", { LiquidOccupancy = cube(2, 2, 2, 1) }); c("c neon", ch(cube(2, 2, 2, Enum.Material.Neon), cube(2, 2, 2, 1))); c("c water", ch(cube(2, 2, 2, Enum.Material.Water), cube(2, 2, 2, 1))); c("c occ text", ch(cube(2, 2, 2, G), cube(2, 2, 2, "a"))); c("c occ 5", ch(cube(2, 2, 2, G), cube(2, 2, 2, 5)))
t:SetMaterialSlot(40, G, "", Color3.new(1, 1, 1)); c("c slot", { SolidMaterialIndex = cube(2, 2, 2, 40), SolidOccupancy = cube(2, 2, 2, 1) }); c("c slot 3", { SolidMaterialIndex = cube(2, 2, 2, 3), SolidOccupancy = cube(2, 2, 2, 1) }); c("c slot 99", { SolidMaterialIndex = cube(2, 2, 2, 99), SolidOccupancy = cube(2, 2, 2, 1) }); c("c slot 41", { SolidMaterialIndex = cube(2, 2, 2, 41), SolidOccupancy = cube(2, 2, 2, 1) }); c("c both", { SolidMaterialIndex = cube(2, 2, 2, 40), SolidMaterial = cube(2, 2, 2, G), SolidOccupancy = cube(2, 2, 2, 1) })
c("c off", ch(cube(2, 2, 2, G), cube(2, 2, 2, 1)), R.new(Vector3.one, Vector3.one * 7)); c("c res 2", ch(cube(2, 2, 2, G), cube(2, 2, 2, 1)), r, 2); c("c text", "a"); c("c nil", nil)
end
