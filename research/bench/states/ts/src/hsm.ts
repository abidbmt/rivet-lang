// hsm (@rbxts/hsm 1.0.1, R-unic, ISC), as its README: a class per state, extending
// HierarchalStateMachine, with ids from a const enum; loadSubState; addTransition(from, to,
// trigger), one move per trigger; activateTrigger(trigger); update(dt) each frame. Which state a
// guard is in is private, so the guard keeps it as each state is entered.
import HierarchalStateMachine from "@rbxts/hsm";
import { Hooks } from "./hooks";

const enum Id {
	Guard,
	Patrol,
	Listen,
	Chase,
	Search,
	Lisen,
}
const enum Trigger {
	HearOnPatrol,
	SeeOnPatrol,
	SeeOnListen,
	SeeOnSearch,
	LoseOnListen,
	LoseOnChase,
	GiveUpOnChase,
	GiveUpOnSearch,
}
const names = ["Guard", "Patrol", "Listen", "Chase", "Search", "Lisen"];
const seeOn: Partial<Record<Id, Trigger>> = {
	[Id.Patrol]: Trigger.SeeOnPatrol,
	[Id.Listen]: Trigger.SeeOnListen,
	[Id.Search]: Trigger.SeeOnSearch,
};
const loseOn: Partial<Record<Id, Trigger>> = {
	[Id.Listen]: Trigger.LoseOnListen,
	[Id.Chase]: Trigger.LoseOnChase,
};
const giveUpOn: Partial<Record<Id, Trigger>> = {
	[Id.Chase]: Trigger.GiveUpOnChase,
	[Id.Search]: Trigger.GiveUpOnSearch,
};

export = (on: Hooks) => {
	class Step extends HierarchalStateMachine<Id, Trigger> {
		constructor(
			public readonly id: Id,
			private readonly guard: Guard,
		) {
			super();
		}
		protected onEnter() {
			this.guard.at = this.id;
			on.enter(names[this.id]);
		}
		protected onUpdate() {}
		protected onLeave() {
			on.exit(names[this.id]);
		}
	}
	class Guard extends HierarchalStateMachine<Id, Trigger> {
		readonly id = Id.Guard;
		at = Id.Patrol;
		constructor(typo: boolean) {
			super();
			const patrol = new Step(Id.Patrol, this);
			const listen = new Step(Id.Listen, this);
			const chase = new Step(Id.Chase, this);
			const search = new Step(Id.Search, this);
			this.loadSubState(patrol);
			this.loadSubState(listen);
			this.loadSubState(chase);
			this.loadSubState(search);
			this.addTransition(patrol, typo ? new Step(Id.Lisen, this) : listen, Trigger.HearOnPatrol);
			this.addTransition(patrol, chase, Trigger.SeeOnPatrol);
			this.addTransition(listen, chase, Trigger.SeeOnListen);
			this.addTransition(search, chase, Trigger.SeeOnSearch);
			this.addTransition(listen, search, Trigger.LoseOnListen);
			this.addTransition(chase, search, Trigger.LoseOnChase);
			this.addTransition(chase, patrol, Trigger.GiveUpOnChase);
			this.addTransition(search, patrol, Trigger.GiveUpOnSearch);
		}
		protected onEnter() {}
		protected onUpdate() {}
		protected onLeave() {}
	}
	const pick = (g: Guard, triggers: Partial<Record<Id, Trigger>>) => {
		const trigger = triggers[g.at];
		if (trigger !== undefined) g.activateTrigger(trigger);
	};
	return {
		make: (typo?: boolean) => {
			const g = new Guard(typo === true);
			g.enter();
			return g;
		},
		hear: (g: Guard) => g.activateTrigger(Trigger.HearOnPatrol),
		see: (g: Guard) => pick(g, seeOn),
		lose: (g: Guard) => pick(g, loseOn),
		give_up: (g: Guard) => pick(g, giveUpOn),
		name: (g: Guard) => names[g.at],
		frame: (guards: Guard[], dt: number) => {
			for (const g of guards) g.update(dt);
		},
		stop: (g: Guard) => g.leave(),
	};
};
