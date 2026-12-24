-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_thread, rivet_ring, rivet_stamp, rivet_said, rivet_unwind

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_wave = Instance.new("RemoteEvent")
remote_wave.Name = "wave"
remote_wave.Parent = rivet_remotes
local remote_crunch = Instance.new("RemoteEvent")
remote_crunch.Name = "crunch"
remote_crunch.Parent = rivet_remotes
local remote_input_Hands_clap = Instance.new("RemoteEvent")
remote_input_Hands_clap.Name = "input Hands.clap"
remote_input_Hands_clap.Parent = rivet_remotes
local remote_input_Hands_tilt = Instance.new("RemoteEvent")
remote_input_Hands_tilt.Name = "input Hands.tilt"
remote_input_Hands_tilt.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
local rivet_readuint, rivet_readint
local rivet_pack, rivet_unpack = {}, {}

do
	rivet_readuint, rivet_readint = readuint, readint

	function rivet_unpack.wave(b, x)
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

	function rivet_unpack.crunch(b, x)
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

local input_Hands = rivet_heard({
	{ "clap", "Bool", "presses", remote_input_Hands_clap, nil, 3 },
	{ "tilt", "Direction1D", "changes", remote_input_Hands_tilt },
})

rivet_said[3] = {"Hands.clap.Pressed", false}
rivet_said[4] = {"Hands.tilt.StateChanged", false, "v"}
local scores: {any} = {3, 5}

local function score_of(place: number)
	return scores[place] or rivet_past_end(scores, place)
end

task.spawn(rivet_thread("`spawn` at threads.rivet:7", function()
	local flag = Instance.new("Part")
	flag.Name = "Flag"
	flag.Anchored = true
	flag.Parent = workspace

	local _1 = rivet_defer(function()
		flag:Destroy()
	end)

	task.wait(1)
	print(score_of(3))
	rivet_done(_1)
end))

local arena = Instance.new("Folder")
arena.Name = "Arena"
arena.Parent = workspace

task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at threads.rivet:20", function()
	local bubble = Instance.new("Part")
	bubble.Name = "Bubble"
	bubble.Anchored = true
	bubble.Parent = workspace

	local _2 = rivet_defer(function()
		bubble:Destroy()
		print("the bubble is gone")
	end)

	local _3 = rivet_defer(function()
		print("the cleanup starts")
		print(score_of(5))
	end)

	task.wait(30)
	print("never: the arena goes first")
	rivet_done(_2)
end)), arena))

task.delay(1.5, rivet_thread("`after` at threads.rivet:37", function()
	arena:Destroy()
end, true))

task.delay(2, rivet_thread("`after` at threads.rivet:41", function()
	error("the timer stopped")
end, true))

Players.PlayerAdded:Connect(rivet_thread("`on` at threads.rivet:45", function(player)
	print(player.Name)
end, true))

local function wave(player, rivet_b)
	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local times
	times, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if times == nil then
		return
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b

	local _4 = rivet_defer(function()
		rivet_logs:Output("{player.Name} put a hand down", { ["player.Name"] = player.Name })
	end)

	rivet_logs:Output("{player.Name} waves {10 // times}", { ["player.Name"] = player.Name, ["10 // times"] = 10 // (if times == 0 then rivet_nonzero(0, "//") else times) })
	rivet_done(_4)
end

remote_wave.OnServerEvent:Connect(rivet_thread("remote `wave`", wave, true, nil, 1))
rivet_said[1] = {"wave", rivet_unpack.wave, "v"}

@native local function crunch(player, rivet_b)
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
	local sum: number = 0

	for i = 1, count do
		sum += i % 7
	end

	rivet_logs:Output("{player.Name} crunched {sum}", { ["player.Name"] = player.Name, sum = sum })
end

remote_crunch.OnServerEvent:Connect(rivet_thread("remote `crunch`", crunch, true, nil, 2))
rivet_said[2] = {"crunch", rivet_unpack.crunch, "v"}

input_Hands.clap.Pressed:Connect(rivet_thread("`on` at threads.rivet:75", function(player)
	rivet_logs:Output("{player.Name} claps {score_of(4)}", { ["player.Name"] = player.Name, ["score_of(4)"] = score_of(4) })
end, true, nil, 3))

input_Hands.tilt.StateChanged:Connect(rivet_thread("`on` at threads.rivet:79", function(player, tilt: number)
	if tilt > 0.5 then
		error(player.Name .. " tipped over")
	end
end, true, nil, 4))
