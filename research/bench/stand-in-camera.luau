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
rivet_bench.client_side = true

-- The player's properties a camera and controls read, at Roblox's defaults (StarterPlayer's, read
-- on Roblox by camera.luau), each with its own changed signal, as Roblox's Player has.
local rivet_bench_player_props = {}
local rivet_bench_player_signals = {}
local rivet_bench_player_changed = {}
local function rivet_bench_prop_signal(player, name: string)
	local signals = rivet_bench_player_signals[player]
	if signals == nil then
		signals = {}
		rivet_bench_player_signals[player] = signals
	end
	local s = signals[name]
	if s == nil then
		s = rivet_bench_signal()
		signals[name] = s
	end
	return s
end
rivet_bench_player_meta.__index = function(player, key)
	local props = rivet_bench_player_props[player]
	if props ~= nil and props[key] ~= nil then
		return props[key]
	end
	if key == "Changed" then
		local s = rivet_bench_player_changed[player]
		if s == nil then
			s = rivet_bench_signal()
			rivet_bench_player_changed[player] = s
		end
		return s
	end
	return rivet_bench_player_methods[key]
end
rivet_bench_player_meta.__newindex = function(player, key, value)
	local props = rivet_bench_player_props[player]
	if props == nil or props[key] == nil then
		rawset(player, key, value)
		return
	end
	if props[key] == value then
		return
	end
	props[key] = value
	rivet_bench_prop_signal(player, key):Fire()
	local changed = rivet_bench_player_changed[player]
	if changed then
		changed:Fire(key)
	end
end
function rivet_bench_player_methods.GetPropertyChangedSignal(player, name: string)
	return rivet_bench_prop_signal(player, name)
end
function rivet_bench_player_methods.FindFirstChild(player, name: string)
	local child = rawget(player, name)
	return if rivet_bench_typeof(child) == "Instance" or rivet_bench_typeof(child) == "table" then child else nil
end
function rivet_bench_player_methods.WaitForChild(player, name: string)
	return rivet_bench_player_methods.FindFirstChild(player, name) or error(`the stand-in's player has no {name}`, 2)
end
function rivet_bench_player_methods.FindFirstChildOfClass(player, class: string)
	for _, name in { "PlayerGui", "PlayerScripts", "Backpack" } do
		local child = rawget(player, name)
		if child and child.ClassName == class then
			return child
		end
	end
	return nil
end
function rivet_bench_player_methods.FindFirstChildWhichIsA(player, class: string)
	return rivet_bench_player_methods.FindFirstChildOfClass(player, class)
end
-- Player:Move, which the controls call each frame: the character's Humanoid moves.
function rivet_bench_player_methods.Move(player, direction: Vector3, relative: boolean?)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid:Move(direction, relative == true)
	end
end
function rivet_bench_player_methods.GetMouse(player)
	return rawget(player, "__mouse")
end

-- Players says when LocalPlayer changes; it never does here.
local rivet_bench_players_signals = {}
function rivet_bench_players.GetPropertyChangedSignal(_, name: string)
	local s = rivet_bench_players_signals[name]
	if s == nil then
		s = rivet_bench_signal()
		rivet_bench_players_signals[name] = s
	end
	return s
end
rivet_bench_players.CharacterAutoLoads = true

-- The mouse a LocalScript gets from Player:GetMouse(), still in the middle of the screen.
local function rivet_bench_mouse()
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
		Move = rivet_bench_signal(),
		Button1Down = rivet_bench_signal(),
		Button1Up = rivet_bench_signal(),
		Button2Down = rivet_bench_signal(),
		Button2Up = rivet_bench_signal(),
		WheelForward = rivet_bench_signal(),
		WheelBackward = rivet_bench_signal(),
		Idle = rivet_bench_signal(),
	}
end

-- The player whose client this is joins with a character of Roblox's: a default R15 character
-- in Workspace, at `at`, which the camera follows from the start.
function rivet_bench.camera_player(name: string, id: number, at: CFrame)
	local player = rivet_bench.local_player(name, id)
	local starter = rivet_bench_game:GetService("StarterPlayer")
	rivet_bench_player_props[player] = {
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
	local backpack = rivet_bench_roblox_instance.new("Backpack")
	rawset(player, "Backpack", backpack)
	rawset(player, "__mouse", rivet_bench_mouse())
	rawset(player, "CharacterAdded", rivet_bench_signal())
	rawset(player, "CharacterRemoving", rivet_bench_signal())
	rawset(player, "CharacterAppearanceLoaded", rivet_bench_signal())
	local players = rivet_bench_game:GetService("Players")
	local rig = players:CreateHumanoidModelFromDescription(rivet_bench_roblox_instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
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
function rivet_bench.mouse_move(dx: number, dy: number)
	local io = rivet_bench_input_io(nil, Enum.UserInputType.MouseMovement, Enum.UserInputState.Change)
	io.Delta = Vector3.new(dx, dy, 0)
	rivet_bench_uis.__delta = Vector2.new(dx, dy)
	rivet_bench_uis_events.InputChanged:Fire(io, false)
	rivet_bench_cas_dispatch(io)
end
function rivet_bench_uis.GetMouseDelta()
	return rawget(rivet_bench_uis, "__delta") or Vector2.zero
end
rivet_bench_uis.MouseIcon = ""

-- The player's own settings (UserGameSettings): Roblox's, read from the server, except what the
-- player or a camera changes, which a script on a server may not write; those changes are kept
-- here, each with its changed signal.
local rivet_bench_settings_real = UserSettings():GetService("UserGameSettings")
local rivet_bench_settings_set = {}
local rivet_bench_settings_signals = {}
local rivet_bench_settings_changed = rivet_bench_signal()
local rivet_bench_settings = setmetatable({}, {
	__type = "Instance",
	__index = function(_, key)
		local value = rivet_bench_settings_set[key]
		if value ~= nil then
			return value
		end
		if key == "Changed" then
			return rivet_bench_settings_changed
		elseif key == "GetPropertyChangedSignal" then
			return function(_, name)
				rivet_bench_settings_signals[name] = rivet_bench_settings_signals[name] or rivet_bench_signal()
				return rivet_bench_settings_signals[name]
			end
		end
		value = rivet_bench_settings_real[key]
		if type(value) == "function" then
			return function(_, ...)
				return value(rivet_bench_settings_real, ...)
			end
		end
		return value
	end,
	__newindex = function(_, key, value)
		if rivet_bench_settings_set[key] == value then
			return
		end
		rivet_bench_settings_set[key] = value
		local s = rivet_bench_settings_signals[key]
		if s then
			s:Fire()
		end
		rivet_bench_settings_changed:Fire(key)
	end,
})
local rivet_bench_user_settings = UserSettings()
local function UserSettings()
	return setmetatable({}, {
		__index = function(_, key)
			if key == "GetService" or key == "GetFFlag" or key == "IsUserFeatureEnabled" then
				return function(_, name)
					if key == "GetService" and name == "UserGameSettings" then
						return rivet_bench_settings
					end
					return rivet_bench_user_settings[key](rivet_bench_user_settings, name)
				end
			end
			if key == "GameSettings" then
				return rivet_bench_settings
			end
			return rivet_bench_user_settings[key]
		end,
	})
end
-- The player turns a setting of theirs on, such as Shift Lock Switch.
function rivet_bench.setting(name: string, value: any)
	rivet_bench_settings[name] = value
end
