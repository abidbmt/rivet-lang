-- Makes random screens and lays each out twice: by Roblox's own engine, and by Rivet's screen.luau. check.py puts
-- `RIVET_LAY` (screen.luau with the letters' widths) and `RIVET_TREES` before this, and runs it on a real server.
local M = RIVET_LAY
local roll = Random.new(RIVET_SEED)

local other = Random.new(RIVET_SEED + 1000) -- where a Folder stands between, and what lies on no screen
local new = Random.new(RIVET_SEED + 1000 + 1)
local function pick(list)
	return list[roll:NextInteger(1, #list)]
end

local function some(share: number): boolean
	return roll:NextNumber() < share
end

local function make(class: string, props, parent)
	local x = Instance.new(class) :: any
	for k, v in props do
		x[k] = v
	end
	x.Parent = parent
	return x
end

local WORDS = string.split("Found in this visit yours point at a thing to see what it does health the shield takes 40 of 100 reload", " ")
local FONTS = { Enum.Font.BuilderSans, Enum.Font.BuilderSansBold, Enum.Font.SourceSans, Enum.Font.GothamMedium }

local function text(): string
	local out = {}
	for _ = 1, roll:NextInteger(1, 9) do
		table.insert(out, pick(WORDS))
	end
	return table.concat(out, " ")
end

local function udim(): UDim2
	local function one()
		if some(0.4) then
			return pick({ 0.25, 0.5, 1 }), roll:NextInteger(-10, 40)
		end
		return 0, roll:NextInteger(20, 260)
	end
	local a, b = one()
	local c, d = one()
	return UDim2.new(a, b, c, d)
end

local AUTO = { Enum.AutomaticSize.X, Enum.AutomaticSize.Y, Enum.AutomaticSize.XY }

local function fill(parent, depth: number, in_grid: boolean?)
	local into = parent -- or a Folder in it
	local grid, wraps = false, false
	-- A canvas that grows by itself starts at its top, as every list that scrolls does.
	local grown = parent:IsA("ScrollingFrame") and parent.AutomaticCanvasSize ~= Enum.AutomaticSize.None
	local down = if grown then Enum.VerticalAlignment.Top else pick(Enum.VerticalAlignment:GetEnumItems())
	if some(0.35) then
		make("UIPadding", {
			PaddingLeft = UDim.new(pick({ 0, 0, 0.05 }), roll:NextInteger(0, 20)), PaddingRight = UDim.new(0, roll:NextInteger(0, 20)),
			PaddingTop = UDim.new(0, roll:NextInteger(0, 20)), PaddingBottom = UDim.new(0, roll:NextInteger(0, 20)),
		}, parent)
	end
	local listed = some(0.6)
	if listed then
		if some(0.2) then
			grid = true
			make("UIGridLayout", {
				CellSize = UDim2.fromOffset(roll:NextInteger(30, 90), roll:NextInteger(20, 60)), SortOrder = Enum.SortOrder.LayoutOrder,
				CellPadding = UDim2.fromOffset(roll:NextInteger(0, 9), roll:NextInteger(0, 9)),
				HorizontalAlignment = pick(Enum.HorizontalAlignment:GetEnumItems()), VerticalAlignment = down,
				FillDirection = pick(Enum.FillDirection:GetEnumItems()), StartCorner = pick(Enum.StartCorner:GetEnumItems()),
				FillDirectionMaxCells = if some(0.5) then roll:NextInteger(1, 3) else 0,
			}, parent)
		else
			local way = pick(Enum.FillDirection:GetEnumItems())
			wraps = way == Enum.FillDirection.Horizontal and some(0.25)
			make("UIListLayout", {
				FillDirection = way, SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, roll:NextInteger(0, 12)), Wraps = wraps,
				HorizontalAlignment = pick(Enum.HorizontalAlignment:GetEnumItems()), VerticalAlignment = down,
				HorizontalFlex = if some(0.1) then pick(Enum.UIFlexAlignment:GetEnumItems()) else Enum.UIFlexAlignment.None,
				ItemLineAlignment = if some(0.2) then pick(Enum.ItemLineAlignment:GetEnumItems()) else Enum.ItemLineAlignment.Automatic,
			}, parent)
		end
	end
	for i = 1, roll:NextInteger(1, 4) do
		local class = pick({ "Frame", "Frame", "TextLabel", "TextLabel", "TextButton", "ScrollingFrame" })
		local x = make(class, {
			Name = `{class}{i}`, Size = udim(), Position = udim(), LayoutOrder = i, BorderSizePixel = 0,
			AnchorPoint = Vector2.new(pick({ 0, 0, 0.5, 1 }), pick({ 0, 0, 0.5, 1 })), Visible = some(0.93),
		}, nil)
		if class == "TextLabel" or class == "TextButton" then
			x.Text, x.Font, x.TextSize = text(), pick(FONTS), roll:NextInteger(12, 30)
			x.TextWrapped, x.TextScaled = some(0.4), some(0.15)
		elseif class == "ScrollingFrame" then
			x.CanvasSize = pick({ UDim2.new(), UDim2.fromOffset(0, 100), UDim2.fromOffset(0, 600), UDim2.new(0, 0, 2, 0), UDim2.new(0.5, 0, 0.5, 50) })
			x.AutomaticCanvasSize = pick({ Enum.AutomaticSize.None, Enum.AutomaticSize.Y })
			x.VerticalScrollBarInset = pick(Enum.ScrollBarInset:GetEnumItems())
		end
		local auto = false
		local words = class == "TextLabel" or class == "TextButton"
		if not grid and not in_grid and class ~= "ScrollingFrame" and some(0.25) and not (words and x.TextScaled) then
			auto = true
			x.Size = UDim2.new(x.Size.X, UDim.new(0, math.abs(x.Size.Y.Offset)))
			x.AutomaticSize = if words and x.TextWrapped or wraps then Enum.AutomaticSize.Y else pick(AUTO)
		end
		if not grid and not in_grid and some(0.1) then
			local limits = make("UISizeConstraint", { MinSize = Vector2.new(roll:NextInteger(0, 60), 0), MaxSize = Vector2.new(roll:NextInteger(80, 300), roll:NextInteger(80, 300)) }, x)
			-- One in six the wrong way round.
			if new:NextNumber() < 0.17 then
				limits.MinSize = limits.MaxSize + Vector2.new(20, 0)
			end
		elseif not listed and not auto and some(0.1) then
			local shape = make("UIAspectRatioConstraint", { AspectRatio = pick({ 0.5, 1, 1.6 }) }, x)
			if new:NextNumber() < 0.5 then
				shape.AspectType = Enum.AspectType.ScaleWithParentSize
				shape.DominantAxis = if new:NextNumber() < 0.5 then Enum.DominantAxis.Width else Enum.DominantAxis.Height
			end
		end
		if not listed and some(0.1) then
			make("UIScale", { Scale = pick({ 0.75, 1.5 }) }, x)
		end
		if listed and not grid and not auto and some(0.08) then
			make("UIFlexItem", { FlexMode = pick(Enum.UIFlexMode:GetEnumItems()) }, x)
		end
		if depth > 0 and not words and some(0.75) then
			fill(x, depth - 1, grid or in_grid)
		end
		if other:NextNumber() < 0.1 then
			local folder = make("Folder", { Name = `Folder{i}` }, parent)
			if other:NextNumber() < 0.3 then
				make("UIListLayout", { Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Center }, folder)
			end
			if other:NextNumber() < 0.3 then
				make("UIPadding", { PaddingLeft = UDim.new(0, 9) }, folder) -- which does nothing there
			end
			into = folder
		end
		x.Parent = into
		into = if other:NextNumber() < 0.5 then into else parent
	end
end

local part = make("Part", { Anchored = true }, workspace)
for _, font in FONTS do
	local params = Instance.new("GetTextBoundsParams")
	params.Text, params.Size, params.Width, params.Font = "a", 20, 1000, Font.fromEnum(font)
	game:GetService("TextService"):GetTextBoundsAsync(params)
end
task.wait(0.5)

local SIZE = Vector2.new(844, 390)
local trees = {}
for i = 1, RIVET_TREES do
	local gui
	if other:NextNumber() < 0.1 then
		gui = make("Frame", { Name = "alone", Size = UDim2.new(0.5, 400, 0.5, 300), Position = UDim2.fromOffset(20, 30) }, make("Folder", {}, workspace))
	else
		gui = make("SurfaceGui", { SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = SIZE }, part)
	end
	fill(gui, 2)
	trees[i] = gui
	if i % 50 == 0 then
		task.wait()
	end
end
task.wait(1)

local function path(x): string
	return if x.Parent:IsA("SurfaceGui") or x.Parent.Name == "alone" then x.Name else path(x.Parent) .. "/" .. x.Name
end

local objects, wrong, texts, off_texts, shown = 0, 0, 0, 0, 0
local layouts, off_layouts, hiddens, off_hiddens, unknown = 0, 0, 0, 0, 0
local why: { [string]: number } = {}
for i, gui in trees do
	local laid = M.lay(gui, { size = SIZE })
	if laid.unsure[1] ~= nil then
		unknown += 1
		continue
	end
	local bad = {}
	for _, x in gui:GetDescendants() do
		if x:IsA("UIGridStyleLayout") then
			local up = laid.at[x.Parent] or laid.folds[x.Parent]
			local is, here = (x :: any).AbsoluteContentSize, up.content
			layouts += 1
			if here == nil or math.abs(is.X - here.X) > 4 or math.abs(is.Y - here.Y) > 4 then
				off_layouts += 1
				if #bad < 4 then
					table.insert(bad, `{path(x)}: its content: Roblox {is.X // 0.1 / 10}x{is.Y // 0.1 / 10}, here {here and here.X}x{here and here.Y}`)
				end
			end
			continue
		elseif not x:IsA("GuiObject") then
			continue
		end
		-- What a layout leaves out keeps an old place.
		local hidden, up = false, x
		while up ~= gui do
			hidden = hidden or up:IsA("GuiObject") and not up.Visible
			up = up.Parent
		end
		if hidden then
			-- What a layout leaves out keeps an old place, but its size is its own.
			if not x.Visible and laid.at[x] ~= nil and laid.at[x].lost == "place" then
				local is, here = x.AbsoluteSize, laid.at[x]
				hiddens += 1
				if math.abs(is.X - here.w) > 4 or math.abs(is.Y - here.h) > 4 then
					off_hiddens += 1
					table.insert(bad, `{path(x)}: hidden: Roblox {is.X // 0.1 / 10}x{is.Y // 0.1 / 10}, here {here.w // 0.1 / 10}x{here.h // 0.1 / 10}`)
				end
			end
			continue
		end
		local at = laid.at[x]
		objects += 1
		local p, s = x.AbsolutePosition, x.AbsoluteSize
		local far = math.max(math.abs(p.X - at.x), math.abs(p.Y - at.y), math.abs(s.X - at.w), math.abs(s.Y - at.h))
		-- What hangs on a width of text is a pixel or two off now and then: letters that stand beside certain others move.
		if far > 4 then
			wrong += 1
			table.insert(bad, `{path(x)}: Roblox {p.X // 0.1 / 10},{p.Y // 0.1 / 10} {s.X // 0.1 / 10}x{s.Y // 0.1 / 10}, here {at.x // 0.1 / 10},{at.y // 0.1 / 10} {at.w // 0.1 / 10}x{at.h // 0.1 / 10}`)
		end
		if at.said ~= nil then
			texts += 1
			local b = x.TextBounds
			if math.abs(b.Y - at.said.high) > 2 or math.abs(b.X - at.said.wide) > math.max(6, b.X * 0.05) then
				off_texts += 1
				if #bad < 4 then
					table.insert(bad, `{path(x)} text: Roblox {b.X}x{b.Y}, here {at.said.wide}x{at.said.high} (size {x.TextSize} in {s.X}x{s.Y}, wraps {x.TextWrapped} scaled {x.TextScaled})`)
				end
			end
		end
	end
	if #bad > 0 and shown < RIVET_SHOW then
		shown += 1
		print(`tree {i}:`)
		for j = 1, math.min(#bad, 3) do
			print("  " .. bad[j])
		end
		-- The first that differs, its layout and what is beside it.
		local first = string.split(string.match(bad[1], "^([^: ]+)") :: string, "/")
		local x: any = gui
		for _, name in first do
			local function say(y, lead: string)
				local out = {}
				for _, k in { "Size", "Position", "AnchorPoint", "AutomaticSize", "FillDirection", "Wraps", "HorizontalFlex", "HorizontalAlignment", "VerticalAlignment", "ItemLineAlignment", "Padding", "CellSize", "CellPadding", "PaddingLeft", "PaddingRight", "PaddingTop", "PaddingBottom", "MaxSize", "MinSize", "AspectRatio", "AspectType", "DominantAxis", "Scale", "FlexMode", "CanvasSize", "AutomaticCanvasSize", "VerticalScrollBarInset", "TextWrapped", "TextScaled", "TextSize", "Visible" } do
					local ok, v = pcall(function() return y[k] end)
					if ok and tostring(v) ~= "Enum.UIFlexAlignment.None" and v ~= false and typeof(v) ~= "Instance" then
						table.insert(out, `{k}={string.gsub(tostring(v), "Enum%.%w+%.", "")}`)
					end
				end
				print(`    {lead}{y.ClassName} {y.Name} {table.concat(out, " ")}`)
			end
			for _, k in x:GetChildren() do
				say(k, if k.Name == name then "> " else "  ")
			end
			x = x[name]
		end
		for _, k in x:GetChildren() do
			print(`      in it: {k.ClassName} {k.Name} {if k:IsA("GuiObject") then tostring(k.Size) .. tostring(k.Position) else ""}`)
		end
	end
end
print(`{RIVET_TREES} screens, {objects} objects, {wrong} in another place or size; {texts} texts, {off_texts} of another size; {layouts} layouts, {off_layouts} with other content; {hiddens} hidden, {off_hiddens} of another size; {unknown} screens not known`)
