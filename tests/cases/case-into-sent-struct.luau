-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Phase_Idle = table.freeze({"Idle"})
local Phase_Done = table.freeze({"Done"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_hand = Instance.new("RemoteEvent")
remote_hand.Name = "hand"
remote_hand.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
local rivet_pack, rivet_unpack = {}, {}

do
	function rivet_pack.hand(a1)
		local at = 0
		local c1 = a1.phase[1]
		buffer.writeu8(out, at, if c1 == "Idle" then 0 elseif c1 == "Busy" then 1 else 2)
		at += 1

		if c1 == "Busy" then
			at = int(at, a1.phase[2])
		end

		return taken(at)
	end
end

local job: {any} = {phase = Phase_Idle}
job.phase = {"Busy", 2}
job.phase = Phase_Done
local _1 = job.phase
local _2 = _1[1]

if _2 == "Done" then
	print("done")
else
	print("not done")
end

remote_hand:FireAllClients(rivet_pack.hand(job))
