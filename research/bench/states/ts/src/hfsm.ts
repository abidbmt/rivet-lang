// hfsm (@rbxts/hfsm 1.0.2, shrjrd, MIT), as its tests: new State({ _default, enter, exit, on,
// ...substates }); a handler in `on` moves with go("Name"); trigger("event"); go() to start.
import { State } from "@rbxts/hfsm";
import { Hooks, Sense, Watch } from "./hooks";

const moves: Record<Watch, Partial<Record<Sense, string>>> = {
	Patrol: { hear: "Listen", see: "Chase" },
	Listen: { see: "Chase", lose: "Search" },
	Chase: { lose: "Search", give_up: "Patrol" },
	Search: { see: "Chase", give_up: "Patrol" },
};

export = (on: Hooks) => {
	const make = (typo?: boolean) => {
		const root: State = new State({ _default: "Patrol" });
		for (const [name, events] of pairs(moves)) {
			const handlers: Record<string, () => void> = {};
			for (const [event, to] of pairs(events)) {
				handlers[event] = () => root.go(typo && to === "Listen" ? "Lisen" : to);
			}
			root.substates[name] = new State({
				enter: () => on.enter(name),
				exit: () => on.exit(name),
				on: handlers,
			});
		}
		root.go();
		return root;
	};
	const name = (root: State) => {
		for (const [n, s] of pairs(root.substates)) {
			if (s === root._current) return n;
		}
		return "none";
	};
	return {
		make,
		hear: (root: State) => root.trigger("hear"),
		see: (root: State) => root.trigger("see"),
		lose: (root: State) => root.trigger("lose"),
		give_up: (root: State) => root.trigger("give_up"),
		send: (root: State, event: string) => root.trigger(event),
		go: (root: State, to: string) => root.go(to),
		name,
	};
};
