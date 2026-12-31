-- What grows with what is in it (`AutomaticSize`), and what scrolls: each small case laid out by Roblox and by Rivet's
-- screen.luau, along both axes. check.py puts the same before it as before trees.luau. It says each case that differs.
local M = RIVET_LAY
local holder = Instance.new("ScreenGui")
holder.Parent = game:GetService("StarterGui")
local along = "Y" -- the axis that grows

local function size(share: number, off: number, across: number?): UDim2
	return if along == "Y" then UDim2.new(0, across or 50, share, off) else UDim2.new(share, off, 0, across or 50)
end
local function place(share: number, off: number): UDim2
	return if along == "Y" then UDim2.new(0, 0, share, off) else UDim2.new(share, off, 0, 0)
end
local function make(class: string, props, parent): any
	local x = Instance.new(class) :: any
	for k, v in props do
		x[k] = v
	end
	x.Parent = parent
	return x
end
local function frame(parent, s: UDim2, at: UDim2?): any
	return make("Frame", { Size = s, Position = at or UDim2.new() }, parent)
end
local function grower(parent, s: UDim2, at: UDim2?): any
	return make("Frame", { Size = s, Position = at or UDim2.new(), AutomaticSize = (Enum.AutomaticSize :: any)[along] }, parent)
end
local function list(parent, gap: number?, more): any
	local l = make("UIListLayout", { Padding = UDim.new(gap or 0, 0), FillDirection = if along == "Y" then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder }, nil)
	for k, v in more or {} do
		l[k] = v
	end
	l.Parent = parent
	return l
end
local function padding(parent, share: number, off: number, last: number)
	make("UIPadding", { PaddingTop = UDim.new(share, off), PaddingLeft = UDim.new(share, off), PaddingBottom = UDim.new(0, last), PaddingRight = UDim.new(0, last) }, parent)
end
local function limit(parent, least: number, most: number)
	make("UISizeConstraint", { MinSize = Vector2.new(least, least), MaxSize = Vector2.new(most, most) }, parent)
end
local function scale(parent, by: number)
	make("UIScale", { Scale = by }, parent)
end
-- Across is what counts, so along it is half as long again.
local function shape(x, how: string)
	make("UIAspectRatioConstraint", {
		AspectRatio = if along == "Y" then 2 / 3 else 1.5, AspectType = (Enum.AspectType :: any)[how],
		DominantAxis = if along == "Y" then Enum.DominantAxis.Width else Enum.DominantAxis.Height,
	}, x)
end
local function folder(parent): any
	return make("Folder", {}, parent)
end

-- What is in it.
local INSIDE: { [string]: (any) -> () } = {
	["nothing"] = function() end,
	["a half"] = function(a) frame(a, size(0.5, 0)) end,
	["a half and 20"] = function(a) frame(a, size(0.5, 20)) end,
	["10 at a quarter"] = function(a) frame(a, size(0, 10), place(0.25, 0)) end,
	["10 at nine tenths, a half"] = function(a) frame(a, size(0, 10), place(0.9, 0)) frame(a, size(0.5, 0)) end,
	["60, six tenths at six tenths"] = function(a) frame(a, size(0, 60)) frame(a, size(0.6, 0), place(0.6, 0)) end,
	["40, a half less 10"] = function(a) frame(a, size(0, 40)) frame(a, size(0.5, -10)) end,
	["in the middle"] = function(a) frame(a, size(0, 10), place(0.5, 0)).AnchorPoint = Vector2.new(0.5, 0.5) frame(a, size(0, 30)) end,
	["at the end"] = function(a) frame(a, size(0, 10), place(1, 0)).AnchorPoint = Vector2.one frame(a, size(0, 30)) end,
	["one hidden"] = function(a) frame(a, size(0, 40)).Visible = false frame(a, size(0, 10)) end,
	["a list, one of 25 at most, 10"] = function(a) list(a) local k = grower(a, size(0.5, 0)) limit(k, 0, 25) frame(k, size(0, 40)) frame(a, size(0, 10)) end,
	["a list, gap a tenth"] = function(a) list(a, 0.1) frame(a, size(0, 10)) frame(a, size(0, 10)) end,
	["a list, gap a tenth, 40 a half 10"] = function(a) list(a, 0.1) frame(a, size(0, 40)) frame(a, size(0.5, 0)) frame(a, size(0, 10)) end,
	["a list in the middle"] = function(a) list(a, 0, { VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Center }) frame(a, size(0, 10)) frame(a, size(0.5, 0)) end,
	["a list at the end"] = function(a) list(a, 0.1, { VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right }) frame(a, size(0, 10)) frame(a, size(0, 10)) end,
	["a list that wraps"] = function(a) list(a, 0, { Wraps = true }) for _ = 1, 5 do frame(a, size(0, 30, 20)) end end,
	["a list with one that fills"] = function(a) list(a) make("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }, frame(a, size(0, 10))) frame(a, size(0, 10)) end,
	["a grid of halves"] = function(a) make("UIGridLayout", { CellSize = size(0.5, 0, 20), CellPadding = place(0.1, 0) }, a) for _ = 1, 3 do frame(a, size(0, 10)) end end,
	["one that grows, a half"] = function(a) frame(grower(a, size(0.5, 0)), size(0, 10)) end,
	["one that grows, 10 at a quarter"] = function(a) frame(grower(a, size(0.5, 0)), size(0, 10), place(0.25, 0)) end,
	["one that grows, a half and 4"] = function(a) frame(grower(a, size(0.5, 0)), size(0.5, 4)) end,
	["one that grows, a list"] = function(a) local k = grower(a, size(0.5, 0)) list(k, 0.1) frame(k, size(0, 10)) frame(k, size(0, 10)) end,
	["one that grows, a list with a half"] = function(a) local k = grower(a, size(0.5, 0)) list(k) frame(k, size(0, 10)) frame(k, size(0.5, 0)) end,
	["two that grow, a list"] = function(a) local k = grower(grower(a, size(0, 0)), size(0.5, 0)) list(k, 0.1) frame(k, size(0, 10)) frame(k, size(0, 10)) end,
	["two lists that grow"] = function(a) local j = grower(a, size(0, 0)) list(j, 0.1) frame(j, size(0, 7)) local k = grower(j, size(0.5, 0)) list(k, 0.1) frame(k, size(0, 10)) frame(k, size(0, 10)) end,
	["one that grows, placed"] = function(a) local k = grower(a, size(0, 0), place(0.1, 5)) k.AnchorPoint = Vector2.new(0.25, 0.25) list(k) frame(k, size(0.5, 0)) end,
	["40, one that could grow"] = function(a) frame(a, size(0, 40)) grower(a, size(0.6, 0), place(0.6, 0)) end,
	["40, one that grew"] = function(a) frame(a, size(0, 40)) frame(grower(a, size(0.6, 0), place(0.6, 0)), size(0, 20)) end,
	["a list, one that could grow"] = function(a) list(a) frame(a, size(0, 40)) grower(a, size(0.5, 0)) end,
	["a list, one that grew"] = function(a) list(a) frame(a, size(0, 40)) frame(grower(a, size(0.5, 0)), size(0, 5)) end,
	["one twice as large"] = function(a) local k = grower(a, size(0.5, 0)) scale(k, 2) list(k) frame(k, size(0, 10)) frame(k, size(0.5, 3)) end,
	["one of 25 at most"] = function(a) local k = grower(a, size(0.5, 0)) limit(k, 0, 25) list(k, 0.1) frame(k, size(0, 5)) frame(k, size(0.5, 0)) end,
	["a folder, 10 at a quarter"] = function(a) frame(folder(a), size(0, 10), place(0.25, 0)) frame(a, size(0.5, 0)) end,
	["a folder with a list"] = function(a) local f = folder(a) list(f, 0.1) frame(f, size(0, 10)) frame(f, size(0.5, 0)) end,
	["40, a picture in shape"] = function(a) frame(a, size(0, 40)) shape(frame(a, size(0, 0)), "ScaleWithParentSize") end,
	["40, a half in shape"] = function(a) frame(a, size(0, 40)) shape(frame(a, size(0.5, 0)), "ScaleWithParentSize") end,
	["a list, 40, a picture in shape"] = function(a) list(a) frame(a, size(0, 40)) shape(frame(a, size(0, 0)), "ScaleWithParentSize") end,
	["a list, a picture in shape, 40"] = function(a) list(a, 0.1) shape(frame(a, size(0, 0)), "ScaleWithParentSize") frame(a, size(0, 40)) end,
	["a list, a picture that fits, 40"] = function(a) list(a, 0.1) shape(frame(a, size(0, 80)), "FitWithinMaxSize") frame(a, size(0.5, 0)) end,
	["one that grows, a picture in shape"] = function(a) local k = grower(a, size(0, 0)) list(k) frame(k, size(0, 20)) shape(frame(k, size(0, 0)), "ScaleWithParentSize") end,
	["both ways"] = function(a) a.AutomaticSize = Enum.AutomaticSize.XY list(a, 0.1) frame(a, UDim2.new(0.5, 10, 0.5, 5)) frame(a, UDim2.fromOffset(20, 30)) end,
}
-- What is done to it.
local OUTSIDE: { [string]: (any) -> () } = {
	["plain"] = function() end,
	["padded by 8 and 3"] = function(a) padding(a, 0, 8, 3) end,
	["padded by a tenth and 3"] = function(a) padding(a, 0.1, 0, 3) end,
	["twice as large"] = function(a) scale(a, 2) end,
	["placed"] = function(a) a.Position = UDim2.new(0.1, 30, 0.1, 30) a.AnchorPoint = Vector2.new(0.25, 0.25) end,
	["placed outside"] = function(a) a.Position = UDim2.fromOffset(230, 230) end,
	["25 at most"] = function(a) limit(a, 0, 25) end,
	["25 at least"] = function(a) limit(a, 25, 1000) end,
	["padded, 25 at most"] = function(a) padding(a, 0, 8, 3) limit(a, 0, 25) end,
	["padded, 25 at least"] = function(a) padding(a, 0, 8, 3) limit(a, 25, 1000) end,
	["padded by a tenth, 25 at least"] = function(a) padding(a, 0.1, 0, 3) limit(a, 25, 1000) end,
}

local cases, wrong, unknown = 0, 0, 0
local function compare(name: string, a, what: (any) -> ())
	what(a)
	local gui = a:FindFirstAncestorOfClass("ScreenGui")
	local laid = M.lay(gui, { size = gui.AbsoluteSize })
	if laid.unsure[1] ~= nil then
		unknown += 1
		cases += 1
		gui:Destroy()
		return
	end
	local all = a:GetDescendants()
	table.insert(all, 1, a)
	-- What stands before and after it in the same list.
	for _, k in a.Parent:GetChildren() do
		if k ~= a and k:IsA("GuiObject") then
			table.insert(all, 2, k)
		end
	end
	local theirs, ours, off = {}, {}, false
	for _, x in all do
		if x:IsA("GuiObject") and x.Visible then
			local at = laid.at[x]
			local s, p = x.AbsoluteSize[along], x.AbsolutePosition[along] - a.Parent.AbsolutePosition[along]
			local w = if along == "Y" then at.h else at.w
			local q = if along == "Y" then at.y - laid.at[a.Parent].y else at.x - laid.at[a.Parent].x
			table.insert(theirs, string.format("%g@%g", s, p))
			table.insert(ours, string.format("%g@%g", w, q))
			off = off or math.abs(s - w) > 0.05 or math.abs(p - q) > 0.05
		end
	end
	cases += 1
	if off then
		wrong += 1
		if wrong <= RIVET_SHOW then
			print(`{along} {name}: Roblox {table.concat(theirs, " ")}, here {table.concat(ours, " ")}`)
		end
	end
	gui:Destroy()
end
local function box(): any
	return frame(make("ScreenGui", { IgnoreGuiInset = true }, holder.Parent), UDim2.fromOffset(100, 100))
end

local row = 0
for _, axis in { "Y", "X" } do
	along = axis
	for outside, done in OUTSIDE do
		for _, own in { size(0, 0), size(0, 30), size(0.5, 0), size(0.5, -10), size(0, 150) } do
			row += 1
			local turn = row
			for inside, what in INSIDE do
				-- A frame, a list without a canvas and one with, by turns.
				turn += 1
				local canvas = if turn % 3 == 0 then nil elseif turn % 3 == 1 then 0 else 160
				local a = make(if canvas then "ScrollingFrame" else "Frame", { Size = own, AutomaticSize = (Enum.AutomaticSize :: any)[along] }, box())
				if canvas then
					a.ScrollBarThickness, a.CanvasSize = 0, place(0, canvas)
				end
				done(a)
				compare(`{if canvas then `list with a canvas of {canvas}` else "frame"} of {own}, {outside}, {inside}`, a, what)
			end
		end
		task.wait()
	end
end
-- The same between two others in what puts them in order, pads or scales them. One in eight of these, others with each
-- seed of check.py.
local HELD: { [string]: (any) -> () } = {
	["a list along"] = function(b) list(b) end,
	["a list across"] = function(b) list(b, 0, { FillDirection = if along == "Y" then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical }) end,
	["a row that wraps"] = function(b) list(b, 0, { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, 4) }) end,
	["a column that wraps"] = function(b) list(b, 0, { FillDirection = Enum.FillDirection.Vertical, Wraps = true, Padding = UDim.new(0, 4) }) end,
	["a row that wraps, a share between"] = function(b) list(b, 0.1, { FillDirection = Enum.FillDirection.Horizontal, Wraps = true }) end,
	["a column that wraps, a share between"] = function(b) list(b, 0.1, { FillDirection = Enum.FillDirection.Vertical, Wraps = true }) end,
	["a row that wraps and stretches"] = function(b) list(b, 0, { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, ItemLineAlignment = Enum.ItemLineAlignment.Stretch }) end,
	["a row that shares its room"] = function(b) list(b, 0, { FillDirection = Enum.FillDirection.Horizontal, HorizontalFlex = Enum.UIFlexAlignment.Fill }) end,
	["a column that fills across"] = function(b) list(b, 0, { FillDirection = Enum.FillDirection.Vertical, HorizontalFlex = Enum.UIFlexAlignment.Fill }) end,
	["a row at the end"] = function(b) list(b, 0, { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Bottom }) end,
	["a grid"] = function(b) make("UIGridLayout", { CellSize = UDim2.fromOffset(60, 40) }, b) end,
	["a padded box"] = function(b) padding(b, 0, 8, 3) end,
	["a scaled box"] = function(b) scale(b, 0.5) end,
}
local roll = Random.new(RIVET_SEED + 5000)
for _, axis in { "Y", "X" } do
	along = axis
	for held, holds in HELD do
		for outside, done in OUTSIDE do
			for _, own in { size(0, 0), size(0.5, 10), size(0.5, -10), size(1, 0) } do
				for inside, what in INSIDE do
					if roll:NextInteger(1, 8) > 1 then
						continue
					end
					local b = box()
					holds(b)
					frame(b, UDim2.fromOffset(30, 20))
					local a = grower(b, own)
					frame(b, UDim2.fromOffset(20, 30))
					done(a)
					compare(`between two others in {held}, {own}, {outside}, {inside}`, a, what)
				end
			end
		end
		task.wait()
	end
end
-- How many find room side by side, when they fill it to a hair or are together a hair too large for it.
for _, axis in { "Y", "X" } do
	along = axis
	for _, n in { 2, 3, 6, 7 } do
		for _, gap in { 0, 0.02 } do
			for _, over in { 0, 0, 0, 0, 0, 0.0004, 0.0006, 0.004, 0.006 } do
				local cell, room = size((1 + over - gap * (n - 1)) / n, 0, 7), roll:NextInteger(100, 900)
				for _, class in { "UIListLayout", "UIGridLayout" } do
					compare(`{n} beside each other in {room}, too large by {over} of it, gap {gap}, {class}`, frame(box(), UDim2.fromOffset(room, room)), function(a)
						local l = if class == "UIListLayout" then list(a, gap, { Wraps = true })
							else make("UIGridLayout", { CellSize = cell, CellPadding = place(gap, 0) }, a)
						l.FillDirection = if along == "Y" then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal
						for _ = 1, n * 2 do
							frame(a, cell)
						end
					end)
				end
			end
		end
	end
end
-- Rows that fit to the dot, as `1/3, -8` with a gap of 12 does, in rooms of all widths.
for _ = 1, 60 do
	local n, gap, room = roll:NextInteger(2, 9), roll:NextInteger(1, 4), roll:NextInteger(100, 900)
	compare(`{n} beside each other in {room}, each {gap * (n - 1)} narrower than its share, gap {gap * n}`, frame(box(), UDim2.fromOffset(room, room)), function(a)
		list(a, 0, { Wraps = true, FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, gap * n) })
		for _ = 1, n do
			frame(a, UDim2.new(1 / n, -gap * (n - 1), 0, 7))
		end
	end)
end
-- Lists that scroll and keep their size, with shares in them.
for _, axis in { "Y", "X" } do
	along = axis
	for _, grows in { "None", "Y" } do
		for _, canvas in { UDim2.new(), UDim2.new(0.5, 0, 0.5, 20), UDim2.fromOffset(160, 160), UDim2.fromScale(2, 2) } do
			for _, bar in { 0, 12 } do
				for _, inset in { "None", "ScrollBar", "Always" } do
					for _, pad in { false, "8 and 3", "a tenth and 3" } do
						for _, order in { "", "along", "across", "end" } do
							for _, tall in { 10, 300 } do
								local a = make("ScrollingFrame", {
									Size = UDim2.fromOffset(100, 100), CanvasSize = canvas, ScrollBarThickness = bar, BorderSizePixel = 0,
									AutomaticCanvasSize = (Enum.AutomaticSize :: any)[grows], VerticalScrollBarInset = (Enum.ScrollBarInset :: any)[inset],
								}, box())
								if pad then
									padding(a, if pad == "8 and 3" then 0 else 0.1, if pad == "8 and 3" then 8 else 0, 3)
								end
								if order ~= "" then
									local l = list(a)
									if order == "across" then
										l.FillDirection = if along == "Y" then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
									elseif order == "end" then
										l.VerticalAlignment, l.HorizontalAlignment = Enum.VerticalAlignment.Bottom, Enum.HorizontalAlignment.Right
									end
								end
								compare(`list that scrolls, canvas {canvas} grows {grows} bar {bar} {inset} padded {pad} order {order} {tall}`, a, function()
									frame(a, UDim2.fromOffset(30, tall))
									frame(a, size(0.5, 0, 7))
									frame(a, size(0.25, 0, 7), place(0.5, 0))
								end)
							end
						end
					end
				end
			end
			task.wait()
		end
	end
end
print(`{cases} small cases, {wrong} otherwise, {unknown} not known`)
