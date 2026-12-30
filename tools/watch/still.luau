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

	-- A move is about the world's middle. Of a man 700 metres from there, one more in the fourth place of a turn is 7 cm: the
	-- evening's soldiers stood otherwise than in Roblox.
	local function moves(at: CFrame): string
		local r, u = at.RightVector, at.UpVector
		return string.format("%.4f %.4f %.4f %.8f %.8f %.8f %.8f %.8f %.8f", at.X, at.Y, at.Z, r.X, r.Y, r.Z, u.X, u.Y, u.Z)
	end

	-- The shapes of the game's own files, by the names above them, as `seen-files.luau` counts them.
	-- And where each lies from the part whose bones move it, since the stand-in server knows no weld.
	local shapes: { [string]: string } = {}
	local lies = {}
	-- How large each is in its file, for a `SpecialMesh`, which knows only how many times as large it shows it.
	local large: { [string]: Vector3 } = {}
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
						local known, size = pcall(function()
							return k.MeshSize
						end)
						large[k.MeshId] = if known then size else k.Size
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

	-- The light, and what the game does to the whole picture, such as the paler one of somebody under fire.
	local function said(value): string
		return if type(value) == "number" then string.format("%.4f", value) elseif typeof(value) == "Color3" then string.format("%.3f %.3f %.3f", value.R, value.G, value.B) elseif type(value) == "boolean" then (if value then "1" else "0") else tostring(value)
	end
	-- Rivet's stand-in server doesn't know what a place's template sets: then `seen.luau` says all of it.
	pcall(function()
		local light, all = game:GetService("Lighting"), {}
		for _, name in { "Ambient", "OutdoorAmbient", "ColorShift_Top", "ColorShift_Bottom", "FogColor", "Brightness", "FogStart", "FogEnd", "ExposureCompensation", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ShadowSoftness", "GlobalShadows" } do
			table.insert(all, `{name}={said((light :: any)[name])}`)
		end
		local way = light:GetSunDirection()
		table.insert(all, string.format("Sun=%.5f %.5f %.5f", way.X, way.Y, way.Z))
		for _, over in { light, camera } :: { Instance } do
			for _, one in over:GetChildren() do
				local names = ({
					Atmosphere = { "Density", "Offset", "Color", "Decay", "Glare", "Haze" },
					ColorCorrectionEffect = { "Brightness", "Contrast", "Saturation", "TintColor" },
					BloomEffect = { "Intensity", "Size", "Threshold" },
					SunRaysEffect = { "Intensity", "Spread" },
					BlurEffect = { "Size" },
					DepthOfFieldEffect = { "FarIntensity", "FocusDistance", "InFocusRadius", "NearIntensity" },
					Sky = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" },
				})[one.ClassName]
				if names and not (one:IsA("PostEffect") and not one.Enabled) then
					for _, name in names do
						table.insert(all, `{one.ClassName}.{name}={said((one :: any)[name])}`)
					end
				end
			end
		end
		put("Z " .. table.concat(all, ";"))
	end)

	-- Every lamp that is on. Rivet's stand-in server doesn't know where everything is.
	for _, lamp in workspace:GetDescendants() do
		if not lamp:IsA("Light") or not lamp.Enabled then
			continue
		end
		pcall(function()
			local on: any = lamp.Parent
			local at: CFrame = if on:IsA("Attachment") then on.WorldCFrame else on.CFrame
			local face = if lamp:IsA("PointLight") then "Front" else (lamp :: any).Face.Name
			local out = if face == "Bottom" then -at.UpVector elseif face == "Top" then at.UpVector elseif face == "Right" then at.RightVector elseif face == "Left" then -at.RightVector elseif face == "Back" then -at.LookVector else at.LookVector
			put(string.format("Y %s\t%.3f %.3f %.3f %.4f %.4f %.4f %.2f %.3f %.1f\t%s\t%s", lamp.ClassName, at.X, at.Y, at.Z, out.X, out.Y, out.Z, (lamp :: any).Range, lamp.Brightness, if lamp:IsA("SpotLight") then lamp.Angle else 360, said(lamp.Color), said(lamp.Shadows)))
		end)
	end

	-- Every wire and ribbon that hangs still. What runs along one by a clock is switched off (`still.client.luau`).
	local function curve(keys, value): string
		local all = {}
		for n, key in keys do
			all[n] = string.format("%.3f %s", key.Time, value(key.Value))
		end
		return table.concat(all, ",")
	end
	for _, one in workspace:GetDescendants() do
		if one:IsA("Beam") and one.Enabled and one.Attachment0 and one.Attachment1 then
			pcall(function()
				local beam: any = one
				local picture = beam.Texture
				local how = string.format("%d %.4f %.4f %.4f %d %.4f 0 %.4f", if beam.FaceCamera then 1 else 0, beam.LightEmission, beam.LightInfluence, beam.Brightness, if beam.TextureMode == Enum.TextureMode.Stretch then 0 else 1, beam.TextureLength, beam.ZOffset)
				local wide = string.format("%.4f %.4f %.4f %.4f %d", beam.Width0, beam.Width1, beam.CurveSize0, beam.CurveSize1, beam.Segments)
				local color = curve(beam.Color.Keypoints, said)
				local through = curve(beam.Transparency.Keypoints, function(value)
					return string.format("%.4f", 1 - (1 - value) * (1 - beam.LocalTransparencyModifier))
				end)
				put("L " .. table.concat({ placed(beam.Attachment0.WorldCFrame), placed(beam.Attachment1.WorldCFrame), wide, color, through, picture, how }, "\t"))
			end)
		end
	end

	local function clear(part): number
		return 1 - (1 - part.Transparency) * (1 - part.LocalTransparencyModifier)
	end
	local function mesh(part): string
		return if not part:IsA("MeshPart") then "" else shapes[part.MeshId] or (if part.MeshId == "" then "made" else part.MeshId)
	end

	-- The pictures it wears, by their ids on Roblox, in the order of `seen.luau`.
	local function worn(wears): string
		if wears and wears:IsA("SpecialMesh") then
			return `{string.match(wears.TextureId, "%d+$") or ""},,,`
		end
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
							table.insert(moved, `{bone.Name} {moves(at * rests:Inverse())}`)
							walk(bone, at, rests)
						end
					end
				end
				walk(one, one.CFrame, one.CFrame)
				for _, skin in if one.Parent then one.Parent:GetChildren() else {} do
					if skin:IsA("MeshPart") and shapes[skin.MeshId] and skin ~= one then
						-- A sword in a hand has no bones in its file and stands where it stands. Rivet's stand-in server knows no
						-- files, and every shape there is 0 large in its own: there it is whatever hangs on nothing, or lies far
						-- from its bones.
						local known, bends = pcall(function()
							if skin.HasSkinnedMesh or skin.MeshSize.X > 0 then
								return skin.HasSkinnedMesh
							end
							return (skin.CFrame.Position - one.CFrame.Position).Magnitude > 12
						end)
						if bends or not known then
							skins[skin] = { moved = moved, on = one }
						end
					end
				end
			end
		end
	end

	-- What shows where its picture is clear, if anything does: the part's own color.
	local function under_paint(part, wears): string
		if wears and wears:IsA("SurfaceAppearance") and wears.AlphaMode == Enum.AlphaMode.Overlay then
			return string.format("%.3f %.3f %.3f", part.Color.R, part.Color.G, part.Color.B)
		end
		return ""
	end

	local kinds, count = {}, 0
	for i, part in parts do
		-- Rivet's stand-in server doesn't know where everything is.
		local known, at = pcall(function()
			return part.CFrame
		end)
		local skin = skins[part]
		-- Roblox lays a skin by its bones alone, wherever its own part is: the crypt's knights have theirs in the world's middle.
		local like = skin and lies[part.MeshId]
		if like then
			known, at = true, skin.on.CFrame * (like.at + like.at.Position * (part.Size.X / like.wide - 1))
		end
		if not known or clear(part) >= 0.99 then
			continue
		end
		local shape = if part:IsA("Part") then part.Shape.Name elseif part:IsA("MeshPart") then "Mesh" else part.ClassName
		local wears = part:FindFirstChildWhichIsA("SurfaceAppearance")
		local size = part.Size
		local under = part:FindFirstChildWhichIsA("DataModelMesh")
		local file = if under and under:IsA("SpecialMesh") then under.MeshId else ""
		if under then
			size = (large[file] or size) * under.Scale
			shape = if file ~= "" then "Mesh" elseif under:IsA("SpecialMesh") then under.MeshType.Name else shape
			wears = if file ~= "" and under.TextureId ~= "" then under else wears
		end
		local kind = table.concat({ shape, if file ~= "" then shapes[file] or file else mesh(part), part.Material.Name, part.Name, if part.CastShadow then "1" else "0", part.MaterialVariant, string.format("%.2f", part.Reflectance), worn(wears), under_paint(part, wears), if part:IsA("MeshPart") and part.DoubleSided then "1" else "0" }, "\t")
		if kinds[kind] == nil then
			count += 1
			kinds[kind] = count
			put(`K {count}\t{kind}`)
		end
		local color = if wears == nil then part.Color elseif wears:IsA("SpecialMesh") then Color3.new(wears.VertexColor.X, wears.VertexColor.Y, wears.VertexColor.Z) else wears.Color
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
