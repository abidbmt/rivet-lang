// The slips, with rotype's Brand and Flavor: a place id where a user id goes, a bare number where
// one goes.
import { Brand, Flavor, Number, Pipe, parse } from "@rbxts/rotype";

type UserId = Brand<"UserId", number>;
type PlayerId = Flavor<"UserId", number>;
const PlaceIdSchema = Pipe(Number(), Brand("PlaceId"));

function ban(id: UserId) {
	return id;
}
function kick(id: PlayerId) {
	return id;
}

ban(parse(PlaceIdSchema, game.PlaceId).unwrap());
ban(game.PlaceId);
kick(game.PlaceId);
export {};
