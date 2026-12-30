--!nocheck
-- For `alone.py`: which Instances of the first player's world are the thing that somebody wants to see alone, and how
-- large it is in each look. Without a name it says what there is. `flies` is no Instance's name but a puff: what emitters
-- let go within a few studs from the second on that was asked for.
return function(S, asked)
	local rec, is_a = nil, nil
	local wanted = asked.name and string.lower(asked.name)
	local chosen, looks = nil, 0
	local REACH = 5

	local function matches(r): boolean
		return string.match(string.lower(tostring(r.props.Name or r.class.name)), wanted) ~= nil
	end

	local function shows(r): boolean
		return 1 - (1 - (r.props.Transparency or 0)) * (1 - (r.props.LocalTransparencyModifier or 0)) < 0.99
	end

	-- Whether a skin shows that these bones carry.
	local function is_worn(root): boolean
		for _, k in rec[root.parent].kids do
			if rec[k].props.WatchedSkin ~= nil and shows(rec[k]) then
				return true
			end
		end
		return false
	end

	-- The corners of a box around all that shows of it. What flies or shines has none of its own: its place counts.
	local function box_of(i, box)
		local function count(at, x: number, y: number, z: number)
			local half = vector.create(
				math.abs(at.RightVector.X) * x + math.abs(at.UpVector.X) * y + math.abs(at.LookVector.X) * z,
				math.abs(at.RightVector.Y) * x + math.abs(at.UpVector.Y) * y + math.abs(at.LookVector.Y) * z,
				math.abs(at.RightVector.Z) * x + math.abs(at.UpVector.Z) * y + math.abs(at.LookVector.Z) * z
			) / 2
			local p = vector.create(at.Position.X, at.Position.Y, at.Position.Z)
			box.least = if box.least then vector.min(box.least, p - half) else p - half
			box.most = if box.most then vector.max(box.most, p + half) else p + half
		end
		local root = nil
		local function walk(i, on)
			local r = rec[i]
			if is_a(r.class, "BasePart") then
				on = r.props.CFrame or on
				root = on
				if on ~= nil and shows(r) and string.sub(r.props.MeshId or "", 1, 5) ~= "skin:" then
					local size = r.props.Size or vector.create(4, 1, 2)
					count(on, size.X, size.Y, size.Z)
				end
			elseif r.class.name == "Bone" and on ~= nil then
				on = on * (r.props.CFrame or S.CFrame.identity) * (r.props.Transform or S.CFrame.identity)
				box.faces = box.faces or root.LookVector
				count(on, 0.5, 0.5, 0.5)
				if r.props.Name == "Head" then
					-- A skull ends well over the joint it turns on.
					box.most = vector.max(box.most, vector.create(box.most.x, on.Position.Y + 1.1, box.most.z))
				end
			elseif is_a(r.class, "Attachment") and on ~= nil then
				on = on * (r.props.CFrame or S.CFrame.identity)
			elseif (r.class.name == "ParticleEmitter" or is_a(r.class, "Light") or r.class.name == "Beam") and on ~= nil then
				count(on, 0.5, 0.5, 0.5)
			end
			local bare = #r.kids > 0 and is_a(r.class, "BasePart") and rec[r.kids[1]].class.name == "Bone" and not is_worn(r)
			for _, k in r.kids do
				if not bare or rec[k].class.name ~= "Bone" then
					walk(k, on)
				end
			end
		end
		-- What hangs on a part begins where the part is.
		local on, up = nil, rec[i].parent
		while up ~= nil and on == nil do
			on = if is_a(rec[up].class, "BasePart") then rec[up].props.CFrame else nil
			up = rec[up].parent
		end
		walk(i, on)
		return box
	end

	-- The places at which something was let go since the last look, the nearest to the player first.
	local function puffs(top, eye, where_point)
		local places = {}
		for _, one in S.fumes do
			local up = rec[one.i] and rec[one.i].parent
			local on = up and rec[up] and (if is_a(rec[up].class, "BasePart") then rec[up].props.CFrame else where_point(up))
			while up ~= nil and up ~= top do
				up = rec[up] and rec[up].parent
			end
			if up ~= nil and on ~= nil then
				local at = vector.create(on.Position.X, on.Position.Y, on.Position.Z)
				local place = nil
				for _, other in places do
					if vector.magnitude(other.at - at) < REACH then
						place = other
					end
				end
				if place == nil then
					place = { at = at, off = vector.magnitude(at - eye), all = {} }
					table.insert(places, place)
				end
				table.insert(place.all, one)
			end
		end
		table.sort(places, function(a, b)
			return a.off < b.off
		end)
		return places
	end

	-- Only the puff at one place flies, and it is where it began.
	local function puff(top, eye, now: number, where_point)
		local places, kept = puffs(top, eye, where_point), {}
		if chosen == nil and now >= asked.from and places[asked.which] then
			chosen = places[asked.which].at
		end
		for _, place in places do
			if chosen ~= nil and vector.magnitude(place.at - chosen) < REACH then
				table.move(place.all, 1, #place.all, #kept + 1, kept)
			end
		end
		table.clear(S.fumes)
		table.move(kept, 1, #kept, 1, S.fumes)
		if chosen ~= nil then
			local a, b = chosen - vector.one / 2, chosen + vector.one / 2
			print(string.format("\1b\t%.3f %.3f %.3f %.3f %.3f %.3f\tflies\t", a.x, a.y, a.z, b.x, b.y, b.z))
		end
		return {}
	end

	-- Once a second, since things come and go.
	local function list(top)
		print("\1N")
		local names = {}
		local function walk(i, path: string)
			for _, k in rec[i].kids do
				local r = rec[k]
				local name = tostring(r.props.Name or r.class.name)
				local counts = is_a(r.class, "BasePart") or is_a(r.class, "Model") or r.class.name == "ParticleEmitter" or r.class.name == "Folder"
				if counts and r.class.name ~= "Terrain" then
					local key = `{path}\t{name}\t{r.class.name}`
					local one = names[key] or { count = 0, size = nil }
					names[key] = one
					one.count += 1
					if one.size == nil then
						local box = box_of(k, {})
						one.size = if box.least then box.most - box.least else vector.zero
					end
				end
				if #r.kids > 0 and r.class.name ~= "MeshPart" then
					walk(k, if path == "" then name else `{path}/{name}`)
				end
			end
		end
		walk(top, "")
		for key, one in names do
			print(`\1n\t{one.count}\t{string.format("%.1f %.1f %.1f", one.size.x, one.size.y, one.size.z)}\t{key}`)
		end
	end

	-- Those to draw at this moment. The one nearest to the player, as long as it is there; then the next one.
	return function(top, eye, now: number, where_point)
		rec, is_a = S.inside.rec, S.inside.is_a
		if wanted == "flies" then
			return puff(top, eye, now, where_point)
		end
		if wanted == nil then
			if looks % 20 == 0 then
				list(top)
			end
			looks += 1
			for _, place in puffs(top, eye, where_point) do
				print(`\1n\t{#place.all}\t1 1 1\t\tflies\t{math.round(place.off)} studs away`)
			end
			return {}
		end
		if chosen ~= nil then
			for k = #chosen, 1, -1 do
				if rec[chosen[k]] == nil or rec[chosen[k]].parent == nil then
					table.remove(chosen, k)
				end
			end
		end
		if chosen == nil or #chosen == 0 then
			local found = {}
			local function walk(i)
				for _, k in rec[i].kids do
					if matches(rec[k]) then
						local box = box_of(k, {})
						if box.least ~= nil then
							table.insert(found, { i = k, off = vector.magnitude((box.least + box.most) / 2 - eye) })
						end
					else
						walk(k)
					end
				end
			end
			walk(top)
			table.sort(found, function(a, b)
				return a.off < b.off
			end)
			chosen = {}
			for n = asked.which, math.min(asked.which + asked.count - 1, #found) do
				table.insert(chosen, found[n].i)
			end
		end
		local box = {}
		for _, i in chosen do
			box_of(i, box)
		end
		if box.least ~= nil then
			-- A body with bones has a front.
			local faces = if box.faces then string.format("%.3f %.3f", box.faces.X, box.faces.Z) else ""
			print(string.format("\1b\t%.3f %.3f %.3f %.3f %.3f %.3f\t%s\t%s", box.least.x, box.least.y, box.least.z, box.most.x, box.most.y, box.most.z,
				tostring(rec[chosen[1]].props.Name), faces))
		end
		return chosen
	end
end
