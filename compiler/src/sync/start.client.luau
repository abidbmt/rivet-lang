-- Written by Rivet: runs the client's part on each player's client. Synced by
-- `rivet dev`, it also lets Rivet's plugin restart the client in a playtest:
-- the screens the last run made are taken out first.
if game:GetService("RunService"):IsStudio() then
	local player = game:GetService("Players").LocalPlayer
	local gui = player:FindFirstChildOfClass("PlayerGui")
	local starter = game:GetService("StarterGui")
	local live = _G.rivet_live
	if live == nil then
		live = { kept = {} }
		_G.rivet_live = live
		if gui then
			for _, child in gui:GetChildren() do
				live.kept[child] = true
			end
		end
	elseif gui then
		for _, child in gui:GetChildren() do
			if not live.kept[child] and starter:FindFirstChild(child.Name) == nil then
				child:Destroy()
			end
		end
	end
end

require(script.Parent.client)
