-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_show_score = Instance.new("UnreliableRemoteEvent")
remote_show_score.Name = "show_score"
remote_show_score.Parent = rivet_remotes
local remote_show_score_sure = Instance.new("RemoteEvent")
remote_show_score_sure.Name = "show_score!"
remote_show_score_sure.Parent = rivet_remotes
local remote_show_names = Instance.new("UnreliableRemoteEvent")
remote_show_names.Name = "show_names"
remote_show_names.Parent = rivet_remotes
local remote_show_names_sure = Instance.new("RemoteEvent")
remote_show_names_sure.Name = "show_names!"
remote_show_names_sure.Parent = rivet_remotes
local remote_burst = Instance.new("RemoteEvent")
remote_burst.Name = "burst"
remote_burst.Parent = rivet_remotes
local remote_names = Instance.new("RemoteEvent")
remote_names.Name = "names"
remote_names.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local remote_show_score_latest = rivet_latest(remote_show_score, remote_show_score_sure)
local remote_show_names_latest = rivet_latest(remote_show_names, remote_show_names_sure)
local rivet_readuint, rivet_readint
local rivet_pack, rivet_unpack = {}, {}

do
	rivet_readuint, rivet_readint = readuint, readint

	function rivet_pack.show_score(a1)
		local at = 2
		at = int(at, a1.wave)
		at = int(at, a1.left)
		return taken(at)
	end

	@native function rivet_pack.show_names(a1)
		local at = 2
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3)
		end

		return taken(at)
	end

	function rivet_unpack.burst(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1
	end

	function rivet_unpack.names(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1
	end
end

local wave: number = 0

Players.PlayerAdded:Connect(rivet_thread("`on` at latest.rivet:18", function(player)
	remote_show_score_latest(player, rivet_pack.show_score({wave = wave, left = 0}))
end, true))

@native local function burst(player, rivet_b)
	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local count
	count, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if count == nil then
		return
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b

	for k = 1, count do
		wave += 1
		remote_show_score_latest(false, rivet_pack.show_score({wave = wave, left = count - k}))
	end
end

remote_burst.OnServerEvent:Connect(rivet_thread("remote `burst`", burst, true, nil, 1))
rivet_said[1] = {"burst", rivet_unpack.burst, "v"}

@native local function names(player, rivet_b)
	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local count
	count, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if count == nil then
		return
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 2, rivet_b
	local list: {any} = {}

	for k = 1, count do
		table.insert(list, `player {k}`)
	end

	remote_show_names_latest(player, rivet_pack.show_names(list))
end

remote_names.OnServerEvent:Connect(rivet_thread("remote `names`", names, true, nil, 2))
rivet_said[2] = {"names", rivet_unpack.names, "v"}
