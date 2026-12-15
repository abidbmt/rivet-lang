// rx (@rbxts/rx 7.8.2-rc.1, lisachandra's port of RxJS, Apache-2.0): timer(ms) and interval(ms),
// each subscribed to and unsubscribed to stop; on luau-polyfill's timers.
import { interval, Subscription, timer } from "@rbxts/rx";

export = () => ({
	after: (seconds: number, f: () => void) => timer(seconds * 1000).subscribe(() => f()),
	every: (seconds: number, f: () => void) => interval(seconds * 1000).subscribe(() => f()),
	cancel: (subscription: Subscription) => subscription.unsubscribe(),
});
