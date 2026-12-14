import { Enemy, damage } from "./enemy";

export interface Tower {
	health: number;
	damage: number;
	part: BasePart;
}

export function newTower(part: BasePart): Tower {
	return { health: 500, damage: 10, part };
}

export function fire(tower: Tower, target: Enemy) {
	if (tower.health > 0) {
		damage(target, tower.damage);
	}
}
