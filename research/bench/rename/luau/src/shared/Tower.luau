--!strict
local Enemy = require(script.Parent.Enemy)

export type Tower = {
	health: number,
	damage: number,
	part: BasePart,
}

local Tower = {}

function Tower.new(part: BasePart): Tower
	return { health = 500, damage = 10, part = part }
end

function Tower.fire(tower: Tower, target: Enemy.Enemy)
	if tower.health > 0 then
		Enemy.damage(target, tower.damage)
	end
end

return Tower
