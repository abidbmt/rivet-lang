--!strict
export type Enemy = {
	health: number,
	speed: number,
	model: Model,
}

local Enemy = {}

function Enemy.new(model: Model): Enemy
	return { health = 100, speed = 16, model = model }
end

function Enemy.damage(enemy: Enemy, amount: number)
	enemy.health -= amount
end

function Enemy.alive(enemy: Enemy): boolean
	return enemy.health > 0
end

return Enemy
