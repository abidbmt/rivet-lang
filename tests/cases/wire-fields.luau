-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_seen = Instance.new("RemoteEvent")
remote_seen.Name = "seen"
remote_seen.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
local rivet_pack, rivet_unpack = {}, {}

do
	@native function rivet_pack.seen(a1)
		local n1 = #a1
		local out, at = buffer.create(n1 * 1), 0
		local l2 = a1

		for i3 = 1, n1 do
			local v4 = l2[i3]
			buffer.writeu8(out, at, v4.turn)
			at += 1
		end

		return out
	end
end

Players.PlayerAdded:Connect(rivet_thread("`on` at wire-fields.rivet:15", function(player)
	local mob: {any} = {0}
	local mob_turn: number = 90000
	mob[1] = mob_turn
	remote_seen:FireClient(player, rivet_pack.seen({{turn = mob_turn % 256}}))
end, true))
