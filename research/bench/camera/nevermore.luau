-- Nevermore's camera stack (@quenty/camera's CameraStackService): Roblox's camera runs as it is, at
-- the bottom of the stack, read each frame by DefaultCamera; an effect on top moves it 1.75 studs
-- right, over the shoulder, as the package's README composes effects.
return function(ctx)
	ctx.start_player_module()
	local require = require(ctx.Packages.Nevermore.camera.Client.loader).load(ctx.Packages.Nevermore.camera.Client) -- bench
	local CameraStackService = require("CameraStackService")
	local CustomCameraEffect = require("CustomCameraEffect")
	local ServiceBag = require("ServiceBag")

	local serviceBag = ServiceBag.new()
	local cameraStack = serviceBag:GetService(CameraStackService)
	serviceBag:Init()
	serviceBag:Start()

	local default = cameraStack:GetDefaultCamera()
	cameraStack:Add(CustomCameraEffect.new(function()
		local state = default.CameraState
		state.CFrame = state.CFrame * CFrame.new(1.75, 0, 0)
		return state
	end))
end
