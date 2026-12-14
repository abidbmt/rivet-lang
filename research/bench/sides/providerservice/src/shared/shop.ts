export const PRICES: Record<string, number> = { Sword: 50, Bow: 30 };

export function canAfford(coins: number, item: string) {
	const price = PRICES[item];
	return price !== undefined && coins >= price;
}
