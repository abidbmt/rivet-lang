import { Enemy, damage } from "shared/enemy";

export function boss(model: Model): Enemy {
	const b: Enemy = { health: 1000, speed: 8, model };
	return b;
}

export function step(enemies: Enemy[], dt: number) {
	for (const enemy of enemies) {
		if (enemy.health < 50) {
			enemy.speed = 24;
		}
		damage(enemy, dt);
	}
}
