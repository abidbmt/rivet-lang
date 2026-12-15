// tool_pack's CallbackTimer (@rbxts/tool_pack 2.1.10, Velover, MIT): the same builder, on a thread
// of task.wait; each callback in task.spawn. Imported from its file, not the index.
import { CallbackTimer } from "@rbxts/tool_pack/out/classes/timers/callback_timer";

const make = (seconds: number, once: boolean, f: () => void) =>
	CallbackTimer.Builder().WithWaitTime(seconds).WithOneShot(once).WithTimeOutCallback(f).WithAutoStart().Build();

export = () => ({
	after: (seconds: number, f: () => void) => make(seconds, true, f),
	every: (seconds: number, f: () => void) => make(seconds, false, f),
	cancel: (timer: CallbackTimer) => timer.Destroy(),
});
