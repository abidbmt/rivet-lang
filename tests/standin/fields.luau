-- Every kind of value: its fields read and set by right, small and wrong names, its methods called on something else, `#`,
-- a loop through it, a call of it, and two reads of the same method.
local p = Instance.new("Part")
p.Anchored = true
p.Parent = workspace
local VALUES: { { any } } = {
	{ "Vector3", Vector3.new(1, 2, 3), "X x Magnitude magnitude Unit unit Dot dot Lerp lerp" }, { "Vector2", Vector2.new(1, 2), "X x Magnitude magnitude Unit unit Dot Lerp lerp" },
	{ "CFrame", CFrame.new(1, 2, 3), "X x Position position p LookVector lookVector Rotation Inverse inverse Lerp lerp" }, { "Color3", Color3.new(1, 0, 0), "R r ToHSV toHSV ToHex Lerp lerp" },
	{ "UDim", UDim.new(1, 2), "Scale scale Offset" }, { "UDim2", UDim2.new(1, 2, 3, 4), "X x Width width Height Lerp lerp" }, { "Rect", Rect.new(1, 2, 3, 4), "Min min Width width" },
	{ "Ray", Ray.new(Vector3.zero, Vector3.xAxis), "Origin origin Direction Unit unit ClosestPoint" }, { "Region3", Region3.new(Vector3.zero, Vector3.one), "CFrame cframe Size size ExpandToGrid" },
	{ "NumberRange", NumberRange.new(1, 2), "Min min Max" }, { "NumberSequence", NumberSequence.new(1), "Keypoints keypoints" }, { "ColorSequence", ColorSequence.new(Color3.new()), "Keypoints keypoints" },
	{ "NumberSequenceKeypoint", NumberSequenceKeypoint.new(0, 1), "Time time Value Envelope" }, { "ColorSequenceKeypoint", ColorSequenceKeypoint.new(0, Color3.new()), "Time time Value" },
	{ "TweenInfo", TweenInfo.new(1), "Time time EasingStyle" }, { "PhysicalProperties", PhysicalProperties.new(1, 1, 1), "Density density Friction" }, { "BrickColor", BrickColor.new("Bright red"), "Name name Number number Color color r" },
	{ "DateTime", DateTime.fromUnixTimestamp(5), "UnixTimestamp unixTimestamp ToIsoDate toIsoDate" }, { "Random", Random.new(1), "NextNumber nextNumber Clone" }, { "Font", Font.fromEnum(Enum.Font.Arial), "Family family Bold bold" },
	{ "RaycastParams", RaycastParams.new(), "IgnoreWater ignoreWater AddToFilter" }, { "OverlapParams", OverlapParams.new(), "MaxParts maxParts AddToFilter" },
	{ "RaycastResult", workspace:Raycast(p.Position + Vector3.yAxis * 9, Vector3.yAxis * -20), "Instance instance Distance Normal" }, { "Enum", Enum, "Material material GetEnums" }, { "Enum.Material", Enum.Material, "Grass grass GetEnumItems" },
	{ "Enum.Material.Grass", Enum.Material.Grass, "Name name Value value EnumType IsA" }, { "signal", p.Changed, "Connect connect Wait wait Once" }, { "connection", p.Changed:Connect(function() end), "Connected connected Disconnect disconnect" },
	{ "Instance", p, "Name name Position position Destroy FindFirstChild" }, { "buffer", buffer.create(2), "len" }, { "function", print, "x" }, { "thread", coroutine.create(print), "x" }, { "number", 5, "x" }, { "text", "abc", "len Len upper" }, { "true", true, "x" },
}
local function told(v: any): string
	return (string.gsub(if type(v) == "table" then "a table" else `{typeof(v)} {tostring(v)}`, "0x%x+", "0x"))
end
local function ask(name: string, f)
	local r = table.pack(pcall(f))
	print(`{string.gsub(name, " = ", ": ")} = {if r[1] then told(r[2]) else `stops: {string.gsub(tostring(r[2]), "0x%x+", "0x")}`}`)
end
for _, one in VALUES do
	local name: string, v: any = one[1], one[2]
	local fields: { any } = string.split(one[3], " ")
	for _, odd in { "Nothing", "", 1, 2, 0, 1.5, true, Vector3.one, p, print } :: { any } do
		table.insert(fields, odd)
	end
	for _, field in fields do
		ask(`{name}[{told(field)}]`, function() return v[field] end)
		if type(v) ~= "table" and name ~= "Instance" then
			ask(`{name}[{told(field)}] = 1`, function() v[field] = 1 end)
			ask(`{name}[{told(field)}] = nil`, function() v[field] = nil end)
		end
		if type(field) == "string" then
			local read, m = pcall(function() return v[field] end)
			if read and type(m) == "function" then
				ask(`{name}.{field} twice is one`, function() return v[field] == v[field] end)
				for what, args in { nothing = {}, ["nil"] = { nil }, ["5"] = { 5 }, ["a text"] = { "x" }, ["a table"] = { {} }, ["a list"] = { { 1 } }, ["a map"] = { { x = 1 } }, Workspace = { workspace }, ["a vector"] = { Vector3.one }, ["another vector"] = { Vector2.one }, ["a frame"] = { CFrame.identity } } :: { [string]: any } do
					if field == "Destroy" or field == "Wait" or field == "wait" or field == "GetEnums" or field == "GetEnumItems" then
						continue
					end
					ask(`{name}.{field}({what})`, function() return m(table.unpack(args)) end)
				end
			end
		end
	end
	ask(`#{name}`, function() return #v end)
	ask(`{name}()`, function() return if name == "function" then nil else v() end)
	ask(`{name} .. "x"`, function() return v .. "x" end)
	ask(`-{name}`, function() return -v end)
	ask(`{name} < itself`, function() return v < v end)
	ask(`{name} <= itself`, function() return v <= v end)
	ask(`a loop through {name}`, function()
		local n = 0
		for _ in v do
			n += 1
		end
		return n
	end)
	ask(`pairs({name})`, function()
		local n = 0
		for _ in pairs(v) do
			n += 1
		end
		return n
	end)
	ask(`next({name})`, function() return next(v) end)
	ask(`rawget({name})`, function() return rawget(v, "x") end)
	ask(`rawlen({name})`, function() return rawlen(v) end)
	ask(`getmetatable({name})`, function() return getmetatable(v) end)
	ask(`setmetatable({name})`, function() return setmetatable(v, {}) end)
	ask(`table.freeze({name})`, function() return table.freeze(v) end)
	ask(`tostring({name}) and back`, function() return tonumber(v) end)
	ask(`{name} as a key`, function() return ({ [v] = 1 })[v] end)
end
-- An event that is read twice is equal, and not the same key of a table.
local tags, bound = game:GetService("CollectionService"), Instance.new("BindableEvent")
for name, get in {
	["a property's"] = function() return p:GetPropertyChangedSignal("Name") end, ["an attribute's"] = function() return p:GetAttributeChangedSignal("x") end,
	["a tag's"] = function() return tags:GetInstanceAddedSignal("x") end, ["a BindableEvent's"] = function() return bound.Event end,
	["a frame's"] = function() return game:GetService("RunService").Heartbeat end, ["the players'"] = function() return game:GetService("Players").PlayerAdded end,
} :: any do
	local a, b = get(), get()
	local by = { [a] = 1 }
	ask(`{name} event twice`, function() return `{a == b} {rawequal(a, b)} {by[a]} {by[b]} {table.find({ a }, b)} {a} {a == p.Changed}` end)
end
ask("two parts' events", function() return p.Changed == Instance.new("Part").Changed end)
