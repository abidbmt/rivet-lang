--!nocheck
-- Marks every mesh of the game's own files with where it is in them, so that whoever draws finds its shape: the model's
-- place in Rivet's folder, the names above it, and which of those with the same names it is. One of a model with
-- bones that a mesh of its own carries is `skin`.
-- Gives how large each is by its name, for a `SpecialMesh` that shows one, which knows only how many times as large.
return function(rec, kept)
	local sizes = {}
	for _, file in rec[kept].kids do
		local model = string.match(rec[file].props.Name, "^ReplicatedStorage/Rivet/(.+)$")
		if model == nil then
			continue
		end
		local seen = {}
		-- The part whose bones they are, if it has any.
		local boned = nil
		local function bones(list)
			for _, i in list do
				if rec[i].class.name == "Bone" then
					boned = boned or rec[rec[i].parent].props.CFrame
				end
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
					local shape = `{model}|{string.sub(own, 2)}|{seen[own]}`
					sizes[shape] = r.props.Size
					r.props.MeshId = if boned then `skin:{shape}` else shape
					-- Where `Clone` takes it along.
					r.props.WatchedSkin = if boned then shape else nil
					r.props.WatchedAt = if boned then boned:Inverse() * r.props.CFrame else nil
					-- How wide it is there, since a copy may be made smaller, and its place in it with it.
					r.props.WatchedWide = if boned then r.props.Size.X else nil
					-- And its picture, which a shape that the game makes itself may wear a copy of.
					for _, worn in r.kids do
						if rec[worn].class.name == "SurfaceAppearance" then
							rec[worn].props.WatchedAs = shape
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
	return sizes
end
