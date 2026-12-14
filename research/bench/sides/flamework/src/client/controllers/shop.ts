import { Controller, OnStart } from "@flamework/core";
import { Events } from "client/network";
import { canAfford } from "shared/shop";

@Controller()
export class ShopController implements OnStart {
	onStart() {
		if (canAfford(40, "Bow")) {
			Events.buy.fire("Bow");
		}
	}
}
