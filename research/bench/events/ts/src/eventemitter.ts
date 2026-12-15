// EventEmitter (@rbxts/eventemitter 1.0.0, Mixu78, ISC by its package.json), as its README: new
// EventEmitter<Events>(), on(name, f), off(name, f), once(name, f), emit(name, ...). It has no
// wait.
import EventEmitter from "@rbxts/eventemitter";

interface Events {
	gathered: (bee: Model, flower: Part, nectar: number) => void;
}

export = () => ({
	make: () => new EventEmitter<Events>(),
	on: (e: EventEmitter<Events>, f: Events["gathered"]) => {
		e.on("gathered", f);
		return f;
	},
	off: (e: EventEmitter<Events>, f: Events["gathered"]) => e.off("gathered", f),
	fire: (e: EventEmitter<Events>, bee: Model, flower: Part, nectar: number) => e.emit("gathered", bee, flower, nectar),
	once: (e: EventEmitter<Events>, f: Events["gathered"]) => e.once("gathered", f),
});
