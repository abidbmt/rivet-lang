-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_cast = Instance.new("RemoteEvent")
remote_cast.Name = "cast"
remote_cast.Parent = rivet_remotes
local remote_report = Instance.new("RemoteEvent")
remote_report.Name = "report"
remote_report.Parent = rivet_remotes
local remote_free = Instance.new("RemoteEvent")
remote_free.Name = "free"
remote_free.Parent = rivet_remotes
local remote_rename = Instance.new("RemoteEvent")
remote_rename.Name = "rename"
remote_rename.Parent = rivet_remotes
local remote_input_Hands_wave = Instance.new("RemoteEvent")
remote_input_Hands_wave.Name = "input Hands.wave"
remote_input_Hands_wave.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local remote_cast_limit = rivet_limit(4)
local remote_report_limit = rivet_limit(0.5)
local remote_input_Hands_wave_limit = rivet_limit(2)
local rivet_readuint, rivet_readint
local rivet_pack, rivet_unpack = {}, {}

do
	rivet_readuint, rivet_readint = readuint, readint

	function rivet_unpack.cast(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 13 then
			return false
		end

		local at = 0
		local a1 = buffer.readu8(b, at)

		if a1 > 1 then
			return false
		end

		local a2 = vector.create(buffer.readf32(b, at + 1), buffer.readf32(b, at + 5), buffer.readf32(b, at + 9))

		if vector.dot(a2, a2) * 0 ~= 0 then
			return false
		end

		return true, a1, a2
	end
end

local input_Hands = rivet_heard({
	{ "wave", "Bool", "presses", remote_input_Hands_wave, remote_input_Hands_wave_limit, 5 },
})

rivet_said[5] = {"Hands.wave.Pressed", false}

local function cast(player, rivet_b)
	if not remote_cast_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 13 then
		return
	end

	local rivet_at = 0
	local ability = buffer.readu8(rivet_b, rivet_at)

	if ability > 1 then
		return
	end

	local at_X, at_Y, at_Z = buffer.readf32(rivet_b, rivet_at + 1), buffer.readf32(rivet_b, rivet_at + 5), buffer.readf32(rivet_b, rivet_at + 9)

	if not (at_X * at_X + at_Y * at_Y + at_Z * at_Z < 3.4e38) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
	rivet_logs:Output("{player.Name} casts at {at.X}", { ["player.Name"] = player.Name, ["at.X"] = at_X })
end

remote_cast.OnServerEvent:Connect(rivet_thread("remote `cast`", cast, true, nil, 1))
rivet_said[1] = {"cast", rivet_unpack.cast, {"Sword", "Heal"}, "v"}
rivet_watch(remote_cast, "cast", "a number that isn't a real one", rivet_unpack.cast)

local function report(player, text: string)
	print(text)
end

remote_report.OnServerEvent:Connect(rivet_thread("remote `report`", function(player, text)
	if not remote_report_limit(player) then
		return
	end

	if not (type(text) == "string" and #text <= 800 and (utf8.len(text) or 201) <= 200) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 2, text
	report(player, text)
end, true, nil, 2))

rivet_said[2] = {"report", false, "s"}
rivet_watch(remote_report, "report", "a text of more than 200 characters", function(text) return (type(text) == "string" and #text <= 800 and (utf8.len(text) or 201) <= 200) end)

local function free(player)
	print(player.Name)
end

remote_free.OnServerEvent:Connect(rivet_thread("remote `free`", function(player)
	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 3
	free(player)
end, true, nil, 3))

rivet_said[3] = {"free", false}

local function rename(player, name: string, motto: string?, title: string?)
	print(name)
end

remote_rename.OnServerEvent:Connect(rivet_thread("remote `rename`", function(player, name, motto, title)
	if not (type(name) == "string" and #name <= 80 and (utf8.len(name) or 21) <= 20) then
		return
	end

	if not (motto == nil or type(motto) == "string" and #motto <= 4000 and (utf8.len(motto) or 1001) <= 1000) then
		return
	end

	if not (title == nil or type(title) == "string" and #title <= 800 and (utf8.len(title) or 201) <= 200) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4], rivet_r[5], rivet_r[6] = rivet_r[1], player, rivet_stamp + 4, name, motto, title
	rename(player, name, motto, title)
end, true, nil, 4))

rivet_said[4] = {"rename", false, "s", "s", "s"}
rivet_watch(remote_rename, "rename", "a text of more than 20 characters, a text of more than 1000 characters, or a text of more than 200 characters", function(name, motto, title) return (type(name) == "string" and #name <= 80 and (utf8.len(name) or 21) <= 20) and (motto == nil or type(motto) == "string" and #motto <= 4000 and (utf8.len(motto) or 1001) <= 1000) and (title == nil or type(title) == "string" and #title <= 800 and (utf8.len(title) or 201) <= 200) end)

input_Hands.wave.Pressed:Connect(rivet_thread("`on` at limit.rivet:31", function(player)
	rivet_logs:Output("{player.Name} waves", { ["player.Name"] = player.Name })
end, true, nil, 5))
