--!optimize 2
--!nocheck
-- How Roblox lays a screen out: where each GUI object is, how big, and how its text breaks. The stand-in server gives
-- `AbsoluteSize` and its like from it, and `rivet story` draws a screen and says what is wrong with it.
--
-- It reads the Instances as any script does, so it runs on real Roblox too: `python3 tests/screens/check.py` lays the
-- same trees out with this and with Roblox's own engine, and lists where they differ. What it doesn't know it says
-- (`unsure`), and never guesses.
--
-- `S` holds Roblox's globals: `Enum`, `Vector2` and `UDim2`.

return function(S, letters)
	local Enum, Vector2 = S.Enum, S.Vector2
	local M = {}

	-----------------------------------------------------------------------
	-- Text
	-----------------------------------------------------------------------

	local fonts: { [string]: any } = {}
	local others: { [number]: number } = {}

	for at, wide in string.gmatch(letters.more, "(%d+):(%d+)") do
		others[tonumber(at) :: number] = tonumber(wide) :: number
	end

	-- The signs no font of Roblox's has, which it shows as an empty box.
	local gone: { { number } } = {}

	for from, to in string.gmatch(letters.lacks, "(%d+)-(%d+)") do
		table.insert(gone, { tonumber(from) :: number, tonumber(to) :: number })
	end

	local function lacks(code: number): boolean
		if code >= 0x2000 then
			for _, range in gone do
				if code >= range[1] and code <= range[2] then
					return true
				end
			end
		end
		return false
	end

	-- Adds the signs of a text that Roblox can't show, each once.
	local function lacking(text: string, out: { string })
		if utf8.len(text) ~= nil then
			for _, code in utf8.codes(text) do
				local sign = utf8.char(code)
				if lacks(code) and not table.find(out, sign) then
					table.insert(out, sign)
				end
			end
		end
	end

	local function font_of(name: string)
		local font = fonts[name]
		if font == nil then
			name = if letters.fonts[name] then name else "BuilderSans"
			font = { name = name, shares = {}, off = {} }
			for wide in string.gmatch(letters.fonts[name], "%d+") do
				table.insert(font.shares, tonumber(wide))
			end
			fonts[name] = font
		end
		return font
	end

	-- Roblox gives each letter whole pixels, rounded up from a tenth on. A font is drawn to look well at each size, so some
	-- letters are a pixel narrower or wider there: `letters.sizes` has them (`tests/screens/labels.luau`).
	local function sized(font, size: number): { [number]: number }
		local off = font.off[size]
		if off == nil then
			off = {}
			font.lines = font.lines or string.split(letters.sizes[font.name] or "", "\n")
			for n, some in string.split(font.lines[size - 4] or "", "\t") do
				for _, code in utf8.codes(some) do
					off[code] = n * 2 - 3
				end
			end
			font.off[size] = off
		end
		return off
	end
	-- What is added to a letter's share before a certain other one ("Ty", "ke"), as `letters.beside` has it: before it is
	-- rounded up, and what the size alone does to the letter counts no more then.
	local function added(font, code: number, next: number?): number?
		local beside = font.beside
		if beside == nil then
			beside = {}
			for _, line in string.split(letters.beside[font.name] or "", "\n") do
				local groups = string.split(line, "\t")
				local by = tonumber(groups[1])
				for i = 2, #groups do
					local first = string.byte(groups[i])
					for j = 2, #groups[i] do
						beside[first * 128 + string.byte(groups[i], j)] = by
					end
				end
			end
			font.beside = beside
		end
		return if next ~= nil and code < 128 and next < 128 then beside[code * 128 + next] else nil
	end
	local function letter_wide(font, code: number, size: number, next: number?): number
		local by = added(font, code, next)
		if by ~= nil then
			return math.ceil((font.shares[code - 31] + by) * size / 10000 - 0.1)
		end
		local share = if code >= 32 and code <= 126 then font.shares[code - 31] else (others[code] or if lacks(code) then 4750 elseif code > 0x2E80 then 10000 else 5600)
		return math.ceil(share * size / 10000 - 0.1) + (sized(font, size)[code] or 0)
	end

	-- `after`: the letter that follows the text.
	local function wide_of(text: string, font, size: number, after: number?): number
		local wide, last = 0, nil
		for _, code in utf8.codes(text) do
			if last ~= nil then
				wide += letter_wide(font, last, size, code)
			end
			last = code
		end
		return if last ~= nil then wide + letter_wide(font, last, size, after) else 0
	end
	M.wide_of = function(text: string, font: string, size: number): number
		return wide_of(text, font_of(font), size)
	end

	-- A rich text as runs of one look. Roblox shows the tags of a text it can't read as they are.
	local function runs_of(text: string, rich: boolean)
		local pieces = if rich and string.find(text, "[<&]") then S.marked(text) else nil
		if pieces == nil then
			return { { text = text } }
		end
		local runs, looks = {}, { {} }
		for _, piece in pieces do
			local look = looks[#looks]
			if piece == false then
				table.remove(looks)
			elseif type(piece) == "string" then
				table.insert(runs, { text = piece, color = look.color, bold = look.bold, italic = look.italic })
			else
				look = table.clone(look)
				local name, says = piece[1], piece[2]
				look.color = name == "font" and says.color or look.color
				look.bold = look.bold or name == "b"
				look.italic = look.italic or name == "i"
				table.insert(looks, look)
			end
		end
		return runs
	end

	-- The text of runs broken into lines no wider than `room`: at spaces, and inside a word only when it alone is wider.
	-- Each line is a list of pieces with their looks.
	-- `box`: how wide the label is, where nothing breaks its text.
	local function broken(runs, font_name: string, size: number, rich: boolean, room: number?, box: number?)
		local plain_font = font_of(font_name)
		local bold_font = font_of(if letters.fonts[font_name .. "Bold"] then font_name .. "Bold" else font_name)
		local lines = {}
		local line = { wide = 0, pieces = {} }
		local widest = 0
		local cut = false
		local gap, spaces = 0, 0 -- how wide the spaces at the end of the line so far are, and how many
		local begins = true -- whether this line begins a paragraph
		local function put(run, text: string, wide: number)
			local last = line.pieces[#line.pieces]
			if last ~= nil and last.run == run then
				last.text ..= text
				last.wide += wide
			else
				table.insert(line.pieces, { run = run, text = text, wide = wide })
			end
			line.wide += wide
		end
		-- The spaces where Roblox breaks a line count for nothing. Those before a new line do, and those at the text's end
		-- where all of them find room or not even the letters do. Of a rich text's as many count as find room, on every line,
		-- but one goes where it is broken (0.753, 2026-12-31).
		local function finish(ends: string?)
			local wall = room or box or math.huge
			local counts = ends == "\n" or ends ~= nil and (line.wide <= wall + 0.01 or line.wide - gap > wall + 0.01)
			line.ink = line.wide - gap
			if rich and gap > 0 and room ~= nil then
				local one = gap / spaces
				line.ink += one * math.clamp((wall - line.ink + 0.01) // one, 0, if ends then spaces else spaces - 1)
			elseif rich or counts then
				line.ink = line.wide
			end
			widest = math.max(widest, line.ink)
			table.insert(lines, line)
			line = { wide = 0, pieces = {} }
			gap, spaces = 0, 0
			begins = ends ~= nil
		end
		for _, run in runs do
			local font = if run.bold then bold_font else plain_font
			for part, space, next in string.gmatch(run.text .. "\0", "([^%s%z]*)([%s%z]?)()") do
				if part ~= "" then
					local wide = wide_of(part, font, size, if space ~= "" and space ~= "\n" and space ~= "\0" then 32 else nil)
					if room ~= nil and line.wide > (if begins and not rich then gap else 0) and line.wide + wide > room + 0.01 then
						finish()
					end
					if room ~= nil and wide > room + 0.01 then
						cut = true
						local codes = { utf8.codepoint(part, 1, -1) }
						for i, code in codes do
							local one = letter_wide(font, code, size, codes[i + 1])
							-- Where a paragraph's first letter is wider than the room, an empty line comes before it.
							if (line.wide > 0 or begins) and line.wide + one > room + 0.01 then
								finish()
							end
							put(run, utf8.char(code), one)
							gap, spaces = 0, 0
						end
					else
						put(run, part, wide)
					end
					gap, spaces = 0, 0
				end
				if space == "\n" then
					finish("\n")
				elseif space ~= "" and space ~= "\0" then
					local wide = if space == "\t" then 4 * letter_wide(font, 32, size) else letter_wide(font, 32, size, string.byte(run.text, next))
					put(run, " ", wide)
					gap += wide
					spaces += 1
				end
			end
		end
		finish("")
		return lines, widest, cut
	end

	-- How much Roblox adds to a text's size for a player who asks for larger text (`GuiService.PreferredTextSize`).
	-- Roblox adds a fixed number and doesn't say which (its staff, DevForum 3136967): these are a guess until a client
	-- is asked for `TextService:GetTextSizeOffsetAsync`.
	M.larger = { Medium = 0, Large = 3, Larger = 6, Largest = 9 }

	-- Words as much longer as another language's: each word's vowels, said twice.
	local function longer(text: string, by: number): string
		if by <= 0 then
			return text
		end
		local owed = 0
		return (string.gsub(text, "%a[%a']*", function(word)
			owed += #word * by
			local more = math.floor(owed)
			owed -= more
			local out = {}
			local letters_left = #word
			for i = 1, #word do
				local c = string.sub(word, i, i)
				table.insert(out, c)
				letters_left -= 1
				if more > 0 and (string.match(c, "[aeiouyAEIOUY]") or letters_left < more) then
					table.insert(out, string.lower(c))
					more -= 1
				end
			end
			return table.concat(out) .. string.rep("e", more)
		end))
	end
	M.longer = longer

	-----------------------------------------------------------------------
	-- Layout
	-----------------------------------------------------------------------

	local TEXT = { TextLabel = true, TextButton = true, TextBox = true }

	-- `screen`: `size`, a Vector2; `insets`, what the device itself covers, as `{ left, top, right, bottom }`; `top`, how
	-- high Roblox's top bar is; `larger`, what is added to each text's size; `longer`, by what share words are longer.
	-- `lost`: `root` is an object that lies nowhere in the game, whose texts nobody measured.
	M.lay = function(root, screen, lost: boolean?)
		local at = {} -- each GUI object's place
		local unsure = {}
		local more_text = screen.larger or 0
		local more_words = screen.longer or 0

		-- What a layout reads of an Instance's children, gathered once.
		local parts = {}
		local function parts_of(x)
			local p = parts[x]
			if p ~= nil then
				return p
			end
			p = { objects = {}, folders = {} }
			for _, k in x:GetChildren() do
				if k:IsA("GuiObject") then
					table.insert(p.objects, k)
				elseif k.ClassName == "Folder" then
					table.insert(p.folders, k)
				elseif k:IsA("UIBase") then
					local name = k.ClassName
					if name == "UIStroke" and not k.Enabled then
						continue
					end
					-- Of two of a kind the one that came first counts, and any two layouts are of a kind.
					if k:IsA("UILayout") then
						if p.ruled then
							continue
						end
						p.ruled = true
						if name == "UIListLayout" or name == "UIGridLayout" or name == "UIPageLayout" then
							p.layout = k
						else
							table.insert(unsure, `can't lay out a {name}`)
						end
					elseif p[name] == nil then
						p[name] = k
					end
				end
			end
			if p.layout ~= nil then
				-- In the order a layout shows them, and without those hidden, which take no room.
				local by_name = p.layout.SortOrder == Enum.SortOrder.Name
				local shown, place = {}, {}
				for i, k in p.objects do
					if k.Visible then
						table.insert(shown, k)
						place[k] = i
					end
				end
				table.sort(shown, function(a, b)
					local x, y = if by_name then a.Name else a.LayoutOrder, if by_name then b.Name else b.LayoutOrder
					if x == y then
						return place[a] < place[b]
					end
					return x < y
				end)
				p.shown = shown
			end
			parts[x] = p
			return p
		end

		-- The limits of an object's size, unless one of the two lies above the other: then Roblox leaves both out.
		local function bound_of(x)
			local bound = parts_of(x).UISizeConstraint
			local fits = bound ~= nil and bound.MinSize.X <= bound.MaxSize.X and bound.MinSize.Y <= bound.MaxSize.Y
			return if fits then bound else nil
		end

		local function udim(u, whole: number, scale: number): number
			return u.Scale * whole + u.Offset * scale
		end
		local function padding(x, w: number, h: number, scale: number)
			local pad = parts_of(x).UIPadding
			if pad == nil or x.ClassName == "Folder" then
				return 0, 0, 0, 0
			end
			return udim(pad.PaddingLeft, w, scale), udim(pad.PaddingTop, h, scale), udim(pad.PaddingRight, w, scale),
				udim(pad.PaddingBottom, h, scale)
		end

		-- A text's size as drawn, its lines, and the room it takes.
		local function text_in(x, w: number, h: number, scale: number)
			local face = if tostring(x.Font) == "Enum.Font.Unknown" then S.Font.nearest(x.FontFace) else x.Font
			local font = string.gsub(tostring(face), "^Enum%.Font%.", "")
			if lost then
				return { size = x.TextSize, lines = {}, wide = 0, high = 0, font = font, lead = 0, step = 0, boxes = {} }
			end
			local text = x.Text
			if x.ClassName == "TextBox" and text == "" then
				text = x.PlaceholderText
			end
			local runs = runs_of(text, x.RichText)
			local boxes = {}
			for _, run in runs do
				lacking(run.text, boxes)
				for _, sign in boxes do
					run.text = string.gsub(run.text, sign, "□")
				end
			end
			if more_words > 0 then
				for _, run in runs do
					run.text = longer(run.text, more_words)
				end
			end
			local bound = parts_of(x).UITextSizeConstraint
			local least = if bound then bound.MinTextSize else 1
			local most = if bound then bound.MaxTextSize else 100
			local line_high = x.LineHeight
			-- The old font, which a label has that was given none, is Arial half as large again as `TextSize` and a
			-- `UITextSizeConstraint` say. That constraint holds whatever a `UIScale` makes of the size
			-- (0.753, 2026-12-30, `tests/screens/labels.luau`).
			local larger = if font == "Legacy" then 1.5 else 1
			font = if font == "Legacy" then "Arial" else font
			local function high_of(lines, size: number): number
				return size + (#lines - 1) * size * line_high
			end
			-- A wrapped text's lines past its box's end aren't drawn.
			local function cut_off(lines, size: number): (number, number)
				local left_out, high = 0, high_of(lines, size)
				while #lines > 1 and high > h + 0.5 and not x.RichText do
					table.remove(lines)
					left_out += 1
					high = high_of(lines, size)
				end
				return high, left_out
			end
			if x.TextScaled then
				-- A rich text grows past 100, which holds another one.
				local high = math.max(1, math.floor(if x.RichText then math.min(h, if bound then most * larger else math.huge) else math.min(100, most * larger)))
				local low = math.clamp(math.floor(least * larger), 1, high)
				local best, best_lines, best_wide = low, nil, 0
				while low <= high do
					local size = (low + high) // 2
					local lines, wide, cut = broken(runs, font, size, x.RichText, w)
					-- A rich text may be broken inside its words, another one stays as small as its longest word needs.
					if (if x.RichText then wide <= w + 0.01 else not cut) and high_of(lines, size) <= h + 0.01 then
						best, best_lines, best_wide, low = size, lines, wide, size + 1
					else
						high = size - 1
					end
				end
				local left_out = 0
				if best_lines == nil then
					best_lines, best_wide = broken(runs, font, best, x.RichText, w)
					_, left_out = cut_off(best_lines, best)
				end
				return { size = best, lines = best_lines, wide = best_wide, high = high_of(best_lines, best), font = font, lead = 0, step = best * line_high, left_out = left_out, boxes = boxes }
			end
			local size = math.clamp(math.floor((x.TextSize + more_text) * scale + 0.01), least, math.max(least, most))
			size = math.max(1, math.floor(size * larger))
			local lines, wide = broken(runs, font, size, x.RichText, if x.TextWrapped and w < math.huge then w else nil, w)
			local high, left_out = high_of(lines, size), 0
			if x.TextWrapped then
				high, left_out = cut_off(lines, size)
			end
			return { size = size, lines = lines, wide = wide, high = high, font = font, lead = size - size / larger, step = size * line_high, left_out = left_out, boxes = boxes }
		end

		local content_of, size_of

		-- How many cells of a grid find room side by side: Roblox lets a thousandth of a cell stick out. In a list that wraps
		-- nothing may, and it counts in 32 bits: three that are each a third as wide as it don't always find room in one row
		-- (0.753, 2026-12-31, `tests/screens/grown.luau`).
		local function f32(n: number): number
			return vector.create(n, 0, 0).x
		end
		local function fitting(room: number, cell: number, gap: number): number
			return math.floor((room + gap) / (cell + gap) + 0.001)
		end

		-- Whether nothing is in it that it could grow with.
		local function bare(x): boolean
			local p = parts_of(x)
			return #p.objects == 0 and #p.folders == 0 and not (TEXT[x.ClassName] and x.Text ~= "")
		end
		-- Whether it is as large as its parent lets it be, in its own shape, and whether something in it is.
		local function keeps_shape(x): boolean
			local ratio = parts_of(x).UIAspectRatioConstraint
			return ratio ~= nil and ratio.AspectType == Enum.AspectType.ScaleWithParentSize
		end
		local function holds_shape(x): boolean
			for _, k in parts_of(x).objects do
				if k.Visible and keeps_shape(k) then
					return true
				end
			end
			return false
		end
		-- Whether what is in it takes its size or place from it, on the side on which it grows, so that Roblox goes round in
		-- a circle: 1, or 2 when something in it grows by a share of it as well, wraps or fills, or 3 when nothing is in that,
		-- or what is in it is placed or sized by a share of that again.
		local function circles(x, side: string): number
			local p = parts_of(x)
			local layout, round, along = p.layout, 0, false
			if layout ~= nil then
				if layout.ClassName == "UIGridLayout" then
					return if layout.CellSize[side].Scale ~= 0 or layout.CellPadding[side].Scale ~= 0 then 1 else 0
				elseif layout.ClassName == "UIPageLayout" then
					return 0
				end
				along = (layout.FillDirection == Enum.FillDirection.Horizontal) == (side == "X")
				if along and layout.Wraps then
					return 2
				end
				round = if layout.Padding.Scale ~= 0 and (along or layout.Wraps) then 1 else 0
			end
			for _, k in if layout ~= nil then p.shown else p.objects do
				local flex = parts_of(k).UIFlexItem
				if not k.Visible then
					continue
				elseif along and flex ~= nil and flex.FlexMode ~= Enum.UIFlexMode.None then
					return 2
				end
				local share, auto = k.Size[side].Scale ~= 0, k.AutomaticSize
				if auto == Enum.AutomaticSize.XY or auto == Enum.AutomaticSize[side] then
					local own = circles(k, side)
					local again = own == 1 and (parts_of(k).layout == nil or holds_shape(k))
					round = math.max(round, if share and bare(k) or again then 3 elseif share then 2 else own)
				elseif share or keeps_shape(k) or layout == nil and k.Position[side].Scale ~= 0 then
					round = math.max(round, 1)
				end
			end
			for _, f in p.folders do
				round = math.max(round, circles(f, side))
			end
			return round
		end
		-- Where Roblox stops in a circle isn't known when a limit cuts into it, or a padding by shares, or when it lies beyond
		-- the wall it grows to (0.753, 2026-12-30, `tests/screens/grown.luau`: 1 in 8 of these came out otherwise).
		local function ends_well(x, side: string, size: number, most: number, room: number, in_cell: boolean?)
			local round, pad = circles(x, side), parts_of(x).UIPadding
			local first, last = if side == "X" then "PaddingLeft" else "PaddingTop", if side == "X" then "PaddingRight" else "PaddingBottom"
			local shares = pad ~= nil and (pad[first].Scale ~= 0 or pad[last].Scale ~= 0)
			if round > 0 and (
				size >= most and (pad ~= nil or round >= 2)
				or room <= 0
				or pad ~= nil and round == 3
				or shares and x.Size[side].Offset < 0
				or in_cell and (shares or size >= most or pad ~= nil and round >= 2)
			) then
				table.insert(
					unsure,
					"can't say how large something with an `AutomaticSize` becomes that a limit, a padding by shares or the end of the screen cuts off, when what is in it takes its size from it"
				)
			end
		end
		-- What each object that grows by itself lays its own out in: `w` and `h` instead of its size, `in_w` and `in_h` inside
		-- its padding, and `room_w` and `room_h` for what grows in it.
		local grown = {}
		-- What an object's own `UIAspectRatioConstraint` makes of a size in a room of `w` by `h`.
		local function shaped(ratio, wide: number, high: number, w: number, h: number): (number, number)
			local r = ratio.AspectRatio
			if ratio.AspectType == Enum.AspectType.FitWithinMaxSize then
				if wide / r <= high then
					return wide, wide / r
				end
				return high * r, high
			end
			-- `ScaleWithParentSize`: as large as its leading side says, and no larger than the room.
			if ratio.DominantAxis == Enum.DominantAxis.Width then
				high = wide / r
			else
				wide = high * r
			end
			local by = math.min(1, w / wide, h / high)
			return wide * by, high * by
		end
		-- An object's size inside `w` by `h`, and the scale of what is in it. `room` is how wide it may grow by itself.
		--
		-- One that grows (`AutomaticSize`) is measured twice, as Roblox does (0.753, `tests/screens/grown.luau`): first by the
		-- size it would have alone, in which a share of a place counts nothing, then by what that gave. So a share of itself
		-- grows it once more and no further, and what is in it is laid out by the first measure, not by its size.
		-- `flexed_w` is how wide a list made it, in place of its own width. `shape_w` and `shape_h` are how large its parent is
		-- so far, where that grows: no larger is what keeps its shape by its parent's size. In a grid (`in_cell`) `w` and `h`
		-- are its cell, which it fills and can grow past, its padding not counted.
		-- What stands in a list that wraps or shares its room is measured only once, and what is in it too (`once`: along
		-- which way the list goes, X or Y), and its own size counts without the share. Along the list it is then laid out as if
		-- that had been its size from the start (0.753, 2026-12-31, `tests/screens/grown.luau`).
		local once: string? = nil
		-- Whether that isn't known, on one side of it.
		local function flex_ends(x, side: string, flex: string): boolean
			local p, share, pad = parts_of(x), x.Size[side].Scale ~= 0, parts_of(x).UIPadding
			local round, layout = circles(x, side), p.layout
			local padded = pad ~= nil and (pad[if side == "X" then "PaddingLeft" else "PaddingTop"].Scale ~= 0 or pad[if side == "X" then "PaddingRight" else "PaddingBottom"].Scale ~= 0)
			local bound = parts_of(x).UISizeConstraint
			if round > 0 and (padded or parts_of(x).UIScale ~= nil and (side == flex or layout ~= nil and layout.ClassName == "UIGridLayout")) or share and bound ~= nil and bare(x) then
				return true
			elseif side ~= flex then
				return share and (round == 3 or round > 0 and parts_of(x).UIScale ~= nil and holds_shape(x))
			end
			local gap = layout ~= nil and layout.ClassName == "UIListLayout" and layout.Padding.Scale ~= 0
			if round > 0 and (layout ~= nil and (round >= 2 or layout.ClassName == "UIGridLayout") or share and gap) then
				return true
			end
			local function odd(k): boolean
				if keeps_shape(k) or k ~= x and (round > 0 and parts_of(k).UIScale ~= nil or gap and parts_of(k).UIAspectRatioConstraint ~= nil) then
					return true
				end
				for _, of in { parts_of(k).objects, parts_of(k).folders } do
					for _, j in of do
						if odd(j) then
							return true
						end
					end
				end
				return false
			end
			return odd(x)
		end
		size_of = function(x, w: number, h: number, scale: number, room_w: number, room_h: number, flexed_w: number?, shape_w: number?, shape_h: number?, in_cell: boolean?, flex: string?)
			local p = parts_of(x)
			local size, by = x.Size, x.SizeConstraint
			local from_w = if by == Enum.SizeConstraint.RelativeYY then h else w
			local from_h = if by == Enum.SizeConstraint.RelativeXX then w else h
			local own = if p.UIScale then p.UIScale.Scale else 1
			local wide = udim(size.X, from_w, scale) * own
			local high = udim(size.Y, from_h, scale) * own
			local inner = scale * own
			wide = flexed_w or wide
			if in_cell then
				wide, high = w * own, h * own
			end
			local single = once ~= nil
			local once_w, once_h = flex ~= nil or once == "X", flex ~= nil or once == "Y"
			if flex ~= nil and x.AutomaticSize ~= Enum.AutomaticSize.None and bare(x) then
				-- One that nothing is in takes across the list its share of what its own padding leaves of the room.
				local left, top, right, bottom = padding(x, w, h, inner)
				wide = if flex == "Y" and x.AutomaticSize ~= Enum.AutomaticSize.Y and flexed_w == nil then udim(size.X, from_w - left - right, scale) * own else wide
				high = if flex == "X" and x.AutomaticSize ~= Enum.AutomaticSize.X then udim(size.Y, from_h - top - bottom, scale) * own else high
			elseif (once_w or once_h) and x.AutomaticSize ~= Enum.AutomaticSize.None and not bare(x) then
				wide = if once_w and x.AutomaticSize ~= Enum.AutomaticSize.Y and flexed_w == nil then size.X.Offset * inner else wide
				high = if once_h and x.AutomaticSize ~= Enum.AutomaticSize.X then size.Y.Offset * inner else high
			end
			local bound = bound_of(x)
			local low_w, low_h, top_w, top_h = 0, 0, math.huge, math.huge
			if bound ~= nil then
				low_w, low_h = bound.MinSize.X * inner, bound.MinSize.Y * inner
				top_w, top_h = bound.MaxSize.X * inner, bound.MaxSize.Y * inner
				wide = math.max(low_w, math.min(wide, top_w))
				high = math.max(low_h, math.min(high, top_h))
			end
			local auto = x.AutomaticSize
			if auto ~= Enum.AutomaticSize.None then
				local auto_w = auto ~= Enum.AutomaticSize.Y and flexed_w == nil
				local auto_h = auto ~= Enum.AutomaticSize.X
				-- What would make it smaller than its share does nothing.
				local whole = in_cell or flex ~= nil and bare(x)
				if auto_w and size.X.Offset < 0 and not whole then
					size = UDim2.new(size.X.Scale, 0, size.Y.Scale, size.Y.Offset)
					wide = math.max(low_w, math.min(if once_w then 0 else udim(size.X, from_w, scale) * own, top_w))
				end
				if auto_h and size.Y.Offset < 0 and not whole then
					size = UDim2.new(size.X.Scale, size.X.Offset, size.Y.Scale, 0)
					high = math.max(low_h, math.min(if once_h then 0 else udim(size.Y, from_h, scale) * own, top_h))
				end
				-- It has room from its place to the wall it grows to, also in a list, which gives it another place. In a list that
				-- wraps or shares its room it has all of that.
				if not in_cell and flex == nil then
					local pos, anchor = x.Position, x.AnchorPoint
					local px, py = udim(pos.X, room_w, scale), udim(pos.Y, room_h, scale)
					room_w = (1 - anchor.X) * (room_w - px) + anchor.X * px
					room_h = (1 - anchor.Y) * (room_h - py) + anchor.Y * py
				end
				local left, top, right, bottom = padding(x, wide, high, inner)
				local pad_w, pad_h = left + right, top + bottom
				local far_w = (if auto_w then math.min(top_w, room_w * own) else wide) - pad_w
				local far_h = (if auto_h then math.min(top_h, room_h * own) else high) - pad_h
				-- What a share in it is a share of, at first: for sizes and gaps its own size as a share of the room, for a
				-- list's items and a grid's cells the room, for places nothing, or a canvas.
				local by = {
					w = if auto_w then math.min(udim(x.Size.X, far_w, inner), top_w) else far_w,
					h = if auto_h then math.min(udim(x.Size.Y, far_h, inner), top_h) else far_h,
					at_w = if auto_w then 0 else far_w, at_h = if auto_h then 0 else far_h,
					grow_w = if auto_w then 0 else far_w, grow_h = if auto_h then 0 else far_h,
				}
				-- What keeps its shape by its size goes at first by all of it on the side on which it doesn't grow.
				by.shape_w, by.shape_h = if auto_w then by.w else wide, if auto_h then by.h else high
				local scrolls = x.ClassName == "ScrollingFrame"
				if scrolls and auto_w then
					by.at_w = udim(x.CanvasSize.X, w * own, inner)
					far_w = math.max(far_w, by.at_w)
				end
				if scrolls and auto_h then
					by.at_h = udim(x.CanvasSize.Y, h * own, inner)
					far_h = math.max(far_h, by.at_h)
				end
				by.item_w, by.item_h, by.room_w, by.room_h = far_w, far_h, far_w, far_h
				-- Of the padding only what is no share counts for its size.
				local least_l, least_t, least_r, least_b = padding(x, 0, 0, inner)
				-- One that nothing is in doesn't grow by its padding either, unless it scrolls.
				if bare(x) and p.layout == nil and not TEXT[x.ClassName] and not scrolls then
					least_l, least_t, least_r, least_b = 0, 0, 0, 0
				end
				local base_w, base_h = wide, high
				local was_once = once
				once = flex or once
				if auto_w then
					-- A `MinSize` holds for what is inside the padding.
					local need = math.max(low_w, (content_of(x, inner, by)))
					base_w = if in_cell then wide else math.min(top_w, math.max(wide, need + least_l + least_r))
					left, _, right = padding(x, base_w, high, inner)
					-- What a `MaxSize` cuts off is cut from the padding first.
					local inside = if need + least_l + least_r > top_w then math.min(need, top_w) + left + right else base_w
					inside = if scrolls then inside else math.abs(inside - left - right)
					inside = if in_cell then math.max(inside, need) else inside
					by.w, by.at_w, by.item_w, by.grow_w = inside, inside, inside, inside
					by.shape_w, by.shape_h = nil, nil
					wide = if once_w or single then base_w else math.max(base_w, (content_of(x, inner, by)))
				end
				if auto_h then
					local _, need = content_of(x, inner, by)
					need = math.max(low_h, need)
					base_h = if in_cell then high else math.min(top_h, math.max(high, need + least_t + least_b))
					_, top, _, bottom = padding(x, base_w, base_h, inner)
					local inside = if need + least_t + least_b > top_h then math.min(need, top_h) + top + bottom else base_h
					inside = if scrolls then inside else math.abs(inside - top - bottom)
					inside = if in_cell then math.max(inside, need) else inside
					by.h, by.at_h, by.item_h, by.grow_h = inside, inside, inside, inside
					by.shape_w, by.shape_h = nil, nil
					if not (once_h or single) then
						_, need = content_of(x, inner, by)
					end
					high = if once_h or single then base_h else math.max(base_h, need)
				end
				once = was_once
				if auto_w then
					ends_well(x, "X", wide, top_w, room_w * own, in_cell)
				end
				-- How thick the list takes it for leaves its own scale out.
				wide = if flex == "Y" and auto_w then wide / own else wide
				high = if flex == "X" and auto_h then high / own else high
				if flex ~= nil and (auto_w and flex_ends(x, "X", flex) or auto_h and flex_ends(x, "Y", flex)) then
					table.insert(unsure, "can't say how large something with an `AutomaticSize` becomes in a list that wraps or shares its room, when what is in it takes its size from it")
				end
				if auto_h then
					ends_well(x, "Y", high, top_h, room_h * own, in_cell)
				end
				grown[x] = {
					wide = if flexed_w ~= nil and flex == "X" then -1 else wide, high = high, w = base_w, h = base_h,
					room_w = if flex == "X" then nil else far_w, room_h = if flex == "Y" then nil else far_h,
					in_w = if auto_w and flex ~= "X" then by.w else nil, in_h = if auto_h and flex ~= "Y" then by.h else nil,
					needs_w = if auto_w then by.w else nil, needs_h = if auto_h then by.h else nil, flex = flex,
				}
			end
			local ratio = p.UIAspectRatioConstraint
			if ratio ~= nil then
				wide, high = shaped(ratio, wide, high, shape_w or w, shape_h or h)
			end
			return wide, high, inner
		end

		-- A text that grows by itself, and what grows and has nothing in it, takes its share of the room without what the padding
		-- takes off, unless its offset is below 0: what lies in no list, and on a canvas what lies in one (0.753, 2026-12-30,
		-- `tests/screens/texts.luau`, `grown.luau`).
		local function unpadded(k, off_w: number, off_h: number): (number, number)
			if not TEXT[k.ClassName] and not bare(k) then
				return 0, 0
			end
			local auto, size = k.AutomaticSize, k.Size
			return if (auto == Enum.AutomaticSize.X or auto == Enum.AutomaticSize.XY) and size.X.Offset >= 0 then off_w else 0,
				if (auto == Enum.AutomaticSize.Y or auto == Enum.AutomaticSize.XY) and size.Y.Offset >= 0 then off_h else 0
		end

		-- Whether a list lays out as CSS's flexible boxes do.
		local function flexes(x, layout): boolean
			if layout.Wraps or layout.HorizontalFlex ~= Enum.UIFlexAlignment.None or layout.VerticalFlex ~= Enum.UIFlexAlignment.None
				or layout.ItemLineAlignment ~= Enum.ItemLineAlignment.Automatic then
				return true
			end
			for _, k in parts_of(x).objects do
				if parts_of(k).UIFlexItem ~= nil then
					return true
				end
			end
			return false
		end
		-- Where a line leans something, and whether it makes it as thick as itself.
		local function leaning(layout, flex, cross): (any, boolean)
			local lean = layout.ItemLineAlignment
			if flex ~= nil and flex.ItemLineAlignment ~= Enum.ItemLineAlignment.Automatic then
				lean = flex.ItemLineAlignment
			end
			return lean, lean == Enum.ItemLineAlignment.Stretch or lean == Enum.ItemLineAlignment.Automatic and cross == Enum.UIFlexAlignment.Fill
		end
		local flexed

		-- The sizes of what a list shows and where each goes, for a list whose inside is `w` by `h`.
		-- `whole` is how long a line may be, and what the gaps are a share of `by_w` or `by_h`.
		local function listed(
			x, layout, w: number, h: number, scale: number, room_w: number, room_h: number, by_w: number?, by_h: number?,
			off_w: number?, off_h: number?, shape_w: number?, shape_h: number?
		)
			local across = layout.FillDirection == Enum.FillDirection.Horizontal
			local whole = if by_w == nil then (if across then w else h) else if across then room_w else room_h
			local gap = udim(layout.Padding, if once == (if across then "X" else "Y") then whole elseif across then by_w or w else by_h or h, scale)
			local lines = {}
			local line = nil
			-- What grows down is as high as it needs to be at the width that the list gives it (0.753, 2026-12-31, `written.luau`).
			local gives = flexes(x, layout)
				and (by_w == nil or x.ClassName ~= "Folder" and x.AutomaticSize ~= Enum.AutomaticSize.X and x.AutomaticSize ~= Enum.AutomaticSize.XY)
			local function down(k): boolean
				return k.AutomaticSize == Enum.AutomaticSize.Y or k.AutomaticSize == Enum.AutomaticSize.XY
			end
			local wraps = layout.Wraps and once ~= (if across then "X" else "Y")
			local flex = if flexes(x, layout) then if across then "X" else "Y" else nil
			for _, k in parts_of(x).shown do
				local more_w, more_h = unpadded(k, off_w or 0, off_h or 0)
				local kw, kh = size_of(k, w + more_w, h + more_h, scale, room_w, room_h, nil, shape_w or by_w, shape_h or by_h, nil, flex)
				if gives and not across and down(k) and select(2, leaning(layout, parts_of(k).UIFlexItem, layout.HorizontalFlex)) then
					local _, high = size_of(k, w + more_w, h + more_h, scale, room_w, room_h, w, shape_w or by_w, shape_h or by_h, nil, flex)
					kh = high
				end
				-- One that could grow and has nothing in it stays as large as its share of the room was.
				local auto = k.AutomaticSize
				if auto ~= Enum.AutomaticSize.None and (room_w > w or room_h > h) and bare(k) then
					local far_w, far_h = size_of(k, room_w, room_h, scale, room_w, room_h)
					kw = if auto == Enum.AutomaticSize.Y then kw else math.max(kw, far_w)
					kh = if auto == Enum.AutomaticSize.X then kh else math.max(kh, far_h)
				end
				-- One that grew past its `MaxSize` counts in the list as large as that.
				local bound, past_w, past_h = if flex == nil and auto ~= Enum.AutomaticSize.None then bound_of(k) else nil, 0, 0
				if bound ~= nil then
					local inner = scale * (if parts_of(k).UIScale then parts_of(k).UIScale.Scale else 1)
					past_w, past_h = math.max(0, kw - bound.MaxSize.X * inner), math.max(0, kh - bound.MaxSize.Y * inner)
				end
				kw, kh = kw - past_w, kh - past_h
				local long, thick = if across then kw else kh, if across then kh else kw
				local flex = parts_of(k).UIFlexItem
				if line == nil or wraps and #line > 0 and f32(f32(line.sizes + f32(long)) + f32(f32(gap) * #line)) > f32(whole) then
					line = { long = 0, thick = 0, sizes = 0 }
					table.insert(lines, line)
				end
				line.long += long + if #line > 0 then gap else 0
				line.sizes = f32(line.sizes + f32(long))
				line.thick = math.max(line.thick, thick)
				table.insert(line, { x = k, long = long, thick = thick, flex = flex, past_w = past_w, past_h = past_h })
			end
			if gives and across then
				for _, l in lines do
					l.flexed = true
					l.long, l.thick = gap * (#l - 1), 0
					local was = {}
					for i, item in ipairs(l) do
						was[i] = item.long
					end
					flexed(l, if by_w == nil then w else room_w, gap, layout.HorizontalFlex, scale, true)
					for i, item in ipairs(l) do
						if math.abs(item.long - was[i]) > 0.01 and down(item.x) then
							local _, high = size_of(item.x, w, h, scale, room_w, room_h, item.long, shape_w or by_w, shape_h or by_h, nil, flex)
							item.thick = high
						end
						l.long += item.long
						l.thick = math.max(l.thick, item.thick)
					end
				end
			end
			local all_thick, all_long = 0, 0
			for i, l in lines do
				all_thick += l.thick + if i > 1 then gap else 0
				all_long = math.max(all_long, l.long)
			end
			return lines, all_long, all_thick, gap, across
		end

		-- How much room what is in an object needs inside its padding. `by` has the room (`room_w`) and what the shares in it
		-- are shares of: `w` for sizes and gaps, `at_w` for places, `item_w` for a list's items and a grid's cells, `grow_w` for
		-- the size of what grows itself.
		content_of = function(x, scale: number, by): (number, number)
			local p = parts_of(x)
			local need_w, need_h = 0, 0
			if TEXT[x.ClassName] then
				-- A wrapped text grows by the lines that find room, and always by one.
				local said = text_in(x, if x.TextWrapped then by.room_w else math.huge, by.room_h - 0.49, scale)
				need_w, need_h = said.wide, said.high
			end
			local layout = p.layout
			if layout ~= nil and layout.ClassName == "UIListLayout" then
				local _, long, thick, _, across = listed(x, layout, by.item_w, by.item_h, scale, by.room_w, by.room_h, by.w, by.h, nil, nil, by.shape_w, by.shape_h)
				need_w = math.max(need_w, if across then long else thick)
				need_h = math.max(need_h, if across then thick else long)
			elseif layout ~= nil and layout.ClassName == "UIPageLayout" then
				table.insert(unsure, "can't say how large something with an `AutomaticSize` becomes that a `UIPageLayout` turns the pages of")
			elseif layout ~= nil then
				local in_w, in_h = by.item_w, by.item_h
				local cell, pad = layout.CellSize, layout.CellPadding
				local cw, ch = udim(cell.X, in_w, scale), udim(cell.Y, in_h, scale)
				local shape = parts_of(layout).UIAspectRatioConstraint
				if shape ~= nil then
					cw, ch = shaped(shape, cw, ch, cw, ch)
				end
				local gw, gh = udim(pad.X, in_w, scale), udim(pad.Y, in_h, scale)
				local n = #p.shown
				local most = layout.FillDirectionMaxCells
				local row = math.max(1, fitting(in_w, cw, gw))
				if most > 0 then
					row = math.min(row, most)
				end
				local rows = math.ceil(n / row)
				need_w = math.max(need_w, math.min(n, row) * (cw + gw) - gw)
				need_h = math.max(need_h, rows * (ch + gh) - gh)
			else
				for _, k in p.objects do
					if k.Visible then
						local auto = if bare(k) then Enum.AutomaticSize.None else k.AutomaticSize
						local kw, kh = size_of(
							k, if auto == Enum.AutomaticSize.X or auto == Enum.AutomaticSize.XY then by.grow_w else by.w,
							if auto == Enum.AutomaticSize.Y or auto == Enum.AutomaticSize.XY then by.grow_h else by.h,
							scale, by.room_w, by.room_h, nil, by.shape_w, by.shape_h
						)
						local pos, anchor = k.Position, k.AnchorPoint
						need_w = math.max(need_w, udim(pos.X, by.at_w, scale) + kw * (1 - anchor.X))
						need_h = math.max(need_h, udim(pos.Y, by.at_h, scale) + kh * (1 - anchor.Y))
					end
				end
			end
			for _, f in p.folders do
				local more_w, more_h = content_of(f, scale, by)
				need_w, need_h = math.max(need_w, more_w), math.max(need_h, more_h)
			end
			return need_w, need_h
		end

		local put_children
		local folds = {} -- what a layout in a Folder needs
		local held = {} -- where a list is scrolled to that was further than its canvas goes
		-- The room in which what is put next lies. A canvas' shares are shares of it, not of the list itself
		-- (0.753, `tests/standin/canvas.luau`).
		local around_w, around_h = 0, 0

		local function put(x, px: number, py: number, w: number, h: number, scale: number, up)
			local own_scale = parts_of(x).UIScale
			local larger = if own_scale then own_scale.Scale else 1
			local out_w, out_h = around_w * larger, around_h * larger
			-- `clip` is where it can be seen once whatever scrolls has scrolled to it, `cut` where it shows now.
			local clip, cut = up.clip, up.cut
			local here = {
				x = px, y = py, w = w, h = h, scale = scale, clip = clip, cut = cut, up = up.of or up, object = x,
				turned = up.turned or x.Rotation % 360 ~= 0, turn = if up.turn ~= nil then up.turn + x.Rotation else x.Rotation,
				shown = up.shown and x.Visible,
				see = up.see,
				-- Whether something above it scrolls across, and down.
				across = up.across == true, down = up.down == true,
			}
			at[x] = here
			local grew = grown[x]
			if grew ~= nil and (math.abs(grew.wide - w) > 0.01 or math.abs(grew.high - h) > 0.01) then
				-- A list gave it another size. What grows in it has the same room, and shares are of what it needs at least.
				-- Along a list that shared its room they are of what it needs in the room that it was given.
				local left, top, right, bottom = padding(x, w, h, scale)
				if grew.flex ~= nil and math.abs(if grew.flex == "X" then grew.wide - w else grew.high - h) > 0.01 then
					size_of(x, w / larger, h / larger, scale / larger, w / larger, h / larger, nil, nil, nil, true)
					local again = grown[x]
					grew = {
						room_w = grew.room_w, room_h = grew.room_h,
						needs_w = if grew.flex == "X" then again.needs_w else grew.needs_w,
						needs_h = if grew.flex == "Y" then again.needs_h else grew.needs_h,
					}
				end
				grew = {
					wide = w, high = h, w = w, h = h, room_w = grew.room_w, room_h = grew.room_h,
					in_w = if grew.needs_w then math.max(math.abs(w - left - right), grew.needs_w) else nil,
					in_h = if grew.needs_h then math.max(math.abs(h - top - bottom), grew.needs_h) else nil,
				}
			end
			here.grew = grew
			table.insert(up.kids, here)
			here.kids = {}
			if x.ClassName == "CanvasGroup" then
				here.see = up.see * (1 - x.GroupTransparency)
			end
			if x.ClipsDescendants and not here.turned then
				here.clip = { math.max(clip[1], px), math.max(clip[2], py), math.min(clip[3], px + w), math.min(clip[4], py + h) }
				here.cut = { math.max(cut[1], px), math.max(cut[2], py), math.min(cut[3], px + w), math.min(cut[4], py + h) }
			end
			if TEXT[x.ClassName] then
				local left, top, right, bottom = padding(x, w, h, scale)
				local said = text_in(x, w - left - right, h - top - bottom, scale)
				here.said = said
				-- Of nothing but spaces Roblox says no size, unless the label grows (0.753, 2026-12-31).
				if x.AutomaticSize == Enum.AutomaticSize.None and not x.RichText and not x.TextScaled and x.Text ~= "" and not string.find(x.Text, "[^ \t]") then
					said.wide, said.high = 0, 0
				end
				local side, down = x.TextXAlignment, x.TextYAlignment
				local free_w, free_h = w - left - right - said.wide, h - top - bottom - said.high
				said.x = px + left + if side == Enum.TextXAlignment.Left then 0 elseif side == Enum.TextXAlignment.Right then free_w else free_w / 2
				said.y = py + top + if down == Enum.TextYAlignment.Top then 0 elseif down == Enum.TextYAlignment.Bottom then free_h else free_h / 2
				said.side = if side == Enum.TextXAlignment.Left then 0 elseif side == Enum.TextXAlignment.Right then 1 else 0.5
				said.box_w, said.box_h = w - left - right, h - top - bottom
				said.room_w, said.room_h = said.box_w, said.box_h
				said.cut = x.TextTruncate ~= Enum.TextTruncate.None and not x.TextScaled and (said.left_out > 0 or said.wide > said.room_w + 0.01)
				-- For `TextFits` one that grew has room up to the wall it grows to, or to its `MinSize`, though it may be larger.
				if grew ~= nil then
					local bound = parts_of(x).UISizeConstraint
					local by = if bound == nil then Vector2.zero else bound.MinSize * scale
					said.room_w = if grew.in_w ~= nil then math.max(grew.room_w or said.room_w, by.X) else said.room_w
					said.room_h = if grew.in_h ~= nil then math.max(grew.room_h or said.room_h, by.Y) else said.room_h
				end
			end
			if x.ClassName == "ScrollingFrame" then
				local size, auto = x.CanvasSize, x.AutomaticCanvasSize
				local cw, ch = udim(size.X, out_w, scale), udim(size.Y, out_h, scale)
				if auto ~= Enum.AutomaticSize.None then
					local left, top, right, bottom = padding(x, w, h, scale)
					local in_w, in_h = w - left - right, h - top - bottom
					local need_w, need_h = content_of(x, scale, {
						w = in_w, h = in_h, at_w = in_w, at_h = in_h, item_w = in_w, item_h = in_h, room_w = in_w, room_h = in_h,
						grow_w = in_w, grow_h = in_h,
					})
					-- A share in the padding takes room and doesn't count for the canvas, of which it then is a share.
					left, top, right, bottom = padding(x, 0, 0, scale)
					need_w += left + right
					need_h += top + bottom
					if auto ~= Enum.AutomaticSize.Y then
						cw = math.max(cw, need_w)
					end
					if auto ~= Enum.AutomaticSize.X then
						ch = math.max(ch, need_h)
					end
				end
				local see_w, see_h, reach_w, reach_h, down, over, room_w, room_h
				cw, ch, see_w, see_h, reach_w, reach_h, down, over, room_w, room_h = S.scrolled(x, w, h, cw, ch, scale)
				here.canvas, here.window, here.reach = Vector2.new(cw, ch), Vector2.new(see_w, see_h), Vector2.new(reach_w, reach_h)
				local to = x.CanvasPosition
				local sx, sy = math.clamp(to.X, 0, reach_w), math.clamp(to.Y, 0, reach_h)
				if sx ~= to.X or sy ~= to.Y then
					held[x] = Vector2.new(sx, sy)
				end
				if x.ScrollingEnabled then
					local c = here.clip
					here.across, here.down = here.across or over, here.down or down
					here.clip = {
						if over then -math.huge else c[1], if down then -math.huge else c[2],
						if over then math.huge else c[3], if down then math.huge else c[4],
					}
				end
				-- A canvas that grows by itself lays what is in it out as if it were no larger than its window.
				local grows_w = auto == Enum.AutomaticSize.X or auto == Enum.AutomaticSize.XY
				local grows_h = auto == Enum.AutomaticSize.Y or auto == Enum.AutomaticSize.XY
				local in_w, in_h = if over and not grows_w then cw else room_w, if down and not grows_h then ch else room_h
				here.rolls_w, here.rolls_h = over and not grows_w, down and not grows_h
				-- Where the canvas or the list itself grows, its padding takes nothing from what shares are shares of. And one that
				-- grows itself takes shares of itself, not of its canvas.
				if grows_w then
					here.in_w, here.pad_w = room_w, cw
				end
				if grows_h then
					here.in_h, here.pad_h = room_h, ch
				end
				if grows_w or grows_h then
					here.share_w, here.share_h = w, h -- of the sizes on its other axis too, if nothing there puts it in order
				end
				if grew ~= nil and grew.in_w ~= nil then
					in_w, here.in_w = math.max(grew.w, udim(size.X, out_w, scale)), grew.in_w - (w - room_w)
				end
				if grew ~= nil and grew.in_h ~= nil then
					in_h, here.in_h = math.max(grew.h, udim(size.Y, out_h, scale)), grew.in_h - (h - room_h)
				end
				put_children(x, px - sx, py - sy, in_w, in_h, scale, here)
				return here
			end
			if grew ~= nil then
				w, h, here.in_w, here.in_h = grew.w, grew.h, grew.in_w, grew.in_h
			end
			put_children(x, px, py, w, h, scale, here)
			return here
		end

		local SHAPED = "can't say how large something with a shape of its own (`UIAspectRatioConstraint`) becomes in a list that wraps or flexes"
		-- Where the first of `n` begins, if the list says so and not its alignment, and the room between two: `left` is what
		-- they leave free, their gaps not counted.
		local function spread(how, n: number, left: number, gap: number): (number?, number)
			local between = gap
			if how == Enum.UIFlexAlignment.SpaceBetween then
				return 0, math.max(gap, left / math.max(1, n - 1))
			elseif how == Enum.UIFlexAlignment.SpaceAround then
				between = math.max(gap, left / n)
			elseif how == Enum.UIFlexAlignment.SpaceEvenly then
				between = math.max(gap, left / (n + 1))
			else
				return nil, gap
			end
			return (left - between * (n - 1)) / 2, between
		end
		-- A line's items, grown or shrunk into `whole`, each within its limits: what one can't take the others share.
		flexed = function(line, whole: number, gap: number, how, scale: number, across: boolean)
			local n = #line
			local grow, shrink, least, most, open = {}, {}, {}, {}, {}
			local long = 0
			for i, item in ipairs(line) do
				local flex, p = item.flex, parts_of(item.x)
				local mode = if flex then flex.FlexMode else Enum.UIFlexMode.None
				grow[i] = if mode == Enum.UIFlexMode.Fill or mode == Enum.UIFlexMode.Grow then 1 elseif mode == Enum.UIFlexMode.Custom then flex.GrowRatio else 0
				shrink[i] = if mode == Enum.UIFlexMode.Fill or mode == Enum.UIFlexMode.Shrink then 1 elseif mode == Enum.UIFlexMode.Custom then flex.ShrinkRatio else 0
				if how == Enum.UIFlexAlignment.Fill and flex == nil then
					grow[i], shrink[i] = 1, 1
				end
				if p.UIAspectRatioConstraint ~= nil and (grow[i] > 0 or shrink[i] > 0) then
					table.insert(unsure, SHAPED)
				end
				open[i] = true
				local bound = p.UISizeConstraint
				least[i] = if bound == nil then 0 else (if across then bound.MinSize.X else bound.MinSize.Y) * scale
				most[i] = if bound == nil then math.huge else (if across then bound.MaxSize.X else bound.MaxSize.Y) * scale
				long += item.long
			end
			local free = whole - gap * (n - 1) - long
			local by = if free > 0 then grow else shrink
			local base = {}
			for i, item in ipairs(line) do
				base[i] = item.long
				open[i] = open[i] and by[i] > 0
			end
			while free ~= 0 do
				local room, share = whole - gap * (n - 1), 0
				for i, item in ipairs(line) do
					room -= if open[i] then base[i] else item.long
					share += if not open[i] then 0 elseif free > 0 then grow[i] else shrink[i] * base[i]
				end
				if share <= 0 or room * free <= 0 then
					break
				end
				local over = 0
				for i, item in ipairs(line) do
					if open[i] then
						local to = base[i] + room * (if free > 0 then grow[i] else shrink[i] * base[i]) / share
						item.long = math.min(math.max(least[i], to, 0), most[i])
						over += item.long - to
					end
				end
				-- Those that stopped at a limit on the side that weighs more keep it, and the others share again.
				local again = false
				for i, item in ipairs(line) do
					if open[i] and (over > 0 and item.long == least[i] or over < 0 and item.long == most[i]) then
						open[i], again = false, true
					end
				end
				if not again then
					break
				end
			end
		end

		local function side_of(which): number
			local name = tostring(which)
			return if string.find(name, "Center") then 0.5 elseif string.find(name, "Right") or string.find(name, "Bottom") then 1 else 0
		end

		local put_in = put
		local put_own
		-- What lies in a Folder lies in the object around it, on its own: no layout, padding or scale there reaches it, and
		-- a layout in the Folder orders what is in the Folder (0.753, `tests/screens/trees.luau`).
		put_children = function(x, px: number, py: number, w: number, h: number, scale: number, here)
			put_own(x, px, py, w, h, scale, here)
			local folders = parts_of(x).folders
			if #folders > 0 then
				local left, top, right, bottom = padding(x, here.pad_w or w, here.pad_h or h, scale)
				local in_w, in_h = here.in_w or math.abs(w - left - right), here.in_h or math.abs(h - top - bottom)
				for _, f in folders do
					local inside = table.clone(here)
					inside.of, inside.content, inside.in_w, inside.in_h = here.of or here, nil, nil, nil
					inside.pad_w, inside.pad_h = nil, nil
					folds[f] = inside
					put_children(f, px + math.min(left, w - right), py + math.min(top, h - bottom), in_w, in_h, scale, inside)
				end
			end
		end
		put_own = function(x, px: number, py: number, w: number, h: number, scale: number, here)
			local p = parts_of(x)
			local outer_w, outer_h = w, h
			local left, top, right, bottom = padding(x, here.pad_w or w, here.pad_h or h, scale)
			-- Padding that is larger than what it pads turns the inside over.
			px += math.min(left, w - right)
			py += math.min(top, h - bottom)
			w, h = here.in_w or math.abs(w - left - right), here.in_h or math.abs(h - top - bottom)
			local grew = here.grew
			local far_w, far_h = w, h -- how large what grows in it may become
			if grew ~= nil then
				far_w, far_h = grew.room_w or w, grew.room_h or h
			elseif here.canvas ~= nil then
				-- What grows goes to the end of a canvas that doesn't, and in one that does to the end of its window.
				far_w = if here.rolls_w then outer_w elseif here.in_w ~= nil then here.in_w - left - right else far_w
				far_h = if here.rolls_h then outer_h elseif here.in_h ~= nil then here.in_h - top - bottom else far_h
			end
			local layout = p.layout
			local whole_w, whole_h = w, h
			if layout == nil and here.of == nil and here.object:IsA("LayerCollector") then
				whole_w, whole_h = here.w, here.h -- a screen's own padding takes nothing from a canvas
			end
			local function put(k, ...)
				around_w, around_h = whole_w, whole_h
				return put_in(k, ...)
			end
			-- What a layout leaves out has its size, and stands where it stood when it was last shown. In a list that wraps or
			-- flexes its size is that of then too, or nothing.
			local function leave_out(k, flexes: boolean, ...)
				put(k, px, py, ...).lost = if flexes then "size" else "place"
			end
			if layout == nil then
				for _, k in p.objects do
					local share_w, share_h = here.share_w or w, here.share_h or h
					if here.grew == nil and here.share_w == nil and not here.object:IsA("LayerCollector") then
						local more_w, more_h = unpadded(k, if here.rolls_w then 0 else outer_w - w, if here.rolls_h then 0 else outer_h - h)
						share_w, share_h = share_w + more_w, share_h + more_h
					end
					local kw, kh, inner = size_of(k, share_w, share_h, scale, far_w, far_h)
					local pos, anchor = k.Position, k.AnchorPoint
					put(k, px + udim(pos.X, w, scale) - kw * anchor.X, py + udim(pos.Y, h, scale) - kh * anchor.Y, kw, kh, inner, here)
				end
				return
			end
			local side_x, side_y = side_of(layout.HorizontalAlignment), side_of(layout.VerticalAlignment)
			if layout.ClassName == "UIGridLayout" then
				local cell, pad = layout.CellSize, layout.CellPadding
				local cw, ch = udim(cell.X, w, scale), udim(cell.Y, h, scale)
				local gw, gh = udim(pad.X, w, scale), udim(pad.Y, h, scale)
				local shape = parts_of(layout).UIAspectRatioConstraint
				if shape ~= nil then
					cw, ch = shaped(shape, cw, ch, cw, ch)
				end
				local n = #p.shown
				local across = layout.FillDirection == Enum.FillDirection.Horizontal
				local line = math.max(1, if across then fitting(w, cw, gw) else fitting(h, ch, gh))
				if layout.FillDirectionMaxCells > 0 then
					line = math.min(line, layout.FillDirectionMaxCells)
				end
				local long, lines = math.min(n, line), math.ceil(n / line)
				local wide = (if across then long else lines) * (cw + gw) - gw
				local high = (if across then lines else long) * (ch + gh) - gh
				local corner = layout.StartCorner
				local from_right = corner == Enum.StartCorner.TopRight or corner == Enum.StartCorner.BottomRight
				local from_bottom = corner == Enum.StartCorner.BottomLeft or corner == Enum.StartCorner.BottomRight
				here.content = Vector2.new(math.max(wide, 0), math.max(high, 0))
				here.cell, here.cells = Vector2.new(cw / scale, ch / scale), if across then Vector2.new(long, lines) else Vector2.new(lines, long)
				-- What is in a cell is as large as that, times its own scale, within its limits and in its shape. What keeps
				-- its shape by its parent's size goes by the grid's whole room.
				local function celled(k): (number, number, number, boolean)
					local own = parts_of(k).UIScale
					local by = if own then own.Scale else 1
					local kw, kh = cw, ch
					local bound, ratio = parts_of(k).UISizeConstraint, parts_of(k).UIAspectRatioConstraint
					if bound ~= nil and bound_of(k) == nil then
						table.insert(unsure, "can't say how large a `UIGridLayout` makes what has a `MinSize` above its `MaxSize`")
					elseif bound ~= nil then
						local low, top = bound.MinSize, bound.MaxSize
						kw = math.max(low.X * scale, math.min(cw, top.X * scale))
						kh = math.max(low.Y * scale, math.min(ch, top.Y * scale))
						-- One that is hidden has its smallest size on both sides when its cell is too small on one.
						if not k.Visible and (cw < low.X * scale or ch < low.Y * scale) then
							kw, kh = low.X * scale, low.Y * scale
						end
					end
					if ratio ~= nil then
						kw, kh = shaped(ratio, kw, kh, w, h)
					end
					local over_w, over_h = kw - cw, kh - ch
					local over = over_w ~= 0 and over_w > -0.001 or over_h ~= 0 and over_h > -0.001
					if k.AutomaticSize ~= Enum.AutomaticSize.None then
						kw, kh = size_of(k, cw, ch, scale, cw, ch, nil, w * by, h * by, true)
						return kw, kh, by, over
					end
					return kw * by, kh * by, by, over
				end
				for i, k in p.shown do
					local column, row = (i - 1) % line, (i - 1) // line
					if not across then
						column, row = row, column
					end
					local right, down = column * (cw + gw), row * (ch + gh)
					if from_right then
						right = wide - cw - right
					end
					if from_bottom then
						down = high - ch - down
					end
					-- It stands in the middle of its cell, also when it grew past that. One that a limit or its shape makes
					-- larger takes several cells, and moves those behind it.
					local kw, kh, by, over = celled(k)
					if over then
						table.insert(unsure, "can't say how a `UIGridLayout` places what its constraint makes larger than its cell")
					end
					put(
						k,
						px + (w - wide) * side_x + right + (cw - kw) / 2,
						py + (h - high) * side_y + down + (ch - kh) / 2,
						kw, kh, scale * by, here
					)
				end
				for _, k in p.objects do
					if not k.Visible then
						local kw, kh, by = celled(k)
						local bound = bound_of(k)
						local both = bound ~= nil and parts_of(k).UIAspectRatioConstraint ~= nil and (cw < bound.MinSize.X * scale or ch < bound.MinSize.Y * scale)
						leave_out(k, both, kw, kh, scale * by, here)
					end
				end
				return
			elseif layout.ClassName == "UIPageLayout" then
				-- Each page has the whole room, and they stand in a row behind and before the one that shows. While one that
				-- shows is hidden the first stands there (0.753, 2026-12-31, `tests/screens/ordered.luau`).
				local across = layout.FillDirection == Enum.FillDirection.Horizontal
				local step = if across then w + udim(layout.Padding, w, scale) else h + udim(layout.Padding, h, scale)
				local shows = table.find(p.shown, layout.CurrentPage) or 1
				local long = math.max(0, #p.shown * step - udim(layout.Padding, if across then w else h, scale))
				here.content = if across then Vector2.new(long, h) else Vector2.new(w, long)
				if S.slides ~= nil and S.slides(layout) then
					table.insert(unsure, "can't say where the pages of a `UIPageLayout` lie while they slide: wait for its `TweenTime`, or switch `Animated` off")
				end
				for i, k in p.shown do
					local kw, kh, inner = size_of(k, w, h, scale, far_w, far_h)
					local off = (i - shows) * step
					put(k, px + (w - kw) * side_x + (if across then off else 0), py + (h - kh) * side_y + (if across then 0 else off), kw, kh, inner, here)
				end
				for _, k in p.objects do
					if not k.Visible then
						local kw, kh, inner = size_of(k, w, h, scale, far_w, far_h)
						leave_out(k, false, kw, kh, inner, here)
					end
				end
				return
			end
			local lines, all_long, all_thick, gap, across = listed(
				x, layout, w, h, scale, far_w, far_h, nil, nil,
				if here.rolls_w then outer_w - w else 0, if here.rolls_h then outer_h - h else 0
			)
			local whole, wall = if across then w else h, if across then h else w
			local along, aside = if across then side_x else side_y, if across then side_y else side_x
			local how = if across then layout.HorizontalFlex else layout.VerticalFlex
			local cross = if across then layout.VerticalFlex else layout.HorizontalFlex
			local flexes = flexes(x, layout)
			local thick_all, long_all = 0, 0
			local limited = false
			for _, line in lines do
				if flexes and not line.flexed then
					flexed(line, whole, gap, how, scale, across)
				end
				thick_all += line.thick
				for _, item in ipairs(line) do
					local its = parts_of(item.x)
					limited = limited or its.UISizeConstraint ~= nil
					if flexes and its.UISizeConstraint ~= nil and its.UIAspectRatioConstraint ~= nil then
						table.insert(unsure, SHAPED)
					end
					if flexes and its.UISizeConstraint ~= nil and bound_of(item.x) == nil then
						table.insert(unsure, "can't lay out a list that wraps or flexes in which a `MinSize` is above the `MaxSize`")
					end
				end
			end
			local down, between = 0, gap
			if cross == Enum.UIFlexAlignment.Fill and #lines > 0 then
				-- What is free goes to each line alike, and what is too much is taken from each by its size.
				local room = wall - gap * (#lines - 1)
				if room < thick_all and limited then
					table.insert(unsure, "can't say how a list whose lines are too thick for it makes them thinner when something in them has limits of its own")
				end
				for _, line in lines do
					line.thick = if room > thick_all then line.thick + (room - thick_all) / #lines else line.thick * room / thick_all
				end
				thick_all = wall
			else
				local first
				first, between = spread(cross, #lines, wall - thick_all, gap)
				thick_all += gap * math.max(0, #lines - 1)
				down = first or (wall - thick_all) * aside
			end
			for _, line in lines do
				for _, item in ipairs(line) do
					local thick, to = item.thick, aside
					local lean, fills = leaning(layout, item.flex, cross)
					if fills then
						thick, to = line.thick, 0
					elseif lean == Enum.ItemLineAlignment.Start then
						to = 0
					elseif lean == Enum.ItemLineAlignment.Center then
						to = 0.5
					elseif lean == Enum.ItemLineAlignment.End then
						to = 1
					end
					local bound, ratio = parts_of(item.x).UISizeConstraint, parts_of(item.x).UIAspectRatioConstraint
					local low, top = if bound then bound.MinSize * scale else Vector2.zero, if bound then bound.MaxSize * scale else Vector2.new(math.huge, math.huge)
					if fills and ratio ~= nil then
						table.insert(unsure, SHAPED)
					end
					if thick ~= item.thick then
						thick = if across then math.min(math.max(low.Y, thick), top.Y) else math.min(math.max(low.X, thick), top.X)
						to = if thick < line.thick then aside else to
					end
					item.thick, item.to = thick, to
				end
				local long = 0
				for _, item in ipairs(line) do
					long += item.long
				end
				local start, step = spread(how, #line, whole - long, gap)
				long += gap * (#line - 1)
				long_all = math.max(long_all, long)
				-- One across that shares its room and has too little begins at the left, wherever it is told to lean.
				start = start or if across and how == Enum.UIFlexAlignment.Fill and long > whole then 0 else (whole - long) * along
				for _, item in ipairs(line) do
					local k = item.x
					local off = down + (line.thick - item.thick) * item.to
					local own = parts_of(k).UIScale
					local inner = scale * (if own then own.Scale else 1)
					if across then
						put(k, px + start, py + off, item.long + item.past_w, item.thick + item.past_h, inner, here)
					else
						put(k, px + off, py + start, item.thick + item.past_w, item.long + item.past_h, inner, here)
					end
					start += item.long + step
				end
				down += line.thick + between
			end
			here.content = if across then Vector2.new(long_all, thick_all) else Vector2.new(thick_all, long_all)
			for _, k in p.objects do
				if not k.Visible then
					local kw, kh, inner = size_of(k, w, h, scale, far_w, far_h)
					leave_out(k, flexes, kw, kh, inner, here)
				end
			end
		end

		-- One that lies on no screen: its shares are shares of nothing, and it stands at 0, 0.
		if root:IsA("GuiObject") then
			local nowhere = { clip = { 0, 0, 0, 0 }, cut = { 0, 0, 0, 0 }, shown = true, see = 1, kids = {} }
			local w, h, inner = size_of(root, 0, 0, 1, 0, 0)
			put(root, 0, 0, w, h, inner, nowhere)
			return { at = at, top = at[root], unsure = unsure, folds = folds, held = held, zero = Vector2.zero }
		end
		local covers = screen.insets or { 0, 0, 0, 0 }
		local size = screen.size
		local x0, y0, x1, y1 = 0, 0, size.X, size.Y
		if root:IsA("ScreenGui") then
			local kind = root.ScreenInsets
			if root.IgnoreGuiInset and kind == Enum.ScreenInsets.CoreUISafeInsets then
				kind = Enum.ScreenInsets.DeviceSafeInsets
			end
			if kind ~= Enum.ScreenInsets.None then
				x0, y0, x1, y1 = covers[1], covers[2], size.X - covers[3], size.Y - covers[4]
				if kind == Enum.ScreenInsets.CoreUISafeInsets then
					y0 += screen.top or 0
				elseif kind == Enum.ScreenInsets.TopbarSafeInsets then
					x0, y1 = x0 + (screen.buttons or 0), y0 + (screen.top or 0)
				end
			end
		end
		local own = root:FindFirstChildWhichIsA("UIScale")
		local top = {
			x = x0, y = y0, w = x1 - x0, h = y1 - y0, clip = { 0, 0, size.X, size.Y }, cut = { 0, 0, size.X, size.Y }, shown = root.Enabled ~= false, see = 1,
			kids = {}, scale = 1, object = root,
		}
		at[root] = top
		put_children(root, x0, y0, x1 - x0, y1 - y0, if own then own.Scale else 1, top)
		-- Roblox counts `AbsolutePosition` from under its top bar.
		return { at = at, top = top, unsure = unsure, folds = folds, held = held, zero = Vector2.new(covers[1], covers[2] + (screen.top or 0)) }
	end

	-- Every object of the screen in the order Roblox draws them, the last on top.
	function M.drawn(laid)
		local all = {}
		local root = laid.top.object
		local by_sibling = root.ZIndexBehavior == Enum.ZIndexBehavior.Sibling
		local function walk(node)
			local kids = table.clone(node.kids)
			if by_sibling then
				local place = {}
				for i, k in kids do
					place[k] = i
				end
				table.sort(kids, function(a, b)
					local x, y = a.object.ZIndex, b.object.ZIndex
					return if x == y then place[a] < place[b] else x < y
				end)
			end
			for _, k in kids do
				if k.shown then
					table.insert(all, k)
					walk(k)
				end
			end
		end
		if laid.top.shown then
			walk(laid.top)
		end
		if not by_sibling then
			local place = {}
			for i, k in all do
				place[k] = i
			end
			table.sort(all, function(a, b)
				local x, y = a.object.ZIndex, b.object.ZIndex
				return if x == y then place[a] < place[b] else x < y
			end)
		end
		for i, k in all do
			k.order = i
		end
		return all
	end

	return M
end
