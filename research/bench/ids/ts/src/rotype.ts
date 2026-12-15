// @rbxts/rotype 0.0.5 (MIT), a run-time type checker whose actions include `Brand("UserId")` and
// `Flavor("UserId")`; its README: "I'd probably not recommend you use this".
import { Brand, Number, Pipe, parse } from "@rbxts/rotype";

const UserIdSchema = Pipe(Number(), Brand("UserId"));

export = () => ({
	id: {
		user: (n: number) => parse(UserIdSchema, n).unwrap(),
		same: (a: unknown, b: unknown) => a === b,
	},
});
