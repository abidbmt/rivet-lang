import { ReplicatedStorage } from "@rbxts/services";
import { providers } from "shared/providers";
import { canAfford } from "shared/shop";

providers.connect("ShopController", "start", () => {
	const remote = ReplicatedStorage.WaitForChild("Buy") as RemoteEvent;
	if (canAfford(40, "Bow")) {
		remote.FireServer("Bow");
	}
});
providers.startAllProviders();
