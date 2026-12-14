import { Players, ReplicatedStorage } from "@rbxts/services";
import { providers } from "shared/providers";
import type { CoinsService } from "./coins";
import "./coins";

const coins = providers.getProvider("CoinsService") as unknown as CoinsService;

const remote = new Instance("RemoteEvent");
remote.Name = "Buy";
remote.Parent = ReplicatedStorage;

remote.OnServerEvent.Connect((player, item) => {
	if (typeIs(item, "string")) {
		coins.buy(player, item);
	}
});

Players.PlayerAdded.Connect((player) => coins.addCoins(player, 0));
providers.startAllProviders();
