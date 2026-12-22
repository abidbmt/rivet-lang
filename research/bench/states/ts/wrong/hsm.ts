// hsm: the guard's mistakes, written as its README writes the guard.
import HierarchalStateMachine from "@rbxts/hsm";
const enum Id {
	Guard,
	Patrol,
	Listen,
	Chase,
}
const enum Trigger {
	HearOnPatrol,
	SeeOnPatrol,
	HearOnChase,
}
class Step extends HierarchalStateMachine<Id, Trigger> {
	constructor(public readonly id: Id) {
		super();
	}
	protected onEnter() {}
	protected onUpdate() {}
	protected onLeave() {}
}
class Guard extends HierarchalStateMachine<Id, Trigger> {
	readonly id = Id.Guard;
	constructor() {
		super();
		const patrol = new Step(Id.Patrol);
		const listen = new Step(Id.Lisen); // a misspelt state
		const chase = new Step(Id.Chase);
		this.loadSubState(patrol);
		this.loadSubState(chase);
		this.addTransition(patrol, listen, Trigger.HearOnPatrol);
		this.addTransition(patrol, chase, Trigger.SeeOnPatrol);
		this.addTransition(chase, listen, Trigger.HearOnChase); // a move the guard may not make, listed
	}
	protected onEnter() {}
	protected onUpdate() {}
	protected onLeave() {}
}
new Guard().activateTrigger(Trigger.HeerOnPatrol); // a misspelt event
