// BehaviorTrees V5 with TypeScript types (@rbxts/btrees5 1.0.0-ts.1, draktovus, ISC; tyridge77's
// and iniich_n's BehaviorTree5): Selector, Sequence, Task and "Blackboard Query" nodes; one
// tree for every guard, each guard a table with its Blackboard, run with tree.run(guard). A tree
// has no states to move between: an event sets the blackboard and runs the tree once.
import { BehaviorTree5 } from "@rbxts/btrees5";
import { Hooks } from "./hooks";

interface Guard {
	Blackboard: { heard: boolean; seen: boolean; searching: boolean };
	doing: string;
}
const SUCCESS = 1;

export = (_on: Hooks) => {
	const task = (doing: string) =>
		BehaviorTree5.Task<Guard>({
			run: (g) => {
				g.doing = doing;
				return SUCCESS;
			},
		});
	const when = (key: keyof Guard["Blackboard"], doing: string) =>
		BehaviorTree5.Sequence<Guard>({
			nodes: [BehaviorTree5["Blackboard Query"]<Guard>({ board: "Entity", key, value: "true" }), task(doing)],
		});
	const define = (typo: boolean) =>
		new BehaviorTree5<Guard>({
			tree: BehaviorTree5.Selector<Guard>({
				nodes: [
					when("seen", "Chase"),
					when("searching", "Search"),
					when((typo ? "heerd" : "heard") as "heard", "Listen"),
					task("Patrol"),
				],
			}),
		});
	let shared: BehaviorTree5<Guard> | undefined;
	let tree = (g: Guard) => (g as unknown as { tree: BehaviorTree5<Guard> }).tree;
	const run = (g: Guard) => tree(g).run(g);
	return {
		make: (typo?: boolean) => {
			const t = typo ? define(true) : (shared ??= define(false));
			const g = { Blackboard: { heard: false, seen: false, searching: false }, doing: "Patrol", tree: t };
			t.run(g);
			return g;
		},
		hear: (g: Guard) => {
			g.Blackboard.heard = true;
			run(g);
		},
		see: (g: Guard) => {
			g.Blackboard.seen = true;
			run(g);
		},
		lose: (g: Guard) => {
			const b = g.Blackboard;
			if (b.seen || b.heard) {
				b.seen = false;
				b.heard = false;
				b.searching = true;
			}
			run(g);
		},
		give_up: (g: Guard) => {
			const b = g.Blackboard;
			b.seen = false;
			b.heard = false;
			b.searching = false;
			run(g);
		},
		name: (g: Guard) => g.doing,
		frame: (guards: Guard[]) => {
			for (const g of guards) run(g);
		},
	};
};
