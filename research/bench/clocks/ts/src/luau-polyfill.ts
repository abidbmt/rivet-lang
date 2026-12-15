// luau-polyfill (@rbxts/luau-polyfill 1.1.3, howmanysmall, MIT), whose timers are jsdotlua's
// @jsdotlua/timers as they are: setTimeout and setInterval in milliseconds, on task.delay.
import { clearInterval, clearTimeout, setInterval, setTimeout } from "@rbxts/luau-polyfill";

export = () => ({
	after: (seconds: number, f: () => void) => setTimeout(f, seconds * 1000),
	every: (seconds: number, f: () => void) => setInterval(f, seconds * 1000),
	cancel_after: (timeout: ReturnType<typeof setTimeout>) => clearTimeout(timeout),
	cancel_every: (interval: ReturnType<typeof setInterval>) => clearInterval(interval),
});
