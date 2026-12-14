--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Enemy = require(Shared.Enemy)

local Debug = {}

function Debug.dump(enemy: Enemy.Enemy): string
	return `{enemy["health"]} at speed {enemy.speed}`
end

function Debug.heal(enemy: Enemy.Enemy)
	if not Enemy.alive(enemy) then
		Enemy.damage(enemy, -100)
	end
end

return Debug
