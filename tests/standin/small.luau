-- Small things that questions of others found wrong (`outside.py`), one by one, with what is next to each.
local H = function(name) return game:GetService(name) end
for _, name in { "Breakpoint", "ExplorerFilter", "StudioAttachment", "StudioCallout", "ParabolaAdornment", "Hopper", "DataModel", "GuiObject", "Nosuch" } do
	ask(`make {name}`, function() return Instance.new(name).ClassName end)
	ask(`make {name} from`, function() return Instance.fromExisting(Instance.new(name)).ClassName end)
end
ask("mouse icon", function() local s = H("UserInputService"); s.MouseIcon = "rbxassetid://1"; local was = s.MouseIcon; s.MouseIcon = ""; return was end)
for n, v in { true, 5, "abc", Vector3.one, workspace, Content.none, Content.fromUri("rbxassetid://2") } do
	ask(`mouse icon {n} of {typeof(v)}`, function() local s = H("UserInputService"); s.MouseIcon = v :: any; local was = s.MouseIcon; s.MouseIcon = ""; return was end)
	ask(`a sound's id {n} of {typeof(v)}`, function() local s = Instance.new("Sound"); s.SoundId = v :: any; return s.SoundId end)
	ask(`a decal's {n} of {typeof(v)}`, function() local s = Instance.new("Decal"); s.Texture = v :: any; return s.Texture end)
end
ask("mouse icon of nothing", function() H("UserInputService").MouseIcon = nil :: any end)
ask("a sound's id of nothing", function() Instance.new("Sound").SoundId = nil :: any end)
ask("terrain's reach", function() return workspace.Terrain.MaxExtents end)
ask("terrain's reach written", function() workspace.Terrain.MaxExtents = Region3int16.new(Vector3int16.new(0, 0, 0), Vector3int16.new(1, 1, 1)) end)
ask("terrain's reach written wrong", function() (workspace.Terrain :: any).MaxExtents = 5 end)
local Coding = H("EncodingService")
for _, way in { "Base64Encode", "Base64Decode", "GetDecompressedBufferSize", "CompressBuffer", "DecompressBuffer" } do
	for _, v in { "text", 5, true, Vector3.one, {} :: any, workspace, buffer.fromstring("QUJD") } do
		ask(`{way} of {typeof(v)}`, function() local b = (Coding :: any)[way](Coding, v, Enum.CompressionAlgorithm.Zstd); return typeof(b) end)
	end
	ask(`{way} of nothing`, function() return typeof((Coding :: any)[way](Coding)) end)
end
ask("Base64Encode, and what comes out", function() return buffer.tostring(Coding:Base64Encode(buffer.fromstring("Anvil"))) end)
ask("memory category", function()
	local a = debug.setmemorycategory("abc"); local b = debug.setmemorycategory("def"); debug.resetmemorycategory(); local c = debug.setmemorycategory("ghi"); debug.resetmemorycategory()
	return string.sub(a, 1, 4) ~= "abc", b, c == a, type(a)
end)
ask("memory category of nothing", function() return debug.setmemorycategory(nil :: any) end)
ask("memory category of a number", function() local was = debug.setmemorycategory(5 :: any); local now = debug.setmemorycategory("a"); debug.resetmemorycategory(); return type(was), now end)
ask("memory category in another thread", function()
	debug.setmemorycategory("mine"); local other
	task.spawn(function() other = debug.setmemorycategory("theirs") end)
	local own = debug.setmemorycategory("x"); debug.resetmemorycategory(); return other, own
end)
for _, name in { "getfenv", "setfenv", "pcall", "print", "require", "typeof", "wait", "tick", "spawn", "delay", "newproxy", "warn", "loadstring", "getmetatable", "xpcall", "error", "assert", "collectgarbage", "gcinfo", "settings", "UserSettings", "stats", "time", "elapsedTime", "version", "printidentity" } do
	ask(`what {name} is`, function() local f = (getfenv() :: any)[name]; if f == nil then return nil end; local s, l, n, a, v = debug.info(f, "slna"); return s, l, n, a, v end)
end
for _, one in { { "math.floor", math.floor }, { "table.insert", table.insert }, { "string.gsub", string.gsub }, { "task.wait", task.wait }, { "Instance.new", Instance.new }, { "Vector3.new", Vector3.new }, { "CFrame.new", CFrame.new }, { "workspace.Raycast", workspace.Raycast }, { "game.GetService", game.GetService }, { "ChildAdded.Connect", workspace.ChildAdded.Connect }, { "vector.create", vector.create }, { "debug.info", debug.info }, { "coroutine.wrap", coroutine.wrap }, { "bit32.band", bit32.band }, { "os.clock", os.clock }, { "Enum.Material.GetEnumItems", Enum.Material.GetEnumItems }, { "Color3.fromRGB", Color3.fromRGB }, { "a wrapped one", coroutine.wrap(print) } } do
	ask(`what {one[1]} is`, function() local s, l, n, a, v = debug.info(one[2], "slna"); return s, l, n, a, v end)
end
ask("an audio player played at a time", function() local a = Instance.new("AudioPlayer"); (a :: any):Play(5) end)
ask("an audio player played", function() local a = Instance.new("AudioPlayer"); (a :: any):Play(); return a.IsPlaying end)
ask("an audio player stopped at a time", function() local a = Instance.new("AudioPlayer"); (a :: any):Stop(5) end)
ask("an encrypted file", function() (H("ContentProvider") :: any):RegisterEncryptedAsset("rbxassetid://1", "key") end)
ask("an encrypted file's session", function() (H("ContentProvider") :: any):RegisterSessionEncryptedAsset("rbxassetid://1", "key") end)
ask("an encrypted file let go", function() (H("ContentProvider") :: any):UnregisterEncryptedAsset("rbxassetid://1") end)
for n, v in { "Head", 2, "Nosuch", 99, true, Enum.MeshType.Head, Enum.Material.Wood } do
	ask(`a mesh's kind {n} {v}`, function() local m = Instance.new("SpecialMesh"); m.MeshType = v :: any; return m.MeshType end)
	ask(`a part's shape {n} {v}`, function() local m = Instance.new("Part"); m.Shape = v :: any; return m.Shape end)
	ask(`a stuff {n} {v}`, function() local m = Instance.new("Part"); m.Material = v :: any; return m.Material end)
	ask(`a label's font {n} {v}`, function() local m = Instance.new("TextLabel"); m.Font = v :: any; return m.Font end)
end
ask("a tween's info kept", function() local p = Instance.new("Part"); p:SetAttribute("a", TweenInfo.new(2)); local a, b = p:GetAttribute("a"), p:GetAttribute("a"); return a == b, rawequal(a, b), typeof(a), a.Time end)
for _, class in { "Sound", "SoundGroup" } do
	for _, v in { 0 / 0, math.huge, -math.huge, -1, 11, 1e30 } do
		ask(`{class}'s loudness {v}`, function() local s = Instance.new(class); (s :: any).Volume = v; return (s :: any).Volume end)
	end
end
for _, p in { "RollOffMaxDistance", "RollOffMinDistance", "PlaybackSpeed", "TimePosition" } do
	for _, v in { 0 / 0, math.huge, -math.huge, -1, 1e30 } do ask(`a sound's {p} {v}`, function() local s = Instance.new("Sound"); (s :: any)[p] = v; return (s :: any)[p] end) end
end
ask("a child by the name of a method", function() local f = Instance.new("Folder"); local k = Instance.new("Folder"); k.Name = "getPropertyChangedSignal"; k.Parent = f; return typeof((f :: any).getPropertyChangedSignal), typeof((f :: any).GetPropertyChangedSignal) end)
ask("a child by the name of a property", function() local f = Instance.new("Folder"); local k = Instance.new("Folder"); k.Name = "Name"; k.Parent = f; local j = Instance.new("Folder"); j.Name = "name"; j.Parent = f; local l = Instance.new("Folder"); l.Name = "className"; l.Parent = f; return (f :: any).Name, (f :: any).name, (f :: any).className end)
for _, v in { "getChildren", "findFirstChild", "isA", "clone", "remove", "children", "destroy", "archivable", "childAdded", "Remove" } do
	ask(`a child by the old name {v}`, function() local f = Instance.new("Folder"); local before = typeof((f :: any)[v]); local k = Instance.new("Folder"); k.Name = v; k.Parent = f; return before, typeof((f :: any)[v]) end)
end
ask("one who isn't there", function() local f = Instance.new("Folder"); return (f :: any).A end)
for _, name in { "nil", "", "5", " ", "players", "Workspace ", "workspace", "ReplicatedStorage\0", "Nosuch" } do
	ask(`service "{name}"`, function() return game:GetService(name) end)
	ask(`service found "{name}"`, function() return game:FindService(name) end)
	ask(`child "{name}" of the game`, function() return (game :: any)[name] end)
end
for _, v in { 5, true, Vector3.one, workspace } do
	ask(`service of {typeof(v)}`, function() return game:GetService(v :: any) end)
	ask(`service found of {typeof(v)}`, function() return game:FindService(v :: any) end)
end
ask("service of nothing", function() return (game :: any):GetService() end)
ask("service found of nothing", function() return (game :: any):FindService() end)
ask("own camera hidden", function() (H("SocialService") :: any):HideSelfView() end)
ask("own camera shown", function() (H("SocialService") :: any):ShowSelfView(Enum.SelfViewPosition.LastPosition) end)
ask("a stuff's color set back", function()
	local t = workspace.Terrain; local was = t:GetMaterialColor(Enum.Material.Grass); t:SetMaterialColor(Enum.Material.Grass, Color3.new(1, 0, 0)); local now = t:GetMaterialColor(Enum.Material.Grass); t:SetMaterialColor(Enum.Material.Grass, was)
	return was, now, t:GetMaterialColor(Enum.Material.Grass)
end)
ask("grass on the ground", function() return (workspace.Terrain :: any).Decoration end)
ask("an audio player's story", function()
	local a = Instance.new("AudioPlayer"); a.Parent = workspace; a.Asset = "rbxassetid://9120386436"
	local out = { a.IsPlaying, a.TimePosition, a.IsReady, a.TimeLength }
	a:Play(); table.insert(out, a.IsPlaying); task.wait(0.2); table.insert(out, a.IsPlaying); table.insert(out, a.TimePosition); a:Stop(); table.insert(out, a.IsPlaying); a:Play(); a:Play(); a.Looping = true; a:Stop(); a:Stop(); table.insert(out, a.IsPlaying)
	return table.unpack(out :: any)
end)
ask("an audio player without a file", function() local a = Instance.new("AudioPlayer"); a:Play(); local b = a.IsPlaying; task.wait(0.1); return b, a.IsPlaying, a.TimePosition end)
