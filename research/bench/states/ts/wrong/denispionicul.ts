// roblox-state-machine: the guard's mistakes, written as its README writes the guard.
import { State, StateMachine } from "@rbxts/roblox-state-machine";
class Patrol extends State {}
class Listen extends State {}
class Chase extends State {}
const machine = new StateMachine("Patrol", [Patrol, Listen, Chase]);
machine.ChangeState("Lisen"); // a misspelt state
machine.ChangeState("Chase");
machine.ChangeState(Listen); // a move the guard may not make
