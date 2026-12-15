-- Shift lock forced by hand on Roblox's own camera, the way DevForum answers write it (239206):
-- after the camera each frame, the mouse stays locked in the middle, the camera sits over the
-- right shoulder, and the character turns to where the camera looks.
return function(ctx)
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local player = Players.LocalPlayer
	ctx.start_player_module()
	RunService:BindToRenderStep("ShiftLock", Enum.RenderPriority.Camera.Value + 1, function()
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid == nil or root == nil then
			return
		end
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		humanoid.AutoRotate = false
		humanoid.CameraOffset = Vector3.new(1.75, 0, 0)
		local look = workspace.CurrentCamera.CFrame.LookVector
		root.CFrame = CFrame.lookAt(root.Position, root.Position + Vector3.new(look.X, 0, look.Z))
	end)
end
