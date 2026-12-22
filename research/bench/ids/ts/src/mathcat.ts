// @rbxts/mathcat 0.0.12-rc (shrjrd, MIT), a port of a vector maths library:
// `degreesToRadians(degrees)`, numbers in and out.
import { degreesToRadians } from "@rbxts/mathcat";

export = () => ({
	angle: {
		radians: (degrees: number) => degreesToRadians(degrees),
	},
});
