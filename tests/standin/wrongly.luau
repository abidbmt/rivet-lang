-- Every method of a signal, a colour, a region, a list of what a ray skips, a Random and an Enum: called on something else
-- with a dot, with nothing, with too much and with the wrong kinds. And their names, which nobody may read or write.
local function shown(v)
	local t = typeof(v)
	return if t == "number" then string.format("%.9g", v) elseif t == "table" or t == "function" then t else `{t} {v}`
end
local function ask(name: string, f)
	local r = table.pack(pcall(f))
	local out = {}
	for n = 2, r.n do
		out[n - 1] = shown(r[n])
	end
	print(`{name} = {if r[1] then table.concat(out, " | ") else `stops: {r[2]}`}`)
end
local event = Instance.new("BindableEvent")
local signal = event.Event
local held = signal:Connect(function() end)
-- What is called, and what it takes, in order.
local HAVE: { [string]: any } = {
	Signal = { signal, { Connect = { print }, Once = { print } } },
	Connection = { held, { Disconnect = {} } },
	Color3 = { Color3.new(0.1, 0.2, 0.3), { Lerp = { Color3.new(1, 1, 1), 0.5 }, ToHSV = {}, ToHex = {} } },
	Region3 = { Region3.new(Vector3.zero, Vector3.one * 7), { ExpandToGrid = { 4 } } },
	UDim2 = { UDim2.new(0, 1, 0, 1), { Lerp = { UDim2.new(1, 0, 1, 0), 0.5 } } },
	RaycastParams = { RaycastParams.new(), { AddToFilter = { event } } },
	OverlapParams = { OverlapParams.new(), { AddToFilter = { event } } },
	Random = { Random.new(5), { Clone = {}, NextInteger = { 2, 2 }, NextNumber = { 3, 3 }, Shuffle = { { 1 } } } },
	Ray = { Ray.new(Vector3.zero, Vector3.one), { ClosestPoint = { Vector3.xAxis }, Distance = { Vector3.xAxis } } },
	Enum = { Enum.Material, { FromName = { "Grass" }, FromValue = { 256 }, GetEnumItems = {} } },
	EnumItem = { Enum.Material.Grass, { IsA = { "Material" } } },
	Enums = { Enum, { GetEnums = {} } },
}
local WRONG: { [string]: any } = {
	text = "x", ["text of a number"] = "3", number = 2, yes = true, table = {}, vector = Vector3.one, ["2 vector"] = Vector2.one, color = Color3.new(1, 0, 0),
	event = event, item = Enum.Material.Grass, enum = Enum.Material, signal = signal, connection = held, params = RaycastParams.new(), random = Random.new(1), call = print,
}
local function sorted(t)
	local names = {}
	for name in t do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end
for _, kind in sorted(HAVE) do
	local one, all = HAVE[kind][1], HAVE[kind][2]
	for _, name in sorted(all) do
		local right: { any } = all[name]
		local many = #right
		local f = one[name]
		ask(`{kind}.{name} of nothing`, function()
			return f()
		end)
		ask(`{kind}.{name} of nil`, function()
			return f(nil, table.unpack(right))
		end)
		for _, other in sorted(WRONG) do
			local v = WRONG[other]
			ask(`{kind}.{name} of {other}`, function()
				return f(v, table.unpack(right))
			end)
			for at = 1, many do
				ask(`{kind}.{name} with {other} as {at}`, function()
					local given = table.clone(right)
					given[at] = v
					return f(one, table.unpack(given, 1, many))
				end)
			end
			ask(`{kind}.{name} with {other} too much`, function()
				local given = table.clone(right)
				given[many + 1] = v
				return f(one, table.unpack(given))
			end)
		end
		for at = 0, many - 1 do
			ask(`{kind}.{name} with {at}`, function()
				return f(one, table.unpack(right, 1, at))
			end)
			ask(`{kind}.{name} with nil as {at + 1}`, function()
				return f(one, table.unpack(right, 1, at), nil)
			end)
		end
	end
	for _, name in { "name", "list", "fire", "on", "f", "hi", "lo", "kept", "keys", "new", "Name", "rivet_name", "__index", "x" } do
		ask(`{kind}: {name}`, function()
			return one[name]
		end)
		ask(`{kind}: {name} written`, function()
			one[name] = 1
		end)
	end
	for _, name in { 1, "", false } :: { any } do
		ask(`{kind}: {typeof(name)} {name}`, function()
			return one[name]
		end)
		ask(`{kind}: {typeof(name)} {name} written`, function()
			one[name] = 1
		end)
	end
end
for _, class in { "ReflectionMetadata", "ReflectionMetadataClass", "ReflectionMetadataItem", "ReflectionMetadataEnums" } do
	ask(`new {class}`, function()
		return Instance.new(class).ClassName
	end)
end
-- Called with a colon, where Roblox leaves the method's name out for some and says it for an Enum.
for name, f in {
	["Enum:FromName"] = function(...) return (Enum.Material :: any):FromName(...) end,
	["Enum:FromValue"] = function(...) return (Enum.Material :: any):FromValue(...) end,
	["EnumItem:IsA"] = function(...) return (Enum.Material.Plastic :: any):IsA(...) end,
	["Color3:Lerp"] = function(...) return (Color3.new(1, 0, 0) :: any):Lerp(...) end,
	["UDim2:Lerp"] = function(...) return (UDim2.new() :: any):Lerp(...) end,
	["Random:NextInteger"] = function(...) return (Random.new(5) :: any):NextInteger(...) end,
	["Random:NextNumber"] = function(...) return (Random.new(5) :: any):NextNumber(...) end,
	["Random:Shuffle"] = function(...) return (Random.new(5) :: any):Shuffle(...) end,
	["RaycastParams:AddToFilter"] = function(...) return (RaycastParams.new() :: any):AddToFilter(...) end,
	["Region3:ExpandToGrid"] = function(...) return (Region3.new(Vector3.zero, Vector3.one) :: any):ExpandToGrid(...) end,
	["Ray:Distance"] = function(...) return (Ray.new(Vector3.zero, Vector3.one) :: any):Distance(...) end,
	["CFrame:ToWorldSpace"] = function(...) return (CFrame.new() :: any):ToWorldSpace(...) end,
	["Vector3:Dot"] = function(...) return (Vector3.one :: any):Dot(...) end,
	["Vector2:Dot"] = function(...) return (Vector2.one :: any):Dot(...) end,
} do
	ask(`{name}()`, function()
		return f()
	end)
	ask(`{name}(nil)`, function()
		return f(nil)
	end)
	ask(`{name}(5)`, function()
		return f(5)
	end)
	ask(`{name}("a")`, function()
		return f("a")
	end)
	ask(`{name}("7", "9")`, function()
		return f("7", "9")
	end)
	ask(`{name}(5, 9, 7)`, function()
		return f(5, 9, 7)
	end)
end
-- A text for a colour, where Roblox casts what it is given.
for _, text in { "", "1", "1,0", "1,0,0", " 1 , 0 , 0 ", "1 0 0", "1,0,0,0", "a,b,c", "ff0000", "#ff0000", "0.5,0.25,1e-1", "255,0,0", ",,", "0x1,0,0", "red", "#fff", "0xff0000", "0xFF8000", "#ff00001", "#gg0000", " #ff0000", "#ff0000 ", "#", "0x", "#ff0000ff", "#1,2,3", "1e400,0,0", "-1,0,0", "+1,0,0", "1a,0,0", ".5,0,0", "5.,0,0", "1,,0", "inf,0,0", "infinity,0,0", "in,0,0", "- 1,0,0", "\t1,0,0", "1,0\n,0", "1:0:0", "1|0|0", "1,0;0", "1e2,1e,1e+", "0,0x10,0", "0x1", "0X10,0,0", "00x1,0,0", "0xabcdef,1,2", "NaN,0,0", "nan(1),0,0", "1_0,0,0", "123456789012345678901234567890,0,0", "0.1,0.2,0.3" } do
	ask(`Color3:Lerp of "{string.gsub(text, "%s", "_")}"`, function()
		return (Color3.new(0.5, 0.5, 0.5) :: any):Lerp(text, 1)
	end)
end
