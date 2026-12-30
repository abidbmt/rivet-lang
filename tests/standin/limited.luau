-- What a value that Roblox makes holds of numbers too large, too small, endless or none, and where it stops.
local BIG = { -1e300, -5, -1e-9, 0, 0.5, 1 + 1e-9, 2, 255, 1e300, math.huge, -math.huge, 0 / 0 }
local function n(v: number): string
	return string.format("%.9g", v)
end
local function color(c: Color3): string
	return `({n(c.R)} {n(c.G)} {n(c.B)})`
end
local function shown(v: any): string
	local t = typeof(v)
	if t == "number" then
		return n(v)
	elseif t == "Color3" then
		return color(v)
	elseif t == "ColorSequence" then
		local out = {}
		for _, k in v.Keypoints do
			table.insert(out, `{n(k.Time)}{color(k.Value)}`)
		end
		return table.concat(out, " ")
	elseif t == "NumberSequence" then
		local out = {}
		for _, k in v.Keypoints do
			table.insert(out, `{n(k.Time)}:{n(k.Value)}±{n(k.Envelope)}`)
		end
		return table.concat(out, " ")
	elseif t == "ColorSequenceKeypoint" then
		return `{n(v.Time)}{color(v.Value)}`
	elseif t == "NumberSequenceKeypoint" then
		return `{n(v.Time)}:{n(v.Value)}±{n(v.Envelope)}`
	elseif t == "NumberRange" then
		return `{n(v.Min)}..{n(v.Max)}`
	elseif t == "PhysicalProperties" then
		return `{n(v.Density)} {n(v.Friction)} {n(v.Elasticity)} {n(v.FrictionWeight)} {n(v.ElasticityWeight)}`
	elseif t == "UDim2" then
		return `{n(v.X.Scale)} {v.X.Offset} {n(v.Y.Scale)} {v.Y.Offset}`
	elseif t == "UDim" then
		return `{n(v.Scale)} {v.Offset}`
	elseif t == "Rect" then
		return `{n(v.Min.X)} {n(v.Min.Y)} {n(v.Max.X)} {n(v.Max.Y)}`
	elseif t == "Region3" then
		return `{v.CFrame.Position} {v.Size}`
	elseif t == "TweenInfo" then
		return `{n(v.Time)} {v.RepeatCount} {n(v.DelayTime)}`
	elseif t == "DateTime" then
		return `{v.UnixTimestampMillis}`
	elseif t == "BrickColor" then
		return v.Name
	end
	return tostring(v)
end
local function ask(name: string, f)
	local ok, v = pcall(f)
	print(`{string.gsub(name, " = ", ": ")} = {if ok then shown(v) else `stops: {v}`}`)
end
local red = Color3.new(1, 0, 0)
for _, x in BIG do
	local c = Color3.new(x, 0.25, x)
	ask(`Color3 of {x}`, function() return c end)
	ask(`ColorSequence of {x}`, function() return ColorSequence.new(c) end)
	ask(`ColorSequence to {x}`, function() return ColorSequence.new(red, c) end)
	ask(`ColorSequence from {x}`, function() return ColorSequence.new(c, red) end)
	ask(`ColorSequence with a point of {x}`, function() return ColorSequence.new({ ColorSequenceKeypoint.new(0, red), ColorSequenceKeypoint.new(1, c) }) end)
	ask(`ColorSequence with a point at {x}`, function() return ColorSequence.new({ ColorSequenceKeypoint.new(0, red), ColorSequenceKeypoint.new(x, red), ColorSequenceKeypoint.new(1, red) }) end)
	ask(`ColorSequenceKeypoint of {x}`, function() return ColorSequenceKeypoint.new(0.5, c) end)
	ask(`ColorSequenceKeypoint at {x}`, function() return ColorSequenceKeypoint.new(x, red) end)
	ask(`NumberSequence of {x}`, function() return NumberSequence.new(x) end)
	ask(`NumberSequence to {x}`, function() return NumberSequence.new(0, x) end)
	ask(`NumberSequence with a point of {x}`, function() return NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, x) }) end)
	ask(`NumberSequence with a point at {x}`, function() return NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(x, 0), NumberSequenceKeypoint.new(1, 0) }) end)
	ask(`NumberSequence as wide as {x}`, function() return NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, x), NumberSequenceKeypoint.new(1, 0) }) end)
	ask(`NumberSequenceKeypoint of {x}`, function() return NumberSequenceKeypoint.new(x, x, x) end)
	ask(`NumberRange of {x}`, function() return NumberRange.new(x) end)
	ask(`NumberRange to {x}`, function() return NumberRange.new(0, x) end)
	ask(`PhysicalProperties of {x}`, function() return PhysicalProperties.new(x, x, x, x, x) end)
	ask(`UDim of {x}`, function() return UDim.new(x, x) end)
	ask(`UDim2 of {x}`, function() return UDim2.new(x, x, x, x) end)
	ask(`Rect of {x}`, function() return Rect.new(x, 0, 1, x) end)
	ask(`Region3 to {x}`, function() return Region3.new(Vector3.zero, Vector3.one * x) end)
	ask(`TweenInfo of {x}`, function() return TweenInfo.new(x, nil, nil, x, false, x) end)
	ask(`DateTime of {x}`, function() return DateTime.fromUnixTimestamp(x) end)
	ask(`DateTime of {x} ms`, function() return DateTime.fromUnixTimestampMillis(x) end)
	ask(`BrickColor of {x}`, function() return BrickColor.new(x) end)
	ask(`BrickColor near {x}`, function() return BrickColor.new(c) end)
	ask(`Color3 from HSV {x}`, function() return Color3.fromHSV(x, 0.5, 0.5) end)
	ask(`Color3 as pale as {x}`, function() return Color3.fromHSV(0.5, x, 0.5) end)
	ask(`Color3 as bright as {x}`, function() return Color3.fromHSV(0.5, 0.5, x) end)
	ask(`Color3 from RGB {x}`, function() return Color3.fromRGB(x, x, x) end)
	ask(`Color3 of {x} in HSV`, function() return table.concat({ n((c:ToHSV())), n((select(2, c:ToHSV()))), n((select(3, c:ToHSV()))) }, " ") end)
	ask(`Color3 of {x} in hex`, function() return c:ToHex() end)
	ask(`Color3 as far as {x}`, function() return red:Lerp(Color3.new(0, 1, 0), x) end)
	if x ~= x then
		continue -- a property that is set to no number stops a test here
	end
	-- As a property holds it.
	for _, one in { { "Part", "Color" }, { "Fire", "Color" }, { "PointLight", "Color" }, { "Frame", "BackgroundColor3" }, { "Lighting", "Ambient" }, { "Highlight", "FillColor" }, { "Color3Value", "Value" } } do
		ask(`{one[1]}.{one[2]} = {x}`, function()
			local i: any = if one[1] == "Lighting" then game:GetService("Lighting") else Instance.new(one[1] :: any)
			i[one[2]] = c
			return i[one[2]]
		end)
	end
	for _, one in { "Color", "Transparency" } do
		ask(`ParticleEmitter.{one} = {x}`, function()
			local i: any = Instance.new("ParticleEmitter")
			i[one] = if one == "Color" then ColorSequence.new(c) else NumberSequence.new(x)
			return i[one]
		end)
	end
	for _, one in { "Lifetime", "Speed", "Rotation", "RotSpeed" } do
		ask(`ParticleEmitter.{one} = {x}`, function()
			local i: any = Instance.new("ParticleEmitter")
			i[one] = NumberRange.new(x)
			return i[one]
		end)
	end
	ask(`an attribute of {x}`, function()
		local i = Instance.new("Folder")
		i:SetAttribute("a", c)
		return i:GetAttribute("a")
	end)
end
for name, points in {
	["none"] = {}, ["one"] = { { 0, red } }, ["starts late"] = { { 0.1, red }, { 1, red } }, ["ends early"] = { { 0, red }, { 0.9, red } },
	["backwards"] = { { 0, red }, { 0.6, red }, { 0.4, red }, { 1, red } }, ["twice"] = { { 0, red }, { 0.5, red }, { 0.5, red }, { 1, red } },
} :: { [string]: { any } } do
	ask(`ColorSequence: {name}`, function()
		local all = {}
		for _, p in points do
			table.insert(all, ColorSequenceKeypoint.new(p[1], p[2]))
		end
		return ColorSequence.new(all)
	end)
	ask(`NumberSequence: {name}`, function()
		local all = {}
		for _, p in points do
			table.insert(all, NumberSequenceKeypoint.new(p[1], 1))
		end
		return NumberSequence.new(all)
	end)
end
for _, count in { 20, 21 } do
	ask(`ColorSequence of {count} points`, function()
		local all = {}
		for k = 0, count - 1 do
			table.insert(all, ColorSequenceKeypoint.new(k / (count - 1), red))
		end
		return #ColorSequence.new(all).Keypoints
	end)
	ask(`NumberSequence of {count} points`, function()
		local all = {}
		for k = 0, count - 1 do
			table.insert(all, NumberSequenceKeypoint.new(k / (count - 1), 1))
		end
		return #NumberSequence.new(all).Keypoints
	end)
end
