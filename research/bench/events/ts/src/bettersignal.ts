// BetterSignal (@rbxts/bettersignal 0.1.2, TrizaCorporation, ISC by its package.json), as its
// README: new BetterSignal(), Connect, Fire, Wait, connection.Disconnect(). It has no once.
import { BetterSignal, BetterSignalConnection } from "@rbxts/bettersignal";

export = () => ({
	make: () => new BetterSignal(),
	on: (e: BetterSignal, f: (bee: Model, flower: Part, nectar: number) => void) =>
		e.Connect(f as (...args: unknown[]) => void),
	off: (_: unknown, c: BetterSignalConnection) => c.Disconnect(),
	fire: (e: BetterSignal, bee: Model, flower: Part, nectar: number) => e.Fire(bee, flower, nectar),
	wait: (e: BetterSignal) => e.Wait(),
});
