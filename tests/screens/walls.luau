-- Laid out on a real server by tests/screens/check.py, which puts screen.luau before this: labels that grow with their text
-- in a frame that is often too small for them, some with a largest size, a padding or a `UIScale` of their own: where the
-- text is broken then, how much of it is left, and whether Roblox says that it fits.
local M = RIVET_LAY
local new = Random.new(RIVET_SEED + 77)
local function one_of(list: { any }): any
	return list[new:NextInteger(1, #list)]
end
loaded(Enum.Font.SourceSans)

local gui = Instance.new("ScreenGui")
gui.Parent = game:GetService("StarterGui")
local all = {}
for _ = 1, 4000 do
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromOffset(new:NextInteger(30, 300), new:NextInteger(30, 300))
	frame.Position = UDim2.fromOffset(new:NextInteger(0, 700), new:NextInteger(0, 500))
	frame.Parent = gui
	local words = {}
	for i = 1, new:NextInteger(1, 12) do
		words[i] = one_of({ "point", "a", "thing", "to see" })
	end
	local x = Instance.new("TextLabel")
	x.Text = table.concat(words, one_of({ " ", "\n" }))
	x.Font, x.TextSize = Enum.Font.SourceSans, new:NextInteger(10, 50)
	x.TextWrapped, x.RichText = new:NextNumber() < 0.5, new:NextNumber() < 0.4
	x.AutomaticSize = one_of({ Enum.AutomaticSize.X, Enum.AutomaticSize.Y, Enum.AutomaticSize.XY })
	x.Size = if new:NextNumber() < 0.3 then UDim2.fromScale(0.5, 0.5) else UDim2.fromOffset(new:NextInteger(0, 200), new:NextInteger(0, 200))
	if new:NextNumber() < 0.3 then
		local bound = Instance.new("UISizeConstraint")
		bound.MaxSize = Vector2.new(new:NextInteger(50, 300), new:NextInteger(50, 300))
		bound.Parent = x
	end
	if new:NextNumber() < 0.4 then
		local by = Instance.new("UIScale")
		by.Scale = one_of({ 0.5, 0.8, 1.5, 2 })
		by.Parent = x
	end
	if new:NextNumber() < 0.2 then
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft, pad.PaddingTop = UDim.new(0, 7), UDim.new(0, 9)
		pad.Parent = x
	end
	x.Parent = frame
	table.insert(all, x)
end
task.wait(1)

local laid = M.lay(gui, { size = Vector2.new(800, 600) })
local otherwise = 0
for _, x in all do
	local b, at = x.TextBounds, laid.at[x]
	local said = at.said
	local size = x.AbsoluteSize
	if b.X ~= said.wide or b.Y ~= said.high or x.TextFits ~= M.fits(said) or math.abs(size.X - at.w) > 0.01 or math.abs(size.Y - at.h) > 0.01 then
		otherwise += 1
		if otherwise <= RIVET_SHOW then
			local with = {}
			for _, k in x:GetChildren() do
				table.insert(with, if k:IsA("UIScale") then `UIScale {k.Scale}` elseif k:IsA("UISizeConstraint") then `MaxSize {k.MaxSize}` else k.ClassName)
			end
			print(`"{(string.gsub(x.Text, "\n", "|"))}" of {x.TextSize}{if x.TextWrapped then ", wrapped" else ""}{if x.RichText then ", rich" else ""}, growing {x.AutomaticSize.Name}, {x.Size} in {x.Parent.Size}, with {table.concat(with, ", ")}: Roblox {b.X}x{b.Y} in {size.X}x{size.Y}, fits {x.TextFits}, here {said.wide}x{said.high} in {at.w}x{at.h}, fits {M.fits(said)}`)
		end
	end
end
print(`{#all} labels in small rooms, {otherwise} otherwise`)
