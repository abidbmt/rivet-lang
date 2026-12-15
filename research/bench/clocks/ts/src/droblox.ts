// droblox-core's Timer (@rbxts/droblox-core 0.2.1, MIT): new Timer(resolution), finished.Connect,
// start(seconds), stop(). It checks tick() each resolution, here 0.1 s, through Promise.delay;
// its README has no docs. Imported from its file, not the index, which loads Roact.
import { Timer } from "@rbxts/droblox-core/services/timer";

export = () => ({
	after: (seconds: number, f: () => void) => {
		const timer = new Timer(0.1);
		timer.finished.Connect(f);
		timer.start(seconds);
		return timer;
	},
	cancel: (timer: Timer) => timer.stop(),
});
