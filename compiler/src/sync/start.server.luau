-- Written by Rivet: runs the program when the place runs. Synced by `rivet dev`,
-- it also lets Rivet's plugin restart the game in a playtest, when a build
-- comes: what the last run made is taken out first, and players stay.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

if game:GetService("RunService"):IsStudio() then
	local where = {
		workspace,
		ReplicatedStorage,
		game:GetService("ServerStorage"),
		game:GetService("Lighting"),
		game:GetService("Teams"),
		game:GetService("SoundService"),
		game:GetService("StarterGui"),
	}
	local live = _G.rivet_live
	if live == nil then
		live = { kept = {}, run = 0 }
		_G.rivet_live = live
		for _, service in where do
			for _, child in service:GetChildren() do
				live.kept[child] = true
			end
		end
	else
		for _, service in where do
			for _, child in service:GetChildren() do
				if not live.kept[child]
					and not child:IsA("Terrain")
					and not child:IsA("Camera")
					and child.Name ~= "RivetStudio" -- the plugin's own (plugin.luau)
					and Players:GetPlayerFromCharacter(child) == nil
				then
					child:Destroy()
				end
			end
		end
		for _, player in Players:GetPlayers() do
			for _, child in player:GetChildren() do
				if not (child:IsA("Backpack") or child:IsA("PlayerGui") or child:IsA("PlayerScripts") or child:IsA("StarterGear")) then
					child:Destroy()
				end
			end
		end
	end
	live.run += 1
	ReplicatedStorage:SetAttribute("RivetRun", live.run)
end

require(script.Parent.main)
