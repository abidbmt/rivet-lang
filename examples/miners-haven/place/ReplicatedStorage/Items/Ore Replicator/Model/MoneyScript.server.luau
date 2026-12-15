
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)

script.Parent.Copy.Touched:connect(function(hit)
	if hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) and hit:FindFirstChild("Cloned") == nil then
		if script.Parent.Parent.Parent.Producing.Value then
			local tag = Instance.new("BoolValue",hit)
			tag.Name="Cloned"
			local part = hit:Clone()
			part.Name = hit.Name
			
	
			part.CFrame = script.Parent.Drop.CFrame
			part.Parent = workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name)
			part:SetNetworkOwner(hit:GetNetworkOwner())
		end
	end
end)