-- Which signs Roblox's fonts lack on a player's screen: each is as wide as a letter that nobody has given a meaning yet,
-- which shows as an empty box. As a ModuleScript in ReplicatedStorage, required on the client in a playtest: the second
-- answer, 5 seconds after the first, goes into signs.txt. Last asked in Studio on Windows, 2026-12-24.
return function(): string
	local T = game:GetService("TextService")
	local ANY = Vector2.new(1e5, 1e5)
	local FONTS = { Enum.Font.BuilderSans, Enum.Font.Legacy, Enum.Font.SourceSans }
	local function wide(c: number, font: Enum.Font): number
		return T:GetTextSize(utf8.char(c), 100, font, ANY).X
	end
	local box = {}
	for i, font in FONTS do
		box[i] = wide(0x378, font)
	end
	local function lacks(c: number): boolean
		for i, font in FONTS do
			if wide(c, font) ~= box[i] then
				return false
			end
		end
		return true
	end
	local out = {}
	for _, range in { { 0xA1, 0x24F }, { 0x2000, 0x2BFF }, { 0x3041, 0x3042 }, { 0x4E2D, 0x4E2D }, { 0xAC00, 0xAC00 }, { 0x1F000, 0x1FAFF } } do
		local from: number? = nil
		for c = range[1], range[2] + 1 do
			local gone = c <= range[2] and lacks(c)
			if gone and from == nil then
				from = c
			elseif not gone and from ~= nil then
				table.insert(out, if from == c - 1 then string.format("%X", from) else string.format("%X-%X", from, c - 1))
				from = nil
			end
		end
	end
	return `box {table.concat(box, " ")}; lacks {table.concat(out, " ")}`
end
