--!nocheck
-- What the first player's side holds, whole, every ten seconds: each part with where it stands, its shape and what it
-- does, and how many of everything else. `weigh.py` puts it in `seen.luau`'s place and weighs what it prints.

local EVERY = 600 -- frames

return function(S, sides)
	local I = S.inside
	local rec, NIL, is_a = I.rec, I.NIL, I.is_a
	local begun = nil
	local ids, count = {}, 0

	local function say(kind: string, ...)
		print(`\1{kind}\t{table.concat({ ... }, "\t")}`)
	end

	local function part(i, r)
		local props = r.props
		local at, size = props.CFrame, props.Size or vector.create(4, 1, 2)
		if at == nil then
			return
		end
		if ids[i] == nil then
			count += 1
			ids[i] = count
		end
		local clear = 1 - (1 - (props.Transparency or 0)) * (1 - (props.LocalTransparencyModifier or 0))
		local shape = if r.class.name == "Part" then (props.Shape and props.Shape.Name or "Block") elseif r.class.name == "MeshPart" then "Mesh" else r.class.name
		local p, x, y, z = at.Position, at.RightVector, at.UpVector, at.LookVector
		say("P", ids[i], string.format("%.4f %.4f %.4f %.5f %.5f %.5f %.5f %.5f %.5f %.5f %.5f %.5f", p.X, p.Y, p.Z, x.X, x.Y, x.Z, y.X, y.Y, y.Z, -z.X, -z.Y, -z.Z),
			string.format("%.4f %.4f %.4f", size.X, size.Y, size.Z), shape, tostring(props.MeshId or ""), props.Material and props.Material.Name or "Plastic",
			string.format("%.2f", clear), if props.CastShadow == false then 0 else 1, if props.CanCollide == false then 0 else 1, (string.gsub(props.Name, "%s", " ")))
	end

	-- A lamp hangs on a part, or on an attachment of one.
	local function lamp(i, r)
		if r.props.Shadows ~= true or r.props.Enabled == false then
			return
		end
		local up, at = r.parent, S.CFrame.identity
		while up ~= NIL and rec[up] ~= nil do
			at = (rec[up].props.CFrame or S.CFrame.identity) * at
			if is_a(rec[up].class, "BasePart") then
				say("S", string.format("%.2f %.2f %.2f", at.Position.X, at.Position.Y, at.Position.Z), r.props.Range or 8)
				return
			end
			up = rec[up].parent
		end
	end

	local function look(side)
		local light = rec[side.services.Lighting].props
		local h, m = string.match(tostring(light.TimeOfDay or "14:00:00"), "(%d+):(%d+)")
		say("L", light.ClockTime or tonumber(h) + tonumber(m) / 60, light.GeographicLatitude or 0)
		local kinds = {}
		local function walk(list)
			for _, i in list do
				local r = rec[i]
				kinds[r.class.name] = (kinds[r.class.name] or 0) + 1
				if is_a(r.class, "BasePart") then
					part(i, r)
				elseif is_a(r.class, "Light") then
					lamp(i, r)
				end
				walk(r.kids)
			end
		end
		-- The copies that `rivet.loading` draws while it is dark are no part of the game.
		local kids = {}
		for _, i in rec[side.services.Workspace].kids do
			if rec[i].props.Name ~= "Loaded" then
				table.insert(kids, i)
			end
		end
		walk(kids)
		for name, count in kinds do
			say("K", name, count)
		end
	end

	return function()
		local side = sides.all[1]
		if side == nil or not side.started then
			return
		end
		begun = begun or I.frame()
		if (I.frame() - begun) % EVERY ~= EVERY - 1 then
			return
		end
		say("T", string.format("%.2f", (I.frame() - begun) * I.FRAME))
		local gap = side.gap
		side.gap = gap or { "", "" }
		local ok, why = pcall(I.on, side, look, side)
		if not ok then
			say("!", (string.gsub(tostring(why), "%s+", " ")))
		end
		side.gap = gap
		say("E")
	end
end
