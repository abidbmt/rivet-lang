--!nocheck
-- What `senses.py` measures, written down in every frame while a game's test runs on Rivet's stand-in server: the
-- eye, the joints of every skeleton within 45 metres of it, and each sound as it begins, changes and is stopped.
-- `watch.py` puts it beside the stand-in. A line begins with a sign no game prints, then one letter for what it is.

local NEAR = 160 -- studs

return function(S, sides)
	local I = S.inside
	local rec, NIL, is_a = I.rec, I.NIL, I.is_a

	local function say(kind: string, ...)
		print(`\1{kind}\t{table.concat({ ... }, "\t")}`)
	end
	local function three(p): string
		return string.format("%.4f %.4f %.4f", p.X, p.Y, p.Z)
	end

	local ids, count = {}, 0
	local function id_of(i): (number, boolean)
		if ids[i] then
			return ids[i], false
		end
		count += 1
		ids[i] = count
		return count, true
	end

	local function bones(r)
		local names, places = {}, {}
		local function walk(kids, on)
			for _, k in kids do
				local bone = rec[k]
				if bone.class.name == "Bone" then
					local at = on * (bone.props.CFrame or S.CFrame.identity) * (bone.props.Transform or S.CFrame.identity)
					table.insert(names, bone.props.Name)
					table.insert(places, three(at.Position))
					-- Which way a soldier's rifle points: one stud ahead of the bone that carries it.
					if bone.props.Name == "Gun" then
						table.insert(names, "Muzzle")
						table.insert(places, three(at * S.Vector3.new(0, 0, -1)))
					end
					walk(bone.kids, at)
				end
			end
		end
		walk(r.kids, r.props.CFrame)
		return names, places
	end

	-- Where the attachment or part is that a sound hangs in, or nil for one in the player's own head.
	local function place_of(i)
		local p = rec[i] and rec[i].parent
		while p ~= nil and p ~= NIL and rec[p] do
			local r = rec[p]
			if r.class.name == "Attachment" then
				return r.props.WorldPosition or (r.props.CFrame or S.CFrame.identity).Position
			elseif is_a(r.class, "BasePart") then
				return r.props.CFrame.Position
			end
			p = r.parent
		end
		return nil
	end

	local told, loud = 0, {}
	local function sounds(side)
		for i = told + 1, #S.heard do
			local h = S.heard[i]
			if h.side == side then
				local id = id_of(h.i)
				if h.stops then
					say("X", id)
				else
					local place = place_of(h.i)
					local stretch = string.format("%.4f %.4f %.4f %.5f", h.region.Min, h.region.Max, h.speed, h.volume)
					say("S", id, string.format("%.4f", h.at + 4294967296), h.asset, stretch, h.loops and "loops" or "once", place and three(place) or "-")
					loud[h.i] = h.volume
				end
			end
		end
		told = #S.heard
		for i, was in loud do
			local volume = rec[i] and rec[i].props.Volume
			if volume ~= nil and volume ~= was then
				loud[i] = volume
				say("V", (id_of(i)), string.format("%.5f", volume))
			end
		end
	end

	local function look(side)
		local world = side.services.Workspace
		local camera = rec[world].props.CurrentCamera
		local eye = camera and rec[camera].props.CFrame or S.CFrame.identity
		say("E", three(eye.Position), three(eye.RightVector), three(eye.UpVector), tostring(rec[world].props.Name))
		local function walk(list)
			for _, i in list do
				local r = rec[i]
				if is_a(r.class, "BasePart") and r.props.CFrame ~= nil and #r.kids > 0
					and vector.magnitude(r.props.CFrame.Position - eye.Position) < NEAR then
					local names, places = bones(r)
					if #names > 8 then
						local id, new = id_of(i)
						if new then
							say("N", id, table.concat(names, " "))
						end
						say("J", id, table.concat(places, " "))
					end
				end
				walk(r.kids)
			end
		end
		walk(rec[world].kids)
		sounds(side)
	end

	return function()
		local side = sides.all[1]
		if side == nil or not side.started then
			return
		end
		say("T", I.frame())
		local gap = side.gap
		side.gap = gap or { "", "" }
		local ok, why = pcall(I.on, side, look, side)
		if not ok then
			say("!", (string.gsub(tostring(why), "%s+", " ")))
		end
		side.gap = gap
	end
end
