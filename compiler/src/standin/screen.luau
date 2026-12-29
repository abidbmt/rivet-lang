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

	local fonts: { [string]: { number } } = {}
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

	local function font_of(name: string): { number }
		local font = fonts[name]
		if font == nil then
			font = {}
			for wide in string.gmatch(letters.fonts[name] or letters.fonts.BuilderSans, "%d+") do
				table.insert(font, tonumber(wide))
			end
			fonts[name] = font
		end
		return font
	end

	-- Roblox gives each letter whole pixels, rounded up.
	local function letter_wide(font: { number }, code: number, size: number): number
		local share = if code >= 32 and code <= 126 then font[code - 31] else (others[code] or if lacks(code) then 4750 elseif code > 0x2E80 then 10000 else 5600)
		return math.ceil(share * size / 10000 - 0.03)
	end

	local function wide_of(text: string, font: { number }, size: number): number
		local wide = 0
		for _, code in utf8.codes(text) do
			wide += letter_wide(font, code, size)
		end
		return wide
	end
	M.wide_of = function(text: string, font: string, size: number): number
		return wide_of(text, font_of(font), size)
	end

	-- A rich text as runs of one look. Roblox shows the tags of a text it can't read as they are.
	local ENTITIES = { lt = "<", gt = ">", amp = "&", quot = "\"", apos = "'" }
	local function runs_of(text: string, rich: boolean)
		if not rich or not string.find(text, "[<&]") or S.plain(text) == nil then
			return { { text = text } }
		end
		local runs = {}
		local looks = { {} }
		local at = 1
		while at <= #text do
			local open = string.find(text, "<", at, true)
			local plain = string.sub(text, at, (open or #text + 1) - 1)
			if plain ~= "" then
				plain = string.gsub(plain, "&#?(%w+);", function(name)
					return ENTITIES[name] or (tonumber(name) and utf8.char(tonumber(name) :: number)) or nil
				end)
				local look = looks[#looks]
				table.insert(runs, { text = plain, color = look.color, bold = look.bold, italic = look.italic })
			end
			if open == nil then
				break
			end
			local close = string.find(text, ">", open, true) or #text
			local tag = string.sub(text, open + 1, close - 1)
			if string.match(tag, "^br") then
				table.insert(runs, { text = "\n" })
			elseif string.sub(tag, 1, 1) == "/" then
				if #looks > 1 then
					table.remove(looks)
				end
			else
				local look = table.clone(looks[#looks])
				look.color = string.match(tag, "^font.-color=[\"']([^\"']+)") or look.color
				look.bold = look.bold or tag == "b"
				look.italic = look.italic or tag == "i"
				table.insert(looks, look)
			end
			at = close + 1
		end
		return runs
	end

	-- The text of runs broken into lines no wider than `room`: at spaces, and inside a word only when it alone is wider.
	-- Each line is a list of pieces with their looks.
	local function broken(runs, font_name: string, size: number, room: number?)
		local plain_font = font_of(font_name)
		local bold_font = font_of(if letters.fonts[font_name .. "Bold"] then font_name .. "Bold" else font_name)
		local lines = {}
		local line = { wide = 0, pieces = {} }
		local widest = 0
		local cut = false
		local gap = 0 -- the spaces at the end of the line so far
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
		local function finish()
			line.ink = line.wide - gap
			widest = math.max(widest, line.ink)
			table.insert(lines, line)
			line = { wide = 0, pieces = {} }
			gap = 0
		end
		for _, run in runs do
			local font = if run.bold then bold_font else plain_font
			for part, space in string.gmatch(run.text .. "\0", "([^%s%z]*)([%s%z]?)") do
				if part ~= "" then
					local wide = wide_of(part, font, size)
					if room ~= nil and line.wide > 0 and line.wide + wide > room + 0.5 then
						finish()
					end
					if room ~= nil and wide > room + 0.5 then
						cut = true
						for _, code in utf8.codes(part) do
							local one = letter_wide(font, code, size)
							if line.wide > 0 and line.wide + one > room + 0.5 then
								finish()
							end
							put(run, utf8.char(code), one)
						end
					else
						put(run, part, wide)
					end
					gap = 0
				end
				if space == "\n" then
					finish()
				elseif space ~= "" and space ~= "\0" then
					local wide = letter_wide(font, 32, size)
					put(run, " ", wide)
					gap += wide
				end
			end
		end
		finish()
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
	M.lay = function(root, screen)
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
			p = { objects = {} }
			for _, k in x:GetChildren() do
				if k:IsA("GuiObject") then
					table.insert(p.objects, k)
				elseif k:IsA("UIBase") then
					local name = k.ClassName
					if name == "UIStroke" and not k.Enabled then
						continue
					end
					if k:IsA("UILayout") then
						if name ~= "UIListLayout" and name ~= "UIGridLayout" then
							table.insert(unsure, `can't lay out a {name}`)
						end
						p.layout = k
					else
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

		local function udim(u, whole: number, scale: number): number
			return u.Scale * whole + u.Offset * scale
		end
		local function padding(x, w: number, h: number, scale: number)
			local pad = parts_of(x).UIPadding
			if pad == nil then
				return 0, 0, 0, 0
			end
			return udim(pad.PaddingLeft, w, scale), udim(pad.PaddingTop, h, scale), udim(pad.PaddingRight, w, scale),
				udim(pad.PaddingBottom, h, scale)
		end

		-- A text's size as drawn, its lines, and the room it takes.
		local function text_in(x, w: number, h: number, scale: number, free: boolean?)
			local face = if tostring(x.Font) == "Enum.Font.Unknown" then S.Font.nearest(x.FontFace) else x.Font
			local font = string.gsub(tostring(face), "^Enum%.Font%.", "")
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
			local function high_of(lines, size: number): number
				return size + (#lines - 1) * size * line_high
			end
			if x.TextScaled then
				local low, high = 1, math.max(1, math.floor(math.min(100, most * scale)))
				local best, best_lines, best_wide = 1, nil, 0
				while low <= high do
					local size = (low + high) // 2
					local lines, wide, cut = broken(runs, font, size, w)
					if not cut and wide <= w + 0.5 and high_of(lines, size) <= h + 0.5 then
						best, best_lines, best_wide, low = size, lines, wide, size + 1
					else
						high = size - 1
					end
				end
				if best_lines == nil then
					best_lines, best_wide = broken(runs, font, best, w)
				end
				return { size = best, lines = best_lines, wide = best_wide, high = high_of(best_lines, best), font = font, step = best * line_high, boxes = boxes }
			end
			local size = math.max(1, math.floor(math.clamp(x.TextSize + more_text, least, math.max(least, most)) * scale + 0.01))
			local lines, wide = broken(runs, font, size, if x.TextWrapped and w < math.huge then w else nil)
			local high = high_of(lines, size)
			-- A wrapped text's lines past its box's end aren't drawn.
			local left_out = 0
			if x.TextWrapped and not free then
				while #lines > 1 and high > h + 0.5 do
					table.remove(lines)
					left_out += 1
					high = high_of(lines, size)
				end
			end
			return { size = size, lines = lines, wide = wide, high = high, font = font, step = size * line_high, left_out = left_out, boxes = boxes }
		end

		local content_of, size_of

		-- An object's size inside `w` by `h`, and the scale of what is in it. `room` is how wide it may grow by itself.
		size_of = function(x, w: number, h: number, scale: number, room_w: number, room_h: number)
			local p = parts_of(x)
			local size, by = x.Size, x.SizeConstraint
			local from_w = if by == Enum.SizeConstraint.RelativeYY then h else w
			local from_h = if by == Enum.SizeConstraint.RelativeXX then w else h
			local own = if p.UIScale then p.UIScale.Scale else 1
			local wide = udim(size.X, from_w, scale) * own
			local high = udim(size.Y, from_h, scale) * own
			local inner = scale * own
			local bound = p.UISizeConstraint
			local low_w, low_h, top_w, top_h = 0, 0, math.huge, math.huge
			if bound ~= nil then
				low_w, low_h = bound.MinSize.X * inner, bound.MinSize.Y * inner
				top_w, top_h = bound.MaxSize.X * inner, bound.MaxSize.Y * inner
				wide = math.max(low_w, math.min(wide, top_w))
				high = math.max(low_h, math.min(high, top_h))
			end
			local auto = x.AutomaticSize
			if auto ~= Enum.AutomaticSize.None then
				local auto_w = auto ~= Enum.AutomaticSize.Y
				local auto_h = auto ~= Enum.AutomaticSize.X
				local most_w = if auto_w then math.min(top_w, math.max(room_w, wide)) else wide
				local most_h = if auto_h then math.min(top_h, math.max(room_h, high)) else high
				local need_w = content_of(x, wide, high, inner, most_w, most_h)
				if auto_w then
					wide = math.max(wide, need_w)
				end
				if auto_h then
					local _, need_h = content_of(x, wide, high, inner, most_w, most_h)
					high = math.max(high, need_h)
				end
			end
			local ratio = p.UIAspectRatioConstraint
			if ratio ~= nil then
				local r = ratio.AspectRatio
				if ratio.AspectType == Enum.AspectType.FitWithinMaxSize then
					if wide / r <= high then
						high = wide / r
					else
						wide = high * r
					end
				elseif ratio.DominantAxis == Enum.DominantAxis.Width then
					high = wide / r
				else
					wide = high * r
				end
			end
			return wide, high, inner
		end

		-- The sizes of what a list shows and where each goes, for a list whose inside is `w` by `h`.
		local function listed(x, layout, w: number, h: number, scale: number, room_w: number, room_h: number, one_line: boolean?)
			local across = layout.FillDirection == Enum.FillDirection.Horizontal
			local whole = if across then w else h
			local gap = udim(layout.Padding, whole, scale)
			local lines = {}
			local line = nil
			for _, k in parts_of(x).shown do
				local kw, kh = size_of(k, w, h, scale, room_w, room_h)
				local long, thick = if across then kw else kh, if across then kh else kw
				local flex = parts_of(k).UIFlexItem
				if line == nil or (layout.Wraps and not one_line and #line > 0 and line.long + gap + long > whole + 0.5) then
					line = { long = 0, thick = 0 }
					table.insert(lines, line)
				end
				line.long += long + if #line > 0 then gap else 0
				line.thick = math.max(line.thick, thick)
				table.insert(line, { x = k, long = long, thick = thick, flex = flex })
			end
			local all_thick, all_long = 0, 0
			for i, l in lines do
				all_thick += l.thick + if i > 1 then gap else 0
				all_long = math.max(all_long, l.long)
			end
			return lines, all_long, all_thick, gap, across
		end

		-- How much room what is in an object needs, its padding with it.
		content_of = function(x, w: number, h: number, scale: number, room_w: number, room_h: number): (number, number)
			local p = parts_of(x)
			local left, top, right, bottom = padding(x, w, h, scale)
			local need_w, need_h = 0, 0
			if TEXT[x.ClassName] then
				local said = text_in(x, if x.TextWrapped then math.max(room_w, w) - left - right else math.huge, math.huge, scale, true)
				need_w, need_h = said.wide, said.high
			end
			local layout = p.layout
			if layout ~= nil and layout.ClassName == "UIListLayout" then
				local in_w, in_h = math.max(room_w, w) - left - right, math.max(room_h, h) - top - bottom
				local _, long, thick, _, across = listed(
					x, layout, in_w, in_h, scale, in_w, in_h,
					x.AutomaticSize == Enum.AutomaticSize.XY or x.AutomaticSize == Enum.AutomaticSize.X
				)
				need_w = math.max(need_w, if across then long else thick)
				need_h = math.max(need_h, if across then thick else long)
			elseif layout ~= nil then
				local in_w = math.max(w, room_w) - left - right
				local cell, pad = layout.CellSize, layout.CellPadding
				local cw, ch = udim(cell.X, in_w, scale), udim(cell.Y, h - top - bottom, scale)
				local gw, gh = udim(pad.X, in_w, scale), udim(pad.Y, h - top - bottom, scale)
				local n = #p.shown
				local most = layout.FillDirectionMaxCells
				local row = math.max(1, math.floor((in_w + gw + 0.5) / (cw + gw)))
				if most > 0 then
					row = math.min(row, most)
				end
				local rows = math.ceil(n / row)
				need_w = math.max(need_w, math.min(n, row) * (cw + gw) - gw)
				need_h = math.max(need_h, rows * (ch + gh) - gh)
			else
				for _, k in p.objects do
					if k.Visible then
						local kw, kh = size_of(k, w - left - right, h - top - bottom, scale, room_w - left - right, room_h - top - bottom)
						local pos, anchor = k.Position, k.AnchorPoint
						need_w = math.max(need_w, udim(pos.X, w - left - right, scale) + kw * (1 - anchor.X))
						need_h = math.max(need_h, udim(pos.Y, h - top - bottom, scale) + kh * (1 - anchor.Y))
					end
				end
			end
			return need_w + left + right, need_h + top + bottom
		end

		local put_children

		local function put(x, px: number, py: number, w: number, h: number, scale: number, up)
			-- `clip` is where it can be seen once whatever scrolls has scrolled to it, `cut` where it shows now.
			local clip, cut = up.clip, up.cut
			local here = {
				x = px, y = py, w = w, h = h, scale = scale, clip = clip, cut = cut, up = up, object = x,
				turned = up.turned or x.Rotation % 360 ~= 0,
				shown = up.shown and x.Visible,
				see = up.see,
				-- Whether something above it scrolls across, and down.
				across = up.across == true, down = up.down == true,
			}
			at[x] = here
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
				local side, down = x.TextXAlignment, x.TextYAlignment
				local free_w, free_h = w - left - right - said.wide, h - top - bottom - said.high
				said.x = px + left + if side == Enum.TextXAlignment.Left then 0 elseif side == Enum.TextXAlignment.Right then free_w else free_w / 2
				said.y = py + top + if down == Enum.TextYAlignment.Top then 0 elseif down == Enum.TextYAlignment.Bottom then free_h else free_h / 2
				said.side = if side == Enum.TextXAlignment.Left then 0 elseif side == Enum.TextXAlignment.Right then 1 else 0.5
				said.room_w, said.room_h = w - left - right, h - top - bottom
			end
			if x.ClassName == "ScrollingFrame" then
				local size, auto = x.CanvasSize, x.AutomaticCanvasSize
				local cw, ch = udim(size.X, w, scale), udim(size.Y, h, scale)
				if auto ~= Enum.AutomaticSize.None then
					local need_w, need_h = content_of(x, w, h, scale, w, h)
					if auto ~= Enum.AutomaticSize.Y then
						cw = math.max(cw, need_w)
					end
					if auto ~= Enum.AutomaticSize.X then
						ch = math.max(ch, need_h)
					end
				end
				local bar = x.ScrollBarThickness * scale
				local down, over = ch > h + 0.01, cw > w + 0.01
				local see_w, see_h = if down then w - bar else w, if over then h - bar else h
				local room_w = if x.VerticalScrollBarInset == Enum.ScrollBarInset.Always or (x.VerticalScrollBarInset == Enum.ScrollBarInset.ScrollBar and down) then w - bar else w
				local room_h = if x.HorizontalScrollBarInset == Enum.ScrollBarInset.Always or (x.HorizontalScrollBarInset == Enum.ScrollBarInset.ScrollBar and over) then h - bar else h
				cw, ch = math.max(cw, room_w), math.max(ch, room_h)
				here.canvas, here.window = Vector2.new(cw, ch), Vector2.new(see_w, see_h)
				local to = x.CanvasPosition
				local sx = math.clamp(to.X, 0, math.max(0, cw - see_w))
				local sy = math.clamp(to.Y, 0, math.max(0, ch - see_h))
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
				put_children(x, px - sx, py - sy, if over and not grows_w then cw else room_w, if down and not grows_h then ch else room_h, scale, here)
				return
			end
			put_children(x, px, py, w, h, scale, here)
		end

		-- A line's items, grown or shrunk into `whole`.
		local function flexed(line, whole: number, gap: number, how, scale: number, across: boolean): (number?, number)
			local free = whole - line.long
			local grow, shrink = 0, 0
			for _, item in line do
				if type(item) ~= "table" then
					continue
				end
				local mode = if item.flex then item.flex.FlexMode else Enum.UIFlexMode.None
				item.grow = if mode == Enum.UIFlexMode.Fill or mode == Enum.UIFlexMode.Grow then 1 elseif mode == Enum.UIFlexMode.Custom then item.flex.GrowRatio else 0
				item.shrink = if mode == Enum.UIFlexMode.Fill or mode == Enum.UIFlexMode.Shrink then 1 elseif mode == Enum.UIFlexMode.Custom then item.flex.ShrinkRatio else 0
				if how == Enum.UIFlexAlignment.Fill and item.flex == nil then
					item.grow, item.shrink = 1, 1
				end
				grow += item.grow
				shrink += item.shrink * item.long
			end
			if free > 0 and grow > 0 then
				for _, item in line do
					if type(item) == "table" then
						item.long += free * item.grow / grow
					end
				end
				line.long = whole
			elseif free < 0 and shrink > 0 then
				local by = math.min(1, -free / shrink)
				for _, item in line do
					if type(item) == "table" then
						item.long -= by * item.shrink * item.long
					end
				end
				line.long += by * shrink
				line.long = math.min(line.long, whole)
			end
			-- A size constraint holds there too.
			line.long = gap * (#line - 1)
			for _, item in line do
				if type(item) == "table" then
					local bound = parts_of(item.x).UISizeConstraint
					if bound ~= nil then
						local low = if across then bound.MinSize.X else bound.MinSize.Y
						local top = if across then bound.MaxSize.X else bound.MaxSize.Y
						item.long = math.max(low * scale, math.min(item.long, top * scale))
					end
					line.long += item.long
				end
			end
			free = whole - line.long
			local n = #line
			if free < 0 and (how == Enum.UIFlexAlignment.SpaceAround or how == Enum.UIFlexAlignment.SpaceEvenly) then
				return free / 2, gap
			end
			if free > 0 then
				if how == Enum.UIFlexAlignment.SpaceBetween then
					return 0, gap + free / math.max(1, n - 1)
				elseif how == Enum.UIFlexAlignment.SpaceAround then
					return free / n / 2, gap + free / n
				elseif how == Enum.UIFlexAlignment.SpaceEvenly then
					return free / (n + 1), gap + free / (n + 1)
				end
			end
			return nil, gap
		end

		local function side_of(which): number
			local name = tostring(which)
			return if string.find(name, "Center") then 0.5 elseif string.find(name, "Right") or string.find(name, "Bottom") then 1 else 0
		end

		put_children = function(x, px: number, py: number, w: number, h: number, scale: number, here)
			local p = parts_of(x)
			local left, top, right, bottom = padding(x, w, h, scale)
			px += left
			py += top
			w -= left + right
			h -= top + bottom
			local layout = p.layout
			if layout == nil then
				for _, k in p.objects do
					local kw, kh, inner = size_of(k, w, h, scale, w, h)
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
				local n = #p.shown
				local across = layout.FillDirection == Enum.FillDirection.Horizontal
				local line = math.max(1, if across then math.floor((w + gw + 0.5) / (cw + gw)) else math.floor((h + gh + 0.5) / (ch + gh)))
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
				for i, k in p.shown do
					-- An object with a scale of its own grows from the middle of its cell.
					local own = parts_of(k).UIScale
					local by = if own then own.Scale else 1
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
					put(
						k,
						px + (w - wide) * side_x + right + cw * (1 - by) / 2,
						py + (h - high) * side_y + down + ch * (1 - by) / 2,
						cw * by, ch * by, scale * by, here
					)
				end
				return
			end
			local lines, all_long, all_thick, gap, across = listed(x, layout, w, h, scale, w, h)
			local whole, wall = if across then w else h, if across then h else w
			local along, aside = if across then side_x else side_y, if across then side_y else side_x
			here.content = if across then Vector2.new(all_long, all_thick) else Vector2.new(all_thick, all_long)
			local how = if across then layout.HorizontalFlex else layout.VerticalFlex
			local cross = if across then layout.VerticalFlex else layout.HorizontalFlex
			local down, between = (wall - all_thick) * aside, 0
			if cross == Enum.UIFlexAlignment.Fill and #lines > 0 then
				local more = math.max(0, wall - all_thick) / #lines
				for _, line in lines do
					line.thick += more
				end
				down = 0
			elseif cross == Enum.UIFlexAlignment.SpaceBetween then
				down = 0
				between = math.max(0, wall - all_thick) / math.max(1, #lines - 1)
			elseif cross == Enum.UIFlexAlignment.SpaceAround then
				down = (wall - all_thick) / #lines / 2
				between = math.max(0, down * 2)
			elseif cross == Enum.UIFlexAlignment.SpaceEvenly then
				down = (wall - all_thick) / (#lines + 1)
				between = math.max(0, down)
			end
			for _, line in lines do
				local start, step = flexed(line, whole, gap, how, scale, across)
				if start == nil then
					start = (whole - line.long) * along
				end
				for _, item in line do
					if type(item) ~= "table" then
						continue
					end
					local k = item.x
					local lean = layout.ItemLineAlignment
					if item.flex ~= nil and item.flex.ItemLineAlignment ~= Enum.ItemLineAlignment.Automatic then
						lean = item.flex.ItemLineAlignment
					end
					local thick = item.thick
					local to = aside
					if lean == Enum.ItemLineAlignment.Stretch then
						thick, to = line.thick, 0
					elseif lean == Enum.ItemLineAlignment.Start then
						to = 0
					elseif lean == Enum.ItemLineAlignment.Center then
						to = 0.5
					elseif lean == Enum.ItemLineAlignment.End then
						to = 1
					elseif cross == Enum.UIFlexAlignment.Fill then
						thick, to = line.thick, 0
					end
					local bound = parts_of(k).UISizeConstraint
					if bound ~= nil and thick ~= item.thick then
						local low = if across then bound.MinSize.Y else bound.MinSize.X
						local top = if across then bound.MaxSize.Y else bound.MaxSize.X
						thick = math.max(low * scale, math.min(thick, top * scale))
					end
					local off = down + (line.thick - thick) * to
					local own = parts_of(k).UIScale
					local inner = scale * (if own then own.Scale else 1)
					if across then
						put(k, px + start, py + off, item.long, thick, inner, here)
					else
						put(k, px + off, py + start, thick, item.long, inner, here)
					end
					start += item.long + step
				end
				down += line.thick + gap + between
			end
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
		return { at = at, top = top, unsure = unsure, zero = Vector2.new(covers[1], covers[2] + (screen.top or 0)) }
	end

	return M
end
