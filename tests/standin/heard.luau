-- What an `AudioPlayer` does of itself: when it plays, how far it is, when it loops and ends.
local ID = "rbxassetid://9120386436"
local function player(): any local a = Instance.new("AudioPlayer") :: any; a.Asset = ID; return a end
local warm = player(); warm.Parent = workspace
local t = os.clock(); while not warm.IsReady and os.clock() - t < 10 do task.wait() end
-- The file is 0.419 seconds long, and here every file is a second long but for what this says.
local function long(a) a:SetAttribute("TimeLength", 0.419375); return a end
-- What was heard, and how far it was half a second or more later, in tenths: a real server's frames are no even ones.
local function heard(a, seconds: number): string
	local log = {}
	a.Ended:Connect(function() table.insert(log, `ended {a.TimePosition} {a.IsPlaying}`) end)
	a.Looped:Connect(function() table.insert(log, `looped {a.IsPlaying}`) end)
	a:GetPropertyChangedSignal("IsPlaying"):Connect(function() table.insert(log, "changed") end)
	task.wait(seconds)
	table.insert(log, `{a.IsReady} {a.IsPlaying} {if a.TimePosition == 0 then "at 0" else "further"}`)
	return table.concat(log, ", ")
end
local function said(name: string, make: () -> any, seconds: number) ask(name, function() return heard(long(make()), seconds) end) end
said("nowhere", function() local a = player(); a:Play(); return a end, 0.6)
said("plain", function() local a = player(); a.Parent = workspace; a:Play(); return a end, 0.7)
said("plain, on its way", function() local a = player(); a.Parent = workspace; a:Play(); return a end, 0.2)
said("looping", function() local a = player(); a.Looping = true; a.Parent = workspace; a:Play(); return a end, 1.05)
said("stopped", function() local a = player(); a.Parent = workspace; a:Play(); task.wait(0.15); a:Stop(); return a end, 0.5)
said("by itself, before it came", function() local a = player(); a.AutoPlay = true; a.Parent = workspace; return a end, 0.7)
said("by itself, once it was there", function() local a = player(); a.Parent = workspace; a.AutoPlay = true; return a end, 0.3)
said("a part of it", function() local a = player(); a.Parent = workspace; a.PlaybackRegion = NumberRange.new(0.1, 0.2); a:Play(); return a end, 0.3)
said("a part of it round and round", function() local a = player(); a.Parent = workspace; a.Looping = true; a.LoopRegion = NumberRange.new(0.1, 0.3); a:Play(); return a end, 0.45)
said("from near its end", function() local a = player(); a.Parent = workspace; a.TimePosition = 0.3; a:Play(); return a end, 0.3)
said("from after its end", function() local a = player(); a.Parent = workspace; a.TimePosition = 9; a:Play(); return a end, 0.3)
said("at speed 0", function() local a = player(); a.Parent = workspace; a.PlaybackSpeed = 0; a:Play(); return a end, 0.3)
said("destroyed", function() local a = player(); a.Parent = workspace; a:Play(); task.wait(0.15); a:Destroy(); return a end, 0.5)
said("played twice", function() local a = player(); a.Parent = workspace; a:Play(); task.wait(0.2); a:Play(); return a end, 0.35)
said("in storage", function() local a = player(); a.Parent = game:GetService("ReplicatedStorage"); a:Play(); return a end, 0.7)
said("not loaded", function() local a = player(); a.AutoLoad = false; a.Parent = workspace; return a end, 0.2)
said("not loaded, and played", function() local a = player(); a.AutoLoad = false; a.Parent = workspace; a:Play(); return a end, 0.7)
said("its file taken", function() local a = player(); a.Parent = workspace; a:Play(); a.Asset = ""; return a end, 0.3)
said("a copy of a playing one", function() local a = player(); a.Parent = workspace; a:Play(); task.wait(0.1); local b = a:Clone(); b.Parent = workspace; return b end, 0.2)
said("taken out and put back", function() local a = player(); a.Parent = workspace; a:Play(); task.wait(0.1); a.Parent = nil; task.wait(0.5); a.Parent = workspace; return a end, 0.15)
ask("words", function() local a = Instance.new("AudioTextToSpeech") :: any; a.Text = "hello"; a.Parent = workspace; a:Play(); local b = a.IsPlaying; a:Pause(); return b, a.IsPlaying, a.TimePosition end)
ask("a time that is no number", function() local a = player(); a.Parent = workspace; a:Play("abc") end)
