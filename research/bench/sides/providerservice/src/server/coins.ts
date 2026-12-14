import { providers } from "shared/providers";
import { PRICES, canAfford } from "shared/shop";
import { Sale } from "./sale";

const coins = new Map<Player, number>();

function addCoins(player: Player, amount: number) {
	coins.set(player, (coins.get(player) ?? 100) + amount);
}

function buy(player: Player, item: string) {
	const have = coins.get(player) ?? 100;
	if (canAfford(have, item)) {
		coins.set(player, have - PRICES[item] * Sale.factor);
	}
}

providers.connect("CoinsService", "addCoins", addCoins as (...args: unknown[]) => unknown);
providers.connect("CoinsService", "buy", buy as (...args: unknown[]) => unknown);

export type CoinsService = { addCoins: typeof addCoins; buy: typeof buy };
