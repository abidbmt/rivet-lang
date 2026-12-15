--3D Gui Module by berezaa
local Gui3D = {}

local Folder = Instance.new("Folder",workspace)
Folder.Name = "Gui3D"

local Player = game.Players.LocalPlayer

function Gui3D:GuiTo3D(Gui, Distance)
	Distance = Distance or 5
	local Part = Instance.new("Part")
	Part.Anchored = true
	Part.CanCollide = false
	Part.Transparency = 1
	Part.Size = Vector3.new(5 * 16/9,5,0.1)
	
	local NewGui = Instance.new("SurfaceGui")
	NewGui.Name = Gui.Name
	
	for i,Child in pairs(Gui:GetChildren()) do
		Child.Parent = NewGui
	end
	NewGui.CanvasSize = Vector2.new(1920,1080)
	NewGui.Face = "Back"
	NewGui.AlwaysOnTop = true
	
	Part.Parent = Folder
	NewGui.Adornee = Part
	
	local GuiString = "3DGui"..Gui.Name..tostring(os.time())
	

	game:GetService("RunService"):BindToRenderStep(GuiString,Enum.RenderPriority.Camera.Value-1,function()
		if NewGui ~= nil then
			Part.CFrame = workspace.CurrentCamera.CFrame + (workspace.CurrentCamera.CFrame.lookVector * Distance)
		else
			Part:Destroy()
			game:GetService("RunService"):UnbindFromRenderStep(GuiString)
		end
	end)

	
	return NewGui
end

return Gui3D
