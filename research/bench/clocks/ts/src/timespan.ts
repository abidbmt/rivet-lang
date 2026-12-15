// timespan (@rbxts/timespan 1.0.2, noahwillcrow, ISC): TimeSpan.fromSeconds(seconds).toString(format),
// with the tokens of its README.
import { TimeSpan } from "@rbxts/timespan";

export = () => ({
	text: (ends: number) => TimeSpan.fromSeconds(math.max(ends - game.Workspace.GetServerTimeNow(), 0)).toString("%{M}:%{ss}"),
	readme: () => TimeSpan.fromSeconds(65.5).toString("%{m}m %{s}s"),
});
