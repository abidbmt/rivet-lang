-- Texts with marks (`<b>`, `<font size="30">`, `<uc>` and more, one in the other), as labels made by chance: some
-- wrapped, some that fill their box, some under a `UIScale` or a `UITextSizeConstraint`. check.py puts the same before it
-- as before trees.luau.
local M = RIVET_LAY
local roll = Random.new(RIVET_SEED + 77)
local function pick(from: { any }): any
	return from[roll:NextInteger(1, #from)]
end
local function some(share: number): boolean
	return roll:NextNumber() < share
end

local FACES = {
	"Gotham", "GothamMedium", "GothamBold", "GothamBlack", "SourceSans", "SourceSansBold", "SourceSansItalic", "FredokaOne", "Nunito",
	"Oswald", "BuilderSans", "Arial", "Ubuntu", "Code", "Legacy", "Bangers", "LuckiestGuy", "Michroma",
}
local FAMILIES = { "GothamSSm", "Montserrat", "SourceSansPro", "FredokaOne", "Nunito", "BuilderSans", "Arimo", "Oswald", "BuilderMono" }
for _, name in FACES do
	loaded(Enum.Font[name])
end
-- Until each weight has come its letters are those of the plain one, which nothing says.
local coming = 0
for _, family in FAMILIES do
	for weight = 100, 900, 100 do
		for _, style in { Enum.FontStyle.Normal, Enum.FontStyle.Italic } do
			coming += 1
			task.spawn(function()
				local params = Instance.new("GetTextBoundsParams")
				params.Text, params.Size, params.Width = "a", 100, 1000
				params.Font = Font.new(`rbxasset://fonts/families/{family}.json`, Enum.FontWeight:FromValue(weight) :: any, style)
				TextService:GetTextBoundsAsync(params)
				coming -= 1
			end)
		end
	end
end
while coming > 0 do
	task.wait()
end
task.wait(1)

local WORDS = { "Eggs", "12", "coins", "x", "the farm", " ", "A", "Hello, you", "\n", "of", "- ", "TAVERN", "50%", "gjpqy" }
local MARKS: { (string) -> string } = {
	function(inside)
		return `<b>{inside}</b>`
	end,
	function(inside)
		return `<font size="{roll:NextInteger(4, 60)}">{inside}</font>`
	end,
	function(inside)
		return `<font face="{pick(FACES)}">{inside}</font>`
	end,
	function(inside)
		return `<font weight="{pick({ "bold", "regular", "Medium", "heavy", "700", "400" })}">{inside}</font>`
	end,
	function(inside)
		return `<uc>{inside}</uc>`
	end,
	function(inside)
		return `<font size="{roll:NextInteger(10, 40)}" weight="bold" color="#ff0000">{inside}</font>`
	end,
	function(inside)
		return `<font family="rbxasset://fonts/families/{pick(FAMILIES)}.json">{inside}</font>`
	end,
	function(inside)
		local mark = pick({ "i", "sc", "uppercase", "u", "s" })
		return `<{mark}>{inside}</{mark}>`
	end,
}
local function text(deep: number): string
	local out = ""
	for _ = 1, roll:NextInteger(1, 3) do
		if deep < 3 and some(0.45) then
			out ..= pick(MARKS)(text(deep + 1))
		else
			out ..= pick(WORDS) .. (if some(0.5) then " " else "")
		end
	end
	return out
end

local gui = Instance.new("ScreenGui")
gui.Parent = game:GetService("StarterGui")
local all = {}
for _ = 1, 2400 do
	local x = Instance.new("TextLabel")
	x.RichText, x.Font, x.TextSize, x.Text = true, Enum.Font[pick(FACES)], roll:NextInteger(8, 50), text(0)
	if some(0.2) then
		local weight = Enum.FontWeight:FromValue(100 * roll:NextInteger(3, 9)) :: any
		x.FontFace = Font.new(`rbxasset://fonts/families/{pick(FAMILIES)}.json`, weight, if some(0.2) then Enum.FontStyle.Italic else Enum.FontStyle.Normal)
	end
	x.Size = UDim2.fromOffset(roll:NextInteger(40, 400), roll:NextInteger(20, 200))
	local kind = roll:NextNumber()
	if kind < 0.35 then
		x.TextWrapped = true
	elseif kind < 0.5 then
		x.TextScaled = true
	end
	if some(0.15) then
		x.LineHeight = pick({ 0.8, 1.2, 1.5 })
	end
	if some(0.15) then
		local by = Instance.new("UIScale")
		by.Scale = pick({ 0.5, 0.75, 1.1, 1.31, 1.5 })
		by.Parent = x
	end
	if some(0.1) then
		local limit = Instance.new("UITextSizeConstraint")
		limit.MinTextSize, limit.MaxTextSize = roll:NextInteger(1, 20), roll:NextInteger(20, 60)
		limit.Parent = x
	end
	x.Parent = gui
	table.insert(all, x)
end
task.wait(1)

local laid = M.lay(gui, { size = Vector2.new(800, 600) })
local wrong, unknown, shown = 0, 0, 0
local function tell(x: TextLabel, what: string)
	wrong += 1
	shown += 1
	if shown <= RIVET_SHOW then
		local kind = if x.TextScaled then "TextScaled " elseif x.TextWrapped then "TextWrapped " else ""
		print(`{what}\n    {x.Font.Name} {x.TextSize} in {x.AbsoluteSize}, {kind}LineHeight {x.LineHeight}: {string.gsub(x.Text, "\n", "\\n")}`)
	end
end
for _, x in all do
	local said, bounds = laid.at[x].said, x.TextBounds
	if said.unsure ~= nil then
		-- Not known. What is said all the same, whether it fits, has to be right.
		unknown += 1
		local fits = M.fits(said)
		if fits ~= nil and fits ~= x.TextFits then
			tell(x, `TextFits is {x.TextFits} on Roblox, {fits} here, though how wide {said.unsure} isn't known`)
		end
	elseif math.abs(said.wide - bounds.X) > 0.01 or math.abs(said.high - bounds.Y) > 0.01 then
		tell(x, `{bounds} on Roblox, {said.wide}, {said.high} here`)
	end
end
print(`{#all} texts with marks, {wrong} otherwise, {unknown} not known`)
