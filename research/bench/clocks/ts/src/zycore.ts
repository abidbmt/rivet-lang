// zycore (@rbxts/zycore 2.8.1, zyrakia, MIT): setTimeout(f, seconds) and setInterval(f, seconds),
// each a thread on task.wait with destroy(); Time.toClockMinutesSeconds for the text; Time.now().
// Imported from their files, not the index, which loads every module of the package.
import { setInterval, setTimeout } from "@rbxts/zycore/out/Interval";
import { Time } from "@rbxts/zycore/out/Time";

export = () => ({
	after: (seconds: number, f: () => void) => setTimeout(f, seconds),
	every: (seconds: number, f: () => void) => setInterval(f, seconds),
	cancel: (handle: { destroy: () => void }) => handle.destroy(),
	text: (ends: number) => Time.toClockMinutesSeconds(ends - game.Workspace.GetServerTimeNow()),
	now: () => Time.now(),
});
