-- camera-shaker (osyrisrblx's roblox-ts package of Sleitnick's RbxCameraShaker, 1.0.8) on Roblox's
-- own camera: a sustained shake, the earthquake preset, as its README starts one.
return function(ctx)
	ctx.start_player_module()
	local CameraShaker = require(ctx.Packages.CameraShaker)
	local camera = workspace.CurrentCamera
	local shaker = CameraShaker.new(Enum.RenderPriority.Camera.Value + 1, function(shake)
		camera.CFrame = camera.CFrame * shake
	end)
	shaker:Start()
	shaker:ShakeSustain(CameraShaker.Presets.Earthquake)
end
