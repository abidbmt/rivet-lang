--!nocheck
-- The ground of `cards.client.luau`: eight kinds beside each other, each 24 studs wide, whose materials are the farm's, and four
-- places whose material's picture has marks. `ONLY` is put before it, the cards that are to be shown, and
-- `STONES`, where the ones stand that show a game's whole ground.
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
-- Nobody stands in a picture.
local Players = game:GetService("Players")
Players.CharacterAutoLoads = false
local function alone(player: Player)
	player.CharacterAdded:Connect(function(body)
		task.wait()
		body:Destroy()
	end)
	if player.Character then
		player.Character:Destroy()
	end
end
Players.PlayerAdded:Connect(alone)
for _, player in Players:GetPlayers() do
	alone(player)
end
local terrain = workspace.Terrain
local whole = false
for n in STONES do
	whole = whole or ONLY[n] == true
end
for k, one in GROUND do
	-- `still.py` lays each kind a material of its own beside it, since two slots with one material get none.
	terrain:SetMaterialSlot(43 + k, (Enum.Material :: any)[one[1]], `{one[2]}{k}`, one[3])
	workspace:SetAttribute(`Ground{k}`, `{one[2]} {math.round(one[3].R * 255)},{math.round(one[3].G * 255)},{math.round(one[3].B * 255)}`)
end
if ONLY[55] or ONLY[56] or ONLY[57] then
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
end

-- Ground whose material's picture is known dot by dot: where does it begin at each corner of the ground, and is it turned there?
-- Three materials: numbered squares, laid as the farm's ground is (`Organic`); the farm's stone, laid the same, for a Studio
-- that doesn't show the squares, since their file lies only on this computer; and the squares laid plainly (`Regular`).
for k, name in { "MarksOrganic", "StoneOrganic", "MarksRegular" } do
	if ONLY[104] or ONLY[105] or ONLY[106] or ONLY[107] or ONLY[112] or ONLY[113] or ONLY[114] or ONLY[115] or ONLY[116] or whole then
		terrain:SetMaterialSlot(51 + k, Enum.Material.LeafyGrass, name, rgb(255, 255, 255))
	end
end
-- `wide` x `deep` cells of four studs round `middle`, so its corners lie at whole fours. `high` says how high the ground is at a
-- place, `kind` of what it is. A cell carries the ground four studs times its share over its own middle.
local function ground(middle: Vector3, wide: number, deep: number, tall: number, high: (number, number) -> number, kind: (number, number) -> number)
	local kinds, fulls = {}, {}
	for i = 1, wide do
		kinds[i], fulls[i] = {}, {}
		for y = 1, tall do
			kinds[i][y], fulls[i][y] = {}, {}
			for j = 1, deep do
				local x, z = (i - wide / 2) * 4 - 2, (j - deep / 2) * 4 - 2
				local full = math.clamp((high(x, z) + 8 - (y - 0.5) * 4) / 4, 0, 1)
				kinds[i][y][j], fulls[i][y][j] = if full > 0 then kind(x, z) else 0, full
			end
		end
	end
	local from = middle - Vector3.new(wide * 2, 8, deep * 2)
	terrain:WriteVoxelChannels(Region3.new(from, from + Vector3.new(wide, tall, deep) * 4), 4, { SolidMaterialIndex = kinds, SolidOccupancy = fulls })
end
-- Stone to the north, the squares as the farm's ground in the middle, the squares laid plainly to the south.
local function stripes(_: number, z: number): number
	return if z < -4 then 53 elseif z < 4 then 52 else 54
end
for n, middle in { [104] = Vector3.new(0, 0, 0), [105] = Vector3.new(-512, 0, 256), [106] = Vector3.new(-388, 64, 420) } do
	if ONLY[n] then
		if n == 104 and (ONLY[55] or ONLY[56] or ONLY[57]) then
			warn("STILL WRONG cards 55 to 57 and card 104 lie on the same ground: build a place for each")
		end
		ground(middle, 24, 16, 4, function()
			return 0
		end, stripes)
	end
end
-- The stone alone, over the whole picture, seen from high up. The first lies under the whole farm, whose ground has 121 x 121
-- corners at height 0, the second where the evening's pictures see the ground, and the third has eight steps, each a cell higher
-- than the one before.
local function steps(x: number): number
	return 4 * math.clamp(x // 40 + 4, 0, 7)
end
for _, one in {
	{ { 112, 114, 116 }, Vector3.zero, 164, 184 },
	{ { 113 }, Vector3.new(-2448, 0, 124), 84, 48 },
	{ { 115 }, Vector3.new(-1000, 64, 420), 84, 48 },
} :: { { any } } do
	for _, n in one[1] do
		if ONLY[n] then
			if ONLY[55] or ONLY[56] or ONLY[57] or ONLY[104] or ONLY[105] or ONLY[106] then
				warn(`STILL WRONG card {n} lies on the same ground as an older one: build a place for each`)
			end
			ground(one[2], one[3], one[4], if n == 115 then 11 else 4, function(x)
				return if n == 115 then steps(x) else 0
			end, function()
				return 53
			end)
			break
		end
	end
end
-- The same for the whole ground of a game (`look/cards/ground.tsv`): a piece for each card, wider than its picture. Where two lie on
-- each other they are alike.
for n, middle in STONES do
	if ONLY[n] then
		ground(middle, 164, 92, 4, function()
			return 0
		end, function()
			return 53
		end)
	end
end
-- A hill, its west half of the squares and its east half of the stone: flat at the top, then 27 degrees, then 63.
if ONLY[107] then
	ground(Vector3.new(-200, 0, 600), 32, 18, 9, function(x, z)
		local out = math.max(math.abs(x), math.abs(z))
		return math.clamp(if out < 12 then 20 - (out - 4) / 2 else 16 - (out - 12) * 2, 0, 20)
	end, function(x)
		return if x < 0 then 52 else 53
	end)
end
