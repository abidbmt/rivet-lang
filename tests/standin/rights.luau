-- What a script may read and not write, asked in three ways: written, asked whether it is changed, put back.
local function of(class: string): any
	local ok, s = pcall(function() return game:GetService(class) end)
	return if class == "Workspace" then workspace elseif ok and s ~= nil then s else Instance.new(class)
end
for _, words in {
	{ "AudioDeviceInput", "Active" },
	{ "AudioPlayer", "IsPlaying" },
	{ "AudioRecorder", "IsRecording" },
	{ "AudioTextToSpeech", "IsPlaying" },
	{ "WrapLayer", "ShrinkFactor", "BindOffset", "ReferenceMeshId", "ReferenceOrigin" },
	{ "HttpService", "HttpEnabled" },
	{ "Humanoid", "UsesAvatarCollider", "CollisionType" },
	{ "MaterialVariant", "BaseMaterial" },
	{ "MeshPart", "MeshId", "HasSkinnedMesh", "HasJointOffset", "JointOffset", "CollisionPrecision", "CollisionFidelity", "FluidFidelity", "RenderFidelity" },
	{ "SurfaceAppearance", "ColorMapContent", "NormalMapContent" },
	{ "Decal", "NormalMapContent" },
	{ "Workspace", "FilteringEnabled", "InterpolationThrottling", "FallenPartsDestroyHeight", "StreamingEnabled", "FallHeightEnabled", "AuthorityMode", "Gravity" },
	{ "RunService", "RunState" },
	{ "SoundService", "CharacterSoundsUseNewApi", "AmbientReverb" },
	{ "StarterPlayer", "AllowCustomAnimations" },
	{ "TextChatService", "ChatVersion", "CreateDefaultCommands" },
	{ "Chat", "LoadDefaultChat" },
	{ "Lighting", "LightingStyle", "LightAttenuationMode", "PrioritizeLightingQuality", "Ambient", "ClockTime" },
	{ "UnionOperation", "SmoothingAngle", "RenderFidelity", "TriangleCount" },
	{ "Script", "RunContext" },
	{ "Players", "CharacterAutoLoads", "MaxPlayers" },
	{ "StarterGui", "ScreenOrientation" },
	{ "Part", "Mass", "ReceiveAge", "CurrentPhysicalProperties" },
} do
	local class = words[1]
	for n = 2, #words do
		local k = words[n]
		ask(`{class}.{k}`, function() return typeof(of(class)[k]) end)
		ask(`{class}.{k} written`, function() local i = of(class); local v = i[k]; i[k] = if type(v) == "boolean" then not v else v; return "it takes it" end)
		ask(`{class}.{k} changed`, function() return typeof(of(class):IsPropertyModified(k)) end)
		ask(`{class}.{k} put back`, function() of(class):ResetPropertyToDefault(k); return "done" end)
	end
end
for _, class in { "Teams", "ServerScriptService", "StarterPack", "StarterPlayer", "StarterGui", "MaterialService", "Players", "Debris", "CollectionService", "TweenService", "Lighting", "ReplicatedStorage", "ServerStorage", "SoundService", "TextService", "PhysicsService", "ContentProvider" } do
	ask(`{class}'s own put back`, function() game:GetService(class):ResetPropertyToDefault("Archivable"); return "done" end)
end
ask("the game's name", function() return (game :: any):IsPropertyModified("Name") end)
ask("the game's name put back", function() (game :: any):ResetPropertyToDefault("Name") end)
ask("the world, nothing of that name", function() workspace:ResetPropertyToDefault("Nope") end)
