--!optimize 2
--!nocheck
-- What `rivet story` says of a screen that screen.luau has laid out: a picture of it, as SVG, and what is wrong with it
-- on the device it is shown on. Every rule here is one a player meets: words they can't read, a button they can't
-- press, a place a gamepad can't get to.

return function(S, heard)
	local M = {}

	-- The devices a story is shown on. `size` is what Roblox gives a script as the viewport's; `insets` what the device
	-- covers, left, top, right and bottom; `finger` how large a button has to be for one: 44, Apple's least. `least` is
	-- the smallest text to read there: 26 on a TV and 18 on a computer by Xbox's guideline 101, 14 on a phone, which
	-- is Android's 12 with the room above and below that Roblox counts.
	M.devices = {
		phone = { name = "phone", w = 800, h = 360, insets = { 32, 0, 32, 16 }, display = "Small", input = "Touch", finger = 44, least = 14 },
		upright = { name = "phone upright", w = 360, h = 800, insets = { 0, 32, 0, 24 }, display = "Small", input = "Touch", finger = 44, least = 14 },
		tablet = { name = "tablet", w = 1024, h = 768, insets = { 0, 0, 0, 0 }, display = "Small", input = "Touch", finger = 44, least = 14 },
		computer = { name = "computer", w = 1920, h = 1080, insets = { 0, 0, 0, 0 }, display = "Medium", input = "KeyboardAndMouse", least = 18 },
		tv = { name = "TV", w = 1920, h = 1080, insets = { 0, 0, 0, 0 }, display = "Large", input = "Gamepad", least = 26 },
	}
	-- Roblox's top bar, and how far its own buttons reach into it from the left. A client says both
	-- (`GuiService.TopbarInset`); these are a computer's on 0.752.
	M.top, M.buttons = 58, 164

	local TEXT = { TextLabel = true, TextButton = true, TextBox = true }

	-- Every object of the screen in the order Roblox draws them, the last on top.
	local function drawn(laid)
		local all = {}
		local root = laid.top.object
		local by_sibling = root.ZIndexBehavior == S.Enum.ZIndexBehavior.Sibling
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

	local function words_of(said): string
		local out = {}
		for _, line in said.lines do
			for _, piece in line.pieces do
				table.insert(out, piece.text)
			end
			table.insert(out, " ")
		end
		return (string.gsub(string.gsub(table.concat(out), "%s+", " "), "^ *(.-) *$", "%1"))
	end

	-- Where a text's ink is, or nil when nothing of it shows.
	local function ink(node)
		local said = node.said
		if said == nil or node.object.TextTransparency >= 0.99 or words_of(said) == "" then
			return nil
		end
		return { said.x, said.y, said.x + said.wide, said.y + said.high }
	end

	local function is_button(x): boolean
		return x:IsA("GuiButton") and x.Active and x.Interactable
	end

	local function holds_button(x): boolean
		for _, inside in x:GetDescendants() do
			if is_button(inside) and inside.Selectable then
				return true
			end
		end
		return false
	end

	local function is_picture(x): boolean
		return (x:IsA("ImageLabel") or x:IsA("ImageButton")) and x.Image ~= "" and x.ImageTransparency < 0.99
	end

	-- What a player would call it.
	local function named(node): string
		local x = node.object
		if node.said ~= nil then
			local words = words_of(node.said)
			if words ~= "" then
				return `"{if #words > 44 then string.sub(words, 1, 40) .. "..." else words}"`
			end
		end
		for _, k in node.kids do
			if k.shown and k.said ~= nil and words_of(k.said) ~= "" then
				return named(k)
			end
		end
		return if x.Name ~= x.ClassName then `{x.Name}, a {x.ClassName},` else `a {x.ClassName}`
	end

	-- How far a box goes past where it can be seen: the farthest side and by how much.
	local function past(box, clip): (string?, number)
		local side, far = nil, 0
		for i, name in { "left", "top", "right", "bottom" } do
			local by = if i <= 2 then clip[i] - box[i] else box[i] - clip[i]
			if by > far then
				side, far = name, by
			end
		end
		return side, far
	end

	local function meets(a, b): (number, number)
		return math.min(a[3], b[3]) - math.max(a[1], b[1]), math.min(a[4], b[4]) - math.max(a[2], b[2])
	end

	-- From one button, the next that a gamepad's stick goes to, each way: the nearest whose middle lies more that way
	-- than aside.
	local function next_to(from, all, dx: number, dy: number)
		local best, best_far = nil, math.huge
		local fx, fy = from.x + from.w / 2, from.y + from.h / 2
		for _, to in all do
			if to ~= from then
				local x, y = to.x + to.w / 2 - fx, to.y + to.h / 2 - fy
				local ahead, aside = x * dx + y * dy, math.abs(x * dy) + math.abs(y * dx)
				-- A row as wide as the screen is ahead of whatever is over it, wherever its middle is.
				local over = if dx == 0 then math.min(from.x + from.w, to.x + to.w) - math.max(from.x, to.x) else math.min(from.y + from.h, to.y + to.h) - math.max(from.y, to.y)
				if ahead > 1 and (over > 0 or aside < ahead * 2) then
					local far = ahead + (if over > 0 then 0 else aside * 2)
					if far < best_far then
						best, best_far = to, far
					end
				end
			end
		end
		return best
	end
	local WAYS = { { 1, 0, "NextSelectionRight" }, { -1, 0, "NextSelectionLeft" }, { 0, 1, "NextSelectionDown" }, { 0, -1, "NextSelectionUp" } }

	-- The buttons a gamepad gets to from the first, and those it doesn't.
	M.reached = function(laid)
		local all, by_object = {}, {}
		for _, node in drawn(laid) do
			local x = node.object
			if (is_button(x) or x:IsA("TextBox")) and node.w > 0 and node.h > 0 and x.Selectable then
				table.insert(all, node)
				by_object[x] = node
			end
		end
		table.sort(all, function(a, b)
			local x, y = a.object.SelectionOrder, b.object.SelectionOrder
			return if x ~= y then x < y elseif math.abs(a.y - b.y) > 1 then a.y < b.y else a.x < b.x
		end)
		local seen, order = {}, {}
		if all[1] ~= nil then
			seen[all[1]] = true
			order = { all[1] }
		end
		local at = 1
		while order[at] ~= nil do
			for _, way in WAYS do
				local said = order[at].object[way[3]]
				local to = if said ~= nil then by_object[said] else next_to(order[at], all, way[1], way[2])
				if to ~= nil and not seen[to] then
					seen[to] = true
					table.insert(order, to)
				end
			end
			at += 1
		end
		local lost = {}
		for _, node in all do
			if not seen[node] then
				table.insert(lost, node)
			end
		end
		return order, lost
	end

	-- What is wrong with a screen as it is laid out: a list of `{ what, node, why, soft }`. `soft` is a word of advice, which
	-- fails no test. `others` are the screens over it: Rivet's touch buttons.
	M.faults = function(laid, device, others)
		local found = {}
		local all = drawn(laid)
		local insets = device.insets
		local safe = { insets[1], insets[2], device.w - insets[3], device.h - insets[4] }
		local function add(node, kind: string, why: string, soft: boolean?)
			table.insert(found, { node = node, kind = kind, why = why, soft = soft == true })
		end

		-- What a game parked outside the screen on purpose: all of a part right under the ScreenGui.
		local parked = {}
		for _, node in laid.top.kids do
			local wide, high = meets({ node.x, node.y, node.x + node.w, node.y + node.h }, { 0, 0, device.w, device.h })
			parked[node] = node.w > 0 and node.h > 0 and (wide <= 0 or high <= 0)
		end
		local function is_parked(node): boolean
			while node.up ~= nil and node.up.up ~= nil do
				node = node.up
			end
			return parked[node] == true
		end

		local pads = {}
		for _, other in others do
			for _, node in drawn(other) do
				if is_button(node.object) then
					table.insert(pads, node)
				end
			end
		end

		local texts = {}
		for _, node in all do
			local x = node.object
			if node.turned or node.see <= 0.01 or is_parked(node) then
				continue
			end
			local box = ink(node)
			local pressed = is_button(x) and node.w > 0 and node.h > 0
			local seen = box or if pressed or is_picture(x) or x:IsA("ScrollingFrame") then { node.x, node.y, node.x + node.w, node.y + node.h } else nil
			if seen == nil then
				continue
			end
			local clip = {
				math.max(node.clip[1], safe[1]), math.max(node.clip[2], safe[2]), math.min(node.clip[3], safe[3]), math.min(node.clip[4], safe[4]),
			}
			-- What scrolls has no end to be past, nor has what it holds: only a box of its own can cut that.
			for i = 1, 4 do
				if if i % 2 == 1 then node.across else node.down then
					clip[i] = node.clip[i]
				end
			end
			local side, far = past(seen, clip)
			local long = if side == "left" or side == "right" then seen[3] - seen[1] else seen[4] - seen[2]
			-- A letter's width is known to about 3 in 100.
			if side ~= nil and far > math.max(2, if box then long * 0.03 else 0) then
				-- What a player reads past an edge is lost, and a picture may be meant to run over it.
				if not is_picture(x) then
					local all_of = far >= long - 1
					local edge = if clip[({ left = 1, top = 2, right = 3, bottom = 4 })[side]] == safe[({ left = 1, top = 2, right = 3, bottom = 4 })[side]] then `the screen's {side} edge` else `the {side} edge of what holds it`
					add(node, "cut", if all_of then `is past {edge}` else `is cut off by {edge}: {math.round(far)} of its {math.round(long)} pixels`)
				end
			end
			if node.said ~= nil and box ~= nil then
				local said = node.said
				for _, sign in said.boxes do
					add(node, "sign", `shows an empty box for {sign}, which Roblox's fonts don't have`)
				end
				if (said.left_out or 0) > 0 then
					add(node, "lines", `has no room for its last {if said.left_out == 1 then "line" else `{said.left_out} lines`}`)
				elseif x.TextTruncate == S.Enum.TextTruncate.None and not x.TextScaled
					and (x.BackgroundTransparency < 0.95 or pressed)
					and (said.wide > said.room_w * 1.03 + 2 or said.high > said.room_h + 2)
				then
					if said.wide > said.room_w * 1.03 + 2 then
						add(node, "wide", `runs out of its box: it is {math.round(said.wide)} wide, and the box {math.round(said.room_w)}`)
					else
						add(node, "wide", `runs out of its box: it is {math.round(said.high)} high, and the box {math.round(said.room_h)}`)
					end
				end
				if said.size < device.least then
					add(node, "small", `is {math.round(said.size)} high, too small to read there`, true)
				end
				table.insert(texts, { node = node, box = box, words = words_of(said) })
			end
			if pressed and device.finger ~= nil and math.min(node.w, node.h) < device.finger - 0.5 then
				add(node, "finger", `is {math.round(node.w)} by {math.round(node.h)}: a finger needs {device.finger}`)
			end
			if (pressed or box) and laid.top.object:IsA("ScreenGui") and seen[1] < insets[1] + M.buttons and seen[2] < insets[2] + M.top - 6 and seen[4] > insets[2] + 6 and seen[3] > insets[1] + 6 then
				add(node, "under", "is under Roblox's own buttons, in the corner")
			end
			for _, pad in pads do
				local wide, high = meets(seen, { pad.x, pad.y, pad.x + pad.w, pad.y + pad.h })
				if (pressed or box) and wide > 4 and high > 4 then
					add(node, "under", `is under the touch button {named(pad)}`)
					break
				end
			end
			-- What only a mouse can do: show something as it is over an object.
			if device.input ~= "KeyboardAndMouse" and (heard(x, "MouseEnter") or heard(x, "MouseMoved")) and not heard(x, "SelectionGained") then
				if device.input == "Gamepad" then
					add(node, "hover", "shows something only while a mouse is over it (`MouseEnter`): a gamepad needs `SelectionGained` too")
				end
			end
		end
		-- An object that hears a click without being a button: no gamepad gets to it, only to the buttons it may hold.
		if device.input == "Gamepad" then
			for _, node in all do
				local x = node.object
				if not x:IsA("GuiButton") and not x:IsA("TextBox") and not x.Selectable and heard(x, "InputBegan") and not holds_button(x) then
					add(node, "pad", "hears a press (`InputBegan`), but a gamepad can't pick it: it isn't a button")
				end
			end
			local _, lost = M.reached(laid)
			for _, node in lost do
				add(node, "pad", "can't be reached with a gamepad from the other buttons")
			end
			for _, node in all do
				if is_button(node.object) and not node.object.Selectable then
					add(node, "pad", "can't be picked with a gamepad: `Selectable` is false")
				end
			end
		end
		-- Words that something solid lies on. A window over a game's other words may be meant: it is a fault where a
		-- computer shows the words and this device doesn't, which `rivet story` sees.
		for _, a in texts do
			-- What has scrolled out of its list isn't there to cover.
			local cut = a.node.cut
			local box = { math.max(a.box[1], cut[1]), math.max(a.box[2], cut[2]), math.min(a.box[3], cut[3]), math.min(a.box[4], cut[4]) }
			local size = (a.box[3] - a.box[1]) * (a.box[4] - a.box[2])
			for k = a.node.order + 1, #all do
				local n = all[k]
				local wide, high = meets(box, n.cut)
				local w, h = meets(box, { n.x, n.y, n.x + n.w, n.y + n.h })
				wide, high = math.min(wide, w), math.min(high, h)
				if n.object.BackgroundTransparency < 0.6 and not n.turned and wide > 2 and high > 2 and wide * high > size * 0.1 then
					add(a.node, "covered", `is covered by {named(n)}`)
					break
				end
			end
		end
		-- Words on words, unless something solid lies between.
		for i, a in texts do
			for j = i + 1, #texts do
				local b = texts[j]
				local wide, high = meets(a.box, b.box)
				if wide > 3 and high > 3 and a.words ~= b.words then
					local over = { math.max(a.box[1], b.box[1]), math.max(a.box[2], b.box[2]), math.min(a.box[3], b.box[3]), math.min(a.box[4], b.box[4]) }
					local low, top = a.node, b.node
					if low.order > top.order then
						low, top = top, low
					end
					local hidden = false
					for k = low.order + 1, top.order do
						local n = all[k]
						local w, h = meets(over, { n.x, n.y, n.x + n.w, n.y + n.h })
						if n.object.BackgroundTransparency < 0.4 and w >= over[3] - over[1] - 1 and h >= over[4] - over[2] - 1 then
							hidden = true
							break
						end
					end
					-- What has scrolled out of its list isn't there.
					local w1, h1 = meets(over, low.cut)
					local w2, h2 = meets(over, top.cut)
					if not hidden and math.min(w1, h1, w2, h2) > 3 then
						add(top, "over", `lies on {named(low)}`)
					end
				end
			end
		end
		return found
	end

	-- The faults as lines: those of one kind among the children of one object said once.
	M.said = function(found)
		local lines, by = {}, {}
		for _, f in found do
			local up = f.node.up
			local key = f.kind .. tostring(f.soft)
			by[key] = by[key] or {}
			local group = by[key][up]
			if group == nil then
				group = { kind = f.kind, text = `{named(f.node)} {f.why}`, more = 0, soft = f.soft }
				by[key][up] = group
				table.insert(lines, group)
			else
				group.more += 1
			end
		end
		return lines
	end

	-----------------------------------------------------------------------
	-- The picture
	-----------------------------------------------------------------------

	local function hex(c): string
		return string.format("#%02x%02x%02x", math.round(math.clamp(c.R, 0, 1) * 255), math.round(math.clamp(c.G, 0, 1) * 255), math.round(math.clamp(c.B, 0, 1) * 255))
	end
	-- Every moment at which one of the two sequences has a key.
	local function key_times(color, clear): { number }
		local times = {}
		for _, sequence in { color, clear } do
			for _, key in sequence.Keypoints do
				if table.find(times, key.Time) == nil then
					table.insert(times, key.Time)
				end
			end
		end
		table.sort(times)
		return times
	end
	-- What a sequence gives at a moment, between the keys on either side.
	local function at_time(sequence, time: number): any
		local before, after = sequence.Keypoints[1], sequence.Keypoints[#sequence.Keypoints]
		for _, key in sequence.Keypoints do
			if key.Time <= time then
				before = key
			elseif key.Time < after.Time then
				after = key
			end
		end
		local part = if after.Time > before.Time then (time - before.Time) / (after.Time - before.Time) else 0
		if type(before.Value) == "number" then
			return before.Value + (after.Value - before.Value) * part
		end
		local a, b = before.Value, after.Value
		return { R = a.R + (b.R - a.R) * part, G = a.G + (b.G - a.G) * part, B = a.B + (b.B - a.B) * part }
	end
	local function safe_text(text: string): string
		return (string.gsub(text, "[&<>\"]", { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ["\""] = "&quot;" }))
	end
	local FAMILY = {
		{ "BuilderSans", "'Builder Sans','Figtree','Inter',sans-serif" }, { "Gotham", "'Montserrat','Inter',sans-serif" },
		{ "SourceSans", "'Source Sans 3','Source Sans Pro',sans-serif" }, { "RobotoMono", "'Roboto Mono',monospace" }, { "Roboto", "'Roboto',sans-serif" },
		{ "Garamond", "'EB Garamond',serif" }, { "Merriweather", "'Merriweather',serif" }, { "Fondamento", "'Fondamento',serif" },
		{ "GrenzeGotisch", "'Grenze Gotisch',serif" }, { "Fantasy", "'Balthazar','EB Garamond',serif" }, { "SpecialElite", "'Special Elite',monospace" },
		{ "Oswald", "'Oswald',sans-serif" }, { "Code", "'Inconsolata',monospace" },
		{ "Sarpanch", "'Sarpanch',sans-serif" }, { "TitilliumWeb", "'Titillium Web',sans-serif" }, { "Jura", "'Jura',sans-serif" },
		{ "Fredoka", "'Fredoka',sans-serif" }, { "Michroma", "'Michroma',sans-serif" },
	}
	local function family(font: string): (string, number)
		local weight = if string.find(font, "Black") or string.find(font, "ExtraBold") then 800 elseif string.find(font, "Semibold") then 600 elseif string.find(font, "Bold") then 700 elseif string.find(font, "Medium") then 500 else 400
		for _, f in FAMILY do
			if string.sub(font, 1, #f[1]) == f[1] then
				return f[2], weight
			end
		end
		return "sans-serif", weight
	end

	-- The screen as SVG, with what is wrong framed in red.
	M.draw = function(laid, device, found, others): string
		local out, defs = {}, {}
		local made = 0
		local function put(text: string)
			table.insert(out, text)
		end
		local function n(x: number): string
			return tostring(math.round(x * 100) / 100)
		end
		local function clip_of(node): string
			local c = node.cut
			if c[1] <= 0 and c[2] <= 0 and c[3] >= device.w and c[4] >= device.h then
				return ""
			end
			made += 1
			table.insert(defs, `<clipPath id="c{made}"><rect x="{n(c[1])}" y="{n(c[2])}" width="{n(math.max(0, c[3] - c[1]))}" height="{n(math.max(0, c[4] - c[2]))}"/></clipPath>`)
			return ` clip-path="url(#c{made})"`
		end
		local all = drawn(laid)
		for _, other in others do
			table.move(drawn(other), 1, #drawn(other), #all + 1, all)
		end
		for _, node in all do
			local x = node.object
			if node.w <= 0 and node.said == nil then
				continue
			end
			local turns = {}
			local up = node
			while up ~= nil and up.up ~= nil do
				local r = up.object.Rotation
				if r ~= 0 then
					table.insert(turns, 1, `rotate({n(r)} {n(up.x + up.w / 2)} {n(up.y + up.h / 2)})`)
				end
				up = up.up
			end
			put(`<g{clip_of(node)}>`)
			put(if #turns > 0 then `<g transform="{table.concat(turns, " ")}">` else "<g>")
			local corner = x:FindFirstChildWhichIsA("UICorner")
			local round = 0
			if corner ~= nil then
				local r = corner.CornerRadius
				round = math.min(r.Scale * math.min(node.w, node.h) + r.Offset * node.scale, math.min(node.w, node.h) / 2)
			end
			local box = `x="{n(node.x)}" y="{n(node.y)}" width="{n(math.max(0, node.w))}" height="{n(math.max(0, node.h))}" rx="{n(round)}"`
			local see = (1 - x.BackgroundTransparency) * node.see
			if see > 0.004 then
				local fill = hex(x.BackgroundColor3)
				local shade = x:FindFirstChildWhichIsA("UIGradient")
				if shade ~= nil and shade.Enabled then
					made += 1
					local angle = math.rad(shade.Rotation)
					local cx, cy = math.cos(angle) / 2, math.sin(angle) / 2
					local base, stops = x.BackgroundColor3, {}
					for _, time in key_times(shade.Color, shade.Transparency) do
						local tint, clear = at_time(shade.Color, time), at_time(shade.Transparency, time)
						local color = { R = tint.R * base.R, G = tint.G * base.G, B = tint.B * base.B }
						table.insert(stops, `<stop offset="{n(time)}" stop-color="{hex(color)}" stop-opacity="{n(1 - clear)}"/>`)
					end
					table.insert(defs, `<linearGradient id="g{made}" x1="{n(0.5 - cx)}" y1="{n(0.5 - cy)}" x2="{n(0.5 + cx)}" y2="{n(0.5 + cy)}">{table.concat(stops)}</linearGradient>`)
					fill = `url(#g{made})`
				end
				put(`<rect {box} fill="{fill}" fill-opacity="{n(see)}"/>`)
				if x.BorderSizePixel > 0 and corner == nil then
					local b = x.BorderSizePixel
					put(`<rect x="{n(node.x - b / 2)}" y="{n(node.y - b / 2)}" width="{n(node.w + b)}" height="{n(node.h + b)}" fill="none" stroke="{hex(x.BorderColor3)}" stroke-width="{n(b)}" stroke-opacity="{n(see)}"/>`)
				end
			end
			local ring = x:FindFirstChildWhichIsA("UIStroke")
			local of_text = ring ~= nil and TEXT[x.ClassName] and ring.ApplyStrokeMode == S.Enum.ApplyStrokeMode.Contextual
			if ring ~= nil and ring.Enabled and not of_text and ring.Transparency < 1 then
				local t = ring.Thickness * node.scale
				put(`<rect x="{n(node.x - t / 2)}" y="{n(node.y - t / 2)}" width="{n(math.max(0, node.w + t))}" height="{n(math.max(0, node.h + t))}" rx="{n(if round > 0 then round + t / 2 else 0)}" fill="none" stroke="{hex(ring.Color)}" stroke-width="{n(t)}" stroke-opacity="{n(1 - ring.Transparency)}"/>`)
			end
			if is_picture(x) then
				put(`<rect {box} fill="{hex(x.ImageColor3)}" fill-opacity="{n(0.35 * (1 - x.ImageTransparency))}"/><path d="M{n(node.x)} {n(node.y)}l{n(node.w)} {n(node.h)}m0 {n(-node.h)}l{n(-node.w)} {n(node.h)}" stroke="#fff" stroke-opacity="0.4"/>`)
			end
			if x.ClassName == "InputActionLabel" then
				put(`<rect {box} fill="none" stroke="#fff" stroke-width="1.5"/>`)
			end
			if node.said ~= nil and x.TextTransparency < 0.99 then
				local said = node.said
				local face, weight = family(said.font)
				local holds = ""
				if of_text and ring.Enabled then
					holds = ` stroke="{hex(ring.Color)}" stroke-width="{n(ring.Thickness * 2 * node.scale)}" stroke-opacity="{n(1 - ring.Transparency)}" paint-order="stroke"`
				elseif x.TextStrokeTransparency < 1 then
					holds = ` stroke="{hex(x.TextStrokeColor3)}" stroke-width="2" stroke-opacity="{n(1 - x.TextStrokeTransparency)}" paint-order="stroke"`
				end
				local color = if x.ClassName == "TextBox" and x.Text == "" then x.PlaceholderColor3 else x.TextColor3
				put(`<g font-family="{face}" font-size="{n(said.size * 0.86)}" font-weight="{weight}" fill="{hex(color)}" fill-opacity="{n((1 - x.TextTransparency) * node.see)}"{holds}>`)
				for i, line in said.lines do
					local at = said.x + (said.wide - line.ink) * said.side
					local base = said.y + (i - 1) * said.step + said.size * 0.77
					for _, piece in line.pieces do
						local look = piece.run
						local own = (if look.color then ` fill="{safe_text(look.color)}"` else "") .. (if look.bold then ` font-weight="700"` else "") .. (if look.italic then ` font-style="italic"` else "")
						local text = string.gsub(piece.text, "%s+$", "")
						if text ~= "" then
							local rest = #piece.text - #text
							local wide = piece.wide * (if rest > 0 then #text / #piece.text else 1)
							put(`<text x="{n(at)}" y="{n(base)}" xml:space="preserve" textLength="{n(wide)}" lengthAdjust="spacingAndGlyphs"{own}>{safe_text(text)}</text>`)
						end
						at += piece.wide
					end
				end
				put("</g>")
			end
			if node.canvas ~= nil and node.canvas.Y > node.h + 1 then
				local share = node.h / node.canvas.Y
				put(`<rect x="{n(node.x + node.w - x.ScrollBarThickness)}" y="{n(node.y + (x.CanvasPosition.Y / node.canvas.Y) * node.h)}" width="{n(x.ScrollBarThickness)}" height="{n(node.h * share)}" fill="{hex(x.ScrollBarImageColor3)}" fill-opacity="{n(1 - x.ScrollBarImageTransparency)}"/>`)
			end
			put("</g></g>")
		end
		-- What the device and Roblox put over it.
		local i = device.insets
		for _, r in { { 0, 0, i[1], device.h }, { device.w - i[3], 0, i[3], device.h }, { 0, 0, device.w, i[2] }, { 0, device.h - i[4], device.w, i[4] } } do
			if r[3] > 0 and r[4] > 0 then
				put(`<rect x="{r[1]}" y="{r[2]}" width="{r[3]}" height="{r[4]}" fill="#000" fill-opacity="0.28"/>`)
			end
		end
		for k = 0, 1 do
			put(`<circle cx="{i[1] + 34 + k * 52}" cy="{i[2] + 30}" r="21" fill="#121215" fill-opacity="0.6"/><circle cx="{i[1] + 34 + k * 52}" cy="{i[2] + 30}" r="8" fill="none" stroke="#fff" stroke-width="2"/>`)
		end
		for _, f in found do
			local node = f.node
			local b = if f.kind ~= "finger" then ink(node) else nil
			b = b or { node.x, node.y, node.x + node.w, node.y + node.h }
			put(`<rect x="{n(math.max(1, b[1] - 2))}" y="{n(math.max(1, b[2] - 2))}" width="{n(math.max(4, math.min(device.w - 1, b[3] + 2) - math.max(1, b[1] - 2)))}" height="{n(math.max(4, math.min(device.h - 1, b[4] + 2) - math.max(1, b[2] - 2)))}" fill="none" stroke="{if f.soft then "#ffc400" else "#ff2020"}" stroke-width="{if f.soft then 1 else 2}"/>`)
		end
		return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {device.w} {device.h}" width="{device.w}" height="{device.h}"><defs><linearGradient id="world" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7c8a92"/><stop offset="0.45" stop-color="#8d9484"/><stop offset="1" stop-color="#4c5344"/></linearGradient>{table.concat(defs)}</defs><rect width="{device.w}" height="{device.h}" fill="url(#world)"/>{table.concat(out)}</svg>`
	end

	return M
end
