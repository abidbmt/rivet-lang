-- An animation's track: what it says of its weight, speed and time after each call, at once and a moment later. The file it
-- names has nothing in it, so nothing moves.
local rig = Instance.new("Model")
rig.Parent = workspace
local holder = Instance.new("AnimationController")
holder.Parent = rig
local animator = Instance.new("Animator")
animator.Parent = holder
local animation = Instance.new("Animation")
animation.AnimationId = "rbxassetid://0"
local function of(track: any): string
	return `weight {track.WeightTarget} {track.WeightCurrent}, speed {track.Speed}, plays {track.IsPlaying}, at {track.TimePosition}`
end
local function look(name: string, ...: (any) -> ...any)
	local track = animator:LoadAnimation(animation)
	local told = {}
	track.Stopped:Connect(function(...)
		table.insert(told, `Stopped {select("#", ...)}`)
	end)
	track.Changed:Connect(function(what)
		table.insert(told, what)
	end)
	for step = 1, select("#", ...) do
		local r = table.pack(pcall((select(step, ...)), track))
		for n = 1, r.n do
			r[n] = tostring(r[n]) :: any
		end
		print(`{name}, {step} = {table.concat(r :: any, " ")}: {of(track)}`)
	end
	task.wait(0.3)
	print(`{name}, later = {of(track)}`)
	print(`{name}, told = {table.concat(told, ", ")}`)
end
look("made")
for _, row: { any } in {
	{ "plays" }, { "plays, fade", 0.5 }, { "plays, weight", 0.5, 2 }, { "plays, speed", 0.5, 2, 3 }, { "plays, weight -1", 0, -1 },
	{ "plays, weight 0", 0, 0 }, { "plays, speed 0", 0, 1, 0 }, { "plays, speed -2", 0, 1, -2 }, { "plays, fade 0", 0 }, { "plays, fade -1", -1 },
	{ "plays, nil for all", nil, nil, nil }, { "plays, nil for the fade", nil, 0.3, 0.4 }, { "plays, nan", 0 / 0, 0 / 0, 0 / 0 },
	{ "plays, much", math.huge, math.huge, math.huge }, { "plays, a tenth", 0.1, 0.1, 0.1 }, { "plays, texts", "0.5", "2", "3" },
	{ "plays, a word", "soon" }, { "plays, a table", 0, {} }, { "plays, four", 0, 1, 1, 1 },
} do
	look(row[1], function(track)
		return track:Play(table.unpack(row, 2, 4))
	end)
end
for _, row: { any } in {
	{ "a weight" }, { "a weight of 0.4", 0.4 }, { "a weight of 0.4 in no time", 0.4, 0 }, { "a weight of -3", -3 }, { "a weight of 7, slowly", 7, 5 },
	{ "a weight of nan", 0 / 0 }, { "a weight as a word", "much" },
} do
	look(row[1], function(track)
		return track:AdjustWeight(table.unpack(row, 2))
	end, function(track)
		return track:Play(0, 0.8)
	end, function(track)
		return track:AdjustWeight(table.unpack(row, 2))
	end)
end
for _, row: { any } in { { "a speed" }, { "a speed of 0.4", 0.4 }, { "a speed of 0", 0 }, { "a speed of -3", -3 }, { "a speed as a word", "much" } } do
	look(row[1], function(track)
		return track:AdjustSpeed(table.unpack(row, 2))
	end, function(track)
		return track:Play(0)
	end, function(track)
		return track:AdjustSpeed(table.unpack(row, 2))
	end)
end
for _, row: { any } in { { "stops" }, { "stops at once", 0 }, { "stops slowly", 9 }, { "stops with a word", "now" } } do
	look(row[1], function(track)
		return track:Stop(table.unpack(row, 2))
	end, function(track)
		return track:Play(0, 2, 3)
	end, function(track)
		return track:Stop(table.unpack(row, 2))
	end, function(track)
		return track:Stop(table.unpack(row, 2))
	end)
end
look("plays twice", function(track)
	return track:Play(0, 2, 3)
end, function(track)
	return track:Play()
end)
look("stops and plays again", function(track)
	return track:Play(0, 2, 3)
end, function(track)
	return track:Stop(0)
end, function(track)
	return track:Play()
end)
look("set", function(track)
	track.Looped = true
end, function(track)
	track.Priority = Enum.AnimationPriority.Action2
end, function(track)
	track.TimePosition = 2
end, function(track)
	track.Speed = 2
end, function(track)
	track.WeightTarget = 2
end, function(track)
	track.IsPlaying = true
end, function(track)
	track.Length = 2
end)
rig:Destroy()
