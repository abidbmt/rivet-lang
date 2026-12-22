// The slips, with valibot's brand: a place id where a user id goes, a bare number where one goes.
import * as v from "@rbxts/valibot";

const UserIdSchema = v.pipe(v.number(), v.brand("UserId"));
const PlaceIdSchema = v.pipe(v.number(), v.brand("PlaceId"));
type UserId = v.InferOutput<typeof UserIdSchema>;

function ban(id: UserId) {
	return id;
}

ban(v.parse(PlaceIdSchema, game.PlaceId));
ban(game.PlaceId);
export {};
