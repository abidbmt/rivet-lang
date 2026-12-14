import { OnStart, Service } from "@flamework/core";
import { Players } from "@rbxts/services";
import { Events } from "server/network";
import { PRICES, canAfford } from "shared/shop";
import { SaleService } from "./sale";

@Service()
export class CoinsService implements OnStart {
	private coins = new Map<Player, number>();

	constructor(private readonly sale: SaleService) {}

	onStart() {
		Events.buy.connect((player, item) => this.buy(player, item));
		Players.PlayerAdded.Connect((player) => this.add(player, 0));
	}

	add(player: Player, amount: number) {
		this.coins.set(player, (this.coins.get(player) ?? 100) + amount);
	}

	buy(player: Player, item: string) {
		const have = this.coins.get(player) ?? 100;
		if (canAfford(have, item)) {
			this.coins.set(player, have - PRICES[item] * this.sale.factor);
		}
	}
}
