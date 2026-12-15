// Velover FSM: the guard's mistakes, written as docs/fsm.md writes a machine.
import { FSM } from "@rbxts/state-management";
class Step implements FSM.IFSMState {
	OnEnter() {}
	Update() {}
	OnExit() {}
}
const fsm = new FSM.FSM("Patrol");
fsm.RegisterState("Patrol", new Step());
fsm.RegisterState("Listen", new Step());
fsm.RegisterState("Chase", new Step());
fsm.AddEventTransition("Patrol", "Lisen", "hear", 1); // a misspelt state
fsm.AddEventTransition("Chase", "Listen", "hear", 1); // a move the guard may not make, listed
fsm.Start();
fsm.HandleEvent("heer"); // a misspelt event
fsm.ForceSetState("Listen"); // a move straight to a state, whatever it is in
