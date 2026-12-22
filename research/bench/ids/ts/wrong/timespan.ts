// The slips, with @rbxts/timespan: milliseconds where seconds go, a number where a TimeSpan goes,
// a TimeSpan where Roblox wants seconds.
import { TimeSpan } from "@rbxts/timespan";

function cooldown(span: TimeSpan) {
	return span;
}

const delayMs = 250;
cooldown(TimeSpan.fromSeconds(delayMs));
cooldown(delayMs);
task.wait(TimeSpan.fromSeconds(2));
export {};
