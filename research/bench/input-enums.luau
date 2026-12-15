--!stand-in stand-in-players.luau stand-in-input.luau
-- The input enums and a new input action's properties as Roblox has them, for stand-in-input.luau,
-- which holds the same off Roblox: each enum's items in Roblox's order, Name=Value, and a legacy
-- name after a bar where Roblox answers to one (KeyCode.None is also KeyCode.Unknown). input.sh
-- runs it on Roblox and off it, on the stand-in, and prints where the two differ.
local LEGACY = { KeyCode = { None = "Unknown", TouchPosition = "Touch" }, ContextActionPriority = { Medium = "Default" } }
local NAMES = {
	"KeyCode",
	"UserInputType",
	"UserInputState",
	"VibrationMotor",
	"InputActionType",
	"MouseBehavior",
	"InputBindingType",
	"PreferredInput",
	"SwipeDirection",
	"ContextActionResult",
	"RenderPriority",
	"PlayerActions",
	"ContextActionPriority",
	"ContentSourceType",
}
for _, name in NAMES do
	local enum = (Enum :: any)[name]
	local parts = {}
	for _, item in enum:GetEnumItems() do
		local part = `{item.Name}={item.Value}`
		local legacy = LEGACY[name] and LEGACY[name][item.Name]
		if legacy then
			local ok, found = pcall(function()
				return enum[legacy]
			end)
			if ok and found == item then
				part ..= "|" .. legacy
			end
		end
		table.insert(parts, part)
	end
	print(`enum | {name} | {table.concat(parts, " ")}`)
end

-- A new input action instance's properties, as Roblox sets them.
local function n(x: number): string
	return string.format("%.6g", x)
end

local function show(value: any): string
	local kind = typeof(value)
	if kind == "number" then
		return n(value)
	elseif kind == "Vector2" then
		return `Vector2({n(value.X)}, {n(value.Y)})`
	elseif kind == "Vector3" then
		return `Vector3({n(value.X)}, {n(value.Y)}, {n(value.Z)})`
	elseif kind == "NumberRange" then
		return `NumberRange({n(value.Min)}, {n(value.Max)})`
	elseif kind == "Content" then
		return `Content({value.SourceType}, {value.Uri})`
	end
	return tostring(value)
end

local PROPERTIES = {
	InputContext = { "Enabled", "Priority", "Sink" },
	InputAction = {
		"Enabled",
		"Type",
		"DisplayName",
		"PreferredBinding",
	},
	InputBinding = {
		"Type",
		"KeyCode",
		"UIButton",
		"UIModifier",
		"PrimaryModifier",
		"SecondaryModifier",
		"Up",
		"Down",
		"Left",
		"Right",
		"Forward",
		"Backward",
		"Scale",
		"Vector2Scale",
		"Vector3Scale",
		"PressedThreshold",
		"ReleasedThreshold",
		"ResponseCurve",
		"Deadzone",
		"ClampMagnitudeToOne",
		"PointerIndex",
		"DisplayName",
		"DisplayImage",
	},
}
for _, class in { "InputContext", "InputAction", "InputBinding" } do
	local object = Instance.new(class)
	local parts = {}
	for _, property in PROPERTIES[class] do
		local ok, value = pcall(function()
			return (object :: any)[property]
		end)
		table.insert(parts, `{property}={if ok then show(value) else "error"}`)
	end
	print(`new | {class} | {table.concat(parts, " ")}`)
end
