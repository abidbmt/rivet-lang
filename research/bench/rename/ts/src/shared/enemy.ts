export interface Enemy {
	health: number;
	speed: number;
	model: Model;
}

export function newEnemy(model: Model): Enemy {
	return { health: 100, speed: 16, model };
}

export function damage(enemy: Enemy, amount: number) {
	enemy.health -= amount;
}

export function alive(enemy: Enemy): boolean {
	return enemy.health > 0;
}
