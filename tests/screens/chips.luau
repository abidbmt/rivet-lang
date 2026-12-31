-- Texts beside each other: labels in lists that wrap or share their room, most of which grow with their words, as rows
-- of buttons do. Each case is laid out by Roblox and by Rivet's screen.luau. check.py puts the same before it as before
-- trees.luau.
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
		local short = string.gsub(tostring(v), "Enum%.%w+%.", "")
		if short ~= "None" and short ~= "Automatic" and k ~= "SortOrder" and k ~= "LayoutOrder" then
			table.insert(out, `{k} {short}`)
		end
	end
	table.sort(out)
	table.insert(said, `{class} ({table.concat(out, ", ")})`)
	x.Parent = parent
	return x
end

local FONTS = { Enum.Font.BuilderSans, Enum.Font.SourceSans, Enum.Font.GothamMedium }
for _, font in FONTS do
	loaded(font)
end
local WORDS = string.split("Found in this visit yours point at a thing to see what it does health the shield takes 40 of 100 reload", " ")
local NONE = Enum.UIFlexAlignment.None
local AUTO = { Enum.AutomaticSize.X, Enum.AutomaticSize.X, Enum.AutomaticSize.Y, Enum.AutomaticSize.XY }
local A = Enum.AutomaticSize

local cases = {}
for i = 1, 3000 do
	said = {}
	local gui = make("ScreenGui", { IgnoreGuiInset = true }, game:GetService("StarterGui"))
	local box = make("Frame", { Size = UDim2.fromOffset(roll:NextInteger(100, 400), roll:NextInteger(60, 300)) }, gui)
	if some(0.3) then
		make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 5), PaddingRight = UDim.new(pick({ 0, 0.05 }), 3) }, box)
	end
	if some(0.15) then
		make("UIScale", { Scale = pick({ 0.5, 0.8, 1.5 }) }, box)
	end
	local wraps = some(0.6)
	make("UIListLayout", {
		FillDirection = if some(0.7) then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical, Padding = UDim.new(0, pick({ 0, 7 })), Wraps = wraps,
		HorizontalFlex = if some(0.3) then pick(Enum.UIFlexAlignment:GetEnumItems()) else NONE,
		VerticalFlex = if some(0.15) then pick(Enum.UIFlexAlignment:GetEnumItems()) else NONE,
		HorizontalAlignment = pick(Enum.HorizontalAlignment:GetEnumItems()), VerticalAlignment = pick(Enum.VerticalAlignment:GetEnumItems()),
		ItemLineAlignment = if some(0.2) then pick(Enum.ItemLineAlignment:GetEnumItems()) else Enum.ItemLineAlignment.Automatic,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, box)
	for j = 1, roll:NextInteger(1, 6) do
		local words = {}
		for _ = 1, roll:NextInteger(1, 5) do
			table.insert(words, pick(WORDS))
		end
		local function one()
			if some(0.4) then
				return pick({ 0, 0.25, 0.5, 1 }), roll:NextInteger(-10, 40)
			end
			return 0, pick({ 0, 0, 20, 40, 90 })
		end
		local a, b = one()
		local c, d = one()
		local auto = if some(0.75) then pick(AUTO) else A.None
		local x = make(if some(0.9) then "TextLabel" else "Frame", { Size = UDim2.new(a, b, c, d), AutomaticSize = auto, LayoutOrder = j }, box)
		if x:IsA("TextLabel") then
			x.Text, x.TextSize, x.Font, x.TextWrapped = table.concat(words, " "), roll:NextInteger(12, 30), pick(FONTS), some(0.4)
			table.insert(said, `[{x.Text}] {x.TextSize} {x.Font.Name}{if x.TextWrapped then " wrapped" else ""}`)
		end
		if some(0.25) then
			make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, pick({ 10, 3 })), PaddingTop = UDim.new(0, pick({ 0, 4 })) }, x)
		end
		if some(0.12) then
			make("UISizeConstraint", { MinSize = Vector2.new(pick({ 0, 50 }), pick({ 0, 25 })), MaxSize = Vector2.new(pick({ 70, 400 }), pick({ 30, 400 })) }, x)
		end
		-- As a button has that gets smaller while it is pressed.
		if some(0.12) then
			make("UIScale", { Scale = pick({ 0.9, 0.95, 1.05, 1.5 }) }, x)
		end
		if some(0.12) then
			make("UIFlexItem", { FlexMode = pick(Enum.UIFlexMode:GetEnumItems()), GrowRatio = pick({ 0, 1, 2 }), ShrinkRatio = pick({ 0, 1, 2 }) }, x)
		end
	end
	cases[i] = { gui = gui, box = box, said = table.concat(said, "; ", 3) }
	if i % 300 == 0 then
		task.wait()
	end
end
task.wait(0.5)

local wrong, shown, unknown, why = 0, 0, 0, {}
for i, case in cases do
	if i % 300 == 0 then
		task.wait()
	end
	local laid = M.lay(case.gui, { size = case.gui.AbsoluteSize })
	if laid.unsure[1] ~= nil then
		unknown += 1
		why[laid.unsure[1]] = (why[laid.unsure[1]] or 0) + 1
		continue
	end
	local off = {}
	local function compare(what: string, x: number, y: number, here_x: number, here_y: number)
		if math.abs(x - here_x) > 0.1 or math.abs(y - here_y) > 0.1 then
			table.insert(off, string.format("%s: Roblox %.4g %.4g, here %.4g %.4g", what, x, y, here_x, here_y))
		end
	end
	local corner, ours = case.box.AbsolutePosition, laid.at[case.box]
	local n = 0
	for _, x in case.box:GetChildren() do
		if x:IsA("UIGridStyleLayout") then
			compare("content", x.AbsoluteContentSize.X, x.AbsoluteContentSize.Y, ours.content.X, ours.content.Y)
		elseif x:IsA("GuiObject") then
			n += 1
			local at = laid.at[x]
			compare(`size of {n}`, x.AbsoluteSize.X, x.AbsoluteSize.Y, at.w, at.h)
			compare(`place of {n}`, x.AbsolutePosition.X - corner.X, x.AbsolutePosition.Y - corner.Y, at.x - ours.x, at.y - ours.y)
			if at.said ~= nil then
				compare(`words of {n}`, (x :: any).TextBounds.X, (x :: any).TextBounds.Y, at.said.wide, at.said.high)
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
end
for what, many in why do
	print(`{many} times {what}`)
end
print(`{#cases} rows of texts, {wrong} otherwise, {unknown} not known`)
