-- Screens as somebody would write them, with sizes by chance: panels, rows, chips, grids, lists that scroll, bars, hints.
-- check.py puts the same before it as before trees.luau. It says each object that Roblox lays out elsewhere.
local M = RIVET_LAY
local new = Random.new(RIVET_SEED + 4000)
local SIZE = ({ Vector2.new(844, 390), Vector2.new(1280, 720), Vector2.new(390, 844) })
local WORDS = string.split("Found in this visit yours point at a thing to see what it does health the shield takes 40 of 100 reload", " ")
local FONTS = { Enum.Font.BuilderSans, Enum.Font.BuilderSansBold, Enum.Font.SourceSans, Enum.Font.GothamMedium }

local function one_of(from: { any }): any
	return from[new:NextInteger(1, #from)]
end
local function chance(of: number): boolean
	return new:NextNumber() < of
end
local function make(class: string, props, parent): any
	local x = Instance.new(class) :: any
	for k, v in props do
		x[k] = v
	end
	x.Parent = parent
	return x
end
local function words(most: number): string
	local out = {}
	for _ = 1, new:NextInteger(1, most) do
		table.insert(out, one_of(WORDS))
	end
	return table.concat(out, " ")
end
local function pad(x, by: number, down: number?)
	make("UIPadding", { PaddingLeft = UDim.new(0, by), PaddingRight = UDim.new(0, by), PaddingTop = UDim.new(0, down or by), PaddingBottom = UDim.new(0, down or by) }, x)
end
local function list(x, way: string, gap: number, more)
	local layout = make("UIListLayout", { FillDirection = Enum.FillDirection[way], Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder }, x)
	for k, v in more or {} do
		layout[k] = v
	end
	return layout
end
local AUTO = Enum.AutomaticSize
local ACROSS, DOWN = Enum.HorizontalAlignment, Enum.VerticalAlignment
local kinds: { [Instance]: string } = {}
local order = 0
local function say(kind: string, class: string, props, parent, most: number?): any
	order += 1
	props.LayoutOrder = order
	if class ~= "Frame" and class ~= "ScrollingFrame" then
		props.Text, props.Font, props.TextSize = words(most or 4), one_of(FONTS), one_of({ 14, 16, 18, 20, 24 })
	end
	local x = make(class, props, nil)
	kinds[x] = kind
	x.Parent = parent
	return x
end

local piece: { (any, number) -> () } = {}
local function row_in(x, depth: number)
	local n = new:NextInteger(1, if depth > 0 then #piece else 10)
	piece[if depth > 0 or n <= 5 then n else n + 4](x, depth)
end
-- A line of words.
piece[1] = function(x)
	if chance(0.5) then
		say("a title", "TextLabel", { Size = UDim2.new(1, 0, 0, 28), TextXAlignment = Enum.TextXAlignment.Left }, x)
	else
		say("words that grow", "TextLabel", { Size = UDim2.fromScale(1, 0), AutomaticSize = AUTO.Y, TextWrapped = true }, x, 24)
	end
end
-- A button as wide as its word.
piece[2] = function(x)
	local b = say("a button that grows", "TextButton", { Size = if chance(0.5) then UDim2.fromOffset(0, 36) else UDim2.new(), AutomaticSize = AUTO.X }, x, 3)
	if b.Size.Y.Offset == 0 then
		b.AutomaticSize = AUTO.XY
	end
	pad(b, 12, 6)
end
-- An icon, words beside it, and a button at the end.
piece[3] = function(x)
	local row = say("a row", "Frame", { Size = if chance(0.5) then UDim2.new(1, 0, 0, 44) else UDim2.fromScale(1, 0) }, x)
	if row.Size.Y.Offset == 0 then
		row.AutomaticSize = AUTO.Y
	end
	local flex = chance(0.4)
	list(row, "Horizontal", 8, { VerticalAlignment = one_of({ DOWN.Center, DOWN.Top }) })
	say("an icon", "Frame", { Size = UDim2.fromOffset(40, 40) }, row)
	local label = say("words in a row", "TextLabel", { Size = UDim2.new(1, -148, 0, 0), AutomaticSize = AUTO.Y, TextWrapped = true }, row, 12)
	if flex then
		label.Size = UDim2.new()
		make("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }, label)
	elseif chance(0.3) then
		label.Size, label.AutomaticSize, label.TextWrapped = UDim2.fromScale(0, 1), AUTO.X, false
	end
	say("a button in a row", "TextButton", { Size = UDim2.fromOffset(92, 36) }, row, 2)
end
-- A bar with how full it is.
piece[4] = function(x)
	local bar = say("a bar", "Frame", { Size = UDim2.new(1, 0, 0, 14) }, x)
	say("what fills a bar", "Frame", { Size = UDim2.fromScale(new:NextNumber(), 1) }, bar)
	say("words on a bar", "TextLabel", { Size = UDim2.fromScale(1, 1), TextScaled = chance(0.5) }, bar, 2)
end
-- Two at the ends of a line.
piece[5] = function(x)
	local row = say("a line with ends", "Frame", { Size = UDim2.new(1, 0, 0, 30) }, x)
	if chance(0.5) then
		list(row, "Horizontal", 0, { HorizontalFlex = one_of({ Enum.UIFlexAlignment.SpaceBetween, Enum.UIFlexAlignment.SpaceEvenly, Enum.UIFlexAlignment.Fill }) })
		for _ = 1, new:NextInteger(2, 4) do
			say("one of a line", "TextLabel", { Size = UDim2.fromScale(0, 1), AutomaticSize = AUTO.X }, row, 2)
		end
	else
		say("at the left", "TextLabel", { Size = UDim2.fromScale(0.6, 1), TextXAlignment = Enum.TextXAlignment.Left }, row)
		say("at the right", "TextLabel", { Size = UDim2.fromScale(0, 1), AutomaticSize = AUTO.X, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0) }, row, 2)
	end
end
-- Chips that go on in the next line.
piece[6] = function(x)
	local around = say("chips", "Frame", { Size = UDim2.fromScale(1, 0), AutomaticSize = AUTO.Y }, x)
	list(around, "Horizontal", 6, { Wraps = true })
	for _ = 1, new:NextInteger(2, 9) do
		pad(say("a chip", "TextLabel", { AutomaticSize = AUTO.XY, Size = UDim2.new() }, around, 2), 8, 4)
	end
end
-- Things in a grid, each with its number.
piece[7] = function(x)
	local around = say("a grid", "Frame", { Size = UDim2.fromScale(1, 0), AutomaticSize = AUTO.Y }, x)
	local cell = one_of({ 48, 64, 90 })
	make("UIGridLayout", { CellSize = UDim2.fromOffset(cell, cell), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = one_of({ ACROSS.Left, ACROSS.Center }) }, around)
	for _ = 1, new:NextInteger(1, 10) do
		local thing = say("a thing in a grid", "Frame", {}, around)
		say("a thing's number", "TextLabel", { Size = UDim2.new(1, -4, 0, 18), Position = UDim2.new(0, 2, 1, -20) }, thing, 1)
	end
end
-- A list that scrolls.
piece[8] = function(x, depth: number)
	local scrolls = say("a list that scrolls", "ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, new:NextInteger(80, 200)), CanvasSize = UDim2.new(), AutomaticCanvasSize = AUTO.Y, ScrollBarThickness = one_of({ 0, 6, 12 }),
		BorderSizePixel = 0, VerticalScrollBarInset = one_of({ Enum.ScrollBarInset.None, Enum.ScrollBarInset.ScrollBar }),
	}, x)
	list(scrolls, "Vertical", one_of({ 0, 4, 8 }))
	if chance(0.5) then
		pad(scrolls, 8)
	end
	for _ = 1, new:NextInteger(1, 6) do
		row_in(scrolls, 0)
	end
end
-- A card in the panel.
piece[9] = function(x, depth: number)
	local card = say("a card", "Frame", { Size = UDim2.fromScale(1, 0), AutomaticSize = AUTO.Y }, x)
	pad(card, one_of({ 6, 10 }))
	list(card, "Vertical", 6)
	for _ = 1, new:NextInteger(1, 3) do
		row_in(card, depth - 1)
	end
end
-- A column that makes its own as wide as itself.
piece[10] = function(x)
	local column = say("a column that fills", "Frame", { Size = UDim2.fromScale(1, 0), AutomaticSize = AUTO.Y }, x)
	list(column, "Vertical", 6, if chance(0.5) then { HorizontalFlex = Enum.UIFlexAlignment.Fill } else { ItemLineAlignment = Enum.ItemLineAlignment.Stretch })
	say("a line of its own", "Frame", { Size = UDim2.new(1, 0, 0, 4) }, column)
	for _ = 1, new:NextInteger(1, 3) do
		if chance(0.6) then
			say("words in a column", "TextLabel", { Size = UDim2.new(), AutomaticSize = AUTO.Y, TextWrapped = true }, column, 16)
		else
			say("a button in a column", "TextButton", { Size = UDim2.fromOffset(100, 34) }, column, 2)
		end
	end
end
-- Pictures that keep their shape, side by side, in a list that scrolls sideways.
piece[11] = function(x)
	local strip = say("a strip", "ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 70), CanvasSize = UDim2.new(), AutomaticCanvasSize = AUTO.X, ScrollingDirection = Enum.ScrollingDirection.X,
		ScrollBarThickness = one_of({ 0, 6 }), BorderSizePixel = 0,
	}, x)
	list(strip, "Horizontal", 6)
	for _ = 1, new:NextInteger(2, 9) do
		make("UIAspectRatioConstraint", { AspectRatio = one_of({ 1, 1.5 }) }, say("a picture", "Frame", { Size = UDim2.fromScale(1, 1) }, strip))
	end
end
-- A grid whose cells are shares of it.
piece[12] = function(x)
	local around = say("a grid of shares", "Frame", { Size = UDim2.new(1, 0, 0, 160) }, x)
	local grid = make("UIGridLayout", { CellSize = UDim2.fromScale(one_of({ 0.2, 0.31 }), 0.45), CellPadding = UDim2.fromScale(0.02, 0.05), SortOrder = Enum.SortOrder.LayoutOrder }, around)
	if chance(0.4) then
		make("UIAspectRatioConstraint", { AspectRatio = 1 }, grid)
	end
	for _ = 1, new:NextInteger(1, 8) do
		local thing = say("a thing in a grid", "Frame", {}, around)
		say("a thing's name", "TextLabel", { Size = UDim2.fromScale(0.9, 0.4), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), TextScaled = true }, thing, 2)
	end
end
-- Placed by hand: a picture at the left, words over each other, a cross in the corner.
piece[13] = function(x)
	local card = say("a card by hand", "Frame", { Size = UDim2.new(1, 0, 0, 96) }, x)
	local picture = say("a picture in a card", "Frame", { Size = UDim2.new(1, -16, 1, -16), Position = UDim2.new(0, 8, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5) }, card)
	make("UIAspectRatioConstraint", { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Height }, picture)
	local name = say("a name in a card", "TextLabel", { Size = UDim2.new(1, -130, 0, 24), Position = UDim2.fromOffset(100, 8), TextScaled = true }, card, 3)
	make("UITextSizeConstraint", { MaxTextSize = 20 }, name)
	say("words in a card", "TextLabel", { Size = UDim2.new(1, -108, 0, 0), Position = UDim2.fromOffset(100, 36), AutomaticSize = AUTO.Y, TextWrapped = true }, card, 14)
	say("a cross", "TextButton", { Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -4, 0, 4), AnchorPoint = Vector2.new(1, 0) }, card, 1)
end
-- A picker: words, less, a number, more.
piece[14] = function(x)
	local row = say("a picker", "Frame", { Size = UDim2.new(1, 0, 0, 40) }, x)
	list(row, "Horizontal", 4, { HorizontalAlignment = one_of({ ACROSS.Right, ACROSS.Center }), VerticalAlignment = DOWN.Center })
	pad(row, 8, 0)
	say("less", "TextButton", { Size = UDim2.fromOffset(32, 32) }, row, 1)
	local number = say("a number", "TextLabel", { Size = UDim2.fromScale(0, 1), AutomaticSize = AUTO.X }, row, 1)
	make("UISizeConstraint", { MinSize = Vector2.new(60, 0) }, number)
	say("more", "TextButton", { Size = UDim2.fromScale(1, 0.8) }, row, 1).SizeConstraint = Enum.SizeConstraint.RelativeYY
end

local part = make("Part", { Anchored = true }, workspace)
for _, font in FONTS do
	game:GetService("TextService"):GetTextBoundsAsync(make("GetTextBoundsParams", { Text = "a", Size = 20, Width = 1000, Font = Font.fromEnum(font) }, nil))
end
task.wait(0.5)
local screens = {}
for i = 1, RIVET_TREES do
	local size = one_of(SIZE)
	local gui = make("SurfaceGui", { SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = size }, part)
	for _ = 1, new:NextInteger(1, 2) do
		local at = one_of({ 0, 0.5, 1 })
		local grows = chance(0.4)
		local panel = say("a panel", "Frame", {
			AnchorPoint = Vector2.new(at, 0.5), Position = UDim2.new(at, 16 - 32 * at, 0.5, 0),
			Size = if grows then one_of({ UDim2.fromOffset(280, 0), UDim2.fromScale(0.5, 0) }) else one_of({ UDim2.fromOffset(300, 260), UDim2.fromScale(0.5, 0.8), UDim2.new(1, -32, 1, -32) }),
			AutomaticSize = if grows then AUTO.Y else AUTO.None,
		}, gui)
		if chance(0.8) then
			pad(panel, one_of({ 8, 12, 16 }))
		end
		if chance(0.3) then
			make("UISizeConstraint", { MaxSize = Vector2.new(one_of({ 360, 480 }), math.huge) }, panel)
		end
		if chance(0.25) then
			make("UIScale", { Scale = one_of({ 0.8, 1.25 }) }, panel)
		end
		list(panel, "Vertical", one_of({ 4, 8, 12 }), { HorizontalAlignment = one_of({ ACROSS.Left, ACROSS.Center }) })
		for _ = 1, new:NextInteger(1, 6) do
			row_in(panel, 2)
		end
	end
	if chance(0.5) then
		local hint = say("a hint", "TextLabel", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), AutomaticSize = AUTO.XY, Size = UDim2.new() }, gui, 8)
		pad(hint, 12, 6)
	end
	table.insert(screens, { gui = gui, size = size })
	if i % 40 == 0 then
		task.wait()
	end
end
task.wait(1)

local function around(x): string
	return if x.Parent:IsA("SurfaceGui") then kinds[x] else `{kinds[x]} in {around(x.Parent)}`
end
local count, wrong, unknown, wrong_screens, shown = 0, 0, 0, 0, 0
local by_kind: { [string]: number } = {}
for _, s in screens do
	local laid = M.lay(s.gui, { size = s.size })
	if laid.unsure[1] ~= nil then
		unknown += 1
		by_kind[laid.unsure[1]] = (by_kind[laid.unsure[1]] or 0) + 1
		continue
	end
	local any = false
	for _, x in s.gui:GetDescendants() do
		if x:IsA("GuiObject") then
			local at = laid.at[x]
			local p, a = x.AbsolutePosition, x.AbsoluteSize
			count += 1
			if math.max(math.abs(p.X - at.x), math.abs(p.Y - at.y), math.abs(a.X - at.w), math.abs(a.Y - at.h)) > 4 then
				wrong += 1
				if not any then
					by_kind[kinds[x]] = (by_kind[kinds[x]] or 0) + 1
					shown += 1
					if shown <= RIVET_SHOW then
						print(`{around(x)}: Roblox {p.X},{p.Y} {a.X}x{a.Y}, here {at.x},{at.y} {at.w}x{at.h}{if x:IsA("TextLabel") or x:IsA("TextButton") then `; {#x.Text} letters of {x.TextSize}` else ""}`)
					end
				end
				any = true
			end
		end
	end
	wrong_screens += if any then 1 else 0
end
for kind, n in by_kind do
	print(`first wrong or not known: {n} times {kind}`)
end
print(`{count} objects on screens as people write them, {wrong} elsewhere; {wrong_screens} of {#screens} screens, {unknown} not known`)
