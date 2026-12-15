// @rbxts/lightsignal 0.2.0: game 21's `gathered`, typed as its types allow. events-checks.py makes two
// slips in copies.
import lightsignal from "@rbxts/lightsignal";

const gathered = new lightsignal.signal<[bee: Model, flower: Part, nectar: number]>();
let total = 0;

gathered.connect((bee, flower, nectar) => {
	total += nectar;
});

gathered.fire(new Instance("Model"), new Instance("Part"), 5);

export = total;
