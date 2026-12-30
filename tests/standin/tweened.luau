-- What a tween leaves behind: where its property stands at the end and on the way, to the last digit, for each kind of
-- value. And a tween that waits before it begins, played again.
local TS = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local home = Instance.new("Folder")
home.Parent = workspace
local r = Random.new(5)
local function digits(n: number): string
	return string.format("%.9g", n)
end
local function told(v: any): string
	local kind = typeof(v)
	if kind == "number" then
		return string.format("%.17g", v)
	elseif kind == "Color3" then
		return `{digits(v.R)} {digits(v.G)} {digits(v.B)}`
	elseif kind == "Vector3" then
		return `{digits(v.X)} {digits(v.Y)} {digits(v.Z)}`
	elseif kind == "Vector2" then
		return `{digits(v.X)} {digits(v.Y)}`
	elseif kind == "UDim" then
		return `{digits(v.Scale)} {v.Offset}`
	elseif kind == "UDim2" then
		return `{told(v.X)} {told(v.Y)}`
	elseif kind == "Rect" then
		return `{told(v.Min)} {told(v.Max)}`
	elseif kind == "CFrame" then
		local out = {}
		for _, n in { v:GetComponents() } do
			table.insert(out, digits(n))
		end
		return table.concat(out, " ")
	end
	return tostring(v)
end
local function any(): number
	return r:NextNumber(-3, 3)
end
local function share(): number
	return r:NextNumber()
end
local function byte(): number
	return r:NextInteger(0, 255)
end
local makes = {
	Color3 = function(i): any
		return if i == 1 then Color3.new(1, 1, 1) elseif i == 2 then Color3.new(0.2, 0.1, 0.7) else Color3.new(share(), share(), share())
	end,
	bytes = function(): any
		return Color3.fromRGB(byte(), byte(), byte())
	end,
	number = function(i): any
		return if i == 1 then 1 elseif i == 2 then 0.2 else any()
	end,
	share = function(i): any
		return if i == 1 then 1 elseif i == 2 then 0.2 else share()
	end,
	int = function(): any
		return r:NextInteger(-50, 50)
	end,
	Vector3 = function(): any
		return Vector3.new(any(), any(), any())
	end,
	size = function(): any
		return Vector3.new(share() + 1, share() + 1, share() + 1)
	end,
	Vector2 = function(): any
		return Vector2.new(any(), any())
	end,
	UDim = function(): any
		return UDim.new(any(), r:NextInteger(-90, 90))
	end,
	UDim2 = function(): any
		return UDim2.new(any(), r:NextInteger(-90, 90), any(), r:NextInteger(-90, 90))
	end,
	Rect = function(): any
		return Rect.new(share(), share(), share() + 2, share() + 2)
	end,
	CFrame = function(): any
		return CFrame.new(any(), any(), any()) * CFrame.Angles(any(), any(), any())
	end,
}
local looks: { () -> () } = {}
local function moves(name: string, of: any, key: string, kind: string, reverses: boolean?)
	local from, to = makes[kind](1), makes[kind](2)
	of[key] = from
	from = of[key]
	of[key] = to
	local plain = of[key]
	of[key] = from
	local t = TS:Create(of, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, reverses == true), { [key] = to })
	t:Play()
	table.insert(looks, function()
		local now = of[key]
		print(`{name} {key} = {told(from)} > {told(to)}: {told(now)}, as set {now == plain}, as asked {now == to}`)
	end)
end
local function a(class: string, parent: any?): any
	local i: any = Instance.new(class :: any)
	if i:IsA("BasePart") then
		i.Anchored = true
	end
	i.Parent = parent or home
	return i
end
local base = a("Part")
for i = 1, 6 do
	moves(`part {i}`, a("Part"), "Color", "bytes")
	moves(`lamp {i}`, a("PointLight", base), "Color", "Color3")
	moves(`value {i}`, a("Color3Value"), "Value", "Color3")
	moves(`number value {i}`, a("NumberValue"), "Value", "number")
	moves(`part {i}`, a("Part"), "Transparency", "share")
	moves(`part {i}`, a("Part"), "Position", "Vector3")
	moves(`part {i}`, a("Part"), "Size", "size")
	moves(`frame {i}`, a("Frame"), "Position", "UDim2")
	moves(`frame {i}`, a("Frame"), "AnchorPoint", "Vector2")
	moves(`corner {i}`, a("UICorner"), "CornerRadius", "UDim")
	moves(`attachment {i}`, a("Attachment", base), "CFrame", "CFrame")
	moves(`cframe value {i}`, a("CFrameValue"), "Value", "CFrame")
	moves(`part {i}`, a("Part"), "CFrame", "CFrame")
end
for i, row in {
	{ "Frame", "BackgroundColor3" }, { "Frame", "BorderColor3" }, { "TextLabel", "TextColor3" }, { "TextLabel", "TextStrokeColor3" },
	{ "ImageLabel", "ImageColor3" }, { "UIStroke", "Color" }, { "Highlight", "FillColor" }, { "Highlight", "OutlineColor" },
	{ "Smoke", "Color" }, { "Fire", "Color" }, { "Fire", "SecondaryColor" }, { "Sparkles", "SparkleColor" }, { "SpotLight", "Color" },
	{ "SurfaceLight", "Color" }, { "Decal", "Color3" }, { "Texture", "Color3" }, { "SelectionBox", "Color3" }, { "BoxHandleAdornment", "Color3" },
	{ "SpecialMesh", "VertexColor" }, { "ColorCorrectionEffect", "TintColor" }, { "Atmosphere", "Color" }, { "Atmosphere", "Decay" },
	{ "SelectionBox", "SurfaceColor3" }, { "MeshPart", "Color" }, { "WedgePart", "Color" }, { "ScrollingFrame", "ScrollBarImageColor3" },
} do
	local class, key = row[1], row[2]
	local on = a(class, if class == "SpotLight" or class == "SurfaceLight" or class == "SpecialMesh" then base else nil)
	moves(`{class} {i}`, on, key, if key == "VertexColor" then "Vector3" elseif on:IsA("BasePart") then "bytes" else "Color3")
end
for _, row in {
	{ "Ambient", "Color3" }, { "OutdoorAmbient", "Color3" }, { "ColorShift_Top", "Color3" }, { "ColorShift_Bottom", "Color3" },
	{ "FogColor", "Color3" }, { "ClockTime", "share" }, { "Brightness", "share" }, { "ExposureCompensation", "number" }, { "FogEnd", "number" },
	{ "GeographicLatitude", "number" }, { "EnvironmentDiffuseScale", "share" }, { "ShadowSoftness", "share" },
} do
	moves("Lighting", Lighting, row[1], row[2])
end
for i, row in {
	{ "PointLight", "Brightness", "share" }, { "PointLight", "Range", "share" }, { "Sound", "Volume", "share" }, { "Sound", "PlaybackSpeed", "share" },
	{ "Sound", "TimePosition", "share" }, { "TextLabel", "TextSize", "share" }, { "TextLabel", "TextTransparency", "share" }, { "UIStroke", "Thickness", "share" },
	{ "UIScale", "Scale", "share" }, { "Frame", "Rotation", "number" }, { "Frame", "BackgroundTransparency", "share" }, { "Frame", "ZIndex", "int" },
	{ "Frame", "LayoutOrder", "int" }, { "Frame", "Size", "UDim2" }, { "IntValue", "Value", "int" }, { "ScrollingFrame", "CanvasPosition", "Vector2" },
	{ "ImageLabel", "ImageRectOffset", "Vector2" }, { "ImageLabel", "SliceCenter", "Rect" }, { "ImageLabel", "SliceScale", "share" },
	{ "UIGradient", "Offset", "Vector2" }, { "UIGradient", "Rotation", "number" }, { "UIPadding", "PaddingLeft", "UDim" }, { "UIListLayout", "Padding", "UDim" },
	{ "Vector3Value", "Value", "Vector3" }, { "SpecialMesh", "Scale", "Vector3" }, { "SpecialMesh", "Offset", "Vector3" }, { "Attachment", "Position", "Vector3" },
	{ "Attachment", "WorldPosition", "Vector3" }, { "Part", "Reflectance", "share" }, { "Part", "Orientation", "Vector3" }, { "Part", "Rotation", "Vector3" },
	{ "Part", "PivotOffset", "CFrame" }, { "Humanoid", "WalkSpeed", "share" }, { "Humanoid", "Health", "share" }, { "Humanoid", "HipHeight", "share" },
	{ "BlurEffect", "Size", "share" }, { "ColorCorrectionEffect", "Contrast", "number" }, { "BloomEffect", "Threshold", "share" },
	{ "Atmosphere", "Density", "share" }, { "ParticleEmitter", "Rate", "share" }, { "ParticleEmitter", "Acceleration", "Vector3" },
	{ "ParticleEmitter", "TimeScale", "share" }, { "Beam", "Width0", "share" }, { "Beam", "CurveSize0", "number" }, { "BillboardGui", "StudsOffset", "Vector3" },
	{ "BillboardGui", "Size", "UDim2" }, { "Motor6D", "C0", "CFrame" }, { "Weld", "C1", "CFrame" }, { "LinearVelocity", "VectorVelocity", "Vector3" },
	{ "AlignPosition", "Position", "Vector3" }, { "HingeConstraint", "TargetAngle", "number" }, { "RopeConstraint", "Length", "share" },
	{ "EqualizerSoundEffect", "HighGain", "number" }, { "ReverbSoundEffect", "WetLevel", "number" }, { "PitchShiftSoundEffect", "Octave", "share" },
	{ "CylinderHandleAdornment", "Height", "share" }, { "Decal", "Transparency", "share" }, { "Texture", "StudsPerTileU", "share" }, { "Texture", "OffsetStudsU", "number" },
} do
	local class = row[1]
	local on = a(class, if class == "PointLight" or class == "SpecialMesh" or class == "Attachment" then base else nil)
	moves(`{class} {i}`, on, row[2], row[3])
end
moves("goes back", a("PointLight", base), "Color", "Color3", true)
moves("goes back", a("Part"), "Color", "bytes", true)
moves("goes back", a("NumberValue"), "Value", "number", true)
moves("goes back", a("Part"), "Position", "Vector3", true)
moves("goes back", a("CFrameValue"), "Value", "CFrame", true)
task.wait(0.8)
for _, look in looks do
	look()
end

-- A part's color set by hand, a hair beside a whole one.
for _, n in { 0.199999988, 0.2, 0.200000003, 0.9999999, 0.99999994, 0.0039215684, 0.0039, 0.50196, 0.5019608, 0.4999, 1.2, -0.1 } do
	local part = a("Part")
	part.Color = Color3.new(n, n, n)
	print(`a part's color at {n} = {digits(part.Color.R)}, {part.Color.R * 255}`)
end

-- One that waits first: the first time and the next ones.
local function waits(name: string, info: TweenInfo, between: ((any, any) -> ())?)
	local part = a("Part")
	local tween = TS:Create(part, info, { Transparency = 1 })
	local log = {}
	tween:GetPropertyChangedSignal("PlaybackState"):Connect(function()
		table.insert(log, tween.PlaybackState.Name)
	end)
	for round = 1, 3 do
		tween:Play()
		local at = { tween.PlaybackState.Name }
		for _ = 1, 4 do
			task.wait(0.1)
			table.insert(at, `{tween.PlaybackState.Name} {part.Transparency > 0}`)
		end
		if between and round < 3 then
			between(tween, part)
			table.insert(at, `then {tween.PlaybackState.Name}`)
			tween:Play()
			table.insert(at, tween.PlaybackState.Name)
		end
		task.wait(1)
		table.insert(at, tween.PlaybackState.Name)
		part.Transparency = 0
		print(`{name}, round {round} = {table.concat(at, ", ")}`)
	end
	print(`{name}, told = {table.concat(log, " ")}`)
end
local Linear, Out = Enum.EasingStyle.Linear, Enum.EasingDirection.Out
local all = {
	function()
		waits("waits first", TweenInfo.new(0.35, Linear, Out, 0, false, 0.25))
	end,
	function()
		waits("no wait", TweenInfo.new(0.375, Linear, Out, 0, false, 0))
	end,
	function()
		waits("waits, goes back", TweenInfo.new(0.35, Linear, Out, 0, true, 0.25))
	end,
	function()
		waits("waits, twice", TweenInfo.new(0.25, Linear, Out, 1, false, 0.25))
	end,
	function()
		waits("waits, cancelled", TweenInfo.new(0.35, Linear, Out, 0, false, 0.15), function(tween)
			tween:Cancel()
		end)
	end,
	function()
		waits("waits, cancelled while it waits", TweenInfo.new(0.35, Linear, Out, 0, false, 0.55), function(tween)
			tween:Cancel()
		end)
	end,
	function()
		waits("waits, paused", TweenInfo.new(0.5, Linear, Out, 0, false, 0.15), function(tween)
			tween:Pause()
		end)
	end,
	function()
		waits("waits, paused while it waits", TweenInfo.new(0.35, Linear, Out, 0, false, 0.55), function(tween)
			tween:Pause()
		end)
	end,
}
local left = #all
for _, one in all do
	task.spawn(function()
		one()
		left -= 1
	end)
end
while left > 0 do
	task.wait()
end
home:Destroy()
