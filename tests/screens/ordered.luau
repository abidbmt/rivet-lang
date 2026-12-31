-- What a list puts in order: how its things share the room (`HorizontalFlex`, `UIFlexItem`), what limits and shapes they
-- have of their own, what it leaves out, and how large its content says it is. Small cases by chance, each laid out by
-- Roblox and by Rivet's screen.luau. check.py puts the same before it as before trees.luau.
local M = RIVET_LAY
local roll = Random.new(RIVET_SEED)

local function pick(from: { any }): any
	return from[roll:NextInteger(1, #from)]
end
local function some(share: number): boolean
	return roll:NextNumber() < share
end
local said = {}
local function make(class: string, props: { [string]: any }, parent): any
	local x = Instance.new(class) :: any
	local out = {}
	for k, v in props do
		x[k] = v
		table.insert(out, `{k} {string.gsub(tostring(v), "Enum%.%w+%.", "")}`)
	end
	table.sort(out)
	table.insert(said, `{class} ({table.concat(out, ", ")})`)
	x.Parent = parent
	return x
end

local NONE = Enum.UIFlexAlignment.None
local FLEX = Enum.UIFlexAlignment:GetEnumItems()
local SIZES = { UDim2.fromOffset(80, 60), UDim2.fromOffset(30, 20), UDim2.fromScale(0.5, 0.5), UDim2.new(0.25, 10, 0, 40), UDim2.new(1, 0, 0, 30), UDim2.new(0.3, 0, 1.2, 0) }

local cases = {}
-- The last 600 are books with pages, and boxes with two of a kind.
for i = 1, 3600 do
	said = {}
	local gui = make("ScreenGui", { IgnoreGuiInset = true }, game:GetService("StarterGui"))
	local box = make("Frame", { Size = UDim2.fromOffset(pick({ 300, 120 }), pick({ 200, 90 })) }, gui)
	if some(0.2) then
		make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 5), PaddingRight = UDim.new(0, 3) }, box)
	end
	if some(0.15) then
		make("UIScale", { Scale = pick({ 0.5, 1.5 }) }, box)
	end
	local kind = if i > 3000 and i <= 3300 then "pages" else pick({ "list", "list", "list", "grid", "alone" })
	if kind == "list" then
		local flexes = some(0.6)
		make("UIListLayout", {
			FillDirection = pick(Enum.FillDirection:GetEnumItems()), Padding = UDim.new(pick({ 0, 0, 0.15 }), pick({ 0, 7 })), Wraps = some(0.25),
			HorizontalFlex = if flexes then pick(FLEX) else NONE, VerticalFlex = if flexes and some(0.5) then pick(FLEX) else NONE,
			HorizontalAlignment = pick(Enum.HorizontalAlignment:GetEnumItems()), VerticalAlignment = pick(Enum.VerticalAlignment:GetEnumItems()),
			ItemLineAlignment = if some(0.15) then pick(Enum.ItemLineAlignment:GetEnumItems()) else Enum.ItemLineAlignment.Automatic,
		}, box)
	elseif kind == "grid" then
		make("UIGridLayout", { CellSize = pick({ UDim2.fromOffset(50, 40), UDim2.fromScale(0.4, 0.3) }), CellPadding = UDim2.fromOffset(pick({ 0, 6 }), 4) }, box)
	end
	local pages = nil
	if kind == "pages" then
		pages = make("UIPageLayout", {
			Padding = UDim.new(pick({ 0, 0.1 }), pick({ 0, 7 })), FillDirection = pick(Enum.FillDirection:GetEnumItems()), Animated = false,
			HorizontalAlignment = pick(Enum.HorizontalAlignment:GetEnumItems()), VerticalAlignment = pick(Enum.VerticalAlignment:GetEnumItems()),
		}, box)
	end
	for _ = 1, if kind == "alone" then 1 else roll:NextInteger(1, 5) do
		local x = make("Frame", { Size = pick(SIZES) }, box)
		if some(0.12) then
			x.Visible = false
			table.insert(said, "hidden")
		end
		if some(0.3) then
			local least, most = Vector2.new(pick({ 0, 50, 90 }), pick({ 0, 25, 50 })), Vector2.new(pick({ 60, 100, 400 }), pick({ 30, 70, 400 }))
			make("UISizeConstraint", { MinSize = least, MaxSize = most }, x)
		end
		if some(if kind == "alone" then 0.8 else 0.1) then
			make("UIAspectRatioConstraint", {
				AspectRatio = pick({ 0.5, 1, 2 }), AspectType = pick(Enum.AspectType:GetEnumItems()), DominantAxis = pick(Enum.DominantAxis:GetEnumItems()),
			}, x)
		end
		if i > 3300 and some(0.5) then
			make("UISizeConstraint", { MaxSize = Vector2.new(20, 15) }, x)
		end
		if kind == "list" and some(0.15) then
			make("UIFlexItem", { FlexMode = pick(Enum.UIFlexMode:GetEnumItems()), GrowRatio = pick({ 0, 1, 2 }), ShrinkRatio = pick({ 0, 1, 2 }) }, x)
		end
	end
	if i > 3300 then
		make("UIPadding", { PaddingLeft = UDim.new(0, 30) }, box)
		make("UIScale", { Scale = 2 }, box)
		make(pick({ "UIListLayout", "UIGridLayout" }), { HorizontalAlignment = Enum.HorizontalAlignment.Right }, box)
	end
	if pages ~= nil then
		pages:JumpToIndex(roll:NextInteger(0, 3))
	end
	cases[i] = { gui = gui, box = box, said = table.concat(said, "; ", 3) }
	if i % 500 == 0 then
		task.wait()
	end
end
task.wait(0.5)

local wrong, shown, unknown = 0, 0, 0
for _, case in cases do
	local laid = M.lay(case.gui, { size = case.gui.AbsoluteSize })
	if laid.unsure[1] ~= nil then
		unknown += 1
		case.gui:Destroy()
		continue
	end
	local off = {}
	local function compare(what: string, x: number, y: number, here_x: number, here_y: number)
		if math.abs(x - here_x) > 0.6 or math.abs(y - here_y) > 0.6 then
			table.insert(off, string.format("%s: Roblox %.4g %.4g, here %.4g %.4g", what, x, y, here_x, here_y))
		end
	end
	local corner, ours = case.box.AbsolutePosition, laid.at[case.box]
	for n, x in case.box:GetChildren() do
		local at = laid.at[x]
		if x:IsA("UIGridStyleLayout") and x ~= case.box:FindFirstChildWhichIsA("UIGridStyleLayout") then
			compare("content of the second", x.AbsoluteContentSize.X, x.AbsoluteContentSize.Y, 0, 0)
		elseif x:IsA("UIGridStyleLayout") then
			compare("content", x.AbsoluteContentSize.X, x.AbsoluteContentSize.Y, ours.content.X, ours.content.Y)
		elseif at ~= nil and at.lost ~= "size" then
			compare(`size of child {n}`, x.AbsoluteSize.X, x.AbsoluteSize.Y, at.w, at.h)
			if at.lost == nil then
				compare(`place of child {n}`, x.AbsolutePosition.X - corner.X, x.AbsolutePosition.Y - corner.Y, at.x - ours.x, at.y - ours.y)
			end
		end
	end
	if #off > 0 then
		wrong += 1
		shown += 1
		if shown <= RIVET_SHOW then
			print(`{table.concat(off, "; ", 1, math.min(#off, 3))}\n    in {case.said}`)
		end
	end
	case.gui:Destroy()
end
print(`{#cases} lists and shapes, {wrong} otherwise, {unknown} not known`)
