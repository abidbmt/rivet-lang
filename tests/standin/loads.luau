local function kept(name: string, make: (any) -> (), long: number?)
	local s = Instance.new("Sound"); local at = os.clock(); local said = {}
	s.Loaded:Connect(function(id) table.insert(said, `Loaded({id})`) end)
	s:GetPropertyChangedSignal("IsLoaded"):Connect(function() table.insert(said, `IsLoaded {s.IsLoaded}`) end)
	s:GetPropertyChangedSignal("TimeLength"):Connect(function() table.insert(said, `TimeLength {s.TimeLength > 0}`) end)
	s.Played:Connect(function() table.insert(said, "Played") end)
	s:GetPropertyChangedSignal("Playing"):Connect(function() table.insert(said, `Playing {s.Playing}`) end)
	make(s)
	local first = `{s.IsLoaded} {s.TimeLength > 0}`
	local seen = {}
	local was = first
	for k = 1, 60 do
		task.wait()
		local now = `{s.IsLoaded} {s.TimeLength > 0}`
		if now ~= was then table.insert(seen, `after some frames {now}`); was = now end
	end
	table.sort(said)
	print(name, "at once " .. first, table.concat(seen, ", "), "| " .. table.concat(said, " "))
	s:Destroy()
end
local W = workspace
kept("set, in the world", function(s) s.SoundId = "rbxasset://sounds/action_falling.ogg"; s.Parent = W end)
kept("set, in no world", function(s) s.SoundId = "rbxasset://sounds/action_get_up.mp3" end)
kept("played", function(s) s.SoundId = "rbxasset://sounds/uuhhh.mp3"; s.Parent = W; s:Play() end)
kept("played in no world", function(s) s.SoundId = "rbxasset://sounds/action_jump.mp3"; s:Play() end)
kept("heard before", function(s) s.SoundId = "rbxasset://sounds/action_falling.ogg"; s.Parent = W end)
kept("heard before, played", function(s) s.SoundId = "rbxasset://sounds/action_falling.ogg"; s.Parent = W; s:Play() end)
kept("none", function(s) s.Parent = W end)
kept("none, played", function(s) s.Parent = W; s:Play() end)
kept("missing", function(s) s.SoundId = "rbxasset://sounds/there_is_none.mp3"; s.Parent = W; s:Play() end)
kept("in storage", function(s) s.SoundId = "rbxasset://sounds/action_jump_land.mp3"; s.Parent = game:GetService("ServerStorage") end)
do
	local s = Instance.new("Sound"); s.SoundId = "rbxasset://sounds/action_footsteps_plastic.mp3"; s.Parent = W
	task.wait(1)
	print("after a second", s.IsLoaded, s.TimeLength > 0)
	s:Play(); task.wait(1)
	print("after Play and a second", s.IsLoaded, s.TimeLength > 0)
	s.SoundId = "rbxasset://sounds/action_falling.ogg"
	print("another", s.IsLoaded, s.TimeLength > 0)
	s.SoundId = ""
	print("nothing", s.IsLoaded, s.TimeLength)
	local c = s:Clone(); print("a clone", c.IsLoaded)
	local p = Instance.new("AudioPlayer"); p.Asset = "rbxasset://sounds/action_falling.ogg"; p.Parent = W
	print("a player", p.IsReady, p.TimeLength > 0); task.wait(1); print("a player later", p.IsReady, p.TimeLength > 0)
	game:GetService("ContentProvider"):PreloadAsync({ s })
	local q = Instance.new("Sound"); q.SoundId = "rbxasset://sounds/action_swim.mp3"; q.Parent = W
	game:GetService("ContentProvider"):PreloadAsync({ q }); print("after PreloadAsync", q.IsLoaded, q.TimeLength > 0)
end
for _, one in { 5, "text", true, Vector3.zero, {}, workspace, "rbxasset://sounds/x.mp3", "" } :: { any } do
	print("preload", typeof(one), pcall(function() game:GetService("ContentProvider"):PreloadAsync({ one }) end))
end
print("preload", pcall(function() (game:GetService("ContentProvider") :: any):PreloadAsync() end))
print("preload 2", pcall(function() (game:GetService("ContentProvider") :: any):PreloadAsync(5) end))
print("preload 3", pcall(function() (game:GetService("ContentProvider") :: any):PreloadAsync({ a = 5 }) end))
print("preload 4", pcall(function() (game:GetService("ContentProvider") :: any):PreloadAsync({ workspace, 5 }) end))
-- How long a file takes hangs on the machine; that it isn't there at once doesn't, nor who hears of it.
local function player(name: string, id: string, make: ((any) -> ())?)
	local p = Instance.new("AudioPlayer"); local said = {}
	p:GetPropertyChangedSignal("IsReady"):Connect(function() table.insert(said, `IsReady {p.IsReady}`) end)
	p:GetPropertyChangedSignal("TimeLength"):Connect(function() table.insert(said, `TimeLength {p.TimeLength > 0}`) end)
	p.Asset = "rbxasset://sounds/" .. id; task.wait()
	if make then make(p) end
	p.Parent = W
	local first, f = p.IsReady, 0
	while not p.IsReady and f < 100 do task.wait(); f += 1 end
	task.wait(0.1)
	print(name, first, f > 0, p.TimeLength > 0, table.concat(said, " "))
	return p
end
local a = player("a player", "bass.mp3")
player("another of the same", "bass.mp3"); a:Destroy(); task.wait(1)
player("one after it", "bass.mp3")
player("played", "splat.mp3", function(p) p:Play() end)
local p = player("changed", "hit.mp3"); p.Asset = "rbxasset://sounds/splat.mp3"; print("then", p.IsReady, p.TimeLength); task.wait(1); print("then", p.IsReady)
local c = p:Clone(); c.Parent = W; print("its clone", c.IsReady); task.wait(0.2); print("its clone", c.IsReady)
local alone = Instance.new("AudioPlayer"); alone.AutoLoad = false; alone.Asset = "rbxasset://sounds/hit.mp3"; alone.Parent = W; task.wait(0.3)
print("not by itself", alone.IsReady); alone.AutoLoad = true; print("told to", alone.IsReady); task.wait(0.2); print("and then", alone.IsReady)
