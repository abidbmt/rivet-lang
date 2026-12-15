// Emitter (@rbxts/emitter 2.0.2, hero-ku, ISC by its package.json), as its README: an object made
// an emitter by CreateEmitter, with events by name: Subscribe gives an id, Unsubscribe(name, id),
// Fire(name, ...). It has no wait and no once.
import { CreateEmitter } from "@rbxts/emitter";

interface Events {
	gathered: (bee: Model, flower: Part, nectar: number) => void;
}

type Hive = ReturnType<typeof CreateEmitter<{}, Events>>;

export = () => ({
	make: () => CreateEmitter<{}, Events>({}),
	on: (e: Hive, f: Events["gathered"]) => e.Subscribe("gathered", f),
	off: (e: Hive, id: number) => e.Unsubscribe("gathered", id),
	fire: (e: Hive, bee: Model, flower: Part, nectar: number) => e.Fire("gathered", bee, flower, nectar),
});
