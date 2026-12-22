// finite-state-machine: the guard's mistakes, written as its README writes the guard.
import { FiniteStateMachine } from "@rbxts/finite-state-machine";
type Watch = "Patrol" | "Listen" | "Chase" | "Search";
type Sense = "hear" | "see" | "lose" | "give_up";
const machine = FiniteStateMachine.create<Watch, Sense>(
	"Patrol",
	new Map<[Watch, Sense], Watch>([
		[["Patrol", "hear"], "Lisen"], // a misspelt state
		[["Chase", "hear"], "Listen"], // a move the guard may not make, listed
	]),
);
machine.handleEvent("heer"); // a misspelt event
