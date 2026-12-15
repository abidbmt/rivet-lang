// Timer (@rbxts/timer 0.0.9, Bytebit, MIT), as its README: new Timer(seconds), completed.Connect,
// start(), destroy(); secondReached gives each whole second left. Once only, on Heartbeat.
import { Timer } from "@rbxts/timer";

export = () => ({
	after: (seconds: number, f: () => void) => {
		const timer = new Timer(seconds);
		timer.completed.Connect(f);
		timer.start();
		return timer;
	},
	cancel: (timer: Timer) => timer.destroy(),
	count: (seconds: number, shown: (left: number) => void) => {
		const timer = new Timer(seconds);
		timer.secondReached.Connect(shown);
		timer.completed.Connect(() => shown(0));
		timer.start();
		return timer;
	},
});
