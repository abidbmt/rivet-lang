// set-timeout (@rbxts/set-timeout 1.1.2, littensy, MIT), as its README: setTimeout(f, seconds) and
// setInterval(f, seconds) give the function that stops them; setCountdown(shown, seconds) gives a
// Promise, cancelled to stop; throttle(f, seconds) for a cooldown. All on Heartbeat.
import { setCountdown, setInterval, setTimeout, throttle } from "@rbxts/set-timeout";

export = () => ({
	after: (seconds: number, f: () => void) => setTimeout(f, seconds),
	every: (seconds: number, f: () => void) => setInterval(f, seconds),
	cancel: (stop: () => void) => stop(),
	count: (seconds: number, shown: (left: number) => void) => {
		const countdown = setCountdown(shown, seconds).then(() => shown(0));
		return () => countdown.cancel();
	},
	cooldown: (seconds: number, f: () => void) => throttle(f, seconds),
});
