-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Mob = rivet_entity("Mob", {"turn"})
local Mob_turn = Mob.turn

local function rivet_add_Mob(v1)
	local free = Mob[3]
	local s = #free

	if s > 0 then
		local f = free[s]
		free[s] = nil
		s = f
	else
		s = Mob[1] + 1
		Mob[1] = s
	end

	Mob[2] += 1
	local n = (Mob[4][s] or 0) + 1
	Mob[4][s] = n
	local h = s + n * 16777216
	Mob[5][s] = h
	Mob_turn[s] = v1
	return h
end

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
	local mob = rivet_add_Mob(0)
	local mob_slot = mob % 16777216
	Mob_turn[mob_slot] = 90000
	remote_seen:FireClient(player, rivet_pack.seen({{turn = Mob_turn[mob_slot] % 256}}))
end, true))
