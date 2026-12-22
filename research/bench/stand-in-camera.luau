-- STAND-IN for one player's client with a character and a camera, on Roblox, for
-- research/bench/camera.luau, after stand-in-players.luau and stand-in-input.luau. A Luau execution
-- task is a server with no player, so Players.LocalPlayer is the stand-in's player; everything
-- else a camera touches is Roblox's own: the player's Character is a real R15 character, made by
-- Players:CreateHumanoidModelFromDescription and put in Workspace, the camera is Workspace's real
-- Camera, and raycasts, CFrames, the Humanoid, StarterPlayer, VRService and UserGameSettings are
-- the server's. Frames, keys and the mouse are the bench's (stand-in-input.luau): a client's engine
-- sets the camera's subject to the character's Humanoid when it spawns, so the stand-in does.
-- What a camera costs here is what its Luau costs on a server of Roblox, with its own engine calls
-- in it; the drawing of a frame is not in it.
anvil_bench.client_side = true

-- The player's properties a camera and controls read, at Roblox's defaults (StarterPlayer's, read
-- on Roblox by camera.luau), each with its own changed signal, as Roblox's Player has.
local anvil_bench_player_props = {}
local anvil_bench_player_signals = {}
local anvil_bench_player_changed = {}
local function anvil_bench_prop_signal(player, name: string)
	local signals = anvil_bench_player_signals[player]
	if signals == nil then
		signals = {}
		anvil_bench_player_signals[player] = signals
	end
	local s = signals[name]
	if s == nil then
		s = anvil_bench_signal()
		signals[name] = s
	end
	return s
end
anvil_bench_player_meta.__index = function(player, key)
	local props = anvil_bench_player_props[player]
	if props ~= nil and props[key] ~= nil then
		return props[key]
	end
	if key == "Changed" then
		local s = anvil_bench_player_changed[player]
		if s == nil then
			s = anvil_bench_signal()
			anvil_bench_player_changed[player] = s
		end
		return s
	end
	return anvil_bench_player_methods[key]
end
anvil_bench_player_meta.__newindex = function(player, key, value)
	local props = anvil_bench_player_props[player]
	if props == nil or props[key] == nil then
		rawset(player, key, value)
		return
	end
	if props[key] == value then
		return
	end
	props[key] = value
	anvil_bench_prop_signal(player, key):Fire()
	local changed = anvil_bench_player_changed[player]
	if changed then
		changed:Fire(key)
	end
end
function anvil_bench_player_methods.GetPropertyChangedSignal(player, name: string)
	return anvil_bench_prop_signal(player, name)
end
function anvil_bench_player_methods.FindFirstChild(player, name: string)
	local child = rawget(player, name)
	return if anvil_bench_typeof(child) == "Instance" or anvil_bench_typeof(child) == "table" then child else nil
end
function anvil_bench_player_methods.WaitForChild(player, name: string)
	return anvil_bench_player_methods.FindFirstChild(player, name) or error(`the stand-in's player has no {name}`, 2)
end
function anvil_bench_player_methods.FindFirstChildOfClass(player, class: string)
	for _, name in { "PlayerGui", "PlayerScripts", "Backpack" } do
		local child = rawget(player, name)
		if child and child.ClassName == class then
			return child
		end
	end
	return nil
end
function anvil_bench_player_methods.FindFirstChildWhichIsA(player, class: string)
	return anvil_bench_player_methods.FindFirstChildOfClass(player, class)
end
-- Player:Move, which the controls call each frame: the character's Humanoid moves.
function anvil_bench_player_methods.Move(player, direction: Vector3, relative: boolean?)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid:Move(direction, relative == true)
	end
end
function anvil_bench_player_methods.GetMouse(player)
	return rawget(player, "__mouse")
end

-- Players says when LocalPlayer changes; it never does here.
local anvil_bench_players_signals = {}
function anvil_bench_players.GetPropertyChangedSignal(_, name: string)
	local s = anvil_bench_players_signals[name]
	if s == nil then
		s = anvil_bench_signal()
		anvil_bench_players_signals[name] = s
	end
	return s
end
anvil_bench_players.CharacterAutoLoads = true

-- The mouse a LocalScript gets from Player:GetMouse(), still in the middle of the screen.
local function anvil_bench_mouse()
	return {
		Hit = CFrame.new(),
		Origin = CFrame.new(),
		Target = nil,
		TargetFilter = nil,
		UnitRay = Ray.new(Vector3.zero, Vector3.new(0, 0, -1)),
		X = 0,
		Y = 0,
		ViewSizeX = 1920,
		ViewSizeY = 1080,
		Icon = "",
		Move = anvil_bench_signal(),
		Button1Down = anvil_bench_signal(),
		Button1Up = anvil_bench_signal(),
		Button2Down = anvil_bench_signal(),
		Button2Up = anvil_bench_signal(),
		WheelForward = anvil_bench_signal(),
		WheelBackward = anvil_bench_signal(),
		Idle = anvil_bench_signal(),
	}
end

-- The player whose client this is joins with a character of Roblox's: a default R15 character
-- in Workspace, at `at`, which the camera follows from the start.
function anvil_bench.camera_player(name: string, id: number, at: CFrame)
	local player = anvil_bench.local_player(name, id)
	local starter = anvil_bench_game:GetService("StarterPlayer")
	anvil_bench_player_props[player] = {
		CameraMode = starter.CameraMode,
		CameraMinZoomDistance = starter.CameraMinZoomDistance,
		CameraMaxZoomDistance = starter.CameraMaxZoomDistance,
		DevCameraOcclusionMode = starter.DevCameraOcclusionMode,
		DevComputerCameraMode = starter.DevComputerCameraMovementMode,
		DevTouchCameraMode = starter.DevTouchCameraMovementMode,
		DevComputerMovementMode = starter.DevComputerMovementMode,
		DevTouchMovementMode = starter.DevTouchMovementMode,
		DevEnableMouseLock = starter.EnableMouseLockOption,
		AutoJumpEnabled = starter.AutoJumpEnabled,
		HealthDisplayDistance = starter.HealthDisplayDistance,
		NameDisplayDistance = starter.NameDisplayDistance,
		Character = false,
	}
	-- PlayerScripts, which a server cannot make: the camera modes a client offers are registered on it.
	local scripts = {
		Name = "PlayerScripts",
		ClassName = "PlayerScripts",
		RegisterComputerCameraMovementMode = function() end,
		RegisterTouchCameraMovementMode = function() end,
		RegisterComputerMovementMode = function() end,
		RegisterTouchMovementMode = function() end,
	}
	rawset(player, "PlayerScripts", scripts)
	local backpack = anvil_bench_roblox_instance.new("Backpack")
	rawset(player, "Backpack", backpack)
	rawset(player, "__mouse", anvil_bench_mouse())
	rawset(player, "CharacterAdded", anvil_bench_signal())
	rawset(player, "CharacterRemoving", anvil_bench_signal())
	rawset(player, "CharacterAppearanceLoaded", anvil_bench_signal())
	local players = anvil_bench_game:GetService("Players")
	local rig = players:CreateHumanoidModelFromDescription(anvil_bench_roblox_instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	rig.Name = name
	rig:PivotTo(at)
	rig.Parent = workspace
	player.Character = rig
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Custom
	camera.CameraSubject = rig:FindFirstChildOfClass("Humanoid")
	player.CharacterAdded:Fire(rig)
	return player, rig
end

-- The mouse moves by (dx, dy) pixels: UserInputService's InputChanged, then what is bound to the
-- mouse's movement in ContextActionService.
function anvil_bench.mouse_move(dx: number, dy: number)
	local io = anvil_bench_input_io(nil, Enum.UserInputType.MouseMovement, Enum.UserInputState.Change)
	io.Delta = Vector3.new(dx, dy, 0)
	anvil_bench_uis.__delta = Vector2.new(dx, dy)
	anvil_bench_uis_events.InputChanged:Fire(io, false)
	anvil_bench_cas_dispatch(io)
end
function anvil_bench_uis.GetMouseDelta()
	return rawget(anvil_bench_uis, "__delta") or Vector2.zero
end
anvil_bench_uis.MouseIcon = ""

-- The player's own settings (UserGameSettings): Roblox's, read from the server, except what the
-- player or a camera changes, which a script on a server may not write; those changes are kept
-- here, each with its changed signal.
local anvil_bench_settings_real = UserSettings():GetService("UserGameSettings")
local anvil_bench_settings_set = {}
local anvil_bench_settings_signals = {}
local anvil_bench_settings_changed = anvil_bench_signal()
local anvil_bench_settings = setmetatable({}, {
	__type = "Instance",
	__index = function(_, key)
		local value = anvil_bench_settings_set[key]
		if value ~= nil then
			return value
		end
		if key == "Changed" then
			return anvil_bench_settings_changed
		elseif key == "GetPropertyChangedSignal" then
			return function(_, name)
				anvil_bench_settings_signals[name] = anvil_bench_settings_signals[name] or anvil_bench_signal()
				return anvil_bench_settings_signals[name]
			end
		end
		value = anvil_bench_settings_real[key]
		if type(value) == "function" then
			return function(_, ...)
				return value(anvil_bench_settings_real, ...)
			end
		end
		return value
	end,
	__newindex = function(_, key, value)
		if anvil_bench_settings_set[key] == value then
			return
		end
		anvil_bench_settings_set[key] = value
		local s = anvil_bench_settings_signals[key]
		if s then
			s:Fire()
		end
		anvil_bench_settings_changed:Fire(key)
	end,
})
local anvil_bench_user_settings = UserSettings()
local function UserSettings()
	return setmetatable({}, {
		__index = function(_, key)
			if key == "GetService" or key == "GetFFlag" or key == "IsUserFeatureEnabled" then
				return function(_, name)
					if key == "GetService" and name == "UserGameSettings" then
						return anvil_bench_settings
					end
					return anvil_bench_user_settings[key](anvil_bench_user_settings, name)
				end
			end
			if key == "GameSettings" then
				return anvil_bench_settings
			end
			return anvil_bench_user_settings[key]
		end,
	})
end
-- The player turns a setting of theirs on, such as Shift Lock Switch.
function anvil_bench.setting(name: string, value: any)
	anvil_bench_settings[name] = value
end
