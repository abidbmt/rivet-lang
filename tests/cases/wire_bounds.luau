-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Walker = rivet_entity("Walker", {"x", "act"})
local Walker_x, Walker_act = Walker.x, Walker.act

local function rivet_add_Walker(v1, v2)
	local free = Walker[3]
	local s = #free

	if s > 0 then
		local f = free[s]
		free[s] = nil
		s = f
	else
		s = Walker[1] + 1
		Walker[1] = s
	end

	Walker[2] += 1
	local n = (Walker[4][s] or 0) + 1
	Walker[4][s] = n
	local h = s + n * 16777216
	Walker[5][s] = h
	Walker_x[s] = v1
	Walker_act[s] = v2
	return h
end

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_moved = Instance.new("RemoteEvent")
remote_moved.Name = "moved"
remote_moved.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
local rivet_pack, rivet_unpack = {}, {}

do
	@native function rivet_pack.moved(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1

		if at + 8 + n4 * 19 > room then
			grow(at + 8 + n4 * 19)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			buffer.writeu16(out, at, v3.x + v3.act * 2048)
			buffer.writeu8(out, at + 2, v3.health)
			at += 3
			at = int(at, v3.far)
		end

		return taken(at)
	end
end

local function quarter(steps: number)
	return math.clamp(steps // 16, 0, 2047)
end

local function health_of(hp: number, most: number)
	if most <= 0 then
		return 0
	end

	return math.clamp(hp * 100 // most, 0, 100)
end

local function far(n: number)
	if n > 3 then
		return n
	end

	return 0
end

Players.PlayerAdded:Connect(rivet_thread("`on` at wire_bounds.rivet:42", function(player)
	local walker = rivet_add_Walker(900, 2)
	local walker_slot = walker % 16777216
	Walker_act[walker_slot] = 5
	Walker_x[walker_slot] += 1
	remote_moved:FireClient(player, rivet_pack.moved({{x = quarter(Walker_x[walker_slot]), act = Walker_act[walker_slot] % 8, health = health_of(30, 60), far = far(7)}}))
end, true))
