--!nocheck
-- Writes down everything that a player sees in this moment, on real Roblox, so that `look/` can draw the very same one
-- (`tools/still.py`). `put` gets each line. A kind of part is told once, and then each part by its kind, its place, its
-- size and its color; a skeleton by how far each bone is from where it rests.
return function(put: (string) -> ())
	local Replicated = game:GetService("ReplicatedStorage")
	local camera = workspace.CurrentCamera
	local function placed(at: CFrame): string
		local r, u = at.RightVector, at.UpVector
		return string.format("%.3f %.3f %.3f %.4f %.4f %.4f %.4f %.4f %.4f", at.X, at.Y, at.Z, r.X, r.Y, r.Z, u.X, u.Y, u.Z)
	end

	-- The shapes of the game's own files, by the names above them, as `seen-files.luau` counts them.
	-- And where each lies from the part whose bones move it, since the stand-in server knows no weld.
	local shapes: { [string]: string } = {}
	local lies = {}
	local rivet = Replicated:FindFirstChild("Rivet")
	for _, of in if rivet then rivet:GetChildren() else {} do
		for _, model in of:GetChildren() do
			local seen = {}
			local bone = model:FindFirstChildWhichIsA("Bone", true)
			local function walk(one: Instance, path: string)
				for _, k in one:GetChildren() do
					local own = if path == "" then k.Name else `{path}/{k.Name}`
					if k:IsA("MeshPart") then
						seen[own] = (seen[own] or 0) + 1
						shapes[k.MeshId] = shapes[k.MeshId] or `{of.Name}/{model.Name}|{own}|{seen[own]}`
						if bone and bone.Parent:IsA("BasePart") then
							lies[k.MeshId] = { at = bone.Parent.CFrame:ToObjectSpace(k.CFrame), wide = k.Size.X }
						end
					end
					walk(k, own)
				end
			end
			walk(model, "")
		end
	end

	put("C " .. placed(camera.CFrame) .. string.format(" %.3f %d %d", camera.FieldOfView, camera.ViewportSize.X, camera.ViewportSize.Y))

	local function clear(part): number
		return 1 - (1 - part.Transparency) * (1 - part.LocalTransparencyModifier)
	end
	local function mesh(part): string
		return if not part:IsA("MeshPart") then "" else shapes[part.MeshId] or (if part.MeshId == "" then "made" else part.MeshId)
	end

	-- The pictures it wears, by their ids on Roblox, in the order of `seen.luau`.
	local function worn(wears): string
		local ids = {}
		for n, name in if wears then { "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap" } else {} do
			local _, from = pcall(function()
				local content = wears[name .. "Content"]
				return if type(content) == "string" then content else content.Uri
			end)
			ids[n] = string.match(tostring(from), "%d+$") or ""
		end
		return table.concat(ids, ",")
	end

	-- Whoever has bones: the part they hang on, and the skins beside it.
	local skins, bones = {}, {}
	local parts = {}
	for _, one in workspace:GetDescendants() do
		if one:IsA("BasePart") and one ~= workspace.Terrain then
			table.insert(parts, one)
			if one:FindFirstChildWhichIsA("Bone") then
				local moved = {}
				local function walk(up: Instance, on: CFrame, still: CFrame)
					for _, bone in up:GetChildren() do
						if bone:IsA("Bone") then
							local rests = still * bone.CFrame
							local at = on * bone.CFrame * bone.Transform
							table.insert(moved, `{bone.Name} {placed(at * rests:Inverse())}`)
							walk(bone, at, rests)
						end
					end
				end
				walk(one, one.CFrame, one.CFrame)
				for _, skin in if one.Parent then one.Parent:GetChildren() else {} do
					if skin:IsA("MeshPart") and shapes[skin.MeshId] and skin ~= one then
						skins[skin] = { moved = moved, on = one }
					end
				end
			end
		end
	end

	local kinds, count = {}, 0
	for i, part in parts do
		-- Rivet's stand-in server doesn't know where everything is.
		local known, at = pcall(function()
			return part.CFrame
		end)
		local skin = skins[part]
		if not known and skin then
			local like = lies[part.MeshId]
			known, at = true, skin.on.CFrame * (like.at + like.at.Position * (part.Size.X / like.wide - 1))
		end
		if not known or clear(part) >= 0.99 then
			continue
		end
		local shape = if part:IsA("Part") then part.Shape.Name elseif part:IsA("MeshPart") then "Mesh" else part.ClassName
		local wears = part:FindFirstChildWhichIsA("SurfaceAppearance")
		local size = part.Size
		local under = part:FindFirstChildWhichIsA("DataModelMesh")
		if under then
			size *= under.Scale
			shape = if under:IsA("SpecialMesh") then under.MeshType.Name else shape
		end
		local kind = table.concat({ shape, mesh(part), part.Material.Name, part.Name, if part.CastShadow then "1" else "0", part.MaterialVariant, string.format("%.2f", part.Reflectance), worn(wears) }, "\t")
		if kinds[kind] == nil then
			count += 1
			kinds[kind] = count
			put(`K {count}\t{kind}`)
		end
		local color = if wears then wears.Color else part.Color
		put(string.format("%s %d %s %.4f %.4f %.4f %.3f %.3f %.3f %.2f", if skin then "J" else "P", kinds[kind], placed(at), size.X, size.Y, size.Z, color.R, color.G, color.B, clear(part)))
		if skin then
			-- A soldier's mesh and his gun hang on the same bones, which are told once.
			if bones[skin.on] == nil then
				bones[skin.on] = i
				for _, bone in skin.moved do
					put(`B {i} {bone}`)
				end
			end
			put(`H {bones[skin.on]}`)
		end
	end
	put("END")
end
