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
	local l = make("UIListLayout", { Padding = UDim.new(gap or 0, 0), FillDirection = if along == "Y" then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal }, nil)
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
local function folder(parent): any
	return make("Folder", {}, parent)
end

-- What is in it.
local INSIDE: { [string]: (any) -> () } = {
	["a half"] = function(a) frame(a, size(0.5, 0)) end,
	["a half and 20"] = function(a) frame(a, size(0.5, 20)) end,
	["10 at a quarter"] = function(a) frame(a, size(0, 10), place(0.25, 0)) end,
	["10 at nine tenths, a half"] = function(a) frame(a, size(0, 10), place(0.9, 0)) frame(a, size(0.5, 0)) end,
	["60, six tenths at six tenths"] = function(a) frame(a, size(0, 60)) frame(a, size(0.6, 0), place(0.6, 0)) end,
	["40, a half less 10"] = function(a) frame(a, size(0, 40)) frame(a, size(0.5, -10)) end,
	["in the middle"] = function(a) frame(a, size(0, 10), place(0.5, 0)).AnchorPoint = Vector2.new(0.5, 0.5) frame(a, size(0, 30)) end,
	["at the end"] = function(a) frame(a, size(0, 10), place(1, 0)).AnchorPoint = Vector2.one frame(a, size(0, 30)) end,
	["one hidden"] = function(a) frame(a, size(0, 40)).Visible = false frame(a, size(0, 10)) end,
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
	local theirs, ours, off = {}, {}, false
	for _, x in all do
		if x:IsA("GuiObject") and x.Visible then
			local at = laid.at[x]
			local s, p = x.AbsoluteSize[along], x.AbsolutePosition[along] - a.AbsolutePosition[along]
			local w = if along == "Y" then at.h else at.w
			local q = if along == "Y" then at.y - laid.at[a].y else at.x - laid.at[a].x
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

for _, axis in { "Y", "X" } do
	along = axis
	for outside, done in OUTSIDE do
		for _, own in { size(0, 0), size(0, 30), size(0.5, 0), size(0.5, -10), size(0, 150) } do
			for inside, what in INSIDE do
				-- A frame, a list without a canvas and one with: every second case is a list.
				local canvas = if cases % 2 == 0 then nil elseif cases % 4 == 1 then 0 else 160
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
-- Lists that scroll and keep their size, with shares in them.
for _, axis in { "Y", "X" } do
	along = axis
	for _, grows in { "None", "Y" } do
		for _, canvas in { UDim2.new(), UDim2.new(0.5, 0, 0.5, 20), UDim2.fromOffset(160, 160), UDim2.fromScale(2, 2) } do
			for _, bar in { 0, 12 } do
				for _, inset in { "None", "ScrollBar", "Always" } do
					for _, pad in { false, true } do
						for _, order in { "", "along", "across", "end" } do
							for _, tall in { 10, 300 } do
								local a = make("ScrollingFrame", {
									Size = UDim2.fromOffset(100, 100), CanvasSize = canvas, ScrollBarThickness = bar, BorderSizePixel = 0,
									AutomaticCanvasSize = (Enum.AutomaticSize :: any)[grows], VerticalScrollBarInset = (Enum.ScrollBarInset :: any)[inset],
								}, box())
								if pad then
									padding(a, 0, 8, 3)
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
