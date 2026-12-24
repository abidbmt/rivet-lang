-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_every = Instance.new("RemoteEvent")
remote_every.Name = "every"
remote_every.Parent = rivet_remotes
local remote_aim = Instance.new("RemoteEvent")
remote_aim.Name = "aim"
remote_aim.Parent = rivet_remotes
local remote_long = Instance.new("RemoteEvent")
remote_long.Name = "long"
remote_long.Parent = rivet_remotes
local remote_show = Instance.new("RemoteEvent")
remote_show.Name = "show"
remote_show.Parent = rivet_remotes
local remote_cells = Instance.new("RemoteEvent")
remote_cells.Name = "cells"
remote_cells.Parent = rivet_remotes
local remote_shown_cells = Instance.new("RemoteEvent")
remote_shown_cells.Name = "shown_cells"
remote_shown_cells.Parent = rivet_remotes
local remote_steps = Instance.new("RemoteEvent")
remote_steps.Name = "steps"
remote_steps.Parent = rivet_remotes
local remote_shown_steps = Instance.new("RemoteEvent")
remote_shown_steps.Name = "shown_steps"
remote_shown_steps.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local rivet_readuint, rivet_readint
local rivet_pack, rivet_unpack = {}, {}

do
	rivet_readuint, rivet_readint = readuint, readint

	function rivet_unpack.every(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if type(x) ~= "table" then
			return false
		end

		local len, at = buffer.len(b), 0
		local xn = 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		if at + 8 > len then
			return false
		end

		local a2 = buffer.readf64(b, at)

		if a2 * 0 ~= 0 then
			return false
		end

		at += 8
		local n1
		n1, at = readuint(b, at, len)

		if n1 == nil or n1 > 800 or at + n1 > len then
			return false
		end

		local a3 = buffer.readstring(b, at, n1)
		at += n1

		if (utf8.len(a3) or 201) > 200 then
			return false
		end

		if at + 1 > len then
			return false
		end

		local c2 = buffer.readu8(b, at)

		if c2 > 1 then
			return false
		end

		local a4 = c2 == 1

		if at + 2 > len then
			return false
		end

		local a5 = buffer.readu8(b, at + 1)

		if a5 > 1 then
			return false
		end

		if at + 14 > len then
			return false
		end

		local a6 = vector.create(buffer.readf32(b, at + 2), buffer.readf32(b, at + 6), buffer.readf32(b, at + 10))

		if vector.dot(a6, a6) * 0 ~= 0 then
			return false
		end

		if at + 22 > len then
			return false
		end

		local c3, c4 = buffer.readf32(b, at + 14), buffer.readf32(b, at + 18)

		if not (c3 * c3 + c4 * c4 < 3.4e38) then
			return false
		end

		local a7 = Vector2.new(c3, c4)

		if at + 34 > len then
			return false
		end

		local a8 = Color3.new(buffer.readf32(b, at + 22), buffer.readf32(b, at + 26), buffer.readf32(b, at + 30))

		if (a8.R + a8.G + a8.B) * 0 ~= 0 then
			return false
		end

		if at + 82 > len then
			return false
		end

		local c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16 = buffer.readf32(b, at + 34), buffer.readf32(b, at + 38), buffer.readf32(b, at + 42), buffer.readf32(b, at + 46), buffer.readf32(b, at + 50), buffer.readf32(b, at + 54), buffer.readf32(b, at + 58), buffer.readf32(b, at + 62), buffer.readf32(b, at + 66), buffer.readf32(b, at + 70), buffer.readf32(b, at + 74), buffer.readf32(b, at + 78)

		if not (c5 * c5 + c6 * c6 + c7 * c7 + c8 * c8 + c9 * c9 + c10 * c10 + c11 * c11 + c12 * c12 + c13 * c13 + c14 * c14 + c15 * c15 + c16 * c16 < 3.4e38) then
			return false
		end

		local a9 = CFrame.new(c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16)
		xn += 1
		local a10 = x[xn]

		if not (typeof(a10) == "EnumItem" and a10.EnumType == Enum.Material) then
			return false
		end

		xn += 1
		local a11 = x[xn]

		if not (typeof(a11) == "Instance" and a11:IsA("Part")) then
			return false
		end

		xn += 1
		local a12 = x[xn]

		if not (typeof(a12) == "Instance" and a12:IsA("Part") and a12:HasTag("Spot")) then
			return false
		end

		xn += 1
		local a13 = x[xn]

		if not (typeof(a13) == "UDim2") then
			return false
		end

		if at + 83 > len then
			return false
		end

		local a14
		local t17 = buffer.readu8(b, at + 82)
		at += 83

		if t17 == 1 then
			local v18
			v18, at = readint(b, at, len)

			if v18 == nil then
				return false
			end

			a14 = v18
		elseif t17 ~= 0 then
			return false
		end

		if at + 1 > len then
			return false
		end

		local a15
		local t19 = buffer.readu8(b, at)
		at += 1

		if t19 == 1 then
			if at + 1 > len then
				return false
			end

			local v20 = buffer.readu8(b, at)

			if v20 > 1 then
				return false
			end

			a15 = v20
			at += 1
		elseif t19 ~= 0 then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15
	end

	function rivet_unpack.aim(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 14 then
			return false
		end

		local at = 0
		local a1 = buffer.readu8(b, at)

		if a1 > 1 then
			return false
		end

		local a2 = vector.create(buffer.readf32(b, at + 1), buffer.readf32(b, at + 5), buffer.readf32(b, at + 9))

		if vector.dot(a2, a2) * 0 ~= 0 then
			return false
		end

		local c1 = buffer.readu8(b, at + 13)

		if c1 > 1 then
			return false
		end

		local a3 = c1 == 1
		return true, a1, a2, a3
	end

	@native function rivet_pack.show(a1, a2, a3, a4, a5, a6, a7)
		local at = 0
		local x, xn = {}, 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 29 > room then
				grow(at + 29)
			end

			buffer.writeu8(out, at, v3.kind)
			at += 1
			at = int(at, v3.score)
			local p5 = v3.at
			buffer.writef32(out, at, p5.X)
			buffer.writef32(out, at + 4, p5.Y)
			buffer.writef32(out, at + 8, p5.Z)
			at += 12

			if at + 1 > room then
				grow(at + 1)
			end

			if v3.note == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				at += 1
				at = str(at, v3.note)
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

		local m10, n11 = a3, 0

		for _ in m10 do
			n11 += 1
		end

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n11)

		for k12, v13 in m10 do
			if at + 9 > room then
				grow(at + 9)
			end

			buffer.writeu8(out, at, k12)
			buffer.writef64(out, at + 1, v13)
			at += 9
		end

		at = str(at, a4.name)

		if at + 29 > room then
			grow(at + 29)
		end

		buffer.writeu8(out, at, a4.kind)
		at += 1
		at = int(at, a4.score)
		local p14 = a4.at
		buffer.writef32(out, at, p14.X)
		buffer.writef32(out, at + 4, p14.Y)
		buffer.writef32(out, at + 8, p14.Z)
		at += 12

		if at + 1 > room then
			grow(at + 1)
		end

		if a4.note == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			at = str(at, a4.note)
		end

		if at + 1 > room then
			grow(at + 1)
		end

		if a5 == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			at = str(at, a5.name)

			if at + 29 > room then
				grow(at + 29)
			end

			buffer.writeu8(out, at, a5.kind)
			at += 1
			at = int(at, a5.score)
			local p15 = a5.at
			buffer.writef32(out, at, p15.X)
			buffer.writef32(out, at + 4, p15.Y)
			buffer.writef32(out, at + 8, p15.Z)
			at += 12

			if at + 1 > room then
				grow(at + 1)
			end

			if a5.note == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				at += 1
				at = str(at, a5.note)
			end
		end

		local l16 = a6
		local n19 = #l16

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n19)

		for i17 = 1, n19 do
			local v18 = l16[i17]
			local l20 = v18
			local n23 = #l20

			if at + 8 + n23 * 16 > room then
				grow(at + 8 + n23 * 16)
			end

			at = uint(out, at, n23)

			for i21 = 1, n23 do
				local v22 = l20[i21]
				at = int(at, v22)
			end
		end

		local l24 = a7
		local n27 = #l24

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n27)

		for i25 = 1, n27 do
			local v26 = l24[i25]
			xn += 1
			x[xn] = InstanceHandle.new(v26)
		end

		return taken(at), x
	end

	@native function rivet_unpack.cells(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local n1 = len // 27

		if len % 27 ~= 0 or n1 > 200 then
			return false
		end

		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local v4 = buffer.readu8(b, at)
				local v5 = buffer.readi8(b, at + 1)
				local v6 = buffer.readu16(b, at + 2)
				local v7 = buffer.readi16(b, at + 4)
				local v8 = buffer.readu32(b, at + 6)
				local v9 = buffer.readi32(b, at + 10)
				local v10 = vector.create(buffer.readf32(b, at + 14), buffer.readf32(b, at + 18), buffer.readf32(b, at + 22))

				if vector.dot(v10, v10) * 0 ~= 0 then
					return false
				end

				local v11 = buffer.readu8(b, at + 26)

				if v11 > 1 then
					return false
				end

				v3 = {a = v4, b = v5, c = v6, d = v7, e = v8, f = v9, at = v10, kind = v11}
			end

			a1[i2] = v3
			at += 27
		end

		if at ~= len then
			return false
		end

		return true, a1
	end

	@native function rivet_pack.shown_cells(a1, a2)
		local at = 0
		at = int(at, a1)
		local l1 = a2
		local n4 = #l1

		if at + 8 + n4 * 27 > room then
			grow(at + 8 + n4 * 27)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			buffer.writeu8(out, at, v3.a)
			buffer.writei8(out, at + 1, v3.b)
			buffer.writeu16(out, at + 2, v3.c)
			buffer.writei16(out, at + 4, v3.d)
			buffer.writeu32(out, at + 6, v3.e)
			buffer.writei32(out, at + 10, v3.f)
			local p5 = v3.at
			buffer.writef32(out, at + 14, p5.X)
			buffer.writef32(out, at + 18, p5.Y)
			buffer.writef32(out, at + 22, p5.Z)
			buffer.writeu8(out, at + 26, v3.kind)
			at += 27
		end

		return taken(at)
	end

	@native function rivet_unpack.steps(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)

		if n1 == nil or n1 > 200 or n1 > len - at then
			return false
		end

		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				if at + 3 > len then
					return false
				end

				local w6 = buffer.readu16(b, at) + buffer.readu8(b, at + 2) * 65536

				if w6 >= 4194304 then
					return false
				end

				local v4 = w6 % 2048
				local v5 = w6 // 2048

				if at + 15 > len then
					return false
				end

				local v7 = vector.create(buffer.readf32(b, at + 3), buffer.readf32(b, at + 7), buffer.readf32(b, at + 11))

				if vector.dot(v7, v7) * 0 ~= 0 then
					return false
				end

				if at + 17 > len then
					return false
				end

				local w13 = buffer.readu16(b, at + 15)

				if w13 >= 51712 then
					return false
				end

				local v8 = w13 % 16
				local v9 = w13 // 16 % 2 == 1
				local v10 = w13 // 32 % 2
				local v11 = w13 // 64 % 101 - 50
				local v12 = w13 // 6464
				at += 17
				local n15
				n15, at = readuint(b, at, len)

				if n15 == nil or n15 > 800 or at + n15 > len then
					return false
				end

				local v14 = buffer.readstring(b, at, n15)
				at += n15

				if (utf8.len(v14) or 201) > 200 then
					return false
				end

				if at + 6 > len then
					return false
				end

				local w19 = buffer.readu32(b, at) + buffer.readu16(b, at + 4) * 4294967296

				if w19 >= 280000000000000 then
					return false
				end

				local v16 = w19 % 1000000
				local v17 = w19 // 1000000 % 1000000
				local v18 = w19 // 1000000000000

				if at + 7 > len then
					return false
				end

				local v20
				local t21 = buffer.readu8(b, at + 6)
				at += 7

				if t21 == 1 then
					local n23
					n23, at = readuint(b, at, len)

					if n23 == nil or n23 > 800 or at + n23 > len then
						return false
					end

					local v22 = buffer.readstring(b, at, n23)
					at += n23

					if (utf8.len(v22) or 201) > 200 then
						return false
					end

					v20 = v22
				elseif t21 ~= 0 then
					return false
				end

				if at + 1 > len then
					return false
				end

				local v24 = buffer.readu8(b, at)

				if v24 < 1 or v24 > 20 then
					return false
				end

				v3 = {x = v4, z = v5, at = v7, face = v8, ready = v9, kind = v10, hp = v11, act = v12, name = v14, far = v16, near = v17, shade = v18, note = v20, level = v24}
			end

			a1[i2] = v3
			at += 1
		end

		if at ~= len then
			return false
		end

		return true, a1
	end

	@native function rivet_pack.shown_steps(a1, a2)
		local at = 0
		at = int(at, a1)
		local l1 = a2
		local n4 = #l1

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]

			if at + 17 > room then
				grow(at + 17)
			end

			local p5 = v3.x + v3.z * 2048
			buffer.writeu16(out, at, p5 % 65536)
			buffer.writeu8(out, at + 2, p5 // 65536)
			local p6 = v3.at
			buffer.writef32(out, at + 3, p6.X)
			buffer.writef32(out, at + 7, p6.Y)
			buffer.writef32(out, at + 11, p6.Z)
			buffer.writeu16(out, at + 15, v3.face + (if v3.ready then 16 else 0) + v3.kind * 32 + (v3.hp + 50) * 64 + v3.act * 6464)
			at += 17
			at = str(at, v3.name)

			if at + 6 > room then
				grow(at + 6)
			end

			local p7 = v3.far + v3.near * 1000000 + v3.shade * 1000000000000
			buffer.writeu32(out, at, p7 % 4294967296)
			buffer.writeu16(out, at + 4, p7 // 4294967296)
			at += 6

			if at + 1 > room then
				grow(at + 1)
			end

			if v3.note == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				at += 1
				at = str(at, v3.note)
			end

			if at + 1 > room then
				grow(at + 1)
			end

			buffer.writeu8(out, at, v3.level)
			at += 1
		end

		return taken(at)
	end
end

local function every(player, rivet_b, rivet_x)
	if type(rivet_b) ~= "buffer" then
		return
	end

	if type(rivet_x) ~= "table" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_xn = 0
	local i
	i, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if i == nil then
		return
	end

	if rivet_at + 8 > rivet_len then
		return
	end

	local n = buffer.readf64(rivet_b, rivet_at)

	if n * 0 ~= 0 then
		return
	end

	rivet_at += 8
	local rivet_n1
	rivet_n1, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

	if rivet_n1 == nil or rivet_n1 > 800 or rivet_at + rivet_n1 > rivet_len then
		return
	end

	local s = buffer.readstring(rivet_b, rivet_at, rivet_n1)
	rivet_at += rivet_n1

	if (utf8.len(s) or 201) > 200 then
		return
	end

	if rivet_at + 1 > rivet_len then
		return
	end

	local rivet_c2 = buffer.readu8(rivet_b, rivet_at)

	if rivet_c2 > 1 then
		return
	end

	local b = rivet_c2 == 1

	if rivet_at + 2 > rivet_len then
		return
	end

	local k = buffer.readu8(rivet_b, rivet_at + 1)

	if k > 1 then
		return
	end

	if rivet_at + 14 > rivet_len then
		return
	end

	local v = vector.create(buffer.readf32(rivet_b, rivet_at + 2), buffer.readf32(rivet_b, rivet_at + 6), buffer.readf32(rivet_b, rivet_at + 10))

	if vector.dot(v, v) * 0 ~= 0 then
		return
	end

	if rivet_at + 22 > rivet_len then
		return
	end

	local rivet_c3, rivet_c4 = buffer.readf32(rivet_b, rivet_at + 14), buffer.readf32(rivet_b, rivet_at + 18)

	if not (rivet_c3 * rivet_c3 + rivet_c4 * rivet_c4 < 3.4e38) then
		return
	end

	local v2 = Vector2.new(rivet_c3, rivet_c4)

	if rivet_at + 34 > rivet_len then
		return
	end

	local c = Color3.new(buffer.readf32(rivet_b, rivet_at + 22), buffer.readf32(rivet_b, rivet_at + 26), buffer.readf32(rivet_b, rivet_at + 30))

	if (c.R + c.G + c.B) * 0 ~= 0 then
		return
	end

	if rivet_at + 82 > rivet_len then
		return
	end

	local rivet_c5, rivet_c6, rivet_c7, rivet_c8, rivet_c9, rivet_c10, rivet_c11, rivet_c12, rivet_c13, rivet_c14, rivet_c15, rivet_c16 = buffer.readf32(rivet_b, rivet_at + 34), buffer.readf32(rivet_b, rivet_at + 38), buffer.readf32(rivet_b, rivet_at + 42), buffer.readf32(rivet_b, rivet_at + 46), buffer.readf32(rivet_b, rivet_at + 50), buffer.readf32(rivet_b, rivet_at + 54), buffer.readf32(rivet_b, rivet_at + 58), buffer.readf32(rivet_b, rivet_at + 62), buffer.readf32(rivet_b, rivet_at + 66), buffer.readf32(rivet_b, rivet_at + 70), buffer.readf32(rivet_b, rivet_at + 74), buffer.readf32(rivet_b, rivet_at + 78)

	if not (rivet_c5 * rivet_c5 + rivet_c6 * rivet_c6 + rivet_c7 * rivet_c7 + rivet_c8 * rivet_c8 + rivet_c9 * rivet_c9 + rivet_c10 * rivet_c10 + rivet_c11 * rivet_c11 + rivet_c12 * rivet_c12 + rivet_c13 * rivet_c13 + rivet_c14 * rivet_c14 + rivet_c15 * rivet_c15 + rivet_c16 * rivet_c16 < 3.4e38) then
		return
	end

	local f = CFrame.new(rivet_c5, rivet_c6, rivet_c7, rivet_c8, rivet_c9, rivet_c10, rivet_c11, rivet_c12, rivet_c13, rivet_c14, rivet_c15, rivet_c16)
	rivet_xn += 1
	local m = rivet_x[rivet_xn]

	if not (typeof(m) == "EnumItem" and m.EnumType == Enum.Material) then
		return
	end

	rivet_xn += 1
	local part = rivet_x[rivet_xn]

	if not (typeof(part) == "Instance" and part:IsA("Part")) then
		return
	end

	rivet_xn += 1
	local spot = rivet_x[rivet_xn]

	if not (typeof(spot) == "Instance" and spot:IsA("Part") and spot:HasTag("Spot")) then
		return
	end

	rivet_xn += 1
	local u = rivet_x[rivet_xn]

	if not (typeof(u) == "UDim2") then
		return
	end

	if rivet_at + 83 > rivet_len then
		return
	end

	local maybe
	local rivet_t17 = buffer.readu8(rivet_b, rivet_at + 82)
	rivet_at += 83

	if rivet_t17 == 1 then
		local rivet_v18
		rivet_v18, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

		if rivet_v18 == nil then
			return
		end

		maybe = rivet_v18
	elseif rivet_t17 ~= 0 then
		return false
	end

	if rivet_at + 1 > rivet_len then
		return
	end

	local none
	local rivet_t19 = buffer.readu8(rivet_b, rivet_at)
	rivet_at += 1

	if rivet_t19 == 1 then
		if rivet_at + 1 > rivet_len then
			return
		end

		local rivet_v20 = buffer.readu8(rivet_b, rivet_at)

		if rivet_v20 > 1 then
			return
		end

		none = rivet_v20
		rivet_at += 1
	elseif rivet_t19 ~= 0 then
		return false
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4], rivet_r[5] = rivet_r[1], player, rivet_stamp + 1, rivet_b, rivet_x
	rivet_logs:Output("every {i}", { i = i })
end

remote_every.OnServerEvent:Connect(rivet_thread("remote `every`", every, true, nil, 1))
rivet_said[1] = {"every", rivet_unpack.every, "v", "v", "s", "v", {"Small", "Big"}, "v", "v", "v", "v", "v", "i", "i", "v", "v", {"Small", "Big"}}
rivet_watch(remote_every, "every", "a number that isn't a real one, a text of more than 200 characters, or an Instance the server doesn't have, as one a client made", rivet_unpack.every)

local function aim(player, rivet_b)
	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 14 then
		return
	end

	local rivet_at = 0
	local k = buffer.readu8(rivet_b, rivet_at)

	if k > 1 then
		return
	end

	local at_X, at_Y, at_Z = buffer.readf32(rivet_b, rivet_at + 1), buffer.readf32(rivet_b, rivet_at + 5), buffer.readf32(rivet_b, rivet_at + 9)

	if not (at_X * at_X + at_Y * at_Y + at_Z * at_Z < 3.4e38) then
		return
	end

	local rivet_c1 = buffer.readu8(rivet_b, rivet_at + 13)

	if rivet_c1 > 1 then
		return
	end

	local held = rivet_c1 == 1
	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 2, rivet_b
	rivet_logs:Output("aim {at.X}", { ["at.X"] = at_X })
end

remote_aim.OnServerEvent:Connect(rivet_thread("remote `aim`", aim, true, nil, 2))
rivet_said[2] = {"aim", rivet_unpack.aim, {"Small", "Big"}, "v", "v"}
rivet_watch(remote_aim, "aim", "a number that isn't a real one", rivet_unpack.aim)

local function long(player, text: string)
	rivet_logs:Output("long {string.len(text)}", { ["string.len(text)"] = string.len(text) })
end

remote_long.OnServerEvent:Connect(rivet_thread("remote `long`", function(player, text)
	if not (type(text) == "string" and #text <= 4000 and (utf8.len(text) or 1001) <= 1000) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 3, text
	long(player, text)
end, true, nil, 3))

rivet_said[3] = {"long", false, "s"}
rivet_watch(remote_long, "long", "a text of more than 1000 characters", function(text) return (type(text) == "string" and #text <= 4000 and (utf8.len(text) or 1001) <= 1000) end)

local function cell(k: number)
	return {a = k % 256, b = k % 256 - 128, c = k % 65536, d = k % 65536 - 32768, e = k % 4294967296, f = k % 4294967296 - 2147483648, at = Vector3.new(k, 1, 2), kind = 1}
end

local function cells(player, rivet_b)
	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_n1 = rivet_len // 27

	if rivet_len % 27 ~= 0 or rivet_n1 > 200 then
		return
	end

	local list = table.create(rivet_n1)

	for rivet_i2 = 1, rivet_n1 do
		local rivet_v3

		do
			local rivet_v4 = buffer.readu8(rivet_b, rivet_at)
			local rivet_v5 = buffer.readi8(rivet_b, rivet_at + 1)
			local rivet_v6 = buffer.readu16(rivet_b, rivet_at + 2)
			local rivet_v7 = buffer.readi16(rivet_b, rivet_at + 4)
			local rivet_v8 = buffer.readu32(rivet_b, rivet_at + 6)
			local rivet_v9 = buffer.readi32(rivet_b, rivet_at + 10)
			local rivet_v10 = vector.create(buffer.readf32(rivet_b, rivet_at + 14), buffer.readf32(rivet_b, rivet_at + 18), buffer.readf32(rivet_b, rivet_at + 22))

			if vector.dot(rivet_v10, rivet_v10) * 0 ~= 0 then
				return
			end

			local rivet_v11 = buffer.readu8(rivet_b, rivet_at + 26)

			if rivet_v11 > 1 then
				return
			end

			rivet_v3 = {a = rivet_v4, b = rivet_v5, c = rivet_v6, d = rivet_v7, e = rivet_v8, f = rivet_v9, at = rivet_v10, kind = rivet_v11}
		end

		list[rivet_i2] = rivet_v3
		rivet_at += 27
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 4, rivet_b
	rivet_logs:Output("cells {list.len()}", { ["list.len()"] = #list })
end

remote_cells.OnServerEvent:Connect(rivet_thread("remote `cells`", cells, true, nil, 4))
rivet_said[4] = {"cells", rivet_unpack.cells, "v"}
rivet_watch(remote_cells, "cells", "a list of more than 200 items, or a number that isn't a real one", rivet_unpack.cells)

local function step(k: number)
	return {x = k % 2048, z = k * 7 % 2048, at = Vector3.new(k, 0, 1), face = k % 16, ready = k % 2 == 0, kind = if k % 3 == 0 then 1 else 0, hp = math.clamp(k, -50, 50), act = k % 8, name = `s{k}`, far = k % 1000000, near = k * 3 % 1000000, shade = k % 280, note = nil, level = math.clamp(k, 1, 20)}
end

@native local function steps(player, rivet_b)
	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_n1
	rivet_n1, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

	if rivet_n1 == nil or rivet_n1 > 200 or rivet_n1 > rivet_len - rivet_at then
		return
	end

	local list = table.create(rivet_n1)

	for rivet_i2 = 1, rivet_n1 do
		local rivet_v3

		do
			if rivet_at + 3 > rivet_len then
				return
			end

			local rivet_w6 = buffer.readu16(rivet_b, rivet_at) + buffer.readu8(rivet_b, rivet_at + 2) * 65536

			if rivet_w6 >= 4194304 then
				return
			end

			local rivet_v4 = rivet_w6 % 2048
			local rivet_v5 = rivet_w6 // 2048

			if rivet_at + 15 > rivet_len then
				return
			end

			local rivet_v7 = vector.create(buffer.readf32(rivet_b, rivet_at + 3), buffer.readf32(rivet_b, rivet_at + 7), buffer.readf32(rivet_b, rivet_at + 11))

			if vector.dot(rivet_v7, rivet_v7) * 0 ~= 0 then
				return
			end

			if rivet_at + 17 > rivet_len then
				return
			end

			local rivet_w13 = buffer.readu16(rivet_b, rivet_at + 15)

			if rivet_w13 >= 51712 then
				return
			end

			local rivet_v8 = rivet_w13 % 16
			local rivet_v9 = rivet_w13 // 16 % 2 == 1
			local rivet_v10 = rivet_w13 // 32 % 2
			local rivet_v11 = rivet_w13 // 64 % 101 - 50
			local rivet_v12 = rivet_w13 // 6464
			rivet_at += 17
			local rivet_n15
			rivet_n15, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

			if rivet_n15 == nil or rivet_n15 > 800 or rivet_at + rivet_n15 > rivet_len then
				return
			end

			local rivet_v14 = buffer.readstring(rivet_b, rivet_at, rivet_n15)
			rivet_at += rivet_n15

			if (utf8.len(rivet_v14) or 201) > 200 then
				return
			end

			if rivet_at + 6 > rivet_len then
				return
			end

			local rivet_w19 = buffer.readu32(rivet_b, rivet_at) + buffer.readu16(rivet_b, rivet_at + 4) * 4294967296

			if rivet_w19 >= 280000000000000 then
				return
			end

			local rivet_v16 = rivet_w19 % 1000000
			local rivet_v17 = rivet_w19 // 1000000 % 1000000
			local rivet_v18 = rivet_w19 // 1000000000000

			if rivet_at + 7 > rivet_len then
				return
			end

			local rivet_v20
			local rivet_t21 = buffer.readu8(rivet_b, rivet_at + 6)
			rivet_at += 7

			if rivet_t21 == 1 then
				local rivet_n23
				rivet_n23, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

				if rivet_n23 == nil or rivet_n23 > 800 or rivet_at + rivet_n23 > rivet_len then
					return
				end

				local rivet_v22 = buffer.readstring(rivet_b, rivet_at, rivet_n23)
				rivet_at += rivet_n23

				if (utf8.len(rivet_v22) or 201) > 200 then
					return
				end

				rivet_v20 = rivet_v22
			elseif rivet_t21 ~= 0 then
				return false
			end

			if rivet_at + 1 > rivet_len then
				return
			end

			local rivet_v24 = buffer.readu8(rivet_b, rivet_at)

			if rivet_v24 < 1 or rivet_v24 > 20 then
				return
			end

			rivet_v3 = {x = rivet_v4, z = rivet_v5, at = rivet_v7, face = rivet_v8, ready = rivet_v9, kind = rivet_v10, hp = rivet_v11, act = rivet_v12, name = rivet_v14, far = rivet_v16, near = rivet_v17, shade = rivet_v18, note = rivet_v20, level = rivet_v24}
		end

		list[rivet_i2] = rivet_v3
		rivet_at += 1
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 5, rivet_b

	for _, s: {any} in list do
		rivet_logs:Output("steps {s.name} {s.z} {s.at.X} {s.face} {s.near} {s.note ?? \"-\"}", { ["s.name"] = s.name, ["s.z"] = s.z, ["s.at.X"] = s.at.X, ["s.face"] = s.face, ["s.near"] = s.near, ["s.note ?? \"-\""] = s.note or "-" })
	end
end

remote_steps.OnServerEvent:Connect(rivet_thread("remote `steps`", steps, true, nil, 5))
rivet_said[5] = {"steps", rivet_unpack.steps, "v"}
rivet_watch(remote_steps, "steps", "a list of more than 200 items, a number that isn't a real one, or a text of more than 200 characters", rivet_unpack.steps)

Players.PlayerAdded:Connect(rivet_thread("`on` at wire.rivet:108", function(player)
	remote_shown_cells:FireClient(player, rivet_pack.shown_cells(1, {cell(7), cell(-9)}))
	remote_shown_steps:FireClient(player, rivet_pack.shown_steps(1, {step(7), step(-9), step(123456789)}))
end, true))
