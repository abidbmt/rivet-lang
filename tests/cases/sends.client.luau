-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Fitting_Lantern = table.freeze({"Lantern"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_launch = rivet_remotes:WaitForChild("launch")
local remote_mark = rivet_remotes:WaitForChild("mark")
local remote_shown = rivet_remotes:WaitForChild("shown")
local rivet_pack, rivet_unpack = {}, {}

do
	@native function rivet_pack.launch(a1)
		local at = 0

		if a1.name == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			at = str(at, a1.name)
		end

		if at + 1 > room then
			grow(at + 1)
		end

		buffer.writeu8(out, at, a1.hull)
		at += 1
		local l1 = a1.fittings
		local n4 = #l1

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			local c5 = v3[1]

			if at + 1 > room then
				grow(at + 1)
			end

			buffer.writeu8(out, at, if c5 == "Sail" then 0 elseif c5 == "Flag" then 1 else 2)
			at += 1

			if c5 == "Sail" then
				if at + 16 > room then
					grow(at + 16)
				end

				at = int(at, v3[2])
			elseif c5 == "Flag" then
				if at + 12 > room then
					grow(at + 12)
				end

				local p6 = v3[2]
				buffer.writef32(out, at, p6.R)
				buffer.writef32(out, at + 4, p6.G)
				buffer.writef32(out, at + 8, p6.B)
				at += 12

				if at + 1 > room then
					grow(at + 1)
				end

				if v3[3] == nil then
					buffer.writeu8(out, at, 0)
					at += 1
				else
					buffer.writeu8(out, at, 1)
					at += 1
					at = str(at, v3[3])
				end
			end
		end

		return taken(at)
	end

	@native function rivet_pack.mark(a1, a2, a3)
		local at = 0
		local x, xn = {}, 0
		local l1 = a1
		local n4 = #l1

		if at + 8 + n4 * 13 > room then
			grow(at + 8 + n4 * 13)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			local p5 = v3.at
			buffer.writef32(out, at, p5.X)
			buffer.writef32(out, at + 4, p5.Y)
			buffer.writef32(out, at + 8, p5.Z)
			at += 12

			if v3.part == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				xn += 1
				x[xn] = v3.part
				at += 1
			end
		end

		local m6, n7 = a2, 0

		for _ in m6 do
			n7 += 1
		end

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n7)

		for k8, v9 in m6 do
			at = str(at, k8)

			if at + 16 > room then
				grow(at + 16)
			end

			at = int(at, v9)
		end

		if at + 1 > room then
			grow(at + 1)
		end

		if a3 == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			local c10 = a3[1]

			if at + 1 > room then
				grow(at + 1)
			end

			buffer.writeu8(out, at, if c10 == "Sail" then 0 elseif c10 == "Flag" then 1 else 2)
			at += 1

			if c10 == "Sail" then
				if at + 16 > room then
					grow(at + 16)
				end

				at = int(at, a3[2])
			elseif c10 == "Flag" then
				if at + 12 > room then
					grow(at + 12)
				end

				local p11 = a3[2]
				buffer.writef32(out, at, p11.R)
				buffer.writef32(out, at + 4, p11.G)
				buffer.writef32(out, at + 8, p11.B)
				at += 12

				if at + 1 > room then
					grow(at + 1)
				end

				if a3[3] == nil then
					buffer.writeu8(out, at, 0)
					at += 1
				else
					buffer.writeu8(out, at, 1)
					at += 1
					at = str(at, a3[3])
				end
			end
		end

		return taken(at), x
	end

	@native function rivet_unpack.shown(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local v1
			local t2 = buffer.readu8(b, at)
			at += 1

			if t2 == 1 then
				local n4
				n4, at = readuint(b, at, len)
				local v3 = buffer.readstring(b, at, n4)
				at += n4
				v1 = v3
			end

			local v5 = buffer.readu8(b, at)
			at += 1
			local n7
			n7, at = readuint(b, at, len)
			local v6 = table.create(n7)

			for i8 = 1, n7 do
				local c10 = buffer.readu8(b, at)
				at += 1
				local v9

				if c10 == 0 then
					local v11
					v11, at = readint(b, at, len)
					v9 = {"Sail", v11}
				elseif c10 == 1 then
					local v12 = Color3.new(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
					local v13
					local t14 = buffer.readu8(b, at + 12)
					at += 13

					if t14 == 1 then
						local n16
						n16, at = readuint(b, at, len)
						local v15 = buffer.readstring(b, at, n16)
						at += n16
						v13 = v15
					end

					v9 = {"Flag", v12, v13}
				else
					v9 = Fitting_Lantern
				end

				v6[i8] = v9
			end

			a1 = {name = v1, hull = v5, fittings = v6}
		end

		return a1
	end
end

local function shown(design: {any})
	rivet_logs:Output("shown {design.hull == .Sloop}", { ["design.hull == .Sloop"] = tostring(design.hull == 1) })
end

remote_shown.OnClientEvent:Connect(rivet_thread("remote `shown`", function(...)
	shown(rivet_unpack.shown(...))
end, true))

do
	remote_launch:FireServer(rivet_pack.launch({name = "Gull", hull = 1, fittings = {{"Sail", 2}, {"Flag", Color3.new(1, 0, 0), nil}, Fitting_Lantern}}))
	remote_mark:FireServer(rivet_pack.mark({{at = Vector3.new(1, 2, 3), part = nil}}, {["a"] = 1}, Fitting_Lantern))
end
