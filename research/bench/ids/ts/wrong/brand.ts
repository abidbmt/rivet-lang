// The slips, with @rbxts/brand: a place id where a user id goes, a bare number where one goes,
// coins added to gems.
import { Brand, make } from "@rbxts/brand";

type UserId = Brand<number, "UserId">;
type PlaceId = Brand<number, "PlaceId">;
type Coins = Brand<number, "Coins">;
type Gems = Brand<number, "Gems">;
const PlaceId = make<PlaceId>();
const Coins = make<Coins>();
const Gems = make<Gems>();

function ban(id: UserId) {
	return id;
}
function earn(coins: Coins): Coins {
	return coins;
}

ban(PlaceId(game.PlaceId));
ban(game.PlaceId);
earn(Coins(5) + Gems(2));
const total: Coins = Coins(5) + Coins(2);
export {};
