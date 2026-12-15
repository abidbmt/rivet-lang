// hfsm: the guard's mistakes, written as its tests write a machine.
import { State } from "@rbxts/hfsm";
const root: State = new State({
	_default: "Patrol",
	Patrol: new State({ on: { hear: () => root.go("Lisen") } }), // a misspelt state
	Listen: new State({}),
	Chase: new State({ on: { hear: () => root.go("Listen") } }), // a move the guard may not make
});
root.go();
root.trigger("heer"); // a misspelt event
