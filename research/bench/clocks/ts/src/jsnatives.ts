// jsnatives (@rbxts/jsnatives 1.1.5, RsMan-Dev, MIT): setTimeout and setInterval in milliseconds,
// each a symbol that clearTimeout and clearInterval take; on task.delay.
import { clearInterval, clearTimeout, setInterval, setTimeout } from "@rbxts/jsnatives";

export = () => ({
	after: (seconds: number, f: () => void) => setTimeout(f, seconds * 1000),
	every: (seconds: number, f: () => void) => setInterval(f, seconds * 1000),
	cancel_after: (timeout: symbol) => clearTimeout(timeout),
	cancel_every: (interval: symbol) => clearInterval(interval),
});
