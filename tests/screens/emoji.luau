-- Which signs a real server has, which of them are emoji, and what joins them to one: `letters.py` runs this first. An
-- emoji is as wide in every font, 85 at a height of 100 and 21 at 24, and each sequence that Roblox knows is one.
loaded(Enum.Font.BuilderSans)
local FACE, TONE = utf8.char(0xFE0F), utf8.char(0x1F3FD)
local function wide(sign: string, size: number?): number
	return text_wide(sign, size or 100, Enum.Font.BuilderSans)
end
local function said(what: string, codes: { number })
	local out, from = {}, nil
	for i, code in codes do
		from = from or code
		if codes[i + 1] ~= code + 1 then
			table.insert(out, `{from}-{code}`)
			from = nil
		end
	end
	print(what, table.concat(out, " "))
end

-- A letter that nobody has given a meaning yet: an empty box, as is each that a server hasn't.
local box = wide("\u{378}")
local has, emoji, turned, toned, flags = {}, {}, {}, {}, {}
for _, range in { { 0x2000, 0x2BFF }, { 0x3030, 0x303D }, { 0x3297, 0x3299 }, { 0xE000, 0xE002 }, { 0xFFFD, 0xFFFD }, { 0x1F000, 0x1FAFF } } do
	for code = range[1], range[2] do
		local sign = utf8.char(code)
		local is = wide(sign)
		if is == 85 and wide(sign, 24) == 21 then
			table.insert(emoji, code)
			if wide(sign .. TONE) == 85 then
				table.insert(toned, code)
			end
		elseif is ~= 0 and is ~= box then
			table.insert(has, code)
		end
	end
	task.wait()
end
for _, code in { 0xA9, 0xAE, unpack(has) } do
	if wide(utf8.char(code) .. FACE) == 85 then
		table.insert(turned, code)
	end
end
for a = 0x1F1E6, 0x1F1FF do
	for b = 0x1F1E6, 0x1F1FF do
		if wide(utf8.char(a, b)) == 85 then
			table.insert(flags, string.char(a - 0x1F1E6 + 65, b - 0x1F1E6 + 65))
		end
	end
end
said("has", has)
said("emoji", emoji)
-- Those that U+FE0F behind them makes an emoji, and those that a skin's tone behind them joins.
said("turned", turned)
said("toned", toned)
print("flags", table.concat(flags, " "))
