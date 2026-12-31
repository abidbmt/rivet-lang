-- Labels that grow with their text (`AutomaticSize`), by chance: in a frame, a list or a canvas, beside others, wrapped or
-- not, placed anywhere. check.py puts the same before it as before trees.luau. It says each that Roblox makes another size.
local M = RIVET_LAY
local new = Random.new(RIVET_SEED + 3000)
local holder = game:GetService("StarterGui")
local WORDS = string.split("point at a thing to see what it does and press the key when you are near enough to open it", " ")
local params = Instance.new("GetTextBoundsParams")
params.Text, params.Size, params.Width, params.Font = "a", 20, 1000, Font.fromEnum(Enum.Font.SourceSans)
game:GetService("TextService"):GetTextBoundsAsync(params)
task.wait(0.5)

local function one_of(from: { any }): any
	return from[new:NextInteger(1, #from)]
end
local function chance(of: number): boolean
	return new:NextNumber() < of
end
local AUTO = { Enum.AutomaticSize.X, Enum.AutomaticSize.Y, Enum.AutomaticSize.Y, Enum.AutomaticSize.XY }
local cases = {}
for _ = 1, 2000 do
	local gui = Instance.new("ScreenGui")
	local said = {}
	local box = Instance.new(if chance(0.4) then "ScrollingFrame" else "Frame") :: any
	box.Size = UDim2.fromOffset(new:NextInteger(40, 300), new:NextInteger(30, 200))
	box.Position = UDim2.fromOffset(new:NextInteger(0, 200), new:NextInteger(0, 100))
	table.insert(said, `{box.ClassName} {box.Size}`)
	if box:IsA("ScrollingFrame") then
		box.ScrollBarThickness = 0
		box.CanvasSize = UDim2.fromOffset(0, one_of({ 0, 400 }))
		box.AutomaticCanvasSize = one_of({ Enum.AutomaticSize.None, Enum.AutomaticSize.Y, Enum.AutomaticSize.Y, Enum.AutomaticSize.XY })
		table.insert(said, `canvas {box.CanvasSize}, growing {box.AutomaticCanvasSize.Name}`)
	end
	if chance(0.3) then
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft, pad.PaddingTop = UDim.new(0, 8), UDim.new(0, 5)
		pad.Parent = box
		table.insert(said, "padded by 8 and 5")
	end
	local how = one_of({ "alone", "alone", "down", "across" })
	if how ~= "alone" then
		local list = Instance.new("UIListLayout")
		list.FillDirection = if how == "down" then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal
		list.Padding = UDim.new(0, 4)
		list.Parent = box
		table.insert(said, `a list {how}`)
	end
	local labels = {}
	for n = 1, new:NextInteger(1, 3) do
		local x = Instance.new("TextLabel")
		x.Font, x.TextSize = Enum.Font.SourceSans, one_of({ 14, 18, 24 })
		x.LayoutOrder = n
		x.Text = string.rep(table.concat(WORDS, " ", 1, new:NextInteger(1, #WORDS)), if chance(0.1) then 8 else 1, " ")
		x.TextWrapped = chance(0.7)
		x.AutomaticSize = one_of(AUTO)
		x.Size = UDim2.new(one_of({ 0, 0, 0.5, 1 }), one_of({ 0, 0, 30, -10 }), one_of({ 0, 0, 0, 0.5 }), one_of({ 0, 0, 20 }))
		if chance(0.5) then
			x.Position = UDim2.new(one_of({ 0, 0.5 }), new:NextInteger(0, 60), one_of({ 0, 0.5 }), new:NextInteger(0, 60))
			x.AnchorPoint = Vector2.new(one_of({ 0, 0.5, 1 }), one_of({ 0, 0.5, 1 }))
		end
		x.Parent = box
		table.insert(labels, x)
		table.insert(said, `{#x.Text} letters of {x.TextSize}, {if x.TextWrapped then "wrapped, " else ""}{x.AutomaticSize.Name}, {x.Size} at {x.Position} by {x.AnchorPoint}`)
	end
	box.Parent = gui
	gui.Parent = holder
	table.insert(cases, { gui = gui, box = box, labels = labels, said = table.concat(said, "; ") })
	if #cases % 200 == 0 then
		task.wait()
	end
end
task.wait(1)

local count, wrong, unknown, shown = 0, 0, 0, 0
for _, case in cases do
	local laid = M.lay(case.gui, { size = case.gui.AbsoluteSize })
	if laid.unsure[1] ~= nil then
		unknown += 1
		continue
	end
	for n, x in case.labels do
		local at = laid.at[x]
		local s, p = x.AbsoluteSize, x.AbsolutePosition - case.box.AbsolutePosition
		local q = Vector2.new(at.x - laid.at[case.box].x, at.y - laid.at[case.box].y)
		count += 1
		-- A letter beside certain others is a hair narrower than alone.
		if math.abs(s.X - at.w) > math.max(2, s.X * 0.05) or math.abs(s.Y - at.h) > 2 then
			wrong += 1
			shown += 1
			if shown <= RIVET_SHOW then
				print(`label {n}: Roblox {s.X}x{s.Y} at {p.X},{p.Y}, here {at.w}x{at.h} at {q.X},{q.Y}\n    in {case.said}`)
			end
		end
	end
	case.gui:Destroy()
end
print(`{count} labels that grow, {wrong} otherwise, {unknown} screens not known`)
