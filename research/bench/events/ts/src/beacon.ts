// Beacon (@rbxts/beacon 2.1.1, Sleitnick, MIT), as its README: new Signal<T>(), Connect, Fire,
// Wait, Once, connection.Disconnect(). Each handler runs in task.spawn.
import { Connection, Signal } from "@rbxts/beacon";

type Gathered = [bee: Model, flower: Part, nectar: number];

export = () => ({
	make: () => new Signal<Gathered>(),
	on: (e: Signal<Gathered>, f: (...args: Gathered) => void) => e.Connect(f),
	off: (_: unknown, c: Connection<Gathered>) => c.Disconnect(),
	fire: (e: Signal<Gathered>, bee: Model, flower: Part, nectar: number) => e.Fire(bee, flower, nectar),
	wait: (e: Signal<Gathered>) => e.Wait(),
	once: (e: Signal<Gathered>, f: (...args: Gathered) => void) => e.Once(f),
});
