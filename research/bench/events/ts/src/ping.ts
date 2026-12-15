// Ping (@rbxts/ping 2.4.8, zyrakia, MIT), as its README: new Ping<T>(), fire, and the connector
// handed out to listeners: connector.connect, connector.wait; ping.once; connection.disconnect().
// A BindableEvent underneath.
import { Ping, PingConnection } from "@rbxts/ping";

type Gathered = [bee: Model, flower: Part, nectar: number];

export = () => ({
	make: () => new Ping<Gathered>(),
	on: (e: Ping<Gathered>, f: (...args: Gathered) => void) => e.connector.connect(f),
	off: (_: unknown, c: PingConnection) => c.disconnect(),
	fire: (e: Ping<Gathered>, bee: Model, flower: Part, nectar: number) => e.fire(bee, flower, nectar),
	wait: (e: Ping<Gathered>) => e.connector.wait(),
	once: (e: Ping<Gathered>, f: (...args: Gathered) => void) => e.once(f),
});
