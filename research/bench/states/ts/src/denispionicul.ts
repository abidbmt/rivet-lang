// RobloxStateMachine for roblox-ts (@rbxts/roblox-state-machine 1.0.1, denispionicul, MIT), as its
// README: a class per state, extending State; CanChangeState(target) says where a state may go;
// machine.ChangeState("Name"). One Heartbeat for every machine runs each state's OnHeartbeat.
import { State, StateMachine } from "@rbxts/roblox-state-machine";
import { Hooks } from "./hooks";

const moves: Record<string, string[]> = {
	Patrol: ["Listen", "Chase"],
	Listen: ["Search", "Chase"],
	Chase: ["Search", "Patrol"],
	Search: ["Chase", "Patrol"],
};

interface Guard {
	machine: StateMachine;
	typo: boolean;
}

export = (on: Hooks) => {
	abstract class Watch extends State {
		CanChangeState(target: State) {
			return moves[this.Name].includes(target.Name);
		}
		OnEnter() {
			on.enter(this.Name);
		}
		OnLeave() {
			on.exit(this.Name);
		}
	}
	class Patrol extends Watch {}
	class Listen extends Watch {}
	class Chase extends Watch {}
	class Search extends Watch {}

	return {
		make: (typo?: boolean): Guard => ({
			machine: new StateMachine("Patrol", [Patrol, Listen, Chase, Search]),
			typo: typo === true,
		}),
		hear: (g: Guard) => g.machine.ChangeState(g.typo ? "Lisen" : "Listen"),
		see: (g: Guard) => g.machine.ChangeState("Chase"),
		lose: (g: Guard) => g.machine.ChangeState("Search"),
		give_up: (g: Guard) => g.machine.ChangeState("Patrol"),
		go: (g: Guard, to: string) => g.machine.ChangeState(to),
		name: (g: Guard) => g.machine.GetCurrentState().Name,
		stop: (g: Guard) => g.machine.Destroy(),
	};
};
