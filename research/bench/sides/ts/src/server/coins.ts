import { PRICES, canAfford } from "shared/shop";
import { Sale } from "./sale";

const coins = new Map<Player, number>();

export function addCoins(player: Player, amount: number) {
	coins.set(player, (coins.get(player) ?? 100) + amount);
}

export function buy(player: Player, item: string) {
	const have = coins.get(player) ?? 100;
	if (canAfford(have, item)) {
		coins.set(player, have - PRICES[item] * Sale.factor);
	}
}
