import { ReplicatedStorage } from "@rbxts/services";
import { canAfford } from "shared/shop";

const remote = ReplicatedStorage.WaitForChild("Buy") as RemoteEvent;

if (canAfford(40, "Bow")) {
	remote.FireServer("Bow");
}
