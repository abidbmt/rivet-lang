--!nocheck
-- Marks every mesh of the game's own files with where it is in them, so that `draw.js` finds its shape: the model's
-- place in Rivet's folder, the names above it, and which of those with the same names it is. One of a model with
-- bones that a mesh of its own carries is `skin`.
return function(rec, kept)
	for _, file in rec[kept].kids do
		local model = string.match(rec[file].props.Name, "^ReplicatedStorage/Rivet/(.+)$")
		if model == nil then
			continue
		end
		local seen = {}
		local boned = false
		local function bones(list)
			for _, i in list do
				boned = boned or rec[i].class.name == "Bone"
				bones(rec[i].kids)
			end
		end
		bones(rec[file].kids)
		local function walk(i, path: string)
			for _, k in rec[i].kids do
				local r = rec[k]
				local own = `{path}/{r.props.Name}`
				if r.class.name == "MeshPart" then
					seen[own] = (seen[own] or 0) + 1
					r.props.MeshId = if boned then "skin" else `{model}|{string.sub(own, 2)}|{seen[own]}`
					-- And its picture, which a shape that the game makes itself may wear a copy of.
					for _, worn in r.kids do
						if rec[worn].class.name == "SurfaceAppearance" then
							rec[worn].props.WatchedAs = r.props.MeshId
						end
					end
				end
				walk(k, own)
			end
		end
		for _, top in rec[file].kids do
			walk(top, "")
		end
	end
end
