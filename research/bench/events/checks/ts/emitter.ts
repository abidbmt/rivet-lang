// @rbxts/emitter 2.0.2: game 21's `gathered`, typed as its types allow. events-checks.py makes two
// slips in copies.
import { CreateEmitter } from "@rbxts/emitter";

interface Events {
	gathered: (bee: Model, flower: Part, nectar: number) => void;
}

const hive = CreateEmitter<{}, Events>({});
let total = 0;

hive.Subscribe("gathered", (bee, flower, nectar) => {
	total += nectar;
});

hive.Fire("gathered", new Instance("Model"), new Instance("Part"), 5);

export = total;
