--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enemy = require(ReplicatedStorage.Shared.Enemy)

local Waves = {}

function Waves.boss(model: Model): Enemy.Enemy
	local boss: Enemy.Enemy = { health = 1000, speed = 8, model = model }
	return boss
end

function Waves.step(enemies: { Enemy.Enemy }, dt: number)
	for _, enemy in enemies do
		if enemy.health < 50 then
			enemy.speed = 24
		end
		Enemy.damage(enemy, dt)
	end
end

return Waves
