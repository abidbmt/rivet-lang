// @rbxts/goodsignal 1.0.0: game 21's `gathered`, typed as its types allow. events-checks.py makes two
// slips in copies.
import Signal from "@rbxts/goodsignal";

const gathered = new Signal<(bee: Model, flower: Part, nectar: number) => void>();
let total = 0;

gathered.Connect((bee, flower, nectar) => {
	total += nectar;
});

gathered.Fire(new Instance("Model"), new Instance("Part"), 5);

export = total;
