-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_moved = rivet_remotes:WaitForChild("moved")
local rivet_readuint, rivet_readint
local rivet_pack, rivet_unpack = {}, {}

do
	rivet_readuint, rivet_readint = readuint, readint

	@native function rivet_unpack.moved(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local w6 = buffer.readu16(b, at)
				local v4 = w6 % 2048
				local v5 = w6 // 2048
				local v7 = buffer.readu8(b, at + 2)
				at += 3
				local v8
				v8, at = readint(b, at, len)
				v3 = {x = v4, act = v5, health = v7, far = v8}
			end

			a1[i2] = v3
		end

		return a1
	end
end

@native local function moved(rivet_b: buffer, rivet_x)
	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_n
	rivet_n, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

	for _ = 1, rivet_n do
		local rivet_w1 = buffer.readu16(rivet_b, rivet_at)
		local move_x = rivet_w1 % 2048
		local move_act = rivet_w1 // 2048
		local move_health = buffer.readu8(rivet_b, rivet_at + 2)
		rivet_at += 3
		local move_far
		move_far, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)
		rivet_logs:Output("{move.x} {move.act} {move.health} {move.far}", { ["move.x"] = move_x, ["move.act"] = move_act, ["move.health"] = move_health, ["move.far"] = move_far })
	end
end

remote_moved.OnClientEvent:Connect(rivet_thread("remote `moved`", moved, true))
