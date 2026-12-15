// behaviour-tree (@rbxts/behaviour-tree 1.0.3, SamuZen, MIT), as its source shows: Selector,
// Sequence, Condition and Action nodes, built with addChild; new BehaviourTree(root, blackboard);
// tick(). Each node keeps its status, so each guard has a tree of its own. A tree has no states to
// move between: each tick picks what to do from the blackboard, and an event sets the blackboard
// and ticks once.
import { Action, BehaviourTree, Condition, Selector, Sequence } from "@rbxts/behaviour-tree";
import { Blackboard } from "@rbxts/behaviour-tree/out/Blackboard"; // its index does not export it
import { Hooks } from "./hooks";

interface Guard {
	tree: BehaviourTree;
	board: Blackboard;
	doing: string;
}

export = (_on: Hooks) => {
	const when = (g: Guard, key: string, doing: string) =>
		new Sequence()
			.addChild(new Condition((bb) => bb.getVariable(key) === true))
			.addChild(new Action(() => void (g.doing = doing)));
	const make = (typo?: boolean): Guard => {
		const board = new Blackboard();
		const g = { board, doing: "Patrol" } as Guard;
		const root = new Selector()
			.addChild(when(g, "seen", "Chase"))
			.addChild(when(g, "searching", "Search"))
			.addChild(when(g, typo ? "heerd" : "heard", "Listen"))
			.addChild(new Action(() => void (g.doing = "Patrol")));
		g.tree = new BehaviourTree(root, board);
		g.tree.tick();
		return g;
	};
	const set = (g: Guard, key: string, value: boolean) => g.board.setVariable(key, value);
	const get = (g: Guard, key: string) => g.board.getVariable(key) === true;
	return {
		make,
		hear: (g: Guard) => {
			set(g, "heard", true);
			g.tree.tick();
		},
		see: (g: Guard) => {
			set(g, "seen", true);
			g.tree.tick();
		},
		lose: (g: Guard) => {
			if (get(g, "seen") || get(g, "heard")) {
				set(g, "seen", false);
				set(g, "heard", false);
				set(g, "searching", true);
			}
			g.tree.tick();
		},
		give_up: (g: Guard) => {
			set(g, "seen", false);
			set(g, "heard", false);
			set(g, "searching", false);
			g.tree.tick();
		},
		name: (g: Guard) => g.doing,
		frame: (guards: Guard[]) => {
			for (const g of guards) g.tree.tick();
		},
	};
};
