-- What each service is like in a new game, in the place that `rivet place` makes for one without a place of its own. Ask it
-- of that place, which `tools/roblox-values.py --begins` saves and names: `RIVET_PLACE_VERSION=<its number> python3 check.py begins`.
local LIST = {
	Chat = "BubbleChatEnabled LoadDefaultChat",
	ContentProvider = "BaseUrl",
	GamepadService = "GamepadCursorEnabled",
	GuiService = "AutoSelectGuiEnabled CoreGuiNavigationEnabled GuiNavigationEnabled MenuIsOpen PreferredTextSize PreferredTransparency ReducedMotionEnabled TopbarInset TouchControlsEnabled ViewportDisplaySize",
	HttpService = "HttpEnabled",
	Lighting = "Ambient AmbientOcclusionIntensity Brightness ClockTime EnvironmentDiffuseScale EnvironmentSpecularScale ExposureCompensation FogColor FogEnd FogStart GeographicLatitude GlobalShadows LightAttenuationMode LightingStyle OutdoorAmbient PrioritizeLightingQuality ShadowSoftness TimeOfDay",
	LocalizationService = "RobloxLocaleId SystemLocaleId",
	Players = "BubbleChat CharacterAutoLoads ClassicChat RespawnTime",
	ProximityPromptService = "Enabled MaxIndicatorsVisible MaxPromptsVisible",
	SoundService = "AcousticSimulationEnabled AmbientReverb CharacterSoundsUseNewApi DiffractionEnabled DistanceFactor DopplerScale ListenerCFrame ListenerType OcclusionEnabled RespectFilteringEnabled ReverbEnabled RolloffScale",
	StarterGui = "ScreenOrientation ShowDevelopmentGui",
	StarterPlayer = "AllowCustomAnimations AutoJumpEnabled CameraMaxZoomDistance CameraMinZoomDistance CameraMode CharacterBreakJointsOnDeath CharacterJumpHeight CharacterJumpPower CharacterMaxSlopeAngle CharacterUseJumpPower CharacterWalkSpeed ClassicDeath DevCameraOcclusionMode DevComputerCameraMovementMode DevComputerMovementMode DevTouchCameraMovementMode DevTouchMovementMode EnableMouseLockOption HealthDisplayDistance LoadCharacterAppearance LuaCharacterController NameDisplayDistance UserEmotesEnabled",
	Terrain = "Anchored AssemblyAngularVelocity AssemblyCenterOfMass AssemblyLinearVelocity AssemblyMass AudioCanCollide BackSurface BottomSurface BrickColor CanCollide CanQuery CanTouch CastShadow CenterOfMass CollisionGroup Color CurrentPhysicalProperties Decoration EnableFluidForces ExtentsCFrame ExtentsSize FrontSurface GrassLength LeftSurface LocalTransparencyModifier Locked Mass Massless Material MaterialVariant Orientation PivotOffset Position Reflectance ResizeIncrement RightSurface RootPriority Rotation Size TopSurface Transparency WaterColor WaterReflectance WaterTransparency WaterWaveSize WaterWaveSpeed",
	TextChatService = "ChatTranslationEnabled ChatVersion CreateDefaultCommands CreateDefaultTextChannels",
	UserInputService = "AccelerometerEnabled GamepadEnabled GyroscopeEnabled KeyboardEnabled MouseBehavior MouseDeltaSensitivity MouseEnabled MouseIcon MouseIconContent MouseIconEnabled OnScreenKeyboardPosition OnScreenKeyboardSize OnScreenKeyboardVisible PreferredInput TouchEnabled VREnabled",
	VRService = "AutomaticScaling AvatarGestures ControllerModels FadeOutViewOnCollision GuiInputUserCFrame LaserPointer ThirdPersonFollowCamEnabled VREnabled",
	Workspace = "AirDensity AirTurbulenceIntensity AllowThirdPartySales AuthorityMode ClientAnimatorThrottling ExplorerIconContent FallHeightEnabled FallenPartsDestroyHeight GlobalWind Gravity InsertPoint ModelStreamingMode Retargeting StreamingEnabled WorldPivot",
}
local function shown(v)
	return if type(v) == "number" then string.format("%.17g", v) else `{typeof(v)} {v}`
end
local names = {}
for name in LIST do
	table.insert(names, name)
end
table.sort(names)
for _, name in names do
	local one = if name == "Terrain" then workspace.Terrain else game:GetService(name)
	for key in string.gmatch(LIST[name], "%S+") do
		local ok, v = pcall(function()
			return one[key]
		end)
		print(`{name}.{key} = {if ok then shown(v) else `stops: {v}`}`)
	end
end
