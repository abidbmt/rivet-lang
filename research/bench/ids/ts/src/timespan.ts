// @rbxts/timespan 1.0.2 (noahwillcrow, ISC): a TimeSpan class, `TimeSpan.fromSeconds(2)`,
// `a.add(b)`, `a.lt(b)`, `d.totalMilliseconds()`, held as whole milliseconds: "Any TimeSpan that
// would have a fractional part of a millisecond is rounded away from zero".
import { TimeSpan } from "@rbxts/timespan";

export = () => ({
	time: {
		make: (seconds: number) => TimeSpan.fromSeconds(seconds),
		add: (a: TimeSpan, b: TimeSpan) => a.add(b),
		less: (a: TimeSpan, b: TimeSpan) => a.lt(b),
		ms: (d: TimeSpan) => d.totalMilliseconds(),
		seconds: (d: TimeSpan) => d.totalSeconds(),
	},
	extra: [
		["TimeSpan.fromMilliseconds(250), in seconds", () => TimeSpan.fromMilliseconds(250).totalSeconds()],
		["TimeSpan.fromSeconds(1 / 60), a frame, in seconds", () => TimeSpan.fromSeconds(1 / 60).totalSeconds()],
	],
});
