-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Stage_Waiting = table.freeze({"Waiting"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_start = rivet_remotes:WaitForChild("start")
local remote_go = rivet_remotes:WaitForChild("go")
local remote_again = rivet_remotes:WaitForChild("again")
local remote_finish = rivet_remotes:WaitForChild("finish")
local remote_synced_race = rivet_remotes:WaitForChild("synced_race")
local remote_synced_rows = rivet_remotes:WaitForChild("synced_rows")
local remote_synced_wind = rivet_remotes:WaitForChild("synced_wind")
local rivet_pack, rivet_unpack = {}, {}

do
	function rivet_unpack.synced_race(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local c2 = buffer.readu8(b, at)
			at += 1
			local v1

			if c2 == 0 then
				v1 = Stage_Waiting
			elseif c2 == 1 then
				local v3
				v3, at = readint(b, at, len)
				v1 = {"Racing", v3}
			else
				v1 = {"Done"}
			end

			local v4
			v4, at = readint(b, at, len)
			local v5
			local t6 = buffer.readu8(b, at)
			at += 1

			if t6 == 1 then
				local n8
				n8, at = readuint(b, at, len)
				local v7 = buffer.readstring(b, at, n8)
				at += n8
				v5 = v7
			end

			a1 = {stage = v1, left = v4, leader = v5}
		end

		return a1
	end

	@native function rivet_unpack.synced_rows(b, x)
		local len, at = buffer.len(b), 0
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
				local v6
				v6, at = readint(b, at, len)
				v3 = {name = v4, laps = v6}
			end

			a1[i2] = v3
		end

		return a1
	end
end

local race: {any} = {stage = Stage_Waiting, left = 30, leader = nil}

local function synced_race(value: {any})
	race = value
end

remote_synced_race.OnClientEvent:Connect(rivet_thread("remote `synced_race`", function(...)
	synced_race(rivet_unpack.synced_race(...))
end, true))

local rows: {any} = {}

local function synced_rows(value: {any})
	rows = value
end

remote_synced_rows.OnClientEvent:Connect(rivet_thread("remote `synced_rows`", function(...)
	synced_rows(rivet_unpack.synced_rows(...))
end, true))

local wind: number = 4.5

local function synced_wind(value: number)
	wind = value
end

remote_synced_wind.OnClientEvent:Connect(rivet_thread("remote `synced_wind`", synced_wind, true))
