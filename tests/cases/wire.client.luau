-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_every = rivet_remotes:WaitForChild("every")
local remote_aim = rivet_remotes:WaitForChild("aim")
local remote_long = rivet_remotes:WaitForChild("long")
local remote_show = rivet_remotes:WaitForChild("show")
local remote_cells = rivet_remotes:WaitForChild("cells")
local remote_shown_cells = rivet_remotes:WaitForChild("shown_cells")
local remote_steps = rivet_remotes:WaitForChild("steps")
local remote_shown_steps = rivet_remotes:WaitForChild("shown_steps")

local rivet_readuint, rivet_readint
local rivet_pack, rivet_unpack = {}, {}

do
	rivet_readuint, rivet_readint = readuint, readint

	function rivet_pack.every(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15)
		local at = 0
		local x, xn = {}, 0
		at = int(at, a1)
		buffer.writef64(out, at, a2)
		at += 8
		at = str(at, a3)

		if at + 101 > room then
			grow(at + 101)
		end

		buffer.writeu8(out, at, if a4 then 1 else 0)
		buffer.writeu8(out, at + 1, a5)
		buffer.writef32(out, at + 2, a6.X)
		buffer.writef32(out, at + 6, a6.Y)
		buffer.writef32(out, at + 10, a6.Z)
		buffer.writef32(out, at + 14, a7.X)
		buffer.writef32(out, at + 18, a7.Y)
		buffer.writef32(out, at + 22, a8.R)
		buffer.writef32(out, at + 26, a8.G)
		buffer.writef32(out, at + 30, a8.B)

		do
			local c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12 = a9:GetComponents()
			buffer.writef32(out, at + 34, c1)
			buffer.writef32(out, at + 38, c2)
			buffer.writef32(out, at + 42, c3)
			buffer.writef32(out, at + 46, c4)
			buffer.writef32(out, at + 50, c5)
			buffer.writef32(out, at + 54, c6)
			buffer.writef32(out, at + 58, c7)
			buffer.writef32(out, at + 62, c8)
			buffer.writef32(out, at + 66, c9)
			buffer.writef32(out, at + 70, c10)
			buffer.writef32(out, at + 74, c11)
			buffer.writef32(out, at + 78, c12)
		end

		xn += 1
		x[xn] = a10
		xn += 1
		x[xn] = a11
		xn += 1
		x[xn] = a12
		xn += 1
		x[xn] = a13
		at += 82

		if a14 == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			at = int(at, a14)
		end

		if a15 == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			buffer.writeu8(out, at + 1, a15)
			at += 2
		end

		return taken(at), x
	end

	function rivet_pack.aim(a1, a2, a3)
		local out, at = buffer.create(14), 0
		buffer.writeu8(out, at, a1)
		buffer.writef32(out, at + 1, a2.X)
		buffer.writef32(out, at + 5, a2.Y)
		buffer.writef32(out, at + 9, a2.Z)
		buffer.writeu8(out, at + 13, if a3 then 1 else 0)
		return out
	end

	@native function rivet_unpack.show(b, x)
		local len, at = buffer.len(b), 0
		local xn = 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local n5
				n5, at = readuint(b, at, len)
				local v4 = buffer.readstring(b, at, n5)
				at += n5
				local v6 = buffer.readu8(b, at)
				at += 1
				local v7
				v7, at = readint(b, at, len)
				local v8 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
				local v9
				local t10 = buffer.readu8(b, at + 12)
				at += 13

				if t10 == 1 then
					local n12
					n12, at = readuint(b, at, len)
					local v11 = buffer.readstring(b, at, n12)
					at += n12
					v9 = v11
				end

				v3 = {name = v4, kind = v6, score = v7, at = v8, note = v9}
			end

			a1[i2] = v3
		end

		local n13
		n13, at = readuint(b, at, len)
		local a2 = {}

		for _ = 1, n13 do
			local n16
			n16, at = readuint(b, at, len)
			local k14 = buffer.readstring(b, at, n16)
			at += n16
			local v15
			v15, at = readint(b, at, len)
			a2[k14] = v15
		end

		local n17
		n17, at = readuint(b, at, len)
		local a3 = {}

		for _ = 1, n17 do
			local k18 = buffer.readu8(b, at)
			local v19 = buffer.readf64(b, at + 1)
			a3[k18] = v19
			at += 9
		end

		local a4

		do
			local n21
			n21, at = readuint(b, at, len)
			local v20 = buffer.readstring(b, at, n21)
			at += n21
			local v22 = buffer.readu8(b, at)
			at += 1
			local v23
			v23, at = readint(b, at, len)
			local v24 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
			local v25
			local t26 = buffer.readu8(b, at + 12)
			at += 13

			if t26 == 1 then
				local n28
				n28, at = readuint(b, at, len)
				local v27 = buffer.readstring(b, at, n28)
				at += n28
				v25 = v27
			end

			a4 = {name = v20, kind = v22, score = v23, at = v24, note = v25}
		end

		local a5
		local t29 = buffer.readu8(b, at)
		at += 1

		if t29 == 1 then
			local v30

			do
				local n32
				n32, at = readuint(b, at, len)
				local v31 = buffer.readstring(b, at, n32)
				at += n32
				local v33 = buffer.readu8(b, at)
				at += 1
				local v34
				v34, at = readint(b, at, len)
				local v35 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
				local v36
				local t37 = buffer.readu8(b, at + 12)
				at += 13

				if t37 == 1 then
					local n39
					n39, at = readuint(b, at, len)
					local v38 = buffer.readstring(b, at, n39)
					at += n39
					v36 = v38
				end

				v30 = {name = v31, kind = v33, score = v34, at = v35, note = v36}
			end

			a5 = v30
		end

		local n40
		n40, at = readuint(b, at, len)
		local a6 = table.create(n40)

		for i41 = 1, n40 do
			local n43
			n43, at = readuint(b, at, len)
			local v42 = table.create(n43)

			for i44 = 1, n43 do
				local v45
				v45, at = readint(b, at, len)
				v42[i44] = v45
			end

			a6[i41] = v42
		end

		local n46
		n46, at = readuint(b, at, len)
		local a7 = table.create(n46)

		for i47 = 1, n46 do
			xn += 1
			local v48 = x[xn]
			a7[i47] = v48
		end

		return a1, a2, a3, a4, a5, a6, a7
	end

	@native function rivet_pack.cells(a1)
		local n1 = #a1
		local out, at = buffer.create(n1 * 27), 0
		local l2 = a1

		for i3 = 1, n1 do
			local v4 = l2[i3]
			buffer.writeu8(out, at, v4.a)
			buffer.writei8(out, at + 1, v4.b)
			buffer.writeu16(out, at + 2, v4.c)
			buffer.writei16(out, at + 4, v4.d)
			buffer.writeu32(out, at + 6, v4.e)
			buffer.writei32(out, at + 10, v4.f)
			local p5 = v4.at
			buffer.writef32(out, at + 14, p5.X)
			buffer.writef32(out, at + 18, p5.Y)
			buffer.writef32(out, at + 22, p5.Z)
			buffer.writeu8(out, at + 26, v4.kind)
			at += 27
		end

		return out
	end

	@native function rivet_unpack.shown_cells(b, x)
		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)
		local n1
		n1, at = readuint(b, at, len)
		local a2 = table.create(n1)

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
				local v11 = buffer.readu8(b, at + 26)
				v3 = {a = v4, b = v5, c = v6, d = v7, e = v8, f = v9, at = v10, kind = v11}
			end

			a2[i2] = v3
			at += 27
		end

		return a1, a2
	end

	@native function rivet_pack.steps(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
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

	@native function rivet_unpack.shown_steps(b, x)
		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)
		local n1
		n1, at = readuint(b, at, len)
		local a2 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local w6 = buffer.readu16(b, at) + buffer.readu8(b, at + 2) * 65536
				local v4 = w6 % 2048
				local v5 = w6 // 2048
				local v7 = vector.create(buffer.readf32(b, at + 3), buffer.readf32(b, at + 7), buffer.readf32(b, at + 11))
				local w13 = buffer.readu16(b, at + 15)
				local v8 = w13 % 16
				local v9 = w13 // 16 % 2 == 1
				local v10 = w13 // 32 % 2
				local v11 = w13 // 64 % 101 - 50
				local v12 = w13 // 6464
				at += 17
				local n15
				n15, at = readuint(b, at, len)
				local v14 = buffer.readstring(b, at, n15)
				at += n15
				local w19 = buffer.readu32(b, at) + buffer.readu16(b, at + 4) * 4294967296
				local v16 = w19 % 1000000
				local v17 = w19 // 1000000 % 1000000
				local v18 = w19 // 1000000000000
				local v20
				local t21 = buffer.readu8(b, at + 6)
				at += 7

				if t21 == 1 then
					local n23
					n23, at = readuint(b, at, len)
					local v22 = buffer.readstring(b, at, n23)
					at += n23
					v20 = v22
				end

				local v24 = buffer.readu8(b, at)
				v3 = {x = v4, z = v5, at = v7, face = v8, ready = v9, kind = v10, hp = v11, act = v12, name = v14, far = v16, near = v17, shade = v18, note = v20, level = v24}
			end

			a2[i2] = v3
			at += 1
		end

		return a1, a2
	end
end

local function show(rows: {any}, counts: {any}, by_kind: {any}, first: {any}, last: {any}?, grid: {any}, parts: {any})
	rivet_logs:Output("show {rows.len()}", { ["rows.len()"] = #rows })
end

remote_show.OnClientEvent:Connect(rivet_there("show", "`parts`", rivet_thread("remote `show`", function(...)
	show(rivet_unpack.show(...))
end, true)))

local function cell(k: number)
	return {a = k % 256, b = k % 256 - 128, c = k % 65536, d = k % 65536 - 32768, e = k % 4294967296, f = k % 4294967296 - 2147483648, at = Vector3.new(k, 1, 2), kind = 1}
end

@native local function shown_cells(rivet_b: buffer, rivet_x)
	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local round
	round, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)
	local rivet_n
	rivet_n, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

	for rivet_at = rivet_at, rivet_at + (rivet_n - 1) * 27, 27 do
		local c_a = buffer.readu8(rivet_b, rivet_at)
		local c_b = buffer.readi8(rivet_b, rivet_at + 1)
		local c_c = buffer.readu16(rivet_b, rivet_at + 2)
		local c_d = buffer.readi16(rivet_b, rivet_at + 4)
		local c_e = buffer.readu32(rivet_b, rivet_at + 6)
		local c_f = buffer.readi32(rivet_b, rivet_at + 10)
		local c_at_X = buffer.readf32(rivet_b, rivet_at + 14)
		local c_at_Y = buffer.readf32(rivet_b, rivet_at + 18)
		local c_at_Z = buffer.readf32(rivet_b, rivet_at + 22)
		local c_kind = buffer.readu8(rivet_b, rivet_at + 26)
		rivet_logs:Output("cell {round} {c.a} {c.b} {c.c} {c.d} {c.e} {c.f} {c.at.X} {c.at.Z} {c.kind == .Big}", { round = round, ["c.a"] = c_a, ["c.b"] = c_b, ["c.c"] = c_c, ["c.d"] = c_d, ["c.e"] = c_e, ["c.f"] = c_f, ["c.at.X"] = c_at_X, ["c.at.Z"] = c_at_Z, ["c.kind == .Big"] = tostring(c_kind == 1) })
	end
end

remote_shown_cells.OnClientEvent:Connect(rivet_thread("remote `shown_cells`", shown_cells, true))

local function step(k: number)
	return {x = k % 2048, z = k * 7 % 2048, at = Vector3.new(k, 0, 1), face = k % 16, ready = k % 2 == 0, kind = if k % 3 == 0 then 1 else 0, hp = math.clamp(k, -50, 50), act = k % 8, name = `s{k}`, far = k % 1000000, near = k * 3 % 1000000, shade = k % 280, note = nil, level = math.clamp(k, 1, 20)}
end

@native local function shown_steps(rivet_b: buffer, rivet_x)
	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local round
	round, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)
	local rivet_n
	rivet_n, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

	for _ = 1, rivet_n do
		local rivet_w1 = buffer.readu16(rivet_b, rivet_at) + buffer.readu8(rivet_b, rivet_at + 2) * 65536
		local s_x = rivet_w1 % 2048
		local rivet_w2 = buffer.readu16(rivet_b, rivet_at + 15)
		local s_ready = rivet_w2 // 16 % 2 == 1
		local s_kind = rivet_w2 // 32 % 2
		local s_hp = rivet_w2 // 64 % 101 - 50
		local s_act = rivet_w2 // 6464
		rivet_at += 17
		local rivet_n4
		rivet_n4, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)
		local rivet_v3 = buffer.readstring(rivet_b, rivet_at, rivet_n4)
		rivet_at += rivet_n4
		local rivet_w5 = buffer.readu32(rivet_b, rivet_at) + buffer.readu16(rivet_b, rivet_at + 4) * 4294967296
		local s_far = rivet_w5 % 1000000
		local s_shade = rivet_w5 // 1000000000000
		local rivet_v6
		local rivet_t7 = buffer.readu8(rivet_b, rivet_at + 6)
		rivet_at += 7

		if rivet_t7 == 1 then
			local rivet_n9
			rivet_n9, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)
			local rivet_v8 = buffer.readstring(rivet_b, rivet_at, rivet_n9)
			rivet_at += rivet_n9
			rivet_v6 = rivet_v8
		end

		local s_level = buffer.readu8(rivet_b, rivet_at)
		rivet_at += 1
		rivet_logs:Output("step {round} {s.x} {s.ready} {s.kind == .Big} {s.hp} {s.act} {s.far} {s.shade} {s.level}", { round = round, ["s.x"] = s_x, ["s.ready"] = tostring(s_ready), ["s.kind == .Big"] = tostring(s_kind == 1), ["s.hp"] = s_hp, ["s.act"] = s_act, ["s.far"] = s_far, ["s.shade"] = s_shade, ["s.level"] = s_level })
	end
end

remote_shown_steps.OnClientEvent:Connect(rivet_thread("remote `shown_steps`", shown_steps, true))

do
	local function _1()
		local part = workspace:FindFirstChild("Spot")

		if part ~= nil and not part:IsA("Part") then
			part = nil
		end

		if part == nil then
			return
		end

		local spot = rivet_as_tag(part, "Spot", "Part")

		if spot == nil then
			return
		end

		remote_every:FireServer(rivet_pack.every(1, 0.5, "a", true, 1, Vector3.new(1, 2, 3), Vector2.new(1, 2), Color3.new(1, 0, 0), CFrame.new(1, 2, 3), Enum.Material.Neon, part, spot, UDim2.new(0, 1, 0, 2), nil, 0))
		remote_long:FireServer("hello")
		local _2 = buffer.create(14)
		buffer.writeu8(_2, 0, 0)
		buffer.writef32(_2, 1, 1)
		buffer.writef32(_2, 5, 2)
		buffer.writef32(_2, 9, 3)
		buffer.writeu8(_2, 13, if true then 1 else 0)
		remote_aim:FireServer(_2)
		remote_cells:FireServer(rivet_pack.cells({cell(300)}))
		remote_steps:FireServer(rivet_pack.steps({step(300)}))
	end

	_1()
end
