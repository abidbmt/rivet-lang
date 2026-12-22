// @rbxts/valibot 0.1.0 (mathfox, MIT), valibot ported: a schema whose pipe ends in `brand("UserId")`
// parses a value, checks it and gives it the brand, `parse(UserIdSchema, n)`.
import * as v from "@rbxts/valibot";

const UserIdSchema = v.pipe(v.number(), v.integer(), v.minValue(1), v.brand("UserId"));
type UserId = v.InferOutput<typeof UserIdSchema>;

export = () => ({
	id: {
		user: (n: number) => v.parse(UserIdSchema, n),
		same: (a: UserId, b: UserId) => a === b,
	},
	extra: [
		[
			"safeParse(UserIdSchema, 1.5), its first issue",
			() => {
				const result = v.safeParse(UserIdSchema, 1.5);
				return result.success ? result.output : result.issues[0].message;
			},
		],
	],
});
