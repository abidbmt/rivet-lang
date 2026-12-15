// BehaviorTree (@rbxts/state-management 0.4.1, Velover, MIT), as docs/behavior-tree.md: one tree
// for every guard, each an agent (AddAgent gives its slot); Fallback, Sequence, Condition and
// Leaf nodes, a Leaf's OnEnter and OnLeave as its state's hooks; TickAgent(slot, dt), or Tick(dt)
// for all. A tree has no states to move between: an event sets the guard's data and ticks it once.
import { BTree } from "@rbxts/state-management";
import { Hooks } from "./hooks";

interface Flags {
	heard: boolean;
	seen: boolean;
	searching: boolean;
	doing: string;
}

export = (on: Hooks) => {
	const flags = new Map<BTree.Slot, Flags>();
	const leaf = (doing: string) =>
		BTree.Leaf({
			Name: doing,
			OnTick: (slot) => {
				flags.get(slot)!.doing = doing;
				return BTree.ENodeStatus.SUCCESS;
			},
			OnEnter: () => on.enter(doing),
			OnLeave: () => on.exit(doing),
		});
	const when = (test: (f: Flags) => boolean, doing: string) =>
		BTree.Sequence(BTree.Condition((slot) => test(flags.get(slot)!)), leaf(doing));
	const define = (typo: boolean) => {
		const tree = new BTree.BehaviorTree(
			BTree.Fallback(
				when((f) => f.seen, "Chase"),
				when((f) => f.searching, "Search"),
				when((f) => (typo ? (f as unknown as Record<string, boolean>).heerd : f.heard), "Listen"),
				leaf("Patrol"),
			),
		);
		tree.RegisterField(flags);
		return tree;
	};
	const shared = define(false);
	const trees = new Map<BTree.Slot, BTree.BehaviorTree>();
	interface Guard {
		slot: BTree.Slot;
		tree: BTree.BehaviorTree;
	}
	const tick = (g: Guard) => g.tree.TickAgent(g.slot, 0);
	return {
		make: (typo?: boolean): Guard => {
			const tree = typo ? define(true) : shared;
			const slot = tree.AddAgent();
			flags.set(slot, { heard: false, seen: false, searching: false, doing: "Patrol" });
			const g = { slot, tree };
			tick(g);
			return g;
		},
		hear: (g: Guard) => {
			flags.get(g.slot)!.heard = true;
			tick(g);
		},
		see: (g: Guard) => {
			flags.get(g.slot)!.seen = true;
			tick(g);
		},
		lose: (g: Guard) => {
			const f = flags.get(g.slot)!;
			if (f.seen || f.heard) {
				f.seen = false;
				f.heard = false;
				f.searching = true;
			}
			tick(g);
		},
		give_up: (g: Guard) => {
			const f = flags.get(g.slot)!;
			f.seen = false;
			f.heard = false;
			f.searching = false;
			tick(g);
		},
		name: (g: Guard) => flags.get(g.slot)!.doing,
		frame: (guards: Guard[], dt: number) => {
			if (guards.size() > 0) guards[0].tree.Tick(dt);
		},
		stop: (g: Guard) => g.tree.RemoveAgent(g.slot),
	};
};
