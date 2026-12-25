--!nocheck
-- What the first player's side holds, written down ten times a second while a game's test runs on Rivet's stand-in
-- server: where everything is, what the screen shows and what is heard. `watch.py` puts it beside the stand-in, and
-- draws from what it prints. A line begins with a sign no game prints, then one letter for what it is.

local EVERY = 6 -- frames
local SEEN = 6000 -- studs

return function(S, sides)
	local I = S.inside
	local rec, NIL, is_a = I.rec, I.NIL, I.is_a
	local layout, shown = nil, nil

	local function say(kind: string, ...)
		print(`\1{kind}\t{table.concat({ ... }, "\t")}`)
	end

	local wrong = {}
	local function try(what: string, f, ...)
		local ok, out = pcall(f, ...)
		if ok then
			return out
		end
		local why = tostring(out)
		if not wrong[why] then
			wrong[why] = true
			say("!", what, (string.gsub(why, "%s+", " ")))
		end
		return nil
	end

	local function placed(at): string
		local p, r, u = at.Position, at.RightVector, at.UpVector
		return string.format("%.3f %.3f %.3f %.4f %.4f %.4f %.4f %.4f %.4f", p.X, p.Y, p.Z, r.X, r.Y, r.Z, u.X, u.Y, u.Z)
	end
	local function tinted(c): string
		return string.format("%.3f %.3f %.3f", c.R, c.G, c.B)
	end

	-- A flat skeleton's bones, each with the one it hangs on.
	local HANGS = {
		Belly = "Hips", Chest = "Belly", Neck = "Chest", Head = "Neck",
		LCollar = "Chest", LArm = "LCollar", LFore = "LArm", LHand = "LFore",
		RCollar = "Chest", RArm = "RCollar", RFore = "RArm", RHand = "RFore",
		LThigh = "Hips", LShin = "LThigh", LFoot = "LShin", LToe = "LFoot",
		RThigh = "Hips", RShin = "RThigh", RFoot = "RShin", RToe = "RFoot",
	}
	local THICK = { Head = 0.38, Chest = 0.55, Belly = 0.5, Hips = 0.5, Neck = 0.3 }

	-------------------------------------------------------------------
	-- What stands in the world
	-------------------------------------------------------------------

	local ids, count = {}, 0
	local was = {}

	local function id_of(i): number
		if ids[i] == nil then
			count += 1
			ids[i] = count
		end
		return ids[i]
	end

	local LOOKS = { "Size", "Color", "Transparency", "LocalTransparencyModifier", "Shape", "MeshId", "Material", "TextureID" }

	local function mesh_under(r)
		for _, k in r.kids do
			local c = rec[k].class
			if is_a(c, "DataModelMesh") then
				return rec[k]
			end
		end
		return nil
	end

	local function part(i, r, now: number, eye)
		local props = r.props
		local at = props.CFrame
		if at == nil then
			return
		end
		local clear = 1 - (1 - (props.Transparency or 0)) * (1 - (props.LocalTransparencyModifier or 0))
		if clear >= 0.99 or vector.magnitude(at.Position - eye) > SEEN + vector.magnitude(props.Size or vector.one) then
			return
		end
		local id = id_of(i)
		local last = was[i]
		local mesh = mesh_under(r)
		local same = last ~= nil and last.mesh == mesh and last.scale == (mesh and mesh.props.Scale)
		if same then
			for k, name in LOOKS do
				if last[k] ~= props[name] then
					same = false
					break
				end
			end
		end
		if not same then
			last = { mesh = mesh, scale = mesh and mesh.props.Scale }
			for k, name in LOOKS do
				last[k] = props[name]
			end
			was[i] = last
			local size = props.Size or vector.create(4, 1, 2)
			local shape = if r.class.name == "Part" then (props.Shape and props.Shape.Name or "Block") elseif r.class.name == "MeshPart" then "Mesh" else r.class.name
			if mesh ~= nil then
				size *= mesh.props.Scale or vector.one
				if mesh.class.name == "SpecialMesh" and mesh.props.MeshType ~= nil then
					shape = mesh.props.MeshType.Name
				end
			end
			say("+", id, placed(at), string.format("%.4f %.4f %.4f", size.X, size.Y, size.Z), tinted(props.Color or S.Color3.new(0.64, 0.635, 0.647)), string.format("%.2f", clear), shape, tostring(props.MeshId or ""), props.Material and props.Material.Name or "Plastic", (string.gsub(props.Name, "%s", " ")))
		elseif last.at ~= at then
			say("@", id, placed(at))
		end
		last.at, last.now = at, now
	end

	local function where_point(i)
		local r = rec[i]
		if r == nil or r.parent == nil then
			return nil
		end
		local up = rec[r.parent]
		local base = if is_a(up.class, "BasePart") then up.props.CFrame elseif is_a(up.class, "Attachment") then where_point(r.parent) else S.CFrame.identity
		return base and base * (r.props.CFrame or S.CFrame.identity)
	end

	-- A skeleton as its bones stand, since the skin of an uploaded model isn't in the game's files. `rest` is where each
	-- bone is with no move on it.
	local function skeleton(i, r, eye)
		local base = r.props.CFrame
		if base == nil or vector.magnitude(base.Position - eye) > 700 then
			return
		end
		local at, rest, named = {}, {}, {}
		local list = {}
		local function walk(kids, on, still, up)
			for _, k in kids do
				local b = rec[k]
				if b.class.name == "Bone" then
					local own = b.props.CFrame or S.CFrame.identity
					local bone = { name = b.props.Name, up = up, rest = still * own }
					bone.at = on * own * (b.props.Transform or S.CFrame.identity)
					named[bone.name] = bone
					table.insert(list, bone)
					walk(b.kids, bone.at, bone.rest, bone)
				end
			end
		end
		walk(r.kids, base, base, nil)
		if #list == 0 then
			return
		end
		local held = {}
		local color = nil
		for _, k in rec[r.parent].kids do
			local m = rec[k]
			if m.class.name == "MeshPart" and (m.props.Transparency or 0) < 0.9 and (m.props.LocalTransparencyModifier or 0) < 0.9 then
				local bone = named[string.gsub(m.props.Name, "^Mesh", "")]
				if bone ~= nil and #list > 3 then
					local put = bone.at * bone.rest:Inverse() * (m.props.CFrame or base)
					local s = m.props.Size
					table.insert(held, `{placed(put)} {string.format("%.3f %.3f %.3f", s.X, s.Y, s.Z)}`)
				else
					color = color or m.props.Color
					for _, sub in m.kids do
						if rec[sub].class.name == "SurfaceAppearance" and rec[sub].props.Color ~= nil then
							color = rec[sub].props.Color
						end
					end
				end
			end
		end
		if color == nil and #held == 0 then
			return
		end
		local limbs = {}
		if color ~= nil then
			for _, bone in list do
				local up = named[HANGS[bone.name] or ""] or bone.up
				if up ~= nil and up.name ~= "root" and up.name ~= "Root" then
					local p, q = up.at.Position, bone.at.Position
					local long = vector.magnitude(q - p)
					if long > 0.01 and long < 6 then
						table.insert(limbs, string.format("%.3f %.3f %.3f %.3f %.3f %.3f %.3f", p.X, p.Y, p.Z, q.X, q.Y, q.Z, THICK[bone.name] or math.min(0.22, long * 0.25)))
					end
				end
			end
			local head = named.Head
			if head ~= nil then
				local p = head.at.Position
				table.insert(limbs, string.format("%.3f %.3f %.3f %.3f %.3f %.3f 0.42", p.X, p.Y, p.Z, p.X, p.Y + 0.45, p.Z))
			end
		end
		say("K", tinted(color or S.Color3.new(0.6, 0.6, 0.6)), table.concat(limbs, ","), table.concat(held, ","), id_of(i))
	end

	local billboards = {}

	local function beam(i, r, eye)
		local a, b = r.props.Attachment0, r.props.Attachment1
		if a == nil or b == nil or a == NIL or b == NIL or r.props.Enabled == false then
			return
		end
		local from, to = where_point(a), where_point(b)
		if from == nil or to == nil then
			return
		end
		local color = r.props.Color
		local clear = r.props.Transparency
		local seen = 1
		if clear ~= nil then
			for _, key in clear.Keypoints do
				seen = math.min(seen, key.Value)
			end
		else
			seen = 0.5
		end
		if seen < 0.99 then
			local p, q = from.Position, to.Position
			say("L", string.format("%.2f %.2f %.2f %.2f %.2f %.2f %.3f", p.X, p.Y, p.Z, q.X, q.Y, q.Z, math.max(r.props.Width0 or 1, r.props.Width1 or 1)), tinted(if color then color.Keypoints[1].Value else S.Color3.new(1, 1, 1)), string.format("%.2f", seen))
		end
	end

	local function world(top, now: number, eye)
		local function walk(list)
			for _, i in list do
				local r = rec[i]
				local c = r.class
				if is_a(c, "BasePart") then
					if r.props.MeshId ~= "skin" then
						part(i, r, now, eye)
					end
					if #r.kids > 0 and rec[r.kids[1]].class.name == "Bone" then
						try("a skeleton", skeleton, i, r, eye)
					end
				elseif c.name == "Beam" then
					beam(i, r, eye)
				elseif c.name == "BillboardGui" then
					table.insert(billboards, i)
				end
				if #r.kids > 0 then
					walk(r.kids)
				end
			end
		end
		walk(rec[top].kids)
		for i, last in was do
			if last.now ~= now then
				say("-", ids[i])
				was[i] = nil
			end
		end
	end

	-------------------------------------------------------------------
	-- What stands on the screen
	-------------------------------------------------------------------

	local last_screen = ""
	local last_words = ""

	-- A text whose labels are all other ones each time one looks is made anew every frame, and Roblox never gets to show it.
	local labels, before, renewed = {}, {}, {}
	local function is_new(label, text: string)
		labels[text] = labels[text] or {}
		labels[text][label] = true
	end

	local function look_for_new()
		for text, now in labels do
			local stays = before[text] == nil
			for label in now do
				stays = stays or before[text][label] ~= nil
			end
			renewed[text] = if stays then 0 else (renewed[text] or 0) + 1
			if renewed[text] == 20 then
				say("R", text)
			end
		end
		before, labels = labels, {}
	end

	-- Every text and every solid box of the screen and its signs, the lowest first, each in the order it is drawn.
	local on_top = {}
	local function lay_down(laid, off: { number }, gui: number)
		local function walk(node)
			for _, k in node.kids do
				if k.shown and k.see > 0.1 then
					local x = k.object
					local cut = { k.cut[1] + off[1], k.cut[2] + off[2], k.cut[3] + off[1], k.cut[4] + off[2] }
					if x.BackgroundTransparency < 0.4 and k.see > 0.6 then
						table.insert(on_top, { cut, gui, nil, x.Name })
					end
					if k.said ~= nil and x.TextTransparency < 0.7 and k.see > 0.4 then
						local text = ""
						for _, line in k.said.lines do
							for _, piece in line.pieces do
								text ..= piece.text
							end
							text ..= " "
						end
						text = string.match(string.gsub(text, "%s+", " "), "^ *(.-) *$")
						local a, b = k.said.x + off[1], k.said.y + off[2]
						-- A line is higher than its letters.
						local low = k.said.high * 0.15
						if text ~= "" then
							table.insert(on_top, { { math.max(a, cut[1]), math.max(b + low, cut[2]), math.min(a + k.said.wide, cut[3]), math.min(b + k.said.high - low, cut[4]) }, gui, text, x.Name })
						end
					end
					walk(k)
				end
			end
		end
		if laid.top.shown then
			walk(laid.top)
		end
	end

	local function meet(a: { number }, b: { number }): number
		return math.max(0, math.min(a[3], b[3]) - math.max(a[1], b[1])) * math.max(0, math.min(a[4], b[4]) - math.max(a[2], b[2]))
	end

	-- Words that lie on others, and words cut by the edge of a box of another screen or sign: a line for each moment.
	local last_over = ""
	local function over()
		local out = {}
		for i, low in on_top do
			local size = meet(low[1], low[1])
			if low[3] == nil or size < 20 then
				continue
			end
			local hidden = false
			for k = i + 1, #on_top do
				hidden = hidden or on_top[k][3] == nil and meet(low[1], on_top[k][1]) > size * 0.9
			end
			if hidden then
				continue
			end
			for k = i + 1, #on_top do
				local top = on_top[k]
				local both = meet(low[1], top[1])
				if top[3] ~= nil then
					local least = math.min(size, meet(top[1], top[1]))
					if least > 20 and both > least * 0.2 and top[3] ~= low[3] then
						local between = false
						for n = i + 1, k - 1 do
							between = between or on_top[n][3] == nil and meet(low[1], on_top[n][1]) > size * 0.4
						end
						if not between then
							table.insert(out, `{low[3]} ~~ {top[3]}`)
						end
					end
				elseif top[2] ~= low[2] and both > size * 0.2 then
					table.insert(out, `{low[3]} ~~ ={top[4]}`)
				end
			end
		end
		local all = table.concat(out, " || ")
		if all ~= last_over then
			last_over = all
			say("O", all)
		end
	end

	local function words(laid, list, off: { number })
		local function walk(node)
			for _, k in node.kids do
				if k.shown then
					local x = k.object
					if k.said ~= nil and x.TextTransparency < 0.9 and k.see > 0.1 then
						local out = {}
						for _, line in k.said.lines do
							for _, piece in line.pieces do
								table.insert(out, piece.text)
							end
							table.insert(out, " ")
						end
						local text = string.gsub(string.gsub(table.concat(out), "%s+", " "), "^ *(.-) *$", "%1")
						local cut = k.cut
						local mx, my = k.said.x + k.said.wide / 2, k.said.y + k.said.high / 2
						if text ~= "" and mx > cut[1] and mx < cut[3] and my > cut[2] and my < cut[4] then
							local box = string.format("%.0f %.0f %.0f %.0f", k.said.x + off[1], k.said.y + off[2], k.said.wide, k.said.high)
							table.insert(list, `{box} {if x:IsA("GuiButton") then "button" else "text"} {text}`)
							is_new(x, text)
						end
					end
					walk(k)
				end
			end
		end
		if laid.top.shown then
			walk(laid.top)
		end
	end

	local function svg(text: string): string
		text = string.gsub(text, `<rect [^>]*fill="url%(#world%)"/>`, "")
		text = string.gsub(text, `<linearGradient id="world".-</linearGradient>`, "")
		text = string.gsub(text, `<circle [^>]*/>`, "")
		return (string.gsub(text, "[\n\t]", " "))
	end

	local side_tops = {}
	local function screen(side)
		local size = rec[side.camera].props.ViewportSize
		local device = { name = "computer", w = size.X, h = size.Y, insets = { 0, 0, 0, 0 }, display = "Medium", input = "KeyboardAndMouse", least = 18 }
		local on = { size = size, insets = device.insets, top = shown.top, buttons = shown.buttons }
		local gui = I.methods.FindFirstChildOfClass(side.player, "PlayerGui")
		local tops, said = {}, {}
		for order, i in rec[gui].kids do
			local r = rec[i]
			if r.class.name == "ScreenGui" and r.props.Enabled ~= false then
				local laid = try(`the screen {r.props.Name}`, layout.lay, i, on)
				if laid ~= nil then
					table.insert(tops, { laid = laid, at = (r.props.DisplayOrder or 0) * 1000 + order })
					try("its words", words, laid, said, { 0, 0 })
				end
			elseif r.class.name == "BillboardGui" then
				table.insert(billboards, i)
			end
		end
		table.sort(tops, function(a, b)
			return a.at < b.at
		end)
		side_tops = tops
		local picture = ""
		if #tops > 0 then
			local rest = {}
			for k = 2, #tops do
				table.insert(rest, tops[k].laid)
			end
			picture = try("its picture", function()
				return svg(shown.draw(tops[1].laid, device, {}, rest))
			end) or last_screen
		end
		if picture ~= last_screen then
			last_screen = picture
			say("G", picture)
		end
		return said
	end

	local near_first = {}
	local function signs(side, said)
		table.clear(near_first)
		local camera = rec[side.camera].props
		local at, size = camera.CFrame, camera.ViewportSize
		local high = math.tan(math.rad(camera.FieldOfView) / 2)
		for _, i in billboards do
			local r = rec[i]
			if r.props.Enabled == false or r.props.Size == nil then
				continue
			end
			local to = r.props.Adornee
			if to == nil or to == NIL then
				to = r.parent
			end
			local on = to and rec[to]
			local where = on and (if is_a(on.class, "BasePart") then on.props.CFrame elseif is_a(on.class, "Attachment") then where_point(to) else nil)
			if where == nil then
				continue
			end
			local p = where.Position + (r.props.StudsOffsetWorldSpace or vector.zero)
			local o = at:PointToObjectSpace(p) + (r.props.StudsOffset or vector.zero)
			local depth = -o.Z
			if depth < 0.5 or depth > math.min(SEEN, if (r.props.MaxDistance or 0) > 0 then r.props.MaxDistance else SEEN) then
				continue
			end
			local stud = size.Y / (2 * high * depth)
			local s = r.props.Size
			local w, h = math.round(s.X.Offset + s.X.Scale * stud), math.round(s.Y.Offset + s.Y.Scale * stud)
			local x, y = size.X / 2 + o.X * stud, size.Y / 2 - o.Y * stud
			if w < 2 or h < 2 or w > 4000 or h > 4000 or x + w / 2 < 0 or x - w / 2 > size.X or y + h / 2 < 0 or y - h / 2 > size.Y then
				continue
			end
			local device = { w = w, h = h, insets = { 0, 0, 0, 0 } }
			local laid = try(`the sign {r.props.Name}`, layout.lay, i, { size = S.Vector2.new(w, h), insets = device.insets })
			if laid ~= nil then
				local left, top = x - w / 2, y - h / 2
				try("its words", words, laid, said, { left, top })
				table.insert(near_first, { depth, laid, { left, top } })
				local picture = try("its picture", function()
					return svg(shown.draw(laid, device, {}, {}))
				end)
				if picture ~= nil then
					say("B", string.format("%.0f %.0f %d %d %.1f", left, top, w, h, depth), if r.props.AlwaysOnTop then 1 else 0, picture)
				end
			end
		end
	end

	-- The sun, by the clock of the place: which way it is, and how high.
	local lit = ""
	local function sun(side)
		local r = rec[side.services.Lighting]
		local clock = r.props.ClockTime
		if clock == nil then
			local h, m = string.match(tostring(r.props.TimeOfDay or "14:00:00"), "(%d+):(%d+)")
			clock = (tonumber(h) or 14) + (tonumber(m) or 0) / 60
		end
		local now = string.format("%.2f %.1f", clock, r.props.GeographicLatitude or 0)
		if now ~= lit then
			lit = now
			say("D", now)
		end
	end

	-------------------------------------------------------------------
	-- What is heard: a line for each sound that begins (S) or is ended (X), and ten times a second for how each that
	-- plays goes on (V) and where the ears are (E). `watch.py` has the stand-in keep them in `S.heard`.
	-------------------------------------------------------------------

	local begun = nil
	local playing, heard_at = {}, ""

	local function film_time(mixer: number): number
		return mixer + 4294967296 - begun * I.FRAME
	end

	local function comes_from(i): string
		local parent = rec[i].parent
		local at = if parent and is_a(rec[parent].class, "Attachment") then where_point(parent) else nil
		return if at then string.format("%.1f %.1f %.1f", at.X, at.Y, at.Z) else "-"
	end

	-- What the music's own fader leaves of a layer.
	local function let_through(side, props): number
		if props.Name ~= "RivetMusic" then
			return 1
		end
		for _, k in rec[side.services.SoundService].kids do
			if rec[k].class.name == "AudioFader" and rec[k].props.Name == "RivetMusic" then
				return rec[k].props.Volume or 1
			end
		end
		return 1
	end

	local function sounds(side)
		for _, one in S.heard do
			local i = one.i
			if one.side ~= side then
				continue
			elseif one.stops then
				if playing[i] then
					say("X", id_of(i), string.format("%.4f", film_time(one.at)))
					playing[i] = nil
				end
				continue
			end
			local region = one.region
			local starts = film_time(one.at)
			playing[i] = { ends = if one.loops then math.huge else starts + (region.Max - region.Min) / one.speed, said = "" }
			say("S", id_of(i), one.asset, region.Min, region.Max, one.speed, one.volume, if one.loops then 1 else 0, string.format("%.4f", starts), comes_from(i), math.max(one.from - region.Min, 0), math.max(one.back - region.Min, 0))
		end
		table.clear(S.heard)
		local now = (I.frame() - begun) * I.FRAME
		for i, one in playing do
			if rec[i] == nil or rec[i].parent == nil then
				say("X", id_of(i), string.format("%.4f", now))
				playing[i] = nil
			elseif now > one.ends then
				playing[i] = nil
			else
				local props = rec[i].props
				local goes = string.format("%.4f\t%.4f\t%s", (props.Volume or 1) * let_through(side, props), props.PlaybackSpeed or 1, comes_from(i))
				if goes ~= one.said then
					one.said = goes
					say("V", id_of(i), goes)
				end
			end
		end
		for _, i in rec[side.services.Workspace].kids do
			if rec[i].class.name == "Terrain" then
				for _, k in rec[i].kids do
					if rec[k].props.Name == "RivetEar" then
						local ear = placed(where_point(k))
						if ear ~= heard_at then
							heard_at = ear
							say("E", ear)
						end
					end
				end
			end
		end
	end

	local seen_as = ""

	local function look(side, now: number)
		table.clear(billboards)
		local camera = rec[side.camera].props
		local size = camera.ViewportSize
		local eye = string.format("%s %.3f %d %d", placed(camera.CFrame), camera.FieldOfView, size.X, size.Y)
		if eye ~= seen_as then
			seen_as = eye
			say("C", eye)
		end
		try("the sun", sun, side)
		try("the world", world, side.services.Workspace, now, camera.CFrame.Position)
		local said = screen(side)
		try("the signs", signs, side, said)
		look_for_new()
		try("what lies on words", function()
			table.clear(on_top)
			table.sort(near_first, function(a, b)
				return a[1] > b[1]
			end)
			for k, one in near_first do
				lay_down(one[2], one[3], -k)
			end
			for k, one in side_tops do
				lay_down(one.laid, { 0, 0 }, k)
			end
			over()
		end)
		try("the sounds", sounds, side)
		local all = table.concat(said, " ~~ ")
		if all ~= last_words then
			last_words = all
			say("W", all)
		end
	end

	return function()
		local side = sides.all[1]
		if side == nil or not side.started then
			return
		end
		if begun == nil then
			begun = I.frame()
			layout = require("./screen")(S, require("./letters"))
			shown = require("./shown")(S, function()
				return false
			end)
		end
		-- What `faults.py` needs of every frame: where the eye is, and how long the server's step and the player's side took.
		local p = rec[side.camera].props.CFrame.Position
		say("P", string.format("%.3f %.3f %.3f %.1f %.1f", p.X, p.Y, p.Z, S.took[1] * 1000, S.took[2] * 1000))
		if (I.frame() - begun) % EVERY ~= 0 then
			return
		end
		local now = (I.frame() - begun) * I.FRAME
		say("T", string.format("%.2f", now), if side.gap then `{side.gap[1]} {side.gap[2]}` else "")
		-- What Roblox can't be asked here stops the writing down of that thing, never the game.
		local gap = side.gap
		side.gap = gap or { "", "" }
		I.on(side, look, side, now)
		side.gap = gap
	end
end
