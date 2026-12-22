// fsm: the guard's mistakes, written as its README writes the guard.
import { FiniteStateMachine } from "@rbxts/fsm";
type Watch = "Patrol" | "Listen" | "Chase" | "Search";
type Sense = "hear" | "see" | "lose" | "give_up";
const machine = new FiniteStateMachine<Watch, Sense>(
	"Patrol",
	{ event: "hear", from: "Patrol", to: "Lisen" }, // a misspelt state
	{ event: "hear", from: "Chase", to: "Listen" }, // a move the guard may not make, listed
);
machine.processEvent("heer"); // a misspelt event
