--!nocheck
-- What the first player's side holds, written down ten times a second while a game's test runs on Rivet's stand-in
-- server: where everything is, what the screen shows and what is heard. `watch.py` puts it beside the stand-in, and
-- draws from what it prints. A line begins with a sign no game prints, then one letter for what it is.

local EVERY = 6 -- frames
local SEEN = 100000 -- studs, and Roblox draws as far as there is something

return function(S, sides)
	local I = S.inside
	local rec, NIL, is_a = I.rec, I.NIL, I.is_a
	local layout, shown = nil, nil

	local function camera_of(side)
		return rec[rec[side.services.Workspace].props.CurrentCamera].props
	end

	-- A window (`live.luau`) hears all of it past Luau's own texts.
	local writes = rivet_native.told
	local live = S.live
	local say = if live then writes.tell else function(kind: string, ...)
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
			if live then
				-- Nobody reads that line there, and a whole kind of thing would be missing from the picture.
				print(`{what} can't be written down: {string.gsub(why, "%s+", " ")}`)
			end
		end
		return nil
	end

	local function placed(at): string
		return writes.placed(at, 3, 4)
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

	local LOOKS = { "Size", "Color", "Transparency", "LocalTransparencyModifier", "Shape", "MeshId", "Material", "TextureID", "CastShadow", "DoubleSided" }

	local function mesh_under(r)
		for _, k in r.kids do
			local c = rec[k].class
			if is_a(c, "DataModelMesh") then
				return rec[k]
			end
		end
		return nil
	end

	-- A shape the game made itself: its triangles as shares of its size from its middle, each corner with the way it faces,
	-- as much longer as the shape is large, and with its color, or, for what wears a picture, its place on that.
	local told, shapes = {}, 0
	local function made(shape, wears: string?): string
		if told[shape] ~= nil then
			return told[shape]
		end
		shapes += 1
		told[shape] = `made|{shapes}`
		local least, most = nil, nil
		for _, at in shape.corners do
			least = if least then vector.min(least, at) else at
			most = if most then vector.max(most, at) else at
		end
		local middle, size = (least + most) / 2, vector.max(most - least, vector.one * 0.001)
		-- Whoever says no way that a corner faces gets one from Roblox: the mean of all sides round that corner, since they share it.
		local round = {}
		for _, face in shape.faces do
			for last = 3, #face do
				local a, b, c = shape.corners[face[1]], shape.corners[face[last - 1]], shape.corners[face[last]]
				local out = vector.cross(b - a, c - a)
				for _, corner in { face[1], face[last - 1], face[last] } do
					round[corner] = (round[corner] or vector.zero) + out
				end
			end
		end
		local function faces(id, n: number, corner): vector
			local ups = shape.face_ups and shape.face_ups[id]
			local up = if ups then shape.ups[ups[n]] else nil
			if up == nil then
				local own = round[corner]
				up = if vector.magnitude(own) > 0 then vector.normalize(own) else vector.create(0, 1, 0)
			end
			return up * size
		end
		local out = {}
		for id, face in shape.faces do
			local uvs = shape.face_uvs and shape.face_uvs[id]
			if wears ~= nil then
				if uvs ~= nil then
					local words = {}
					for n, corner in face do
						local at, uv, up = (shape.corners[corner] - middle) / size, shape.uvs[uvs[n]], faces(id, n, corner)
						words[n] = string.format("%.5f %.5f %.5f %.4g %.4g %.4g %.4f %.4f", at.x, at.y, at.z, up.x, up.y, up.z, uv.X, uv.Y)
					end
					for last = 3, #face do
						table.insert(out, `{words[1]} {words[last - 1]} {words[last]}`)
					end
				end
				continue
			end
			local tints = shape.face_tints and shape.face_tints[id]
			for last = 3, #face do
				local words = {}
				for _, n in { 1, last - 1, last } do
					local at, up = (shape.corners[face[n]] - middle) / size, faces(id, n, face[n])
					local color = if tints then shape.tints[tints[n]] else S.Color3.new(1, 1, 1)
					table.insert(words, string.format("%.5f %.5f %.5f %.4g %.4g %.4g %.3g %.3g %.3g", at.x, at.y, at.z, up.x, up.y, up.z, color.R, color.G, color.B))
				end
				table.insert(out, table.concat(words, " "))
			end
		end
		say("M", told[shape], table.concat(out, ","), wears or "", string.format("%.4f %.4f %.4f", size.x, size.y, size.z))
		return told[shape]
	end

	-- What a mesh wears over its material, by a number, and what that is tinted with: a picture hides the part's own color.
	-- "own" are the pictures of its file, which have no ids here.
	local MAPS = { "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap" }
	local worn_as, worn_count = {}, 0
	local function by_number(all: string): string?
		if worn_as[all] == nil and all ~= "\t\t\t" then
			worn_count += 1
			worn_as[all] = tostring(worn_count)
			say("U", worn_count, all)
		end
		return worn_as[all]
	end
	-- What shows where its picture is clear, if anything does: the part's own color.
	local function paint_under(r): string?
		for _, k in r.kids do
			local over = rec[k].class.name == "SurfaceAppearance" and rec[k].props.AlphaMode
			if over and over.Name == "Overlay" then
				return tinted(r.props.Color or S.Color3.new(0.64, 0.635, 0.647))
			end
		end
		return nil
	end
	local function worn(r)
		for _, k in r.kids do
			local one = rec[k]
			if one.class.name == "SpecialMesh" then
				local picture = string.match(tostring(one.props.TextureId or ""), "%d+$")
				if picture ~= nil then
					local tint = one.props.VertexColor or vector.one
					return by_number(`{picture}\t\t\t`), S.Color3.new(tint.x, tint.y, tint.z)
				end
			end
			if one.class.name == "SurfaceAppearance" then
				local ids = {}
				for n, name in MAPS do
					ids[n] = string.match(one.props[`{name}Content`] or "", "%d+$") or ""
				end
				return by_number(table.concat(ids, "\t")) or "own", one.props.Color or S.Color3.new(1, 1, 1)
			end
		end
		return "", r.props.Color or S.Color3.new(0.64, 0.635, 0.647)
	end

	-- The shape of a file whose picture it wears.
	local function worn_by(r): string?
		for _, k in r.kids do
			if rec[k].props.WatchedAs ~= nil then
				return rec[k].props.WatchedAs
			end
		end
		return nil
	end

	-- Whether it is seen.
	local function part(i, r, eye): boolean
		local props = r.props
		local at = props.CFrame
		if at == nil then
			return false
		end
		local clear = 1 - (1 - (props.Transparency or 0)) * (1 - (props.LocalTransparencyModifier or 0))
		if clear >= 0.99 then
			return false
		end
		local mesh = mesh_under(r)
		-- A `SpecialMesh` shows its own shape, as many times as large as in its file, wherever the part ends.
		local file = if mesh ~= nil and mesh.class.name == "SpecialMesh" then tostring(mesh.props.MeshId or "") else ""
		local size = S.shapes_of_files and S.shapes_of_files[file] or props.Size or vector.create(4, 1, 2)
		if mesh ~= nil then
			size *= mesh.props.Scale or vector.one
		end
		if vector.magnitude(at.Position - eye) > SEEN + vector.magnitude(size) then
			return false
		end
		local id = id_of(i)
		local last = was[i]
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
			local shape = if r.class.name == "Part" then (props.Shape and props.Shape.Name or "Block") elseif r.class.name == "MeshPart" then "Mesh" else r.class.name
			if mesh ~= nil then
				if mesh.class.name == "SpecialMesh" and mesh.props.MeshType ~= nil then
					shape = if file ~= "" then "Mesh" else mesh.props.MeshType.Name
				end
			end
			local wears, color = worn(r)
			say("+", id, placed(at), string.format("%.4f %.4f %.4f", size.X, size.Y, size.Z), tinted(color), string.format("%.2f", clear), shape, if r.drawn_as then made(r.drawn_as, worn_by(r)) elseif file ~= "" then file else tostring(props.MeshId or ""), props.Material and props.Material.Name or "Plastic", (string.gsub(props.Name, "%s", " ")), if props.CastShadow == false then "0" else "1", tostring(props.MaterialVariant or ""), wears, string.format("%.2f", props.Reflectance or 0), paint_under(r) or "", if props.DoubleSided then "1" else "0")
		elseif last.at ~= at then
			say("@", id, placed(at))
		end
		last.at = at
		return true
	end

	-- A picture (`Decal`) or a screen (`SurfaceGui`) on one side of a block, as somebody before that side sees it: its right,
	-- its upper edge, how wide and high it is, and how far the side is from the middle. On top and below its upper edge lies
	-- toward `z`, as with our own materials, which was read off plates.
	local X, Y, Z = vector.create(1, 0, 0), vector.create(0, 1, 0), vector.create(0, 0, 1)
	local SIDES = {
		Front = { -X, Y, -Z }, Back = { X, Y, Z }, Right = { -Z, Y, X }, Left = { Z, Y, -X }, Top = { -X, Z, Y }, Bottom = { X, Z, -Y },
	}
	local function on_side(up, r, off: number)
		local at, size = up.props.CFrame, up.props.Size or vector.create(4, 1, 2)
		if at == nil then
			return nil
		end
		local side = SIDES[if r.props.Face then r.props.Face.Name else "Front"]
		local function along(way): number
			return math.abs(vector.dot(way, size))
		end
		local middle = side[3] * (along(side[3]) / 2 + off)
		return at * S.CFrame.fromMatrix(middle, side[1], side[2], side[3]), along(side[1]), along(side[2])
	end
	local function is_block(up): boolean
		return up.class.name == "Part" and (up.props.Shape == nil or up.props.Shape.Name == "Block") and mesh_under(up) == nil
	end

	local function is_mark(r): boolean
		return r.class.name == "Decal" and is_a(rec[r.parent].class, "BasePart") and is_block(rec[r.parent])
	end
	-- A mark lies flat on its block, which itself often isn't seen.
	local function mark(i, r): boolean
		local up = rec[r.parent]
		up.marked = true
		local picture = string.match(tostring(r.props.Texture or r.props.TextureContent or r.props.ColorMapContent or ""), "%d+$")
		local clear = 1 - (1 - (r.props.Transparency or 0)) * (1 - (r.props.LocalTransparencyModifier or 0))
		if picture == nil or clear >= 0.99 then
			return false
		end
		local at, wide, high = on_side(up, r, 0.002)
		if at == nil then
			return false
		end
		local said = table.concat({ placed(at), string.format("%.4f %.4f 0.0010", wide, high), tinted(r.props.Color3 or S.Color3.new(1, 1, 1)),
			string.format("%.2f", clear), "Sheet", "", "Plastic", (string.gsub(tostring(r.props.Name), "%s", " ")), "0", "", by_number(`{picture}\t\t\t`) }, "\t")
		if was[i] == nil or was[i].said ~= said then
			was[i] = { said = said }
			say("+", id_of(i), said)
		end
		return true
	end

	local function where_point(i)
		local r = rec[i]
		if r == nil or r.parent == nil then
			return nil
		end
		local up = rec[r.parent]
		local base = if is_a(up.class, "BasePart") then up.props.CFrame or S.CFrame.identity elseif is_a(up.class, "Attachment") then where_point(r.parent) else S.CFrame.identity
		return base and base * (r.props.CFrame or S.CFrame.identity)
	end

	-- Where a skin lies from the part that holds its bones.
	local function lies_on(m)
		return m.WatchedAt + m.WatchedAt.Position * (m.Size.X / m.WatchedWide - 1)
	end

	-- The bones of each skeleton as `posed` in Rust asks for them, kept until a bone comes or goes anywhere. Of several with one
	-- name the last counts.
	local skeletons = {}
	local function bones_of(i, r)
		if skeletons[i] == nil then
			local bones, ups, named = {}, {}, {}
			local function walk(kids, up: number)
				for _, k in kids do
					local b = rec[k]
					if b.class.name == "Bone" then
						table.insert(bones, b.props)
						table.insert(ups, up)
						local n, name = #bones, b.props.Name
						if named[name] ~= nil then
							ups[named[name]] = -ups[named[name]] - 1
						end
						named[name] = n
						walk(b.kids, n)
					end
				end
			end
			walk(r.kids, 0)
			skeletons[i] = { bones, ups }
		end
		return skeletons[i][1], skeletons[i][2]
	end

	-- What a skin wears and how large it is, as text, kept until it changes.
	local function worn_skin(r)
		local m, as = r.props, r.skin_as
		if as == nil or as.size ~= m.Size or as.own ~= m.Color or as.casts ~= m.CastShadow then
			for _, k in r.kids do
				rec[k].dresses = r
			end
			local wears, color = worn(r)
			as = { size = m.Size, own = m.Color, casts = m.CastShadow,
				text = `{string.format("%.4f %.4f %.4f", m.Size.X, m.Size.Y, m.Size.Z)}\t{tinted(color)}\t{wears}\t{if m.CastShadow == false then "0" else "1"}` }
			r.skin_as = as
		end
		return as.text
	end

	-- The skins on a skeleton that show, each as it lies with no move on it, and by how much each bone moved since. A window
	-- hears of the bones once for all skins on them.
	local function skins(i, r, base): number
		local bones, count = nil, 0
		for _, k in rec[r.parent].kids do
			local m = rec[k].props
			if m.WatchedSkin == nil then
				continue
			end
			local clear = 1 - (1 - (m.Transparency or 0)) * (1 - (m.LocalTransparencyModifier or 0))
			if clear < 0.99 then
				if bones == nil and live then
					writes.tell_posed("j", id_of(i), base, bones_of(i, r))
					bones = `={id_of(i)}`
				elseif bones == nil then
					bones = writes.posed(base, bones_of(i, r))
				end
				say("J", id_of(k), m.WatchedSkin, placed(base * lies_on(m)), worn_skin(rec[k]), if clear == 0 then "0.00" else string.format("%.2f", clear), bones)
				count += 1
			end
		end
		return count
	end

	-- A skeleton as its bones stand, since the skin of an uploaded model isn't in the game's files. `rest` is where each
	-- bone is with no move on it.
	local function skeleton(i, r, eye)
		local base = r.props.CFrame
		if base == nil or vector.magnitude(base.Position - eye) > 700 then
			return
		end
		local shows = false
		for _, k in rec[r.parent].kids do
			local m = rec[k]
			if m.class.name == "MeshPart" and (m.props.Transparency or 0) < 0.9 and (m.props.LocalTransparencyModifier or 0) < 0.9 then
				shows = true
				break
			end
		end
		if not shows then
			return
		end
		-- The bones alone are drawn only where no skin is at hand, and by what draws no skins (`page.js`).
		local worn_over = skins(i, r, base)
		if live and worn_over > 0 then
			return
		end
		local named = {}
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
		say("K", tinted(color or S.Color3.new(0.6, 0.6, 0.6)), table.concat(limbs, ","), table.concat(held, ","), id_of(i), worn_over)
	end

	-- Whether the part that a light is on has flames or smoke of its own, and all of them are off.
	local function without_its_fire(i): boolean
		local up = rec[i].parent
		while up and not is_a(rec[up].class, "BasePart") do
			up = rec[up].parent
		end
		local has = false
		local function burns(list): boolean
			for _, k in list do
				local r = rec[k]
				if r.class.name == "ParticleEmitter" then
					has = true
					if r.props.Enabled ~= false and r.props.Rate ~= 0 then
						return true
					end
				end
				if burns(r.kids) then
					return true
				end
			end
			return false
		end
		return up ~= nil and not burns(rec[up].kids) and has
	end

	local billboards, sheets, lit_up, flies, ribbons = {}, {}, {}, {}, {}

	-- Most of a world stands still: of the farm's 7,400 parts 160 moved between two looks. So what holds nothing that has to be
	-- looked at each time is marked `quiet`, and is gone past until something in it changes. `watch.py` has the stand-in tell of
	-- each change (`S.stir`) and of each thing that comes or goes (`S.moves_to`).
	local stirred, left = {}, {}
	local marks_stirred = {} -- a mark lies still until it changes, or the block that it is on
	local screen_stirred = true
	local function on_screen(r): boolean
		return r.class.is.GuiBase2d or r.class.is.UIBase or r.class.name == "GuiService" or r.class.name == "Folder"
	end

	local function wake(i)
		while i ~= nil do
			local r = rec[i]
			if r == nil or r.quiet == nil then
				return
			end
			r.quiet = nil
			i = r.parent
			if i ~= nil and rec[i] ~= nil then
				rec[i].loud = nil
			end
		end
	end

	function S.stir(r)
		if r.dresses ~= nil then
			r.dresses.skin_as = nil
		end
		local i = r.met
		if r.marked then
			for _, k in r.kids do
				if rec[k].class.name == "Decal" then
					table.insert(marks_stirred, k)
				end
			end
		end
		if i == nil then
			screen_stirred = screen_stirred or on_screen(r)
			return
		elseif r.class.name == "Decal" then
			table.insert(marks_stirred, i)
		elseif was[i] ~= nil and r.quiet then
			stirred[i] = true
		else
			wake(i)
		end
	end

	function S.moves_to(i, r, from, to)
		screen_stirred = screen_stirred or on_screen(r)
		if r.class.name == "Bone" then
			table.clear(skeletons)
		end
		for _, up in { from or false, to or false } do
			if up and rec[up] ~= nil then
				rec[up].loud, rec[up].skin_as = nil, nil
				wake(up)
			end
		end
		if r.met ~= nil then
			r.quiet = nil
			table.insert(left, i)
		end
	end

	local function gone(i)
		if was[i] ~= nil then
			say("-", ids[i])
			was[i] = nil
		end
	end

	local function world(top, now: number, eye)
		-- Whether nothing below it has to be looked at the next time.
		local walk
		local function visit(i, r): boolean
			local c = r.class
			local quiet = true
			r.met = i
			if is_a(c, "BasePart") then
				if string.sub(r.props.MeshId or "", 1, 5) ~= "skin:" and not part(i, r, eye) then
					gone(i)
				end
				if #r.kids > 0 and rec[r.kids[1]].class.name == "Bone" then
					quiet = false
					try("a skeleton", skeleton, i, r, eye)
				end
			elseif is_a(c, "Light") and r.props.Enabled ~= false then
				quiet = false
				local base = where_point(i) or rec[r.parent].props.CFrame
				local up = rec[r.parent]
				base = if is_a(up.class, "BasePart") then up.props.CFrame else where_point(r.parent)
				if base ~= nil then
					local face = r.props.Face and r.props.Face.Name or "Front"
					local way = if face == "Bottom" then -base.UpVector elseif face == "Top" then base.UpVector elseif face == "Right" then base.RightVector elseif face == "Left" then -base.RightVector elseif face == "Back" then -base.LookVector else base.LookVector
					local q = base.Position
					say("Y", c.name, string.format("%.3f %.3f %.3f %.4f %.4f %.4f %.2f %.3f %.1f", q.X, q.Y, q.Z, way.X, way.Y, way.Z, r.props.Range or 8, r.props.Brightness or 1, if c.name == "SpotLight" then (r.props.Angle or 90) else 360), tinted(r.props.Color or S.Color3.new(1, 1, 1)), if r.props.Shadows then "1" else "0", if without_its_fire(i) then "1" else "0")
				end
			elseif is_mark(r) then
				if not mark(i, r) then
					gone(i)
				end
			elseif c.name == "SurfaceGui" then
				quiet = false
				table.insert(sheets, i)
			elseif c.name == "Highlight" and r.props.Enabled ~= false then
				quiet = false
				table.insert(lit_up, i)
			elseif c.name == "Beam" and r.props.Enabled ~= false or c.name == "Trail" then
				quiet = false
				table.insert(ribbons, i)
			elseif c.name == "BillboardGui" then
				quiet = false
				table.insert(billboards, i)
			elseif c.name == "ParticleEmitter" and r.props.Enabled ~= false and r.props.Rate ~= 0 then
				quiet = false
				table.insert(flies, i)
			end
			if #r.kids > 0 and not walk(r) then
				quiet = false
			end
			r.quiet = if quiet then true else nil
			return quiet
		end
		walk = function(r): boolean
			local loud = {}
			for _, i in r.loud or r.kids do
				local kid = rec[i]
				if kid.quiet == nil and not visit(i, kid) then
					table.insert(loud, i)
				end
			end
			r.loud = loud
			return #loud == 0
		end

		if S.alone then
			for _, i in S.alone(top, eye, now, where_point) do
				rec[i].quiet = nil
				visit(i, rec[i])
			end
			return
		end
		-- What was taken out of the world, with all that is in it. What was only put elsewhere is looked at below.
		for _, i in left do
			local up = i
			while up ~= nil and up ~= top do
				up = rec[up] and rec[up].parent
			end
			if up == nil then
				local function out(k)
					gone(k)
					local r = rec[k]
					if r ~= nil then
						r.quiet, r.loud, r.met = nil, nil, nil
						for _, kid in r.kids do
							out(kid)
						end
					end
				end
				out(i)
			end
		end
		table.clear(left)
		-- What nobody tells of anew stays where it was in the record, whatever order a table has.
		local list = {}
		for i in stirred do
			if was[i] ~= nil and rec[i] ~= nil and rec[i].quiet then
				table.insert(list, i)
			end
		end
		table.clear(stirred)
		table.sort(list, function(a, b)
			return ids[a] < ids[b]
		end)
		for _, i in list do
			if not part(i, rec[i], eye) then
				gone(i)
			end
		end
		for _, i in marks_stirred do
			local r = rec[i]
			if r ~= nil and r.quiet and not (is_mark(r) and mark(i, r)) then
				gone(i)
			end
		end
		table.clear(marks_stirred)
		walk(rec[top])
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

	local names = {} -- each label with its text, as they go into `is_new`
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
							table.insert(names, { x, text })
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

	-- A screen is laid out again only when something on it changed, or what it lies on.
	local kept = nil
	local function screen(side)
		local size = camera_of(side).ViewportSize
		if kept ~= nil and not screen_stirred and kept.w == size.X and kept.h == size.Y then
			for _, one in kept.names do
				is_new(one[1], one[2])
			end
			for _, i in kept.billboards do
				table.insert(billboards, i)
			end
			for _, i in kept.sheets do
				table.insert(sheets, i)
			end
			return table.clone(kept.said)
		end
		screen_stirred = false
		kept = { w = size.X, h = size.Y, billboards = {}, sheets = {} }
		table.clear(names)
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
				table.insert(kept.billboards, i)
			elseif r.class.name == "SurfaceGui" then
				table.insert(sheets, i)
				table.insert(kept.sheets, i)
			end
		end
		table.sort(tops, function(a, b)
			return a.at < b.at
		end)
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
		kept.said, kept.names = table.clone(said), names
		names = {}
		return said
	end

	local function signs(side, said)
		local camera = camera_of(side)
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
				local picture = try("its picture", function()
					return svg(shown.draw(laid, device, {}, {}))
				end)
				if picture ~= nil then
					say("B", string.format("%.0f %.0f %d %d %.1f", left, top, w, h, depth), if r.props.AlwaysOnTop then 1 else 0, picture)
				end
			end
		end
	end

	-- The block that a screen lies on, if it is seen.
	local function under(r)
		local to = r.props.Adornee
		local up = rec[if to == nil or to == NIL then r.parent else to]
		return if up ~= nil and is_a(up.class, "BasePart") and is_block(up) and r.props.Enabled ~= false then up else nil
	end

	-- The screens on things (q): where each lies, how wide and high it is, how much of the light counts, and its picture.
	local function screens(side, said)
		local eye = camera_of(side).CFrame
		for _, i in sheets do
			local r = rec[i]
			local up = under(r)
			local at, wide, high
			if up ~= nil then
				at, wide, high = on_side(up, r, 0.004 + (r.props.ZOffset or 0) * 0.001)
			end
			if at == nil or vector.dot(eye.Position - at.Position, -at.LookVector) <= 0 or vector.magnitude(eye.Position - at.Position) > math.min(SEEN, if (r.props.MaxDistance or 0) > 0 then r.props.MaxDistance else SEEN) then
				continue
			end
			local size = r.props.CanvasSize or S.Vector2.new(800, 600)
			if r.props.SizingMode and r.props.SizingMode.Name == "PixelsPerStud" then
				size = S.Vector2.new(wide, high) * (r.props.PixelsPerStud or 50)
			end
			local w, h = math.clamp(math.round(size.X), 1, 4096), math.clamp(math.round(size.Y), 1, 4096)
			local laid = try(`the screen {r.props.Name}`, layout.lay, i, { size = S.Vector2.new(w, h), insets = { 0, 0, 0, 0 } })
			local picture = laid and try("its picture", function()
				return svg(shown.draw(laid, { w = w, h = h, insets = { 0, 0, 0, 0 } }, {}, {}))
			end)
			if picture ~= nil then
				say("q", placed(at), string.format("%.4f %.4f %.3f %.3f %d", wide, high, r.props.LightInfluence or 1, r.props.Brightness or 1, if r.props.AlwaysOnTop then 1 else 0), picture)
			end
		end
	end

	-- What a `Highlight` lights up (h): its parts, how they are filled and lined, and whether what stands before them hides it.
	local function highlights()
		for _, i in lit_up do
			local p = rec[i].props
			local fill, line = p.FillTransparency or 0.5, p.OutlineTransparency or 0
			local to = p.Adornee
			if to == nil or to == NIL then
				to = rec[i].parent
			end
			if rec[to] == nil or fill >= 0.99 and line >= 0.99 then
				continue
			end
			local parts = {}
			local function walk(k)
				if is_a(rec[k].class, "BasePart") then
					table.insert(parts, tostring(id_of(k)))
				end
				for _, kid in rec[k].kids do
					walk(kid)
				end
			end
			walk(to)
			say("h", if p.DepthMode and p.DepthMode.Name == "Occluded" then 1 else 0, `{tinted(p.FillColor or S.Color3.new(1, 0, 0))} {string.format("%.3f", fill)}`,
				`{tinted(p.OutlineColor or S.Color3.new(1, 1, 1))} {string.format("%.3f", line)}`, table.concat(parts, " "))
		end
	end

	-- The sun, by the clock of the place: which way it is, and how high.
	local lit, lit_by = "", ""
	-- What a place has that says nothing of its light, `baseplate` in compiler/src/project.rs: the owner's template.
	local GREY = S.Color3.fromRGB(70, 70, 70)
	local USUAL = {
		Brightness = 4, Ambient = GREY, OutdoorAmbient = GREY, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1,
		ShadowSoftness = 0.2, TimeOfDay = "14:30:00", FogStart = 0, FogEnd = 100000, ExposureCompensation = 0,
	}
	local USUAL_KIDS = {
		"Atmosphere.Density=0.3", "Atmosphere.Offset=0.25", "Atmosphere.Color=0.780 0.780 0.780",
		"Atmosphere.Decay=0.416 0.439 0.490", "Atmosphere.Glare=0", "Atmosphere.Haze=0", "BloomEffect.Intensity=1",
		"BloomEffect.Size=24", "BloomEffect.Threshold=2", "SunRaysEffect.Intensity=0.01", "SunRaysEffect.Spread=0.1",
	}
	local function sun(side)
		local r = rec[side.services.Lighting]
		if #r.kids == 0 then
			-- As the template would: what the game sets itself stays.
			for name, value in USUAL do
				if r.props[name] == nil and not (name == "TimeOfDay" and r.props.ClockTime ~= nil) then
					r.props[name] = value
				end
			end
		end
		local clock = r.props.ClockTime
		if clock == nil then
			local h, m = string.match(tostring(r.props.TimeOfDay or "14:00:00"), "(%d+):(%d+)")
			clock = (tonumber(h) or 14) + (tonumber(m) or 0) / 60
		end
		local now = string.format("%.2f %.1f", clock, r.props.GeographicLatitude or 0)
		local q, none = r.props, S.Color3.new(0, 0, 0)
		local list = {}
		local function put(name: string, ...)
			table.insert(list, `{name}={table.concat({ ... }, " ")}`)
		end
		put("Ambient", tinted(q.Ambient or none))
		put("OutdoorAmbient", tinted(q.OutdoorAmbient or none))
		put("ColorShift_Top", tinted(q.ColorShift_Top or none))
		put("ColorShift_Bottom", tinted(q.ColorShift_Bottom or none))
		put("FogColor", tinted(q.FogColor or none))
		for _, name in { "Brightness", "FogStart", "FogEnd", "ExposureCompensation", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ShadowSoftness" } do
			put(name, string.format("%.4f", if name == "ShadowSoftness" then q[name] or 0.2 else I.get(side.services.Lighting, r, name)))
		end
		put("GlobalShadows", if q.GlobalShadows == false then "0" else "1")
		local way = I.methods.GetSunDirection(side.services.Lighting)
		put("Sun", string.format("%.5f %.5f %.5f", way.X, way.Y, way.Z))
		for _, k in r.kids do
			local one = rec[k]
			if one.props.Enabled == false then
				continue
			end
			for _, name in ({
				Atmosphere = { "Density", "Offset", "Color", "Decay", "Glare", "Haze" },
				ColorCorrectionEffect = { "Brightness", "Contrast", "Saturation", "TintColor" },
				BloomEffect = { "Intensity", "Size", "Threshold" },
				SunRaysEffect = { "Intensity", "Spread" },
				Sky = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" },
			})[one.class.name] or {} do
				local value = I.get(k, one, name)
				put(`{one.class.name}.{name}`, if type(value) == "number" then string.format("%.4f", value) elseif S.typeof(value) == "Color3" then tinted(value) else tostring(value))
			end
		end
		if #r.kids == 0 then
			table.move(USUAL_KIDS, 1, #USUAL_KIDS, #list + 1, list)
		end
		local all = table.concat(list, ";")
		if all ~= lit_by then
			lit_by = all
			say("Z", all)
		end
		if now ~= lit then
			lit = now
			say("D", now)
		end
	end

	-- The ground, when it changed: its corners with the slot each is of, its triangles, and what each slot looks like.
	local laid_at = {}
	local function ground(side)
		for k, i in { rec[side.services.Workspace].props.Terrain, rec[S.server_side.services.Workspace].props.Terrain } do
			local r = rec[i]
			if r.laid == nil or laid_at[i] == r.changed then
				continue
			end
			laid_at[i] = r.changed
			local at, slot_of, threes, slots, whole = S.ground_shape(i)
			-- Millions of short words at once are gigabytes, so each thousand is joined at once.
			local function joined(n: number, word: (number) -> string): string
				local all, some = {}, {}
				for k = 1, n do
					table.insert(some, word(k))
					if #some == 1000 or k == n then
						table.insert(all, table.concat(some, ","))
						table.clear(some)
					end
				end
				return table.concat(all, ",")
			end
			local words = joined(#at, function(n)
				return string.format("%.3f %.3f %.3f %d", at[n].x, at[n].y, at[n].z, slot_of[n])
			end)
			local faces = joined(#threes // 3, function(n)
				return `{threes[3 * n - 2] - 1} {threes[3 * n - 1] - 1} {threes[3 * n] - 1}`
			end)
			local looks = {}
			for slot, one in slots do
				table.insert(looks, `{slot} {one[1].Name} {one[2]} {tinted(one[3])}`)
			end
			say("H", k, words, faces, table.concat(looks, ","), if whole then "1" else "0")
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

	-------------------------------------------------------------------
	-- What flies: how an emitter is set (F), again when that changes, how fast its time runs (k), if not as ours, when it is gone (x), and what
	-- it let go (f): how many, within how long a time up to when, and from where. `watch.py` has the stand-in keep each `Emit` in `S.fumes`.
	-------------------------------------------------------------------

	local emitters = {}

	local function curve(keys, value: (any) -> string): string
		local out = {}
		for _, key in keys.Keypoints do
			table.insert(out, `{string.format("%.3f", key.Time)} {value(key)}`)
		end
		return table.concat(out, ",")
	end

	local function amount(key): string
		return string.format("%.4f %.4f", key.Value, key.Envelope or 0)
	end

	-- What isn't set is as Roblox makes it.
	local function set_as(p): string
		local flat = S.NumberSequence.new(0)
		local function span(range, a: number, b: number): string
			return if range then string.format("%.4f %.4f", range.Min, range.Max) else `{a} {b}`
		end
		local spread, falls = p.SpreadAngle or S.Vector2.zero, p.Acceleration or S.Vector3.zero
		local function named(value, usual: string): string
			return if value then value.Name else usual
		end
		return table.concat({
			curve(p.Color or S.ColorSequence.new(S.Color3.new(1, 1, 1)), function(key)
				return tinted(key.Value)
			end),
			curve(p.Size or S.NumberSequence.new(1), amount),
			curve(p.Transparency or flat, amount),
			curve(p.Squash or flat, amount),
			span(p.Lifetime, 5, 10),
			span(p.Speed, 5, 5),
			span(p.Rotation, 0, 0),
			span(p.RotSpeed, 0, 0),
			string.format("%.2f %.2f", spread.X, spread.Y),
			string.format("%.4f %.4f %.4f", falls.X, falls.Y, falls.Z),
			string.format("%.4f %.4f %.4f %.4f %.4f", p.Drag or 0, p.LightEmission or 0, p.LightInfluence or 0, p.Brightness or 1, p.ZOffset or 0),
			named(p.Orientation, "FacingCamera"),
			named(p.EmissionDirection, "Top"),
			`{named(p.FlipbookLayout, "None")} {named(p.FlipbookMode, "Loop")} {span(p.FlipbookFramerate, 1, 1)} {if p.FlipbookStartRandom then 1 else 0}`,
			tostring(p.Texture or p.TextureContent or "rbxasset://textures/particles/sparkles_main.dds"),
		}, ";")
	end

	-- A beam (L) as its two ends stand, and a trail (l) with all that it still leaves behind, both with how they are set.
	local function by_life(p): (string?, string)
		local shows = 1 - (p.LocalTransparencyModifier or 0)
		local most = 0
		for _, key in if p.Transparency then p.Transparency.Keypoints else {} do
			most = math.max(most, (1 - key.Value) * shows)
		end
		if p.Transparency ~= nil and most < 0.002 then
			return nil, ""
		end
		return curve(p.Color or S.ColorSequence.new(S.Color3.new(1, 1, 1)), function(key)
			return tinted(key.Value)
		end), curve(p.Transparency or S.NumberSequence.new(0.5), function(key)
			return string.format("%.4f", 1 - (1 - key.Value) * shows)
		end)
	end

	local function how(p, now: number): string
		local mode = if p.TextureMode then p.TextureMode.Name else "Stretch"
		return string.format(
			"%d %.4f %.4f %.4f %d %.4f %.4f %.4f", if p.FaceCamera then 1 else 0, p.LightEmission or 0, p.LightInfluence or 0,
			p.Brightness or 1, if mode == "Stretch" then 0 else 1, p.TextureLength or 1, (p.TextureSpeed or 1) * now, p.ZOffset or 0
		)
	end

	local function there(end_): any
		return if end_ == nil or end_ == NIL or rec[end_] == nil then nil else where_point(end_)
	end

	local trailed, ended = {}, {}
	local function beams(now: number)
		for _, i in ribbons do
			local p = rec[i].props
			local color, clear = by_life(p)
			if color == nil then
				continue
			end
			local picture = tostring(p.Texture or p.TextureContent or "")
			if rec[i].class.name == "Trail" then
				local points = {}
				for _, point in trailed[i] or {} do
					local a, b = point.a, point.b
					table.insert(points, string.format("%.3f %.3f %.3f %.3f %.3f %.3f %.4f %d", a.X, a.Y, a.Z, b.X, b.Y, b.Z, (now - point.at) / (p.Lifetime or 2), if point.begins then 1 else 0))
				end
				if #points > 1 then
					local wide = curve(p.WidthScale or S.NumberSequence.new(1), function(key)
						return string.format("%.4f", key.Value)
					end)
					say("l", table.concat(points, ","), color, clear, picture, how(p, 0), wide)
				end
				continue
			end
			local from, to = there(p.Attachment0), there(p.Attachment1)
			if from ~= nil and to ~= nil then
				say("L", placed(from), placed(to), string.format("%.4f %.4f %.4f %.4f %d", p.Width0 or 1, p.Width1 or 1, p.CurveSize0 or 0, p.CurveSize1 or 0, p.Segments or 10), color, clear, picture, how(p, now))
			end
		end
		table.clear(ribbons)
	end

	-- What a trail leaves is where its two ends were, so it is looked at also when nothing is written down.
	local function leave(now: number)
		for i in S.trails do
			local r = rec[i]
			if r == nil then
				S.trails[i], trailed[i], ended[i] = nil, nil, nil
				continue
			end
			local p, left = r.props, trailed[i] or {}
			trailed[i] = left
			while left[1] ~= nil and now - left[1].at > (p.Lifetime or 2) do
				table.remove(left, 1)
			end
			local a, b = there(p.Attachment0), there(p.Attachment1)
			if p.Enabled == false or a == nil or b == nil then
				ended[i] = true
				continue
			end
			table.insert(left, { a = a.Position, b = b.Position, at = now, begins = ended[i] })
			ended[i] = nil
		end
	end

	-- What `TimeScale` slows are the particles that fly already, too.
	local function pace_of(i): number
		local one = emitters[i] or { said = "" }
		emitters[i] = one
		local pace = rec[i].props.TimeScale or 1
		if pace ~= (one.pace or 1) then
			one.pace = pace
			say("k", id_of(i), string.format("%.4f", pace))
		end
		return pace
	end

	local function let_go(i, count: number, long: number, till: number)
		local parent = rec[i].parent
		if count == 0 or parent == nil or rec[parent] == nil then
			return
		end
		local p, from = rec[i].props, rec[parent]
		local at = if is_a(from.class, "BasePart") then from.props.CFrame else where_point(parent)
		if at == nil then
			return
		end
		pace_of(i)
		local one = emitters[i]
		local set = set_as(p)
		if set ~= one.said then
			one.said = set
			say("F", id_of(i), set)
		end
		local size = if is_a(from.class, "BasePart") then from.props.Size or vector.create(4, 1, 2) else S.Vector3.zero
		say("f", id_of(i), count, string.format("%.4f %.4f", long, till), placed(at), string.format("%.3f %.3f %.3f", size.X, size.Y, size.Z))
	end

	-- What flies all the time, a share for each look. One that is new flew before, as long as its particles live.
	local function flown(side, now: number)
		for i in emitters do
			if rec[i] ~= nil and rec[i].parent ~= nil then
				pace_of(i)
			else
				say("x", id_of(i))
				emitters[i] = nil
			end
		end
		for _, one in S.fumes do
			if one.side == side and rec[one.i] ~= nil then
				let_go(one.i, one.count, 0, film_time(one.at))
			end
		end
		table.clear(S.fumes)
		for _, i in flies do
			local p = rec[i].props
			local one = emitters[i] or { said = "" }
			emitters[i] = one
			local long = if one.now then now - one.now else math.min(now, if p.Lifetime then p.Lifetime.Max else 10)
			local due = (p.Rate or 20) * long * pace_of(i) + (one.due or 0)
			one.now, one.due = now, due % 1
			let_go(i, due // 1, long, now)
		end
		table.clear(flies)
	end

	-- The player's world as the camera of a request asks for it. A loose part, which the stand-in moves for nobody, is
	-- where the game put it, and a model of such parts is where its first one is. A soldier's skin goes with the part that
	-- holds his bones: without that the farm's second picture looked at the empty middle of its world.
	local function asked_of(workspace)
		local function place(i)
			local r = rec[i]
			if r.props.WatchedSkin ~= nil then
				for _, k in rec[r.parent].kids do
					for _, bone in rec[k].kids do
						if rec[bone].class.name == "Bone" and rec[k].props.CFrame then
							return rec[k].props.CFrame * lies_on(r.props)
						end
					end
				end
			end
			if is_a(r.class, "BasePart") then
				-- A soldier's meshes go where his `RootPart` goes, which stood at the middle of his file.
				local root = r.props.Anchored ~= true and r.parent and I.methods.FindFirstChild(r.parent, "RootPart")
				return if root and root ~= i then rec[root].props.CFrame * r.props.CFrame else r.props.CFrame
			end
			local ok, at = pcall(I.methods.GetPivot, i)
			if ok then
				return at
			end
			for _, k in r.kids do
				local its = if is_a(rec[k].class, "PVInstance") then place(k) else nil
				if its then
					return its
				end
			end
			return nil
		end
		return {
			FindFirstChild = function(_, name: string)
				local i = I.methods.FindFirstChild(workspace, name, true)
				local at = i and place(i)
				return at and { CFrame = at, IsA = function() return false end } or nil
			end,
		}
	end

	-- What has a picture in Roblox and none in ours was left out without a word: crypt's outlines, bullet marks, the screens in
	-- the F-16. Every class that is met is in one of these two lists, or its name goes into the record (Q), once a run.
	local DRAWN = {
		"BasePart", "Bone", "DataModelMesh", "SurfaceAppearance", "Light", "Beam", "Trail", "ParticleEmitter", "Highlight", "BillboardGui", "ScreenGui",
		"Frame", "ScrollingFrame", "CanvasGroup", "TextLabel", "TextButton", "TextBox", "ImageLabel", "ImageButton", "InputActionLabel",
		"UICorner", "UIGradient", "UIStroke", "UIScale", "Sky", "Atmosphere", "ColorCorrectionEffect", "BloomEffect", "SunRaysEffect",
	}
	local UNSEEN = {
		"Model", "Folder", "Configuration", "Camera", "Attachment", "Constraint", "JointInstance", "WeldConstraint", "NoCollisionConstraint",
		"LuaSourceContainer", "ValueBase", "Humanoid", "Animator", "AnimationController", "Animation", "Sound", "SoundGroup", "SoundEffect",
		"BodyMover", "Wire", "UILayout", "UIConstraint", "UIPadding", "UIFlexItem", "UIDragDetector", "InputContext", "InputAction", "InputBinding",
		"RemoteEvent", "UnreliableRemoteEvent", "RemoteFunction", "BindableEvent", "BindableFunction", "TouchTransmitter",
	}
	local kinds: { [any]: string } = {}
	local function kind_of(c): string
		local kind = kinds[c]
		if kind == nil then
			kind = if string.sub(c.name, 1, 5) == "Audio" then "unseen" else "passed over"
			for its, list in { drawn = DRAWN, unseen = UNSEEN } do
				for _, name in list do
					kind = if is_a(c, name) then its else kind
				end
			end
			kinds[c] = kind
		end
		return kind
	end

	local told_of = {}
	local function passed_over(side)
		local met = {}
		local function walk(list)
			for _, i in list do
				local r = rec[i]
				-- A mark and a screen are drawn on a block, and not yet on any other shape.
				local flat = r.class.name == "Decal" and is_block(rec[r.parent]) or r.class.name == "SurfaceGui" and (r.props.Enabled == false or under(r) ~= nil)
				if flat or kind_of(r.class) ~= "passed over" then
					walk(r.kids)
				elseif r.props.Enabled ~= false and r.props.Visible ~= false and (r.props.Transparency or 0) ~= 1 then
					local one = met[r.class.name] or { count = 0, name = tostring(r.props.Name or r.class.name) }
					one.count += 1
					met[r.class.name] = one
				end
			end
		end
		walk(rec[side.services.Workspace].kids)
		walk(rec[side.services.Lighting].kids)
		walk(rec[I.methods.FindFirstChildOfClass(side.player, "PlayerGui")].kids)
		for class, one in met do
			if not told_of[class] then
				told_of[class] = true
				say("Q", class, one.count, (string.gsub(one.name, "%s", " ")))
			end
		end
	end

	local seen_as = ""

	local function look(side, now: number)
		table.clear(billboards)
		table.clear(sheets)
		table.clear(lit_up)
		local camera = camera_of(side)
		-- A request to the PC may put the camera elsewhere than the game does (`job.py`).
		local own = camera.CFrame
		local put = S.eye and try("the request's camera", S.eye, asked_of(side.services.Workspace), S.CFrame, S.Vector3, now)
		if put then
			camera.CFrame, camera.FieldOfView = put, 70
		elseif S.eye and put == nil then
			say("N")
		end
		local size = camera.ViewportSize
		local eye = string.format("%s %.3f %d %d", placed(camera.CFrame), camera.FieldOfView, size.X, size.Y)
		if eye ~= seen_as then
			seen_as = eye
			say("C", eye)
		end
		try("the sun", sun, side)
		try("the ground", ground, side)
		try("the world", world, side.services.Workspace, now, camera.CFrame.Position)
		-- Whoever looks from elsewhere looks at the world, and not through what lies over the player's eyes.
		local said = if S.watch_bare then {} else screen(side)
		try("the signs", signs, side, said)
		try("the screens on things", screens, side, said)
		try("the highlights", highlights)
		look_for_new()
		try("the sounds", sounds, side)
		try("what flies", flown, side, now)
		try("the beams", beams, now)
		if S.still ~= nil then
			-- Its own `pcall` too: the server's ends the test at whatever the server doesn't know.
			local env = { game = side.game, workspace = side.services.Workspace, pcall = pcall }
			setmetatable(env, { __index = function(_, k)
				return if S[k] ~= nil then S[k] else getfenv(0)[k]
			end })
			setfenv(S.still, env)(function(line)
				say("still", line)
			end)
		end
		if put then
			camera.CFrame = own
		end
		local all = table.concat(said, " ~~ ")
		if all ~= last_words then
			last_words = all
			say("W", all)
		end
	end

	-- The looks that somebody asks for, each by how many come before it. Without a list, all of them.
	local asked, zero = nil, nil
	local function is_asked(n: number): number?
		if zero == nil and not S.from then
			zero = n
		end
		if asked == nil and zero ~= nil then
			asked = {}
			for k, at in S.asked do
				asked[zero + math.round(at / (EVERY * I.FRAME))] = k
			end
		end
		return asked and asked[n]
	end

	-- The drawer's first picture takes 5 seconds longer than any other, since all pictures and shapes have to come to it. So it
	-- gets one look early (a), which nobody sees, and makes ready while the game plays on.
	local WARM = 3 -- seconds
	local warmed = false

	-- The look of this moment, and which of those that somebody asked for it is.
	local function written(side, which: number?)
		local now = (I.frame() - begun) * I.FRAME
		say("T", string.format("%.2f", now), if side.gap then `{side.gap[1]} {side.gap[2]}` else "")
		-- What Roblox can't be asked here stops the writing down of that thing, never the game.
		local gap = side.gap
		side.gap = gap or { "", "" }
		I.on(side, look, side, now)
		side.gap = gap
		-- A film's looks are ten a second: one in ten is enough there. In a window nobody hears it, and it takes 10 ms of a step.
		if not live and (which ~= nil or not S.asked and (I.frame() - begun) % 60 == 0) then
			try("what is passed over", passed_over, side)
		end
		if which ~= nil then
			-- So many letters push the whole look out of Luau's hands, so that it is drawn while the game goes on.
			say("A", which, string.rep(" ", 4096))
		end
	end

	-- For whoever plays (`hands.luau`): the game stands still, and this is what they see.
	function S.look_now(which: number)
		written(sides.all[1], which)
	end

	return function()
		local side = sides.all[1]
		if side == nil or not side.started then
			return
		end
		if begun == nil then
			begun = I.frame()
			layout = S.layout()
			shown = require("./shown")(S, function()
				return false
			end)
		end
		-- For `faults.py`, which finds a jump of the picture: the eye in every frame.
		local at = camera_of(side).CFrame.Position
		say("P", string.format("%.3f %.3f %.3f", at.X, at.Y, at.Z))
		if (I.frame() - begun) % EVERY ~= 0 then
			return
		end
		try("the trails", leave, (I.frame() - begun) * I.FRAME)
		local which = if S.asked then is_asked((I.frame() - begun) // EVERY) else nil
		if S.asked and which == nil and not warmed and not S.still and (I.frame() - begun) * I.FRAME >= WARM then
			warmed = true
			written(side, nil)
			say("a", string.rep(" ", 4096))
			return
		end
		-- The look before each of them too: so whoever draws knows what moves.
		if S.asked and which == nil and not is_asked((I.frame() - begun) // EVERY + 1) then
			say("T", string.format("%.2f", (I.frame() - begun) * I.FRAME), if side.gap then `{side.gap[1]} {side.gap[2]}` else "")
			return
		end
		written(side, which)
	end
end
