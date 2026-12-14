--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from limit.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_cast = rivet_remotes:WaitForChild("cast")
local remote_report = rivet_remotes:WaitForChild("report")
local remote_free = rivet_remotes:WaitForChild("free")
local remote_rename = rivet_remotes:WaitForChild("rename")
do
	remote_cast:FireServer("Heal", Vector3.new(1, 2, 3))
	remote_report:FireServer("hello")
	remote_free:FireServer()
	remote_rename:FireServer("Ana", "Onward", nil)
end
return nil
