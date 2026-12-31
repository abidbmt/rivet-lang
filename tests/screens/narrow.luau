-- Laid out on a real server by tests/screens/check.py, which puts screen.luau before this: where a text of few letters is
-- broken in a box that may be narrower than its words, with letters of several languages, emoji, spaces and new lines.
local M = RIVET_LAY
local new = Random.new(RIVET_SEED + 9000)
local PARTS = { "a", "b", "T", "o", "✅", "👍", "👍🏽", "é", "ф", "V", "A", ".", "fi", "ft", "🇩🇪" }
local BETWEEN = { " ", " ", " ", " ", "  ", "\n", " \n", "\n ", "   ", "\n\n", "\t" }
loaded(Enum.Font.SourceSans)

local gui = Instance.new("ScreenGui")
gui.Parent = game:GetService("StarterGui")
local all = {}
for _ = 1, 6000 do
	local text = if new:NextNumber() < 0.1 then BETWEEN[new:NextInteger(1, #BETWEEN)] else ""
	for i = 1, new:NextInteger(1, 4) do
		text ..= if i > 1 then BETWEEN[new:NextInteger(1, #BETWEEN)] else ""
		for _ = 1, new:NextInteger(1, 7) do
			text ..= PARTS[new:NextInteger(1, #PARTS)]
		end
	end
	local x = Instance.new("TextLabel")
	x.Font, x.TextSize, x.TextWrapped = Enum.Font.SourceSans, 40, new:NextNumber() < 0.9
	x.TextScaled = new:NextNumber() < 0.2
	if new:NextNumber() < 0.3 then
		local by = Instance.new("UIScale")
		by.Scale = new:NextInteger(50, 200) / 100
		by.Parent = x
	end
	x.Text = text .. if new:NextNumber() < 0.1 then BETWEEN[new:NextInteger(1, #BETWEEN)] else ""
	x.RichText = new:NextNumber() < 0.4
	x.Size = UDim2.fromOffset(new:NextInteger(5, 130), if new:NextNumber() < 0.7 then 900 else new:NextInteger(20, 200))
	x.Parent = gui
	table.insert(all, x)
end
task.wait(1)

local laid = M.lay(gui, { size = Vector2.new(844, 390) })
local otherwise = {}
for _, x in all do
	local b, said = x.TextBounds, laid.at[x].said
	if b.X ~= said.wide or b.Y ~= said.high or x.TextFits ~= M.fits(said) then
		table.insert(otherwise, x)
	end
end
table.sort(otherwise, function(a, b) return #a.Text < #b.Text end)
for i = 1, math.min(#otherwise, RIVET_SHOW) do
	local x = otherwise[i]
	local b, said, lines = x.TextBounds, laid.at[x].said, {}
	for _, line in said.lines do
		local pieces = {}
		for _, piece in line.pieces do
			table.insert(pieces, piece.text)
		end
		table.insert(lines, table.concat(pieces))
	end
	local how = `{if x.RichText then "rich, " else ""}{if x.TextScaled then "scaled" elseif x.TextWrapped then "wrapped" else "in one line"}{if x:FindFirstChild("UIScale") then `, times {math.round(x.UIScale.Scale * 100) / 100}` else ""}`
	print(string.format("%q", x.Text):gsub("\\\n", "\\n") .. ` {how}, in {x.Size.X.Offset}x{x.Size.Y.Offset}: Roblox {b.X}x{b.Y}, fits {x.TextFits}, here {said.wide}x{said.high}, fits {M.fits(said)}: {table.concat(lines, " | ")}`)
end
print(`{#all} texts in narrow boxes, {#otherwise} otherwise`)
