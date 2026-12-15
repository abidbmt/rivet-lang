// SignalsTooling (@rbxts/signals-tooling 1.0.8, Bytebit, MIT), as its README: new Signal<T>(),
// Connect, fire, Wait, connection.Disconnect(), and listenOnce(signal, f) for once.
import { listenOnce, Signal } from "@rbxts/signals-tooling";

type Gathered = (bee: Model, flower: Part, nectar: number) => void;

export = () => ({
	make: () => new Signal<Gathered>(),
	on: (e: Signal<Gathered>, f: Gathered) => e.Connect(f),
	off: (_: unknown, c: { Disconnect(): void }) => c.Disconnect(),
	fire: (e: Signal<Gathered>, bee: Model, flower: Part, nectar: number) => e.fire(bee, flower, nectar),
	wait: (e: Signal<Gathered>) => e.Wait(),
	once: (e: Signal<Gathered>, f: Gathered) => listenOnce(e, f),
});
