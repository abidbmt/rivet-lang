// tool_pack's Timer (@rbxts/tool_pack 2.1.10, Velover, MIT): Timer.Builder() with WithWaitTime,
// WithOneShot, WithTimeOutCallback and WithAutoStart, then Destroy(). On Heartbeat; its timeout is
// a BindableEvent. Imported from its file, not the index, which loads every tool of the package.
import { Timer } from "@rbxts/tool_pack/out/classes/timers/timer";

const make = (seconds: number, once: boolean, f: () => void) =>
	Timer.Builder().WithWaitTime(seconds).WithOneShot(once).WithTimeOutCallback(f).WithAutoStart().Build();

export = () => ({
	after: (seconds: number, f: () => void) => make(seconds, true, f),
	every: (seconds: number, f: () => void) => make(seconds, false, f),
	cancel: (timer: Timer) => timer.Destroy(),
});
