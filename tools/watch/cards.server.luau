--!nocheck
-- The ground of `cards.client.luau`: eight kinds beside each other, each 24 studs wide. Its materials are the farm's.
local rgb = Color3.fromRGB
local GROUND = {
	{ "LeafyGrass", "Turf", rgb(255, 255, 255) },
	{ "LeafyGrass", "Turf", rgb(205, 235, 175) },
	{ "LeafyGrass", "Turf", rgb(128, 128, 128) },
	{ "LeafyGrass", "Turf", rgb(255, 60, 60) },
	{ "Mud", "Mud", rgb(255, 255, 255) },
	{ "Mud", "Mud", rgb(128, 128, 128) },
	{ "Ground", "Track", rgb(255, 255, 255) },
	{ "Ground", "Track", rgb(182, 164, 142) },
}
-- The place that Studio begins with has a floor of its own at the same height.
for _, name in { "Baseplate", "SpawnLocation" } do
	local floor = workspace:FindFirstChild(name)
	if floor then
		floor:Destroy()
	end
end
local terrain = workspace.Terrain
for k, one in GROUND do
	-- `still.py` lays each kind a material of its own beside it, since two slots with one material get none.
	terrain:SetMaterialSlot(43 + k, (Enum.Material :: any)[one[1]], `{one[2]}{k}`, one[3])
	workspace:SetAttribute(`Ground{k}`, `{one[2]} {math.round(one[3].R * 255)},{math.round(one[3].G * 255)},{math.round(one[3].B * 255)}`)
end
-- 24 x 12 cells of four studs, whose third layer is half full, so that the ground is at 0.
local kinds, fulls = {}, {}
for i = 1, 24 do
	kinds[i], fulls[i] = { {}, {}, {}, {} }, { {}, {}, {}, {} }
	for y = 1, 4 do
		for j = 1, 12 do
			kinds[i][y][j] = if y == 4 then 0 else 44 + (i - 1) // 6 + 4 * ((j - 1) // 6)
			fulls[i][y][j] = if y < 3 then 1 elseif y == 4 then 0 else 0.5
		end
	end
end
terrain:WriteVoxelChannels(
	Region3.new(Vector3.new(-48, -12, -24), Vector3.new(48, 4, 24)),
	4,
	{ SolidMaterialIndex = kinds, SolidOccupancy = fulls }
)
