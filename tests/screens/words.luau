-- Words of many languages, with signs and emoji between them, by chance: in every font, at any size, wrapped or not.
-- check.py puts the same before it as before trees.luau. It says each that Roblox makes another size.
local M = RIVET_LAY
local new = Random.new(RIVET_SEED + 9000)
local gui = Instance.new("ScreenGui")
gui.Parent = game:GetService("StarterGui")

local function one_of(from: { any }): any
	return from[new:NextInteger(1, #from)]
end
local function letters_of(text: string): { string }
	local out = {}
	for _, code in utf8.codes(text) do
		table.insert(out, utf8.char(code))
	end
	return out
end
local PLAIN = letters_of("abcdefghijklmnopqrstuvwxyzeeeeaaiinnttABDEFGHKLMOPRSTUVWY")
local MARKS = letters_of("äöüßéèêëàâçîïôûùœæñáíóúãõåøąćęłńśźżčďěňřšťůžőűğışÄÖÜÉÀÇÑÓÅØŁŚŽČŠÞðđ")
local GREEK = letters_of("αβγδεζηθικλμνξοπρσςτυφχψωάέήίόύώΑΒΓΔΕΖΗΘΚΛΜΝΟΠΡΣΤΥΦΧΨΩ")
local CYRILLIC = letters_of("абвгдежзийклмнопрстуфхцчшщъыьэюяАБВГДЕЖЗИКЛМНОПРСТУФХЦЧШЭЮЯёіїєґЁІЇЄҐ")
local AROUND = letters_of(".,:;!?'\"()-–—…’‘“”„«»¡¿•·€£$%°²×÷±½¼™©®+/0123456789→←↑↓▲▼►◄●○◆■□≤≥≠∞√♥♦♪✓")
local EMOJI = { "🥕", "⭐", "❤️", "❤", "👍", "👍🏽", "🇩🇪", "🇫🇷", "🇩🇫", "1️⃣", "🔥", "✨", "⚠️", "✅", "🎉", "😀", "⚔️", "☀️", "™️" }

local function word(): string
	local luck = new:NextNumber()
	local out = {}
	if luck < 0.12 then
		for _ = 1, new:NextInteger(1, 3) do
			table.insert(out, one_of(EMOJI))
		end
		return table.concat(out)
	end
	local of = if luck < 0.7 then { PLAIN, PLAIN, PLAIN, MARKS } elseif luck < 0.8 then { GREEK } elseif luck < 0.95 then { CYRILLIC } else { PLAIN, MARKS, GREEK, CYRILLIC, AROUND }
	for _ = 1, new:NextInteger(1, 9) do
		table.insert(out, one_of(one_of(of)))
	end
	for _ = 1, 2 do
		if new:NextNumber() < 0.25 then
			table.insert(out, new:NextInteger(1, #out + 1), one_of(AROUND))
		end
	end
	return table.concat(out)
end

local fonts = {}
for _, font in Enum.Font:GetEnumItems() do
	if font ~= Enum.Font.Unknown then
		table.insert(fonts, font)
		loaded(font)
	end
end

local all = {}
for _ = 1, 4000 do
	local words = {}
	for i = 1, new:NextInteger(1, 6) do
		words[i] = word()
	end
	local x = Instance.new("TextLabel")
	x.Font, x.TextSize, x.Text = one_of(fonts), new:NextInteger(5, 60), table.concat(words, " ")
	x.TextWrapped = new:NextNumber() < 0.5
	x.RichText = new:NextNumber() < 0.2
	x.Size = UDim2.fromOffset(new:NextInteger(60, 500) + 0.5 * new:NextInteger(0, 1), if new:NextNumber() < 0.7 then 600 else new:NextInteger(5, 120))
	x.Parent = gui
	table.insert(all, x)
end
task.wait(1)

local laid = M.lay(gui, { size = Vector2.new(844, 390) })
local otherwise, far, unknown, shown = 0, 0, 0, 0
for _, x in all do
	local b, said = x.TextBounds, laid.at[x].said
	if said.unsure then
		unknown += 1
	elseif math.abs(b.X - said.wide) > 0.01 or math.abs(b.Y - said.high) > 0.01 or x.TextFits ~= M.fits(said) then
		otherwise += 1
		far += if math.abs(b.X - said.wide) > 2 or math.abs(b.Y - said.high) > 0.01 then 1 else 0
		shown += 1
		if shown <= RIVET_SHOW then
			print(`"{x.Text}" in {x.Font.Name} of {x.TextSize}, {if x.RichText then "rich, " else ""}{if x.TextWrapped then "wrapped in" else "in"} {x.AbsoluteSize}: Roblox {b.X}x{b.Y}{if x.TextFits then "" else " no room"}, here {said.wide}x{said.high}{if M.fits(said) then "" else " no room"}`)
		end
	end
end
print(`{#all} texts of many languages, {otherwise} otherwise, {far} of them by more than 2 pixels; {unknown} not known`)
