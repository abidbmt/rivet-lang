// fsm (@rbxts/fsm 1.0.0, zyrakia, MIT), as its README: new FiniteStateMachine(initial,
// ...{ event, from, to }); processEvent(event) gives whether it moved; onAnyState(new, old).
import { FiniteStateMachine } from "@rbxts/fsm";
import { Hooks, Sense, Watch } from "./hooks";

interface Guard {
	machine: FiniteStateMachine<Watch, Sense>;
}

export = (on: Hooks) => {
	const make = (typo?: boolean): Guard => {
		const machine = new FiniteStateMachine<Watch, Sense>(
			"Patrol",
			{ event: "hear", from: "Patrol", to: (typo ? "Lisen" : "Listen") as Watch },
			{ event: "see", from: "Patrol", to: "Chase" },
			{ event: "see", from: "Listen", to: "Chase" },
			{ event: "lose", from: "Listen", to: "Search" },
			{ event: "lose", from: "Chase", to: "Search" },
			{ event: "give_up", from: "Chase", to: "Patrol" },
			{ event: "see", from: "Search", to: "Chase" },
			{ event: "give_up", from: "Search", to: "Patrol" },
		);
		machine.onAnyState((now, before) => {
			on.exit(before);
			on.enter(now);
		});
		return { machine };
	};
	return {
		make,
		hear: (g: Guard) => g.machine.processEvent("hear"),
		see: (g: Guard) => g.machine.processEvent("see"),
		lose: (g: Guard) => g.machine.processEvent("lose"),
		give_up: (g: Guard) => g.machine.processEvent("give_up"),
		send: (g: Guard, event: string) => g.machine.processEvent(event as Sense),
		name: (g: Guard) => g.machine.getState(),
	};
};
