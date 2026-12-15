// FSM (@rbxts/state-management 0.4.1, Velover, MIT), as docs/fsm.md: a state object with OnEnter,
// Update and OnExit, RegisterState, AddEventTransition(from, to, event, priority), Start(),
// HandleEvent(event), Update(dt) each frame; ForceSetState(name) moves without a transition. A state
// is a class, as there.
import { FSM } from "@rbxts/state-management";
import { Hooks, Watch } from "./hooks";

export = (on: Hooks) => {
	class Step implements FSM.IFSMState {
		constructor(private readonly name: Watch) {}
		OnEnter() {
			on.enter(this.name);
		}
		Update() {}
		OnExit() {
			on.exit(this.name);
		}
	}
	const step = (name: Watch) => new Step(name);
	const make = (typo?: boolean) => {
		const fsm = new FSM.FSM("Patrol");
		fsm.RegisterState("Patrol", step("Patrol"));
		fsm.RegisterState("Listen", step("Listen"));
		fsm.RegisterState("Chase", step("Chase"));
		fsm.RegisterState("Search", step("Search"));
		fsm.AddEventTransition("Patrol", typo ? "Lisen" : "Listen", "hear", 1);
		fsm.AddEventTransition("Patrol", "Chase", "see", 1);
		fsm.AddEventTransition("Listen", "Chase", "see", 1);
		fsm.AddEventTransition("Listen", "Search", "lose", 1);
		fsm.AddEventTransition("Chase", "Search", "lose", 1);
		fsm.AddEventTransition("Chase", "Patrol", "give_up", 1);
		fsm.AddEventTransition("Search", "Chase", "see", 1);
		fsm.AddEventTransition("Search", "Patrol", "give_up", 1);
		fsm.Start();
		return fsm;
	};
	return {
		make,
		hear: (fsm: FSM.FSM) => fsm.HandleEvent("hear"),
		see: (fsm: FSM.FSM) => fsm.HandleEvent("see"),
		lose: (fsm: FSM.FSM) => fsm.HandleEvent("lose"),
		give_up: (fsm: FSM.FSM) => fsm.HandleEvent("give_up"),
		send: (fsm: FSM.FSM, event: string) => fsm.HandleEvent(event),
		go: (fsm: FSM.FSM, to: string) => fsm.ForceSetState(to),
		name: (fsm: FSM.FSM) => fsm.GetCurrentState(),
		frame: (guards: FSM.FSM[], dt: number) => {
			for (const fsm of guards) fsm.Update(dt);
		},
		stop: (fsm: FSM.FSM) => fsm.Stop(),
	};
};
