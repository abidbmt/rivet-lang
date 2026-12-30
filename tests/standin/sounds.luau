-- A Sound: which of Roblox's own files are there and how long each is, when it is loaded and whom it tells.
local function ask(name: string, f)
	local r = table.pack(pcall(f))
	local out = {}
	for n = 2, r.n do
		out[n - 1] = tostring(r[n])
	end
	print(`{name} = {if r[1] then table.concat(out, " | ") else `stops: {r[2]}`}`)
end
local function sound(id: string, parent: Instance?): Sound
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Parent = parent
	return s
end
local FALL, OUCH = "rbxasset://sounds/action_falling.ogg", "rbxasset://sounds/uuhhh.mp3"
local storage = game:GetService("ReplicatedStorage")
local all: { [string]: Sound } = {}
for _, name in {
	"action_falling", "action_footsteps_plastic", "action_get_up", "action_jump", "action_jump_land", "action_swim", "bass",
	"bfsl-minifigfoots1", "bfsl-minifigfoots2", "button", "clickfast", "collide", "electronicpingshort", "flashbulb", "grass",
	"grass2", "grass3", "grassstone", "grassstone2", "grassstone3", "hit", "impact_water", "impact_explosion_03", "Kerplunk",
	"Kid saying Ouch", "Launching rocket", "metal", "metal2", "metal3", "ouch", "pageturn", "Rocket shot", "Rocket whoosh 01",
	"Rubber band", "Rubber band sling shot", "Shoulder fired rocket", "snap", "splat", "SWITCH3", "switch", "swoosh",
	"swordlunge", "swordslash", "unsheath", "uuhhh", "victory", "volume_slider", "woodgrass", "woodgrass2", "woodgrass3",
	"paintball", "ice", "oof", "none",
} do
	for _, kind in { "ogg", "wav", "mp3" } do
		all[`{name}.{kind}`] = sound(`rbxasset://sounds/{name}.{kind}`, workspace)
	end
end
task.wait(5)
for name, s in all do
	ask(name, function()
		return s.IsLoaded, string.format("%.9g", s.TimeLength)
	end)
	s:Destroy()
end
local function told(s: Sound): () -> string
	local heard = {}
	s.Changed:Connect(function(name)
		table.insert(heard, name)
	end)
	s.Loaded:Connect(function(...)
		table.insert(heard, `Loaded({...})`)
	end)
	for _, name in { "IsLoaded", "TimeLength" } do
		s:GetPropertyChangedSignal(name):Connect(function()
			table.insert(heard, `its {name}`)
		end)
	end
	return function()
		task.wait(0.3)
		local text = table.concat(heard, ",")
		table.clear(heard)
		return `{text} -> {s.IsLoaded} {string.format("%.9g", s.TimeLength)}`
	end
end
ask("nowhere", function()
	local s = sound(FALL)
	task.wait(1)
	return s.IsLoaded, s.TimeLength
end)
ask("nowhere, but played", function()
	local s = sound(FALL)
	s:Play()
	task.wait(1)
	return s.IsLoaded, s.TimeLength, s.Playing
end)
ask("in storage", function()
	local s = sound(FALL, storage)
	return s.IsLoaded, s.TimeLength
end)
ask("in a part of the world", function()
	local s = sound(FALL, Instance.new("Part", workspace))
	return s.IsLoaded, s.TimeLength
end)
ask("in a part that comes", function()
	local p = Instance.new("Part")
	local s = sound(FALL, p)
	local before = s.IsLoaded
	p.Parent = workspace
	return before, s.IsLoaded, s.TimeLength
end)
ask("comes and goes", function()
	local s = sound(FALL)
	local look = told(s)
	s.Parent = workspace
	local a = look()
	s.Parent = nil
	local b = look()
	s.Parent = storage
	return a, b, look()
end)
ask("a file, then others", function()
	local s = sound("", workspace)
	local look = told(s)
	s.SoundId = FALL
	local a = look()
	s.SoundId = OUCH
	local b = look()
	s.SoundId = "rbxasset://sounds/uuhhh.wav"
	local c = look()
	s.SoundId = "rbxasset://sounds/none.mp3"
	local d = look()
	s.SoundId = FALL
	local e = look()
	s.SoundId = ""
	return a, b, c, d, e, look()
end)
ask("nonsense", function()
	local s = sound("nonsense", workspace)
	return s.IsLoaded, s.TimeLength
end)
ask("a copy", function()
	local s = sound(FALL, workspace)
	local copy = s:Clone()
	local before = copy.IsLoaded
	copy.Parent = workspace
	return before, copy.IsLoaded, copy.TimeLength
end)
ask("destroyed", function()
	local s = sound(FALL, workspace)
	s:Destroy()
	return s.IsLoaded, s.TimeLength
end)
ask("written", function()
	(sound(FALL, workspace) :: any).IsLoaded = false
end)
ask("written too", function()
	(sound(FALL, workspace) :: any).TimeLength = 5
end)
ask("a place in it", function()
	local s = sound(OUCH, workspace)
	s.TimePosition = 3
	local a = s.TimePosition
	s.TimePosition = -1
	return a, s.TimePosition
end)
ask("played in a task", function()
	local s = sound(OUCH, workspace)
	local heard = {}
	for _, name in { "Played", "Ended", "Stopped", "Paused", "Resumed", "DidLoop" } do
		(s :: any)[name]:Connect(function()
			table.insert(heard, name)
		end)
	end
	s:Play()
	task.wait(0.6)
	s:Pause()
	s:Resume()
	s:Stop()
	task.wait(0.1)
	return table.concat(heard, ","), s.Playing, s.PlaybackLoudness
end)
ask("fetched before", function()
	local heard = {}
	local s = sound(FALL)
	game:GetService("ContentProvider"):PreloadAsync({ s, OUCH } :: { any }, function(id, status)
		table.insert(heard, `{id} {status.Name}`)
	end)
	table.sort(heard)
	return table.concat(heard, ","), s.IsLoaded
end)
