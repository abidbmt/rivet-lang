-- Laid out on a real server by tests/screens/check.py, which puts screen.luau before this: how large a text is, in each
-- font a game is likely to have, wrapped, filling its box, held by a `UITextSizeConstraint` and under a `UIScale`.
local M = RIVET_LAY
local FONTS = {
	Enum.Font.Legacy, Enum.Font.Arial, Enum.Font.SourceSans, Enum.Font.SourceSansBold, Enum.Font.BuilderSans, Enum.Font.GothamMedium,
}
-- The second ends in spaces and the third has letters that stand closer together or further apart beside others.
local TEXTS = { "point at a thing to see what it does", "take it:  ", "Ty, LT. AVA \"fi\"\nkeep \nf? 11" }
for _, font in FONTS do
	local params = Instance.new("GetTextBoundsParams")
	params.Text, params.Size, params.Width, params.Font = "a", 20, 1000, Font.fromEnum(font)
	game:GetService("TextService"):GetTextBoundsAsync(params)
end
task.wait(0.5)

local gui = Instance.new("ScreenGui")
gui.Parent = game:GetService("StarterGui")
local all = {}
for _, font in FONTS do
	for _, size in { 8, 13, 14, 19, 26, 40 } do
		for _, how in { "", "wrapped", "scaled", "rich wrapped", "rich scaled" } do
			for _, limits in { false, { 1, 14 }, { 28, 40 } } :: { any } do
				for _, scale in { 0.7, 1, 1.31 } do
					for _, wide in { 60, 150, 400 } do
						local x = Instance.new("TextLabel")
						x.Text, x.Font, x.TextSize = TEXTS[#all % 4 % 3 + 1], font, size
						x.TextWrapped, x.TextScaled = string.find(how, "wrapped") ~= nil, string.find(how, "scaled") ~= nil
						x.RichText = string.find(how, "rich") ~= nil
						x.Size = UDim2.fromOffset(wide, if size % 2 == 0 then 50 else 300)
						if limits then
							local held = Instance.new("UITextSizeConstraint")
							held.MinTextSize, held.MaxTextSize = limits[1], limits[2]
							held.Parent = x
						end
						if scale ~= 1 then
							local by = Instance.new("UIScale")
							by.Scale = scale
							by.Parent = x
						end
						x.Parent = gui
						table.insert(all, { x = x, name = `{font.Name} {size} {how}, {if limits then `{limits[1]} to {limits[2]}` else "no limit"}, a scale of {scale}, {wide} wide` })
					end
				end
			end
		end
	end
	task.wait()
end
task.wait(1)

local laid = M.lay(gui, { size = Vector2.new(844, 390) })
local otherwise, by_font = 0, {}
for _, one in all do
	local b, said = one.x.TextBounds, laid.at[one.x].said
	if math.abs(b.Y - said.high) > 2 or math.abs(b.X - said.wide) > math.max(6, b.X * 0.05) then
		otherwise += 1
		by_font[one.x.Font.Name] = (by_font[one.x.Font.Name] or 0) + 1
		if by_font[one.x.Font.Name] <= RIVET_SHOW then
			print(`{one.name}: Roblox {b.X}x{b.Y}, here {said.wide}x{said.high}`)
		end
	end
end
print(`{#all} labels, {otherwise} of another size`)
