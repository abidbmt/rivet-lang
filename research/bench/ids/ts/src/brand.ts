// @rbxts/brand 0.0.3 (mathfox, MIT): `type UserId = Brand<number, "UserId">`, a number that only
// TypeScript tells apart, made by `make<UserId>()`, which "at runtime simply returns the value
// as-is"; with a validator it checks the value first.
import { Brand, make } from "@rbxts/brand";

type UserId = Brand<number, "UserId">;
const UserId = make<UserId>();
const CheckedUserId = make<UserId>((value) => {
	if (value <= 0 || value % 1 !== 0) {
		throw `not a user id: ${value}`;
	}
});

export = () => ({
	id: {
		user: (n: number) => UserId(n),
		same: (a: UserId, b: UserId) => a === b,
	},
	extra: [
		["a checked brand, make<UserId>(validator), of 1.5", () => CheckedUserId(1.5)],
	],
});
