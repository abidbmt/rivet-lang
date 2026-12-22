// @rbxts/atlas 1.1.4 (surfdev7, MIT): `Conversions.distance.studsToMeters(studs)` and
// `Conversions.speed.mph(studsPerSecond)`, numbers in and out; its Conversions module alone, since
// the package's index loads its networking too.
import { Conversions } from "@rbxts/atlas/out/Conversions";

export = () => ({
	length: {
		studs: (n: number) => n,
		metres: (studs: number) => Conversions.distance.studsToMeters(studs),
		mph: (studsPerSecond: number) => Conversions.speed.mph(studsPerSecond),
		add: (a: number, b: number) => a + b,
	},
});
