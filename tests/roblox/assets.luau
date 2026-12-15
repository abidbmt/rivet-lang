-- A sound and an image that `rivet assets` uploaded from the game's files,
-- on a real Roblox server: the game's own Luau plays the sound by name, and
-- Roblox loads both from the ids in tests/roblox/assets/assets.lock.
-- tests/roblox/run.py builds and runs it.
for _, d in workspace:GetChildren() do
	if d:IsA("Decal") then
		d:Destroy()
	end
end

local function program(game, Instance, expose)
{{PROGRAM}}
end

program(game, Instance, function() end)

local failed = 0
local function check(what, ok)
	if not ok then
		failed += 1
	end
	print((if ok then "ok    " else "FAIL  ") .. what)
end

local sign = workspace:FindFirstChildOfClass("Decal")
check("the Decal is made", sign ~= nil)
local chime = sign and sign:FindFirstChild("chime")
check("its sound is put in it, by name", chime ~= nil and chime:IsA("Sound"))
check("with the id rivet uploaded", chime ~= nil and string.match(chime.SoundId, "^rbxassetid://%d+$") ~= nil and chime.SoundId ~= "rbxassetid://0")
check("and its volume", chime ~= nil and math.abs(chime.Volume - 0.8) < 1e-6)
check("the Decal's texture is the uploaded image", string.match(sign.Texture, "^rbxassetid://%d+$") ~= nil)

local statuses = {}
game:GetService("ContentProvider"):PreloadAsync({ chime, sign }, function(id, status)
	statuses[id] = status
	print(`{id}: {status.Name}`)
end)
check("Roblox loads the sound", statuses[chime.SoundId] == Enum.AssetFetchStatus.Success)
check("Roblox loads the image", statuses[sign.Texture] == Enum.AssetFetchStatus.Success)
local started = os.clock()
while not chime.IsLoaded and os.clock() - started < 10 do
	task.wait(0.1)
end
check("the sound is the file: 0.6 seconds", math.abs(chime.TimeLength - 0.6) < 0.05)
print(`TimeLength {chime.TimeLength}, IsPlaying {chime.IsPlaying}, TimePosition {chime.TimePosition}`)
check("and it plays", chime.IsPlaying or chime.TimePosition > 0)
sign:Destroy()
print(if failed == 0 then "all passed" else `{failed} failed`)
