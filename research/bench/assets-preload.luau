-- Pain 49: what a server learns from ContentProvider:PreloadAsync about an asset, for some ids
-- the collection and Anvil's games use, the two `anvil assets` uploaded for tests/roblox/assets,
-- and one id Roblox no longer has (Vesteria's). Run by tools/roblox-run.py as a Luau execution task.
print(`Roblox {version()}`)
local ContentProvider = game:GetService("ContentProvider")
local function try(kind, id)
	local inst
	if kind == "audio" then
		inst = Instance.new("Sound")
		inst.SoundId = `rbxassetid://{id}`
	elseif kind == "animation" then
		inst = Instance.new("Animation")
		inst.AnimationId = `rbxassetid://{id}`
	else
		inst = Instance.new("Decal")
		inst.Texture = `rbxassetid://{id}`
	end
	local status = "none"
	local start = os.clock()
	local ok, err = pcall(function()
		ContentProvider:PreloadAsync({ inst }, function(_, s)
			status = tostring(s)
		end)
	end)
	print(`{kind} {id}: {if ok then status else "raises " .. tostring(err)} {string.format("%.0f ms", (os.clock() - start) * 1000)}`)
	if kind == "audio" then
		print(`  IsLoaded {inst.IsLoaded} TimeLength {inst.TimeLength}`)
	end
end
for _, id in { 10128760939, 9120262423, 110332722919137, 12222140, 127645268874265, 16829037315, 169736440, 2066645345, 75946704103621 } do
	try("audio", id)
end
for _, id in { 522635514, 616163682 } do
	try("animation", id)
end
try("image", 86471768414552)
try("image", 29202694692)
