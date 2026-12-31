-- How wide a text is in one of Roblox's fonts. `TextService:GetTextSize` is the quickest way to ask, but takes
-- `SourceSansItalic` for `SourceSans`; and a label whose `Text` went from "||" to "|  |" keeps its `TextBounds` until the
-- next picture (0.753, 2026-12-31). `check.py` and `letters.py` put this before what they run.
local TextService = game:GetService("TextService")
local ANY = Vector2.new(1e6, 1e6)
local slanted = Instance.new("GetTextBoundsParams")
slanted.Width, slanted.Font = 1e6, Font.fromEnum(Enum.Font.SourceSansItalic)
local function text_wide(text: string, size: number, font: Enum.Font): number
	if font == Enum.Font.SourceSansItalic then
		slanted.Size, slanted.Text = size, text
		return TextService:GetTextBoundsAsync(slanted).X
	end
	return TextService:GetTextSize(text, size, font, ANY).X
end

-- Waits until a server has fetched `font`: until then its letters are as wide as those of SourceSans, which nothing says.
local function loaded(font: Enum.Font)
	local params = Instance.new("GetTextBoundsParams")
	params.Text, params.Size, params.Width, params.Font = "a", 20, 1000, Font.fromEnum(font)
	TextService:GetTextBoundsAsync(params)
	local tries = 0
	local function wide(of: Enum.Font): number
		return text_wide(`Hamburg fonts, 1234 wxyz {tries}`, 100, of)
	end
	while font ~= Enum.Font.SourceSans and wide(font) == wide(Enum.Font.SourceSans) do
		tries += 1
		assert(tries < 100, `{font.Name} never came`)
		task.wait(0.1)
	end
end
