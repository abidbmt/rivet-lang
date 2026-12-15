// @rbxts/signals-tooling 1.0.8: game 21's `gathered`, typed as its types allow. events-checks.py makes two
// slips in copies.
import { Signal } from "@rbxts/signals-tooling";

const gathered = new Signal<(bee: Model, flower: Part, nectar: number) => void>();
let total = 0;

gathered.Connect((bee, flower, nectar) => {
	total += nectar;
});

gathered.fire(new Instance("Model"), new Instance("Part"), 5);

export = total;
