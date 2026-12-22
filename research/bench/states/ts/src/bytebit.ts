// FiniteStateMachine (@rbxts/finite-state-machine 1.0.11, Bytebit, MIT), as its README: a map from
// [state, event] to the state it goes to; handleEvent(event); stateChanged(new, old, event) is all
// it tells, so the hooks hang on it.
import { FiniteStateMachine } from "@rbxts/finite-state-machine";
import { Hooks, Sense, Watch } from "./hooks";

interface Guard {
	machine: FiniteStateMachine<Watch, Sense>;
}

export = (on: Hooks) => {
	const make = (typo?: boolean): Guard => {
		const machine = FiniteStateMachine.create<Watch, Sense>(
			"Patrol",
			new Map<[Watch, Sense], Watch>([
				[["Patrol", "hear"], (typo ? "Lisen" : "Listen") as Watch],
				[["Patrol", "see"], "Chase"],
				[["Listen", "see"], "Chase"],
				[["Listen", "lose"], "Search"],
				[["Chase", "lose"], "Search"],
				[["Chase", "give_up"], "Patrol"],
				[["Search", "see"], "Chase"],
				[["Search", "give_up"], "Patrol"],
			]),
		);
		machine.stateChanged.Connect((now, before) => {
			on.exit(before);
			on.enter(now);
		});
		return { machine };
	};
	return {
		make,
		hear: (g: Guard) => g.machine.handleEvent("hear"),
		see: (g: Guard) => g.machine.handleEvent("see"),
		lose: (g: Guard) => g.machine.handleEvent("lose"),
		give_up: (g: Guard) => g.machine.handleEvent("give_up"),
		send: (g: Guard, event: string) => g.machine.handleEvent(event as Sense),
		name: (g: Guard) => g.machine.getCurrentState(),
		stop: (g: Guard) => g.machine.destroy(),
	};
};
