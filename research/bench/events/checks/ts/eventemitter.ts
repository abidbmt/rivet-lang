// @rbxts/eventemitter 1.0.0: game 21's `gathered`, typed as its types allow. events-checks.py makes two
// slips in copies.
import EventEmitter from "@rbxts/eventemitter";

interface Events {
	gathered: (bee: Model, flower: Part, nectar: number) => void;
}

const hive = new EventEmitter<Events>();
let total = 0;

hive.on("gathered", (bee, flower, nectar) => {
	total += nectar;
});

hive.emit("gathered", new Instance("Model"), new Instance("Part"), 5);

export = total;
