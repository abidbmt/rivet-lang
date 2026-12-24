-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_synced_lot = Instance.new("RemoteEvent")
remote_synced_lot.Name = "synced_lot"
remote_synced_lot.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
local rivet_pack, rivet_unpack = {}, {}

do
	function rivet_pack.synced_lot(a1)
		local at = 0
		buffer.writeu8(out, at, a1.number)
		buffer.writeu8(out, at + 1, a1.bid)
		at += 2

		if at + 1 > room then
			grow(at + 1)
		end

		if a1.leader == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			at = str(at, a1.leader)
		end

		return taken(at)
	end
end

local lot: {any} = {number = 0, bid = 0, leader = nil}
rivet_syncs[1] = rivet_sync(function() return lot end, function(v) remote_synced_lot:FireAllClients(rivet_pack.synced_lot(v)) end, function(p, v) remote_synced_lot:FireClient(p, rivet_pack.synced_lot(v)) end)
