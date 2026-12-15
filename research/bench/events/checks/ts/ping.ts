// @rbxts/ping 2.4.8: game 21's `gathered`, typed as its types allow. events-checks.py makes two
// slips in copies.
import { Ping } from "@rbxts/ping";

const gathered = new Ping<[bee: Model, flower: Part, nectar: number]>();
let total = 0;

gathered.connector.connect((bee, flower, nectar) => {
	total += nectar;
});

gathered.fire(new Instance("Model"), new Instance("Part"), 5);

export = total;
