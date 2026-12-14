import { Enemy } from "shared/enemy";

// shows each enemy's health above its model
export function show(enemy: Enemy) {
	enemy.model.SetAttribute("health", enemy.health);
}
