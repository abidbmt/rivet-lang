-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

local Stage_Waiting = table.freeze({"Waiting"})
local Stage_Done = table.freeze({"Done"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_start = Instance.new("RemoteEvent")
remote_start.Name = "start"
remote_start.Parent = rivet_remotes
local remote_go = Instance.new("RemoteEvent")
remote_go.Name = "go"
remote_go.Parent = rivet_remotes
local remote_again = Instance.new("RemoteEvent")
remote_again.Name = "again"
remote_again.Parent = rivet_remotes
local remote_finish = Instance.new("RemoteEvent")
remote_finish.Name = "finish"
remote_finish.Parent = rivet_remotes
local remote_synced_race = Instance.new("RemoteEvent")
remote_synced_race.Name = "synced_race"
remote_synced_race.Parent = rivet_remotes
local remote_synced_rows = Instance.new("RemoteEvent")
remote_synced_rows.Name = "synced_rows"
remote_synced_rows.Parent = rivet_remotes
local remote_synced_wind = Instance.new("RemoteEvent")
remote_synced_wind.Name = "synced_wind"
remote_synced_wind.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
local rivet_pack, rivet_unpack = {}, {}

do
	function rivet_pack.synced_race(a1)
		local at = 0
		local c1 = a1.stage[1]
		buffer.writeu8(out, at, if c1 == "Waiting" then 0 elseif c1 == "Racing" then 1 else 2)
		at += 1

		if c1 == "Racing" then
			at = int(at, a1.stage[2])
		end

		at = int(at, a1.left)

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

	@native function rivet_pack.synced_rows(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 16 > room then
				grow(at + 16)
			end

			at = int(at, v3.laps)
		end

		return taken(at)
	end
end

local race: {any} = {stage = Stage_Waiting, left = 30, leader = nil}
rivet_syncs[1] = rivet_sync(function() return race end, function(v) remote_synced_race:FireAllClients(rivet_pack.synced_race(v)) end, function(p, v) remote_synced_race:FireClient(p, rivet_pack.synced_race(v)) end)
local rows: {any} = {}
rivet_syncs[2] = rivet_sync(function() return rows end, function(v) remote_synced_rows:FireAllClients(rivet_pack.synced_rows(v)) end, function(p, v) remote_synced_rows:FireClient(p, rivet_pack.synced_rows(v)) end)
local wind: number = 4.5
rivet_syncs[3] = rivet_sync(function() return wind end, function(v) remote_synced_wind:FireAllClients(v) end, function(p, v) remote_synced_wind:FireClient(p, v) end)

@native local function lap(row: {any})
	row.laps += 1
	rivet_synced(2)
end

local function start(player)
	race.stage = {"Racing", 1}
	race.left = 29
	rivet_synced(1)
	race.leader = player.Name
	rivet_synced(1)
	table.insert(rows, {name = player.Name, laps = 0})
	rivet_synced(2)
	wind = 6.5
	rivet_synced(3)
end

remote_start.OnServerEvent:Connect(rivet_thread("remote `start`", function(player)
	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 1
	start(player)
end, true, nil, 1))

rivet_said[1] = {"start", false}

@native local function go(player)
	for _, row: {any} in rows do
		if row.name == player.Name then
			lap(row)
		end
	end
end

remote_go.OnServerEvent:Connect(rivet_thread("remote `go`", function(player)
	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 2
	go(player)
end, true, nil, 2))

rivet_said[2] = {"go", false}

local function again(player)
	race.left = race.left
	rivet_synced(1)
	wind = 6.5
	rivet_synced(3)
end

remote_again.OnServerEvent:Connect(rivet_thread("remote `again`", function(player)
	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 3
	again(player)
end, true, nil, 3))

rivet_said[3] = {"again", false}

local function finish(player)
	race = {stage = Stage_Done, left = 0, leader = race.leader}
	rivet_synced(1)
	table.clear(rows)
	rivet_synced(2)
end

remote_finish.OnServerEvent:Connect(rivet_thread("remote `finish`", function(player)
	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 4
	finish(player)
end, true, nil, 4))

rivet_said[4] = {"finish", false}
