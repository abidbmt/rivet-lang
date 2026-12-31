--!nocheck
-- What Roblox makes of known things in known light (`tools/still.py cards`): cards, balls, haze, lamps, shadows, ground and
-- smoke, one after the other, each still until its picture was taken. From the pictures come the numbers in
-- `tools/look/src/tune.rs`, so that our own drawer guesses nothing that can be measured. `ONLY` is put before it: the cards
-- that are to be shown, `{ [92] = true }`. A card keeps its number for good, so a new one goes to the end.
local Lighting = game:GetService("Lighting")
local Run = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
if not game:IsLoaded() then
	game.Loaded:Wait()
end

local white, black = Color3.new(1, 1, 1), Color3.new()
local function grey(c: number): Color3
	return Color3.new(c, c, c)
end
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

pcall(function()
	game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
end)
player:WaitForChild("PlayerGui").DescendantAdded:Connect(function(one)
	if one:IsA("ScreenGui") then
		one.Enabled = false
	end
end)
-- A picture says by itself which card it shows, and in which state: at its lower left lies a row of 33 squares, black or
-- white, 4 dots each. `BEGINS`, the card's number in 8, what its state adds up to in 16, and a white one. While a card is
-- being put up the row is away, so a picture that was taken too early or too late has none. `still.py taken` reads it.
local BEGINS = { 1, 1, 1, 0, 0, 1, 0, 1 }
local row = Instance.new("ScreenGui")
row.Name, row.IgnoreGuiInset, row.ScreenInsets, row.DisplayOrder, row.ResetOnSpawn = "CardNumber", true, Enum.ScreenInsets.None, 1000, false
row.Enabled = false
local squares: { Frame } = {}
for i = 1, 33 do
	local one = Instance.new("Frame")
	one.Size, one.Position = UDim2.fromOffset(4, 4), UDim2.new(0, (i - 1) * 4, 1, -4)
	one.BorderSizePixel, one.Parent = 0, row
	squares[i] = one
end
row.Parent = player.PlayerGui
local function say_number(n: number, state: number)
	for i, one in squares do
		local on = if i <= 8 then BEGINS[i] elseif i <= 16 then n // 2 ^ (16 - i) % 2 elseif i <= 32 then state // 2 ^ (32 - i) % 2 else 1
		one.BackgroundColor3 = if on == 1 then white else black
	end
	row.Enabled = true
end
local MIDDLE = CFrame.new(0, 1000, 0)
local at, wide = MIDDLE, 70
local function hold()
	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	workspace.CurrentCamera.CFrame = at
	workspace.CurrentCamera.FieldOfView = wide
end
Run:BindToRenderStep("Cards", 10000, hold)
Run.PreRender:Connect(hold)

for _, one in Lighting:GetChildren() do
	if not one:IsA("Sky") then
		one.Parent = nil
	end
end
local own = Lighting:FindFirstChildOfClass("Sky")
local shown = Instance.new("Folder")
shown.Name = "Cards"
shown.Parent = workspace

local function make(class: string, how: { [string]: any }): any
	local one = Instance.new(class)
	for name, value in how do
		if name ~= "Parent" then
			(one :: any)[name] = value
		end
	end
	one.Parent = how.Parent or shown
	return one
end
local function part(how: { [string]: any }): any
	local all = { Anchored = true, CastShadow = false, Material = Enum.Material.SmoothPlastic, Color = white }
	for name, value in how do
		all[name] = value
	end
	return make(how.Class or "Part", (function()
		all.Class = nil
		return all
	end)())
end

-- What a picture is asked about: a place, how far round it all is alike, and what stands there.
local asked: { string } = {}
local function ask(where: Vector3, half: number, what: string)
	local p, there = workspace.CurrentCamera:WorldToViewportPoint(where)
	local side = workspace.CurrentCamera:WorldToViewportPoint(where + at.RightVector * half)
	table.insert(asked, string.format("%.1f %.1f %.1f %s%s", p.X, p.Y, math.abs(side.X - p.X), what, if there then "" else " unseen"))
end
local function told(c: Color3): string
	return string.format("%d,%d,%d", c.R * 255 + 0.5, c.G * 255 + 0.5, c.B * 255 + 0.5)
end

-- The light of a picture: nothing at all, but what is named.
local NONE = {
	Ambient = black,
	OutdoorAmbient = black,
	Brightness = 0,
	ColorShift_Top = black,
	ColorShift_Bottom = black,
	EnvironmentDiffuseScale = 0,
	EnvironmentSpecularScale = 0,
	ExposureCompensation = 0,
	ShadowSoftness = 0.2,
	ClockTime = 15,
	GeographicLatitude = 52,
	GlobalShadows = true,
	FogStart = 0,
	FogEnd = 100000,
	FogColor = black,
}
local function light(how: { [string]: any })
	for name, value in NONE do
		(Lighting :: any)[name] = if how[name] ~= nil then how[name] else value
	end
end
local EVEN = { Ambient = white, OutdoorAmbient = white }

-- 17 greys, 17 steps of each color, and 102 colors by luck that is always the same.
local colors: { Color3 } = {}
for _, way in { white, Color3.new(1, 0, 0), Color3.new(0, 1, 0), Color3.new(0, 0, 1) } do
	for i = 0, 16 do
		local c = math.min(i * 16, 255) / 255
		table.insert(colors, Color3.new(way.R * c, way.G * c, way.B * c))
	end
end
local luck = Random.new(7)
while #colors < 170 do
	table.insert(colors, rgb(luck:NextInteger(0, 255), luck:NextInteger(0, 255), luck:NextInteger(0, 255)))
end
-- A wall of them, 17 beside and 10 over each other, ten studs before the eye.
local function chart(how: { [string]: any }?)
	for i, color in colors do
		local x, y = (i - 1) % 17 - 8, 4.5 - (i - 1) // 17
		local all = { Size = Vector3.new(1.3, 1.3, 0.2), CFrame = at * CFrame.new(x * 1.4, y * 1.4, -10.1), Color = color }
		for name, value in how or {} do
			all[name] = value
		end
		ask(part(all).Position, 0.5, told(color))
	end
end
local function towards(way: Vector3): CFrame
	return CFrame.lookAlong(MIDDLE.Position, way)
end
local function sun(): Vector3
	return Lighting:GetSunDirection()
end

-- Eight balls of what a part can be made of.
local function balls(only: { string }?)
	local M = Enum.Material
	local all = {
		{ "smooth white", M.SmoothPlastic, white, 0 },
		{ "smooth black", M.SmoothPlastic, black, 0 },
		{ "smooth grey", M.SmoothPlastic, grey(0.5), 0 },
		{ "plastic black", M.Plastic, black, 0 },
		{ "metal grey", M.Metal, grey(0.5), 0 },
		{ "smooth black mirror 0.3", M.SmoothPlastic, black, 0.3 },
		{ "smooth black mirror 1", M.SmoothPlastic, black, 1 },
		{ "foil white", M.Foil, white, 0 },
	}
	for i, one in all do
		local x, y = (i - 1) % 4 - 1.5, 0.5 - (i - 1) // 4
		local ball = part({
			Shape = Enum.PartType.Ball,
			Size = Vector3.one * 5,
			CFrame = at * CFrame.new(x * 5.6, y * 5.8, -10),
			Material = one[2],
			Color = one[3],
			Reflectance = one[4],
		})
		ask(ball.Position, 2.5, "ball " .. one[1])
	end
end

-- Cards at 17 distances, each as large as it looks: white, grey, black and red.
local function far_away()
	for i = 0, 16 do
		local far = 10 * 1.5 ^ i
		for k, color in { white, grey(0.5), black, Color3.new(0.8, 0.2, 0.1) } do
			local on = CFrame.new((i - 8) * 1.4 * far / 10, (1.5 - k) * 1.4 * far / 10, -far)
			ask(
				part({ Size = Vector3.new(0.13, 0.13, 0.01) * far, CFrame = at * on, Color = color }).Position,
				0.05 * far,
				string.format("%s far %.1f", told(color), (on.Position).Magnitude)
			)
		end
	end
	for _, up in { -30, -20, -10, 0, 3, 6, 10, 15, 20, 25, 30 } do
		ask(at * (CFrame.Angles(math.rad(up), 0, 0) * Vector3.new(0, 0, -100)) + at.RightVector * 121.5, 1, `sky {up}`)
	end
end
local function air(how: { [string]: any })
	local all = { Density = 0.27, Offset = 0, Haze = 0, Glare = 0, Color = white, Decay = white, Parent = Lighting }
	for name, value in how do
		all[name] = value
	end
	make("Atmosphere", all)
end

-- One white wall over the whole picture, asked about at 17 x 10 places.
local function sheet(ask_it: boolean?)
	part({ Size = Vector3.new(30, 18, 0.2), CFrame = at * CFrame.new(0, 0, -10.1) })
	for y = -4.5, 4.5 do
		for x = -8, 8 do
			if ask_it ~= false then
				ask((at * CFrame.new(x * 1.4, y * 1.4, -10)).Position, 0.1, string.format("sheet %.1f,%.1f", x * 1.4, y * 1.4))
			end
		end
	end
end
local function lamp(class: string, how: { [string]: any }, away: number)
	local holder = part({ Size = Vector3.one * 0.1, Transparency = 1, CFrame = at * CFrame.new(0, 0, -10 + away) })
	how.Parent = holder
	make(class, how)
end

-- Ground: eight kinds beside each other, each 24 studs wide, seen from above. `cards.server.luau` lays it.
local FLOOR = Vector3.new(0, 0, 0)
local function from_above(high: number, x: number, z: number)
	at = CFrame.lookAlong(FLOOR + Vector3.new(x, high, z), -Vector3.yAxis, -Vector3.zAxis)
	hold()
end
local function ask_ground()
	for k = 1, 8 do
		local x, z = ((k - 1) % 4) * 24 - 36, ((k - 1) // 4) * 24 - 12
		ask(FLOOR + Vector3.new(x, 0, z), 8, `ground {workspace:GetAttribute(`Ground{k}`)}`)
	end
end
-- The same materials on parts.
local function plates()
	local M = Enum.Material
	local all = { { M.LeafyGrass, "Turf" }, { M.Mud, "Mud" }, { M.Ground, "Track" }, { M.Cobblestone, "Stone" }, { M.Wood, "Wood" } }
	for i, kind in all do
		for k, color in { white, grey(0.5), rgb(205, 235, 175) } do
			local plate = part({
				Size = Vector3.new(16, 16, 1),
				CFrame = at * CFrame.new((i - 3) * 17, (2 - k) * 17, -40),
				Material = kind[1],
				MaterialVariant = kind[2],
				Color = color,
			})
			ask(plate.Position, 7.5, `plate {kind[2]} {told(color)}`)
		end
	end
end
-- Pieces of the farm, on their own.
local THINGS = { "HedgeB", "SwardB", "TreeLeaves", "Mark_dirtA", "HouseFront", "FarGreen2", "FarStone0", "BaleRound0" }
local function thing(name: string, long: number, where: CFrame): any
	for _, one in game:GetService("ReplicatedStorage"):QueryDescendants("MeshPart") do
		if one.Name:sub(1, #name) == name then
			local copy = one:Clone()
			copy:ClearAllChildren()
			for _, child in one:GetChildren() do
				if child:IsA("SurfaceAppearance") then
					child:Clone().Parent = copy
				end
			end
			copy.Anchored, copy.CastShadow = true, false
			copy.Size *= long / math.max(copy.Size.X, copy.Size.Y, copy.Size.Z)
			copy.CFrame = where
			copy.Parent = shown
			return copy
		end
	end
	error(`no {name} is here`)
end
local function things()
	for n, name in THINGS do
		local x, y = (n - 1) % 4 - 1.5, 0.5 - (n - 1) // 4
		local copy = thing(name, 5, at * CFrame.new(x * 5.6, y * 5.8, -10) * CFrame.Angles(math.rad(30), 0.5, 0))
		ask(copy.Position, 2.5, "thing " .. name)
	end
end

-- What flies: ten puffs of known size before a card of the same size.
local GLOW, SMOKE = "rbxassetid://90696566457919", "rbxassetid://121835415089505"
local puffs: { { any } } = {}
local function puff(k: number, picture: string, how: { [string]: any })
	local x, y = (k - 1) % 5 - 2, 0.5 - (k - 1) // 5
	local where = at * CFrame.new(x * 4.8, y * 6, -10)
	local holder = part({ Size = Vector3.one * 0.05, Transparency = 1, CFrame = where })
	local all = {
		Texture = picture,
		Rate = 0,
		Speed = NumberRange.new(0),
		Lifetime = NumberRange.new(100),
		Rotation = NumberRange.new(0),
		Size = NumberSequence.new(2),
		LightInfluence = 0,
		LightEmission = 0,
		Transparency = NumberSequence.new(0),
		EmissionDirection = Enum.NormalId.Front,
		Shape = Enum.ParticleEmitterShape.Box,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
	}
	for name, value in how do
		all[name] = value
	end
	all.Parent = holder
	make("ParticleEmitter", all):Emit(1)
	-- Four small marks at the corners of the size that was asked for.
	local half = all.Size.Keypoints[1].Value / 2
	for _, to in { Vector3.new(1, 1), Vector3.new(-1, 1), Vector3.new(1, -1), Vector3.new(-1, -1) } do
		part({ Size = Vector3.new(0.1, 0.1, 0.02), CFrame = where * CFrame.new(to * half), Color = rgb(255, 0, 0), Material = Enum.Material.Neon })
	end
	ask(where.Position, half, how.Name or "puff")
end

local FARM = { Density = 0.27, Offset = 0.1, Haze = 0.9, Glare = 0.05, Color = Color3.new(0.76, 0.78, 0.8), Decay = Color3.new(0.5, 0.53, 0.56) }
local function flat(way: Vector3): Vector3
	return (way * Vector3.new(1, 0, 1)).Unit
end
local function with(all: { [string]: any }, more: { [string]: any }): { [string]: any }
	local out = table.clone(all)
	for name, value in more do
		out[name] = value
	end
	return out
end
local ACROSS = CFrame.Angles(0, math.rad(90), 0)

-- Each picture: its name, how long the game needs until it stands, and what is put up. What an earlier one put up is gone.
local pictures: { { any } } = {}
local function picture(name: string, waits: number, put: () -> ())
	table.insert(pictures, { name, waits, put })
end
local function charted(name: string, how: { [string]: any }, effect: { [string]: any }?)
	picture(name, 0.6, function()
		light(how)
		if effect then
			make("ColorCorrectionEffect", with({ Parent = Lighting }, effect))
		end
		chart()
	end)
end
charted("even 1", EVEN)
charted("even 0.5", { Ambient = grey(0.5), OutdoorAmbient = grey(0.5) })
charted("even 0.25", { Ambient = grey(0.25), OutdoorAmbient = grey(0.25) })
charted("even 1, exposure -2", with(EVEN, { ExposureCompensation = -2 }))
charted("even 1, exposure 1", with(EVEN, { ExposureCompensation = 1 }))
charted("even 1, exposure 3", with(EVEN, { ExposureCompensation = 3 }))
charted("contrast 0.5", EVEN, { Contrast = 0.5 })
charted("saturation -0.5", EVEN, { Saturation = -0.5 })
charted("brightness 0.2", EVEN, { Brightness = 0.2 })
charted("tint", EVEN, { TintColor = Color3.new(1, 0.7, 0.4) })
for _, one in { { 1, 0 }, { 3, 0 }, { 10, 0 }, { 3, 60 } } do
	picture(`sun {one[1]}, {one[2]} degrees aside`, 0.8, function()
		light({ Brightness = one[1] })
		at = towards(-sun()) * CFrame.Angles(0, math.rad(one[2]), 0)
		hold()
		chart()
	end)
end
picture("neon", 0.6, function()
	light({})
	chart({ Material = Enum.Material.Neon })
end)
picture("even 1, half clear before white", 0.6, function()
	light(EVEN)
	part({ Size = Vector3.new(30, 18, 0.2), CFrame = at * CFrame.new(0, 0, -11) })
	chart({ Transparency = 0.5 })
end)

for _, one in {
	{ "sun 3 with shifts", { Brightness = 3, ColorShift_Top = Color3.new(0.5, 0, 0), ColorShift_Bottom = Color3.new(0, 0, 0.5) } },
	{ "sun 3", { Brightness = 3 } },
	{ "the sky, matt 1", { EnvironmentDiffuseScale = 1 } },
	{ "the sky, matt 0.5", { EnvironmentDiffuseScale = 0.5 } },
	{ "the sky, mirrored 1", { EnvironmentSpecularScale = 1 } },
	{ "the sky, mirrored 0.5", { EnvironmentSpecularScale = 0.5 } },
	{ "outside red, inside blue", { OutdoorAmbient = Color3.new(1, 0, 0), Ambient = Color3.new(0, 0, 1) } },
} do
	picture("balls, " .. one[1], 2.5, function()
		light(one[2])
		at = towards(flat(-sun())) * CFrame.Angles(0, math.rad(35), 0)
		hold()
		balls()
	end)
end
picture("a tunnel, outside red, inside blue", 3, function()
	light({ OutdoorAmbient = Color3.new(1, 0, 0), Ambient = Color3.new(0, 0, 1) })
	for _, side in { Vector3.xAxis, -Vector3.xAxis, Vector3.yAxis, -Vector3.yAxis } do
		local flat_one = Vector3.new(24, 24, 160) - side:Abs() * 22
		part({ Size = flat_one, CFrame = at * CFrame.new(side * 11 - Vector3.zAxis * 90), CastShadow = true })
	end
	part({ Size = Vector3.new(24, 24, 2), CFrame = at * CFrame.new(0, 0, -171), CastShadow = true })
	for far = 14, 160, 6 do
		ask(at * Vector3.new(0, -10, -far), 0.3, `floor {far - 10} inside`)
	end
end)

for _, one in {
	{ "density 0.1", { Density = 0.1 } },
	{ "density 0.27", {} },
	{ "density 0.5", { Density = 0.5 } },
	{ "density 1", { Density = 1 } },
	{ "offset 0.5", { Offset = 0.5 } },
	{ "offset 1", { Offset = 1 } },
	{ "haze 1", { Haze = 1 } },
	{ "haze 5", { Haze = 5 } },
	{ "color", { Color = Color3.new(0.2, 0.4, 0.8), Decay = Color3.new(0.8, 0.2, 0.1), Haze = 2 } },
	{ "haze 2 glare 5, to the sun", { Haze = 2, Glare = 5 }, 0 },
	{ "haze 2 glare 5, away", { Haze = 2, Glare = 5 }, 180 },
	{ "farm, to the sun", FARM, 0 },
	{ "farm, away", FARM, 180 },
	{ "farm, aside", FARM },
} do
	picture("air, " .. one[1], 1.5, function()
		light(with(EVEN, { Brightness = 1 }))
		air(one[2])
		at = towards(flat(sun())) * CFrame.Angles(0, math.rad(one[3] or 90), 0)
		hold()
		far_away()
	end)
end
picture("fog 100 to 1000", 1, function()
	light(with(EVEN, { FogStart = 100, FogEnd = 1000, FogColor = Color3.new(0.6, 0.3, 0.3) }))
	far_away()
end)

for _, one in {
	{ "PointLight", { Brightness = 1, Range = 16 }, 4 },
	{ "PointLight", { Brightness = 4, Range = 16 }, 4 },
	{ "PointLight", { Brightness = 1, Range = 60 }, 4 },
	{ "SpotLight", { Brightness = 1, Range = 30, Angle = 60, Face = Enum.NormalId.Front }, 8 },
	{ "SurfaceLight", { Brightness = 1, Range = 16, Angle = 90, Face = Enum.NormalId.Front }, 4 },
} do
	picture(`{one[1]} {one[2].Brightness}, range {one[2].Range}, {one[3]} before`, 1, function()
		light({})
		sheet()
		lamp(one[1], with({ Shadows = false }, one[2]), one[3])
	end)
end
for _, soft in { 0, 0.2, 0.5, 1 } do
	picture(`shadows, softness {soft}`, 1, function()
		light({ Brightness = 3, ShadowSoftness = soft })
		at = towards(-sun()) * CFrame.Angles(0, math.rad(35), 0)
		hold()
		sheet(false)
		for i, away in { 0.5, 2, 8, 30 } do
			local on = at * Vector3.new(0, (2.5 - i) * 3, -10)
			part({ Size = Vector3.new(6, 0.8, 0.2), CFrame = CFrame.lookAlong(on + sun() * away, sun(), at.UpVector), CastShadow = true, Transparency = 0 })
			ask(on, 3, `shadow of a bar {away} away`)
		end
	end)
end

picture("bloom 1, size 24, over 0.8", 1, function()
	light({ Ambient = grey(0.2), OutdoorAmbient = grey(0.2) })
	make("BloomEffect", { Intensity = 1, Size = 24, Threshold = 0.8, Parent = Lighting })
	sheet(false)
	for i, size in { 0.2, 1, 3 } do
		local card = part({ Size = Vector3.new(size, size, 0.1), CFrame = at * CFrame.new((i - 2) * 7, 0, -9), Material = Enum.Material.Neon })
		ask(card.Position, size / 2, "bright")
	end
end)

picture("plates, even 1", 4, function()
	light(EVEN)
	plates()
end)
picture("plates, sun 3", 1, function()
	light({ Brightness = 3 })
	at = towards(-sun())
	hold()
	plates()
end)
picture("things, even 1", 4, function()
	light(EVEN)
	things()
end)
picture("things, sun 3", 1, function()
	light({ Brightness = 3 })
	at = towards(-sun()) * CFrame.Angles(0, math.rad(35), 0)
	hold()
	things()
end)
picture("things, the sky", 2.5, function()
	light({ EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1 })
	things()
end)
picture("ground, even 1", 6, function()
	light(EVEN)
	from_above(40, 0, 0)
	ask_ground()
end)
picture("ground, sun 3", 1, function()
	light({ Brightness = 3 })
	from_above(40, 0, 0)
	ask_ground()
end)
picture("ground, even 1, near", 1.5, function()
	light(EVEN)
	from_above(14, 24, 0)
end)

picture("puffs that glow", 1, function()
	light({ Ambient = grey(0.2), OutdoorAmbient = grey(0.2) })
	part({ Size = Vector3.new(30, 18, 0.2), CFrame = at * CFrame.new(0, 0, -12), Color = grey(0.5) })
	puff(1, GLOW, { Name = "size 2" })
	puff(2, GLOW, { Name = "size 4", Size = NumberSequence.new(4) })
	puff(3, GLOW, { Name = "squash 1", Squash = NumberSequence.new(1) })
	puff(4, GLOW, { Name = "squash -1", Squash = NumberSequence.new(-1) })
	puff(5, GLOW, { Name = "squash 0.5", Squash = NumberSequence.new(0.5) })
	puff(6, GLOW, { Name = "emission 1", LightEmission = 1 })
	puff(7, GLOW, { Name = "emission 0.5", LightEmission = 0.5 })
	puff(8, GLOW, { Name = "brightness 3", Brightness = 3 })
	puff(9, GLOW, { Name = "half clear, red", Transparency = NumberSequence.new(0.5), Color = ColorSequence.new(rgb(255, 0, 0)) })
	puff(10, GLOW, { Name = "nearer", ZOffset = 4 })
end)
for _, one in { { "even 0.5", { Ambient = grey(0.5), OutdoorAmbient = grey(0.5) } }, { "sun 3", { Brightness = 3 } }, { "the sky", { EnvironmentDiffuseScale = 1 } } } do
	picture("puffs in the light, " .. one[1], 1.5, function()
		light(one[2])
		for i = 0, 4 do
			local how = { Name = `takes {i * 0.25} of the light`, LightInfluence = i * 0.25 }
			puff(i + 1, GLOW, how)
			puff(i + 6, SMOKE, with(how, { Name = `smoke takes {i * 0.25}` }))
		end
	end)
end

-- What Roblox's own materials do to a color, for whoever wears no picture of ours: the mean of each is written down, never its
-- picture. A block is 12 studs wide, since they repeat after about ten.
local OURS: { [Enum.Material]: boolean } = { [Enum.Material.Air] = true, [Enum.Material.Water] = true, [Enum.Material.ForceField] = true }
local function materials(color: Color3)
	local n = 0
	for _, material in Enum.Material:GetEnumItems() do
		if OURS[material] then
			continue
		end
		local x, y = n % 9 - 4, 2 - n // 9
		n += 1
		pcall(function()
			ask(part({ Size = Vector3.new(12, 12, 1), CFrame = at * CFrame.new(x * 13, y * 13, -48), Material = material, Color = color }).Position, 5, material.Name)
		end)
	end
end
for _, one in { { "white", white }, { "grey", grey(0.5) }, { "red", rgb(200, 40, 40) } } do
	picture(`materials, {one[1]}, even 1`, 4, function()
		light(EVEN)
		materials(one[2])
	end)
end
for _, aside in { 0, 60 } do
	picture(`materials, white, sun 3, {aside} degrees aside`, 1.5, function()
		light({ Brightness = 3 })
		at = towards(-sun()) * CFrame.Angles(0, math.rad(aside), 0)
		hold()
		materials(white)
	end)
end
picture("materials, white, the sky", 2.5, function()
	light({ EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1 })
	materials(white)
end)

-- Roblox's own skies: that of a place without a `Sky`, that of its templates, and that of a `Sky` nobody said a thing about.
-- How bright each is, and of what color, by the way one looks, is written down, never its picture. Each side of it fills
-- the height of one picture.
local TEMPLATE = {
	SkyboxBk = "rbxassetid://6444884337", SkyboxFt = "rbxassetid://6444884337", SkyboxLf = "rbxassetid://6444884337",
	SkyboxRt = "rbxassetid://6444884337", SkyboxUp = "rbxassetid://6412503613", SkyboxDn = "rbxassetid://6444884785",
	CelestialBodiesShown = false, StarCount = 0,
}
local SIDES = {
	{ "Ft", 0, 0 }, { "Lf", 90, 0 }, { "Bk", 180, 0 }, { "Rt", 270, 0 }, { "Up", 0, 90 }, { "Dn", 0, -90 },
}
local function sky(is: { [string]: any }?, air: { [string]: any }?, round: number, up: number, high: number)
	light({ Ambient = grey(0.275), OutdoorAmbient = grey(0.275), Brightness = 4 })
	if own then
		own.Parent = nil
	end
	if is then
		make("Sky", with({ Parent = Lighting }, is))
	end
	if air then
		make("Atmosphere", with({ Parent = Lighting }, air))
	end
	at = CFrame.new(at.Position) * CFrame.Angles(0, math.rad(round), 0) * CFrame.Angles(math.rad(up), 0, 0)
	wide = high
	hold()
end
for _, one in { { "none" }, { "template", TEMPLATE }, { "unsaid", { CelestialBodiesShown = false, StarCount = 0 } } } :: { { any } } do
	for _, side in SIDES do
		picture(`sky {one[1]}, {side[1]}`, 1.5, function()
			sky(one[2], nil, side[2], side[3], 90)
		end)
	end
end
for _, one in {
	{ "the usual air", { Density = 0.3, Offset = 0.25, Color = rgb(199, 199, 199), Decay = rgb(106, 112, 125), Glare = 0, Haze = 0 } },
	{ "thick air", { Density = 0.4, Offset = 0.5, Color = rgb(199, 199, 199), Decay = rgb(106, 112, 125), Glare = 0, Haze = 2 } },
} :: { { any } } do
	for _, up in { 0, 90, -90 } do
		picture(`sky template, {one[1]}, {up} degrees up`, 1.5, function()
			sky(TEMPLATE, one[2], 0, up, 90)
		end)
	end
end

-- What the first round left open. Nothing of it was photographed yet: it stands here for the next time somebody sits at the PC.
-- Two corrections at once, in both orders: does the second begin where the first ended?
for _, order in { { 1, 2 }, { 2, 1 } } do
	picture(`two corrections, {order[1]} first`, 0.6, function()
		light(EVEN)
		local two = { { Contrast = 0.3, Saturation = -0.4 }, { Brightness = 0.1, TintColor = Color3.new(1, 0.8, 0.6) } }
		for _, k in order do
			make("ColorCorrectionEffect", with({ Parent = Lighting }, two[k]))
		end
		chart()
	end)
end
-- Things that mirror a little, as the F-16's sea and the racer's do. Aside, as card 14: straight before the sun its own shine
-- would lie over what they mirror.
for _, mirrors in { 0.06, 0.12 } do
	picture(`the chart mirrors {mirrors}`, 2.5, function()
		light({ Brightness = 3, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1 })
		at = towards(-sun()) * CFrame.Angles(0, math.rad(60), 0)
		hold()
		chart({ Reflectance = mirrors })
	end)
end
-- One lamp close to a floor of each kind: how strong and how wide it shines on rough stone and on smooth paint.
for _, material in { Enum.Material.SmoothPlastic, Enum.Material.Plastic, Enum.Material.Slate, Enum.Material.Rock } do
	picture(`a lamp over {material.Name}`, 2.5, function()
		light({})
		at = MIDDLE * CFrame.new(0, 6, 14) * CFrame.Angles(math.rad(-22), 0, 0)
		hold()
		part({ Size = Vector3.new(60, 1, 60), CFrame = MIDDLE * CFrame.new(0, -0.5, 0), Material = material, Color = grey(0.5) })
		local bulb = part({ Size = Vector3.one * 0.2, CFrame = MIDDLE * CFrame.new(0, 4, -4), Transparency = 1 })
		make("PointLight", { Parent = bulb, Brightness = 2, Range = 24, Color = rgb(255, 190, 120), Shadows = false })
	end)
end
-- Does the softness of shadows also go for those that a lamp throws? A post before a lamp.
for _, soft in { 0, 1 } do
	picture(`a lamp's shadow, softness {soft}`, 1, function()
		light({ ShadowSoftness = soft })
		at = MIDDLE * CFrame.new(0, 22, 0) * CFrame.Angles(math.rad(-90), 0, 0)
		hold()
		part({ Size = Vector3.new(60, 1, 60), CFrame = MIDDLE * CFrame.new(0, -0.5, 0) })
		part({ Size = Vector3.new(1, 6, 1), CFrame = MIDDLE * CFrame.new(4, 3, 0), CastShadow = true })
		local bulb = part({ Size = Vector3.one * 0.2, CFrame = MIDDLE * CFrame.new(-4, 4, 0), Transparency = 1 })
		make("PointLight", { Parent = bulb, Brightness = 2, Range = 40, Shadows = true })
	end)
end
-- The soft dark where things touch: crates of three sizes in a corner, where nothing but the sky gives light. The three on the
-- left throw a shadow, the three on the right don't, which says whether that has a part in it.
picture("crates in a corner", 2.5, function()
	light({ OutdoorAmbient = grey(0.5), EnvironmentDiffuseScale = 1 })
	at = MIDDLE * CFrame.new(0, 5, 9) * CFrame.Angles(math.rad(-20), 0, 0)
	hold()
	part({ Size = Vector3.new(60, 1, 60), CFrame = MIDDLE * CFrame.new(0, -0.5, 0), CastShadow = true })
	part({ Size = Vector3.new(60, 12, 1), CFrame = MIDDLE * CFrame.new(0, 6, -6), CastShadow = true })
	for k, casts in { true, false } do
		for i, long in { 1, 2, 4 } do
			local x = k * 15 - 31.5 + i * 3 + long / 2
			local crate = part({ Size = Vector3.one * long, CFrame = MIDDLE * CFrame.new(x, long / 2, -5.5 + long / 2), CastShadow = casts })
			ask(crate.Position + Vector3.zAxis * long / 2, long / 2, `crate {long} casts {casts}`)
		end
	end
end)
-- From which distance on a plain piece has no shine of the sun: equal plates, each farther away and as much larger. Each is
-- turned so that it mirrors the sun right into the eye, so that only the distance differs.
picture("plates far away, the sun behind them", 1, function()
	light({ Brightness = 3, ClockTime = 17 })
	task.wait()
	local way = sun()
	at = CFrame.lookAlong(MIDDLE.Position, Vector3.new(way.X, -0.15 * math.sqrt(way.X ^ 2 + way.Z ^ 2), way.Z))
	hold()
	for i, far in { 400, 800, 1100, 1400, 1700, 2000, 2250, 2500 } do
		local x, y = (i - 1) % 4 - 1.5, 0.5 - (i - 1) // 4
		local middle = at * Vector3.new(x * 0.4 * far, y * 0.4 * far, -far)
		local out = (middle - at.Position).Unit
		local plate = part({ Size = Vector3.new(0.3, 0.6, 0.002) * far, CFrame = CFrame.lookAlong(middle, way - out, out), Color = grey(0.3) })
		ask(plate.Position, 0.05 * far, `{far} deep, {math.round((middle - at.Position).Magnitude)} away`)
	end
end)

-- Where a material's picture begins on the ground: it is another place at each corner, and nobody knows the rule. The server lays
-- numbered squares there, `watch/corners.py` finds which of them lies at which corner, and how it is turned. At the middle of
-- the world, 512 and 256 studs aside (does the rule repeat?), at an odd place 64 studs up, and on a hill.
local function corners(middle: Vector3, high: number, name: string)
	light(EVEN)
	at = CFrame.lookAlong(middle + Vector3.yAxis * high, -Vector3.yAxis, -Vector3.zAxis)
	hold()
	if name == "flat" then
		for z = -16, 16, 4 do
			for x = -28, 28, 4 do
				ask(middle + Vector3.new(x, 0, z), 1, `corner {middle.X + x},{middle.Y},{middle.Z + z}`)
			end
		end
	else
		for _, to in { Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis } do
			ask(middle + to * 8 + Vector3.yAxis * 18, 2, `gentle side {to}`)
			ask(middle + to * 16 + Vector3.yAxis * 8, 2, `steep side {to}`)
		end
	end
end
for _, one in { { "the world's middle", Vector3.zero }, { "512 and 256 aside", Vector3.new(-512, 0, 256) }, { "an odd place, 64 up", Vector3.new(-388, 64, 420) } } :: { { any } } do
	picture(`marks on the ground, {one[1]}`, 6, function()
		corners(one[2], 26, "flat")
	end)
end
picture("marks on a hill", 6, function()
	corners(Vector3.new(-200, 0, 600), 50, "hill")
end)
-- Roblox's own materials as a floor in the sun: how bright each is, and how much it shines, by how steeply one looks. A number is
-- read off it, never its grain. On the left the floor lies 12 studs below the eye and on the right 120, and from the middle
-- outwards both have the same strips, so that the two stand under the same angles.
for _, one in { { "toward the sun", 0 }, { "away from it", 180 } } :: { { any } } do
	picture(`floors in the sun, {one[1]}`, 5, function()
		light({ Brightness = 3 })
		local level = towards(flat(sun())) * CFrame.Angles(0, math.rad(one[2]), 0)
		at = level * CFrame.Angles(math.rad(-38), 0, 0)
		hold()
		for _, half in { { -1, 12 }, { 1, 120 } } do
			local side, deep = half[1], half[2]
			for i, material in { Enum.Material.Concrete, Enum.Material.Slate, Enum.Material.Ground, Enum.Material.Grass, Enum.Material.SmoothPlastic } do
				local x, strip = side * (i - 0.5) * 0.4 * deep, 0.4 * deep
				part({ Size = Vector3.new(strip, 1, 10 * deep), CFrame = level * CFrame.new(x, -deep - 0.5, -4 * deep), Material = material, Color = grey(0.5) })
				for _, down in { 15, 25, 38, 50, 60 } do
					ask(level * Vector3.new(x, -deep, -deep / math.tan(math.rad(down))), strip * 0.4, `floor {material.Name} {deep} below, {down} degrees down`)
				end
			end
		end
	end)
end

-- What a part's own color does to a picture that lies on it, with holes and without: four things in three colors, all in even light.
local WORN = { "HedgeB", "TreeLeaves", "StackCaps", "Sacks" }
picture("things in three colors", 5, function()
	light(EVEN)
	for i, name in WORN do
		for k, color in { white, grey(0.64), rgb(205, 180, 140) } do
			local copy = thing(name, 4, at * CFrame.new((i - 2.5) * 5, (2 - k) * 4.4, -10) * CFrame.Angles(math.rad(30), 0.5, 0))
			copy.Color = color
			ask(copy.Position, 2, `thing {name} {told(color)}`)
		end
	end
end)
-- What a `Highlight` does: how wide its line is, and how its two colors are mixed with what they lie on.
picture("a glow around things", 2, function()
	light(EVEN)
	for i, clear in { 0, 0.5, 1 } do
		for k, line in { 0, 0.5 } do
			local one = part({ Size = Vector3.one * 3, CFrame = at * CFrame.new((i - 2) * 6, 3 - (k - 1) * 6, -12), Color = grey(0.5) })
			make("Highlight", { Parent = one, FillColor = rgb(255, 60, 60), OutlineColor = rgb(60, 60, 255), FillTransparency = clear, OutlineTransparency = line })
			ask(one.Position, 1, `glow fill {clear} line {line}`)
		end
	end
end)
-- The farm's stone laid as its ground is, over the whole picture: which part of it lies at each corner. The numbered squares never
-- came, since Studio shows no file of its own computer on the ground, and the stone can be told dot by dot as well. From high up,
-- so that one picture has thousands of corners: 16 dots from one to the next are enough, tried with places that were known.
for _, one in
	{
		{ "stone on the ground where the farm is seen", Vector3.new(0, 0, 64), 125, 8 },
		{ "stone on the ground where the evening is seen", Vector3.new(-2448, 0, 124), 125, 8 },
		{ "stone on the farm's whole ground, its south", Vector3.new(0, 0, 72), 250, 16 },
		{ "stone on steps, each a cell higher", Vector3.new(-1000, 64, 420), 140, 8 },
		{ "stone on the farm's whole ground, its north", Vector3.new(0, 0, -72), 250, 16 },
	} :: { { any } }
do
	picture(one[1], 6, function()
		light(EVEN)
		at = CFrame.lookAlong(one[2] + Vector3.yAxis * one[3], -Vector3.yAxis, -Vector3.zAxis)
		hold()
		local step = one[4] * 4
		for j = -2, 2 do
			for i = -4, 4 do
				local to = one[2] + Vector3.new(i * step, 0, j * step)
				ask(to, 1, `corner {to.X},{to.Y},{to.Z}`)
			end
		end
	end)
end
-- Leaves got a fifth less of the sky's light than solid things in the farm and the road. Has their own shadow a part in it?
picture("things that throw a shadow, and don't", 5, function()
	light({ OutdoorAmbient = grey(0.5), EnvironmentDiffuseScale = 1 })
	for i, name in WORN do
		for k, casts in { true, false } do
			local copy = thing(name, 6, at * CFrame.new((i - 2.5) * 7, (1.5 - k) * 8, -16) * CFrame.Angles(math.rad(30), 0.5, 0))
			copy.CastShadow = casts
			ask(copy.Position, 2.5, `thing {name} casts {casts}`)
		end
	end
end)

-- How Roblox lays its own concrete and slate, seen straight from above in even light. Two floors of two sizes, one of them moved
-- by an odd way: whether the picture begins at the block or in the world, and which pieces of it lie where.
for _, material in { Enum.Material.Concrete, Enum.Material.Slate } do
	picture(`a floor of {material.Name} from above`, 5, function()
		light(EVEN)
		at = MIDDLE * CFrame.new(0, 26, 0) * CFrame.Angles(math.rad(-90), 0, 0)
		hold()
		for _, one in { { Vector3.new(32, 1, 40), Vector3.new(-16, -0.5, 0) }, { Vector3.new(30, 1, 37), Vector3.new(15.6, -0.5, 1.3) } } do
			local floor = part({ Size = one[1], CFrame = MIDDLE * CFrame.new(one[2]), Material = material })
			ask(floor.Position + Vector3.yAxis / 2, 14, `floor {material.Name} {floor.Size}`)
		end
	end)
end

-- What is there, in words: the size, the camera, the light, how much stands there, and what is asked. Its sum tells one state
-- from another.
local function state_of(n: number): ({ string }, number)
	local size, way = workspace.CurrentCamera.ViewportSize, sun()
	local lit = {}
	for name in NONE do
		table.insert(lit, `{name}={(Lighting :: any)[name]}`)
	end
	table.sort(lit)
	for _, one in Lighting:GetChildren() do
		table.insert(lit, one.ClassName)
	end
	local lines = {
		string.format("EYE %d %d %d sun %.5f %.5f %.5f at %s", n, size.X, size.Y, way.X, way.Y, way.Z, tostring(workspace.CurrentCamera.CFrame)),
		`LIT {n} {table.concat(lit, ";")}`,
		`THERE {n} {#shown:GetDescendants()} things, {string.format("%.2f", workspace.CurrentCamera.FieldOfView)} degrees high`,
	}
	for i = 1, #asked, 14 do
		table.insert(lines, `ASK {n} {table.concat(asked, "|", i, math.min(i + 13, #asked))}`)
	end
	local sum = 7
	for _, line in lines do
		for i = 1, #line do
			sum = (sum * 31 + line:byte(i)) % 65521
		end
	end
	return lines, sum
end

-- Every picture there is comes in before the first is taken, and what doesn't is named.
local Files = game:GetService("ContentProvider")
Files:PreloadAsync({ game:GetService("MaterialService"), Lighting }, function(id: string, how: Enum.AssetFetchStatus)
	if how ~= Enum.AssetFetchStatus.Success then
		print(`STILL LACKS {id} {how.Name}`)
	end
end)
-- The same stone over the whole ground of a game, one picture after the other: `look/cards/ground.tsv` says where. Read off cards 114
-- and 116, whose 5,693 corners that a lower card shows as well were all right.
for n = 120, 120 + 999 do
	local middle = STONES[n]
	if middle == nil then
		break
	end
	picture(`stone on the ground at {middle.X // 4} {middle.Z // 4}`, 6, function()
		light(EVEN)
		at = CFrame.lookAlong(middle + Vector3.yAxis * 250, -Vector3.yAxis, -Vector3.zAxis)
		hold()
		for j = -2, 2 do
			for i = -4, 4 do
				local to = middle + Vector3.new(i * 48, 0, j * 40)
				ask(to, 1, `corner {to.X},{to.Y},{to.Z}`)
			end
		end
	end)
end

-- How a rim of leaves is drawn. In the games' pictures a dot of a leaf is there by quarters, never softly: five steps. Which share
-- of a picture gives which step? Pictures that are made here, white where they are there, before black, so that no file is needed:
-- a slope over many dots and over few, dots that lie so close that one of the screen holds many, and two sheets over each other.
local Assets = game:GetService("AssetService")
local square: any
local function cut_out(size: number, there: (number, number) -> number, color: Color3, wide_: number, high: number, where: CFrame, mode: string?): any
	if square == nil then
		square = Assets:CreateEditableMesh()
		local points, normal = {}, square:AddNormal(Vector3.zAxis)
		for i, to in { Vector2.new(0, 0), Vector2.new(0, 1), Vector2.new(1, 1), Vector2.new(1, 0) } do
			points[i] = { square:AddVertex(Vector3.new(to.X - 0.5, 0.5 - to.Y, 0)), square:AddUV(to) }
		end
		for _, three in { { 1, 2, 3 }, { 1, 3, 4 } } do
			local face = square:AddTriangle(points[three[1]][1], points[three[2]][1], points[three[3]][1])
			square:SetFaceNormals(face, { normal, normal, normal })
			square:SetFaceUVs(face, { points[three[1]][2], points[three[2]][2], points[three[3]][2] })
		end
	end
	local image = Assets:CreateEditableImage({ Size = Vector2.new(size, size) })
	local dots = buffer.create(size * size * 4)
	for y = 0, size - 1 do
		for x = 0, size - 1 do
			local to = (y * size + x) * 4
			buffer.writeu32(dots, to, 0xFFFFFF)
			buffer.writeu8(dots, to + 3, math.clamp(math.round(there(x, y) * 255), 0, 255))
		end
	end
	image:WritePixelsBuffer(Vector2.zero, Vector2.new(size, size), dots)
	local one = Assets:CreateMeshPartAsync(Content.fromObject(square))
	one.Anchored, one.CastShadow, one.Material, one.Color = true, false, Enum.Material.SmoothPlastic, white
	one.Size, one.CFrame = Vector3.new(wide_, high, 0.01), where
	local worn = Assets:CreateSurfaceAppearanceAsync({ ColorMap = Content.fromObject(image) })
	worn.AlphaMode = (Enum.AlphaMode :: any)[mode or "Transparency"]
	worn.Color = color
	worn.Parent = one
	one.Parent = shown
	return one
end
picture("the rim of what has holes", 4, function()
	light(EVEN)
	part({ Size = Vector3.new(60, 40, 1), CFrame = at * CFrame.new(0, 0, -20), Color = black })
	-- So near that a stud is this many dots of the screen: a picture's dot can then be as large as one of those.
	local dots = 720 / math.tan(math.rad(35)) / 10
	local function put(name: string, x: number, y: number, size: number, wide_: number, high: number, there: (number, number) -> number, color: Color3?, mode: string?, near: number?)
		local where = at * CFrame.new((x + wide_ / 2 - 1280) / dots, (720 - y - high / 2) / dots, -10 + (near or 0))
		local fine, one = pcall(cut_out, size, there, color or white, wide_ / dots, high / dots, where, mode)
		if not fine then
			print(`STILL LACKS rim {name}: {one}`)
			return part({ Size = Vector3.one * 0.01, CFrame = where })
		end
		ask(one.Position, wide_ / dots / 2, "rim " .. name)
		return one
	end
	local function slope(x: number): number
		return x / 255
	end
	put("256 over 1024", 40, 40, 256, 1024, 100, slope)
	put("256 over 256", 40, 180, 256, 256, 100, slope)
	put("256 over 64", 340, 180, 256, 64, 100, slope)
	put("256 over 16", 440, 180, 256, 16, 100, slope)
	put("256 over 1024, Overlay", 40, 320, 256, 1024, 100, slope, white, "Overlay")
	put("256 over 1024, part 0.5 clear", 40, 460, 256, 1024, 100, slope).Transparency = 0.5
	-- Each line of 32 has 1 to 8 dots of 9 that are there. Small enough, a dot of the screen holds as many as its share.
	local function shares(x: number, y: number): number
		return if (x * 5 + y * 3) % 9 < 1 + y // 32 then 1 else 0
	end
	for i, small in { 1, 2, 4, 8 } do
		put(`shares, {small} times smaller`, 1160 + ({ 0, 280, 420, 500 })[i], 40, 256, 256 / small, 256 / small, shares)
	end
	for i = 0, 7 do
		put(`even {i + 1} of 9`, 1160 + i * 60, 320, 16, 50, 50, function()
			return (i + 1) / 9
		end)
	end
	-- Red before green, their slopes the same way and against each other.
	put("behind", 40, 640, 256, 1024, 100, slope, Color3.new(0, 1, 0))
	put("before", 40, 640, 256, 1024, 100, slope, Color3.new(1, 0, 0), nil, 0.05)
	put("behind, against", 40, 780, 256, 1024, 100, function(x)
		return 1 - slope(x)
	end, Color3.new(0, 1, 0))
	put("before, against", 40, 780, 256, 1024, 100, slope, Color3.new(1, 0, 0), nil, 0.05)
	-- The same slanted, so that its rim runs across the dots, and a round hole.
	for i, how in { 0, 12, 45 } do
		put(`ring, {how} degrees`, 1160 + (i - 1) * 320, 460, 64, 256, 256, function(x, y)
			return math.clamp((Vector2.new(x - 31.5, y - 31.5).Magnitude - 12) / 8, 0, 1)
		end).CFrame *= CFrame.Angles(0, 0, math.rad(how))
	end
end)
-- The leaves of the farm before white, six times, each twice as far as the one before: how dense they stay as they get small.
local LEAVES = { "HedgeB", "TreeLeaves", "SwardB" }
for _, back in { { "white", white }, { "black", black } } do
	picture(`leaves near and far, before {back[1]}`, 5, function()
		light(EVEN)
		part({ Size = Vector3.new(2000, 1400, 1), CFrame = at * CFrame.new(0, 0, -800), Color = back[2] })
		for j, name in LEAVES do
			for i, far in { 16, 32, 64, 128, 256, 512 } do
				local many = ({ 1, 2, 3, 5, 7, 7 })[i]
				for k = 0, many * many - 1 do
					local x = (i - 3.5) * 0.4 * far + (k % many - (many - 1) / 2) * 6.5
					local y = (2 - j) * 0.44 * far + (k // many - (many - 1) / 2) * 6.5
					local copy = thing(name, 6, at * CFrame.new(x, y, -far) * CFrame.Angles(math.rad(20), 0.5 + k * 0.7, 0))
					if k == many * many // 2 then
						ask(copy.Position, 3, `leaves {name} {far}`)
					end
				end
			end
		end
	end)
end
-- From some distance on leaves lose the picture of how rough they are, and the sun shines at their corners alone. The same leaves,
-- each farther and as much larger, so that only the distance differs. In a forest ours had white flecks there, and Roblox none.
for _, side in { { "toward the sun", 1 }, { "away from the sun", -1 } } do
	picture(`leaves far away, {side[1]}`, 5, function()
		light({ Brightness = 3, ClockTime = 16, OutdoorAmbient = grey(0.2) })
		task.wait()
		at = CFrame.lookAlong(MIDDLE.Position, (flat(sun()) * side[2] + Vector3.new(0, 0.1, 0)).Unit)
		hold()
		for j, name in LEAVES do
			for i, far in { 300, 600, 900, 1150, 1400, 1800 } do
				local copy = thing(name, 0.34 * far, at * CFrame.new((i - 3.5) * 0.4 * far, (2 - j) * 0.44 * far, -far) * CFrame.Angles(math.rad(20), 0.5, 0))
				ask(copy.Position, 0.15 * far, `leaves {name} {far}`)
			end
		end
	end)
end
-- The shadow that leaves throw, from two heights: whether its rim has the same steps, and which share of a picture throws one.
picture("the shadow of leaves", 5, function()
	light({ Brightness = 3, ClockTime = 13, OutdoorAmbient = grey(0.3) })
	at = MIDDLE * CFrame.new(0, 26, 0) * CFrame.Angles(math.rad(-90), 0, 0)
	hold()
	part({ Size = Vector3.new(80, 1, 60), CFrame = MIDDLE * CFrame.new(0, -0.5, 0) })
	for i, name in LEAVES do
		for k, up in { 1, 6 } do
			local copy = thing(name, 7, MIDDLE * CFrame.new((i - 2) * 13, 3 + up, (k - 1.5) * 15))
			copy.CastShadow = true
			ask(copy.Position, 3, `shadow {name} {up} up`)
		end
	end
end)
-- What Roblox itself gives fire, smoke and sparks to wear, before black and before white, with no light of its own and with all.
picture("Roblox's own flame, smoke and spark", 3, function()
	light(EVEN)
	for k, back in { black, grey(0.5) } do
		part({ Size = Vector3.new(40, 6, 1), CFrame = at * CFrame.new(0, 6 - 3 * (2 * k - 1), -14), Color = back })
	end
	for k = 1, 10 do
		local name = ({ "fire_main", "fire_main", "fire_main", "smoke_main", "sparkles_main" })[(k - 1) % 5 + 1]
		local own_light = ({ 0, 0.5, 1, 0, 1 })[(k - 1) % 5 + 1]
		puff(k, `rbxasset://textures/particles/{name}.dds`, { LightEmission = own_light, Size = NumberSequence.new(4), Name = `{name} light {own_light}` })
	end
end)

task.wait(3)
local level = "unknown"
pcall(function()
	level = (UserSettings():GetService("UserGameSettings") :: any).SavedQualityLevel.Name
end)
local wanted, seen = {}, workspace.CurrentCamera.ViewportSize
for n in pictures do
	if ONLY[n] then
		table.insert(wanted, n)
	end
end
print(`STILL VIEW 0`)
print(`STILL ROUND {#wanted} cards: {table.concat(wanted, " ")}. The view is {seen.X} x {seen.Y}, the graphics level {level}, Roblox {version()}`)
if seen ~= Vector2.new(2560, 1440) then
	print("STILL WRONG the view must be 2560 x 1440: stop, set it, and press Play again")
end
local function show(n: number)
	local one = pictures[n]
	row.Enabled = false
	workspace:SetAttribute("Taken", nil)
	shown:ClearAllChildren()
	-- What an earlier card put up is gone, its sky and its wide view too: a card is the same whichever came before it.
	for _, left in Lighting:GetChildren() do
		if left ~= own then
			left:Destroy()
		end
	end
	if own then
		own.Parent = Lighting
	end
	table.clear(asked)
	at, wide = MIDDLE, 70
	hold()
	local fine, why = pcall(one[3])
	if not fine then
		print(`STILL WRONG {n} {why}`)
	end
	task.wait(one[2])
	local since = os.clock()
	while Files.RequestQueueSize > 0 and os.clock() - since < 15 do
		task.wait()
	end
	if Files.RequestQueueSize > 0 then
		print(`STILL WRONG {n} {Files.RequestQueueSize} files are still on their way`)
	end
	local lines, sum = state_of(n)
	print(`STILL CARD {n} {one[1]}`)
	for _, line in lines do
		print(`STILL {line}`)
	end
	print(`STILL STATE {n} {sum}`)
	say_number(n, sum)
	-- The row has to be in the picture before anybody is told to take it.
	task.wait(0.1)
	print(`STILL PICTURE NOW {n}`)
	-- It stands for as long as it takes. Before, it went on by itself after a minute.
	while workspace:GetAttribute("Taken") ~= n and not workspace:GetAttribute("Again") do
		task.wait()
	end
	local _, later = state_of(n)
	print(`STILL OVER {n} {if later == sum then "nothing changed" else "WRONG, something changed: take it again"}`)
end
for _, n in wanted do
	show(n)
	while workspace:GetAttribute("Again") do
		local again = workspace:GetAttribute("Again") :: number
		workspace:SetAttribute("Again", nil)
		show(if pictures[again] then again else n)
	end
end
print(`STILL DONE {#wanted} pictures`)
-- Whoever finds a wrong one among them has it shown once more.
while true do
	local again = workspace:GetAttribute("Again") :: number?
	if again and pictures[again] then
		workspace:SetAttribute("Again", nil)
		show(again)
		print("STILL DONE once more")
	end
	task.wait()
end
