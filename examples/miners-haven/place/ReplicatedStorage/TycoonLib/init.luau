local lib = {}


function lib.getTycoon(Player)
	if Player:FindFirstChild("ActiveTycoon") then
		return Player.ActiveTycoon.Value
	end
end

lib.PermTemplate = script.Template:Clone()

function lib.hasPermission(Player, Task)
	local Tycoon = lib.getTycoon(Player)
	if Tycoon then
		local Owner = game.Players:FindFirstChild(Tycoon.Owner.Value)
		if Owner then
			if Owner == Player then
				return true
			else
				local Perms = Player.Permissions:FindFirstChild(Owner.Name)
				if Perms then
					if Perms:FindFirstChild(Task) and Perms[Task].Value then
						return true
					end
				end
			end
		end
	end
	return false
end

return lib
