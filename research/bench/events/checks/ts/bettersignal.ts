// @rbxts/bettersignal 0.1.2: game 21's `gathered`, typed as its types allow. events-checks.py makes two
// slips in copies.
import { BetterSignal } from "@rbxts/bettersignal";

const gathered = new BetterSignal();
let total = 0;

gathered.Connect((bee, flower, nectar) => {
	total += nectar;
});

gathered.Fire(new Instance("Model"), new Instance("Part"), 5);

export = total;
