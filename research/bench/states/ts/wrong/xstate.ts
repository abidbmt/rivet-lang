// XState: the guard's mistakes, written as XState's docs write a machine, its events typed by setup.
import { createActor, setup } from "@rbxts/xstate";
type Sense = "hear" | "see" | "lose" | "give_up";
const machine = setup({ types: { events: {} as { type: Sense } } }).createMachine({
	initial: "Patrol",
	states: {
		Patrol: { on: { hear: "Lisen" } }, // a misspelt state
		Listen: {},
		Chase: { on: { hear: "Listen" } }, // a move the guard may not make, listed
	},
});
createActor(machine).start().send({ type: "heer" }); // a misspelt event
