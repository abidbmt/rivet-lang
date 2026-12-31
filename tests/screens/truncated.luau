-- Texts that `TextTruncate` may cut, in boxes about as wide as they are: whether they fit, and how large the text of those
-- is that aren't cut. How much a cut one leaves isn't known. check.py puts the same before it as before trees.luau.
local M = RIVET_LAY
local roll = Random.new(RIVET_SEED)
local FONTS = { Enum.Font.Gotham, Enum.Font.GothamBold, Enum.Font.SourceSans, Enum.Font.LuckiestGuy }
for _, font in FONTS do
	loaded(font)
end
local TEXTS = { "Town hall", "Town ", "a b c", "Hello, you", "aaa bbb ", " x y", "one\ntwo three", "A  B" }
local gui = Instance.new("ScreenGui")
gui.Parent = game:GetService("StarterGui")
local all = {}
for _ = 1, 3000 do
	local x = Instance.new("TextLabel")
	x.RichText, x.TextWrapped = roll:NextNumber() < 0.3, roll:NextNumber() < 0.3
	x.Font, x.TextSize, x.Text = FONTS[roll:NextInteger(1, #FONTS)], roll:NextInteger(8, 40), TEXTS[roll:NextInteger(1, #TEXTS)]
	x.TextTruncate = if roll:NextNumber() < 0.8 then Enum.TextTruncate.AtEnd else Enum.TextTruncate.SplitWord
	local wide = text_wide(x.Text, x.TextSize, x.Font)
	x.Size = UDim2.fromOffset(math.max(1, wide + roll:NextInteger(-12, 5)), roll:NextInteger(math.max(1, x.TextSize - 3), x.TextSize * 3))
	x.Parent = gui
	table.insert(all, x)
end
task.wait(1)

local laid = M.lay(gui, { size = Vector2.new(800, 600) })
local wrong, cut, shown = 0, 0, 0
for _, x in all do
	local said, bounds = laid.at[x].said, x.TextBounds
	local fits = M.fits(said)
	cut += if said.cut then 1 else 0
	if fits ~= x.TextFits or not said.cut and (said.wide ~= bounds.X or said.high ~= bounds.Y) then
		wrong += 1
		shown += 1
		if shown <= RIVET_SHOW then
			print(`{bounds}, fits {x.TextFits} on Roblox, {said.wide}, {said.high}, fits {fits} here: {x.Font.Name} {x.TextSize} in {x.AbsoluteSize}, {string.gsub(x.Text, "\n", "\\n")}`)
		end
	end
end
print(`{#all} texts that may be cut, {wrong} otherwise, {cut} cut`)
