import { Enemy, alive, damage } from "../shared/enemy";

export function dump(enemy: Enemy): string {
	return `${enemy["health"]} at speed ${enemy.speed}`;
}

export function heal(enemy: Enemy) {
	if (!alive(enemy)) {
		damage(enemy, -100);
	}
}
