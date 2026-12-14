--!strict
local Enemy = require(game:GetService("ReplicatedStorage").Shared.Enemy)

local Hud = {}

-- shows each enemy's health above its model
function Hud.show(enemy: Enemy.Enemy)
	enemy.model:SetAttribute("health", enemy.health)
end

return Hud
