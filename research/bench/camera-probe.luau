-- What a server of the test place says about Roblox's camera, controls and characters (pain 42,
-- research/player-scripts.md). Run on Roblox: python3 tools/roblox-run.py research/bench/camera-probe.luau
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")

local function ask(question: string, f: () -> any)
	local ok, answer = pcall(f)
	print(`probe | {question} | {if ok then tostring(answer) else "error: " .. tostring(answer)}`)
end

ask("Roblox", function()
	return version()
end)
ask("workspace.CurrentCamera", function()
	local camera = workspace.CurrentCamera
	camera.CFrame = CFrame.new(1, 2, 3)
	return `{camera:GetFullName()}, CFrame set to {camera.CFrame.Position}`
end)
ask("UserSettings().GameSettings, read", function()
	local settings = UserSettings().GameSettings
	return `RotationType {settings.RotationType.Name}, ControlMode {settings.ControlMode.Name}, IsUserFeatureEnabled("UserFixStuckShiftLock") {UserSettings():IsUserFeatureEnabled("UserFixStuckShiftLock")}`
end)
ask("UserSettings().GameSettings.ControlMode, set", function()
	UserSettings().GameSettings.ControlMode = Enum.ControlMode.MouseLockSwitch
	return UserSettings().GameSettings.ControlMode
end)
ask("UserSettings():GetService(\"UserGameSettings\").ControlMode, set", function()
	local settings = UserSettings():GetService("UserGameSettings")
	settings.ControlMode = Enum.ControlMode.MouseLockSwitch
	return settings.ControlMode
end)
ask("StarterPlayer.AvatarJointUpgrade, read", function()
	return (StarterPlayer :: any).AvatarJointUpgrade
end)
ask("StarterPlayer", function()
	return `CameraMode {StarterPlayer.CameraMode.Name}, EnableMouseLockOption {StarterPlayer.EnableMouseLockOption}, zoom {StarterPlayer.CameraMinZoomDistance} to {StarterPlayer.CameraMaxZoomDistance}`
end)
ask("RunService:BindToRenderStep", function()
	RunService:BindToRenderStep("probe", Enum.RenderPriority.Camera.Value, function() end)
	return "bound"
end)
ask("RunService.RenderStepped", function()
	return RunService.RenderStepped:Connect(function() end)
end)

local rig = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
rig.Parent = workspace
ask("a default R15 character's joints", function()
	local count = {}
	for _, part in rig:GetDescendants() do
		if part:IsA("JointInstance") or part:IsA("Constraint") then
			count[part.ClassName] = (count[part.ClassName] or 0) + 1
		end
	end
	local said = {}
	for class, n in count do
		table.insert(said, `{n} {class}`)
	end
	table.sort(said)
	return table.concat(said, ", ")
end)
ask("its LeftShoulder's Part0, set", function()
	local shoulder = rig.LeftUpperArm.LeftShoulder :: any
	shoulder.Part0 = rig.UpperTorso
	return `{shoulder.ClassName}, set`
end)
ask("a new Motor6D's Part0, set", function()
	local joint = Instance.new("Motor6D")
	joint.Part0 = rig.UpperTorso
	return "set"
end)
ask("its Animate's moves", function()
	local animate = rig:FindFirstChild("Animate")
	local moves = {}
	for _, child in animate:GetChildren() do
		if child:IsA("StringValue") then
			table.insert(moves, child.Name)
		end
	end
	table.sort(moves)
	return `{#moves} StringValues: {table.concat(moves, ", ")}`
end)
