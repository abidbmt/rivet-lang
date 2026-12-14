import { Players, ReplicatedStorage } from "@rbxts/services";
import { addCoins, buy } from "./coins";

const remote = new Instance("RemoteEvent");
remote.Name = "Buy";
remote.Parent = ReplicatedStorage;

remote.OnServerEvent.Connect((player, item) => {
	if (typeIs(item, "string")) {
		buy(player, item);
	}
});

Players.PlayerAdded.Connect((player) => addCoins(player, 0));
