-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_seen = rivet_remotes:WaitForChild("seen")
local rivet_readuint, rivet_readint
local rivet_pack, rivet_unpack = {}, {}

do
	rivet_readuint, rivet_readint = readuint, readint

	@native function rivet_unpack.seen(b, x)
		local len, at = buffer.len(b), 0
		local n1 = len // 1
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local v4 = buffer.readu8(b, at)
				v3 = {turn = v4}
			end

			a1[i2] = v3
			at += 1
		end

		return a1
	end
end

@native local function seen(rivet_b: buffer, rivet_x)
	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_n = rivet_len // 1

	for rivet_at = rivet_at, rivet_at + (rivet_n - 1) * 1, 1 do
		local s_turn = buffer.readu8(rivet_b, rivet_at)
		rivet_logs:Output("turn {s.turn}", { ["s.turn"] = s_turn })
	end
end

remote_seen.OnClientEvent:Connect(rivet_thread("remote `seen`", seen, true))
