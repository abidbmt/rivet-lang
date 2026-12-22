// XState for roblox-ts (@rbxts/xstate 5.20.2-rc.2, MIT, ported from statelyai/xstate), as XState's
// docs: setup({ types }).createMachine({ initial, states: { X: { on: { event: "Target" }, entry,
// exit } } }), made once; createActor(machine).start() for each guard; actor.send({ type }).
import { createActor, setup } from "@rbxts/xstate";
import { Hooks, Sense, Watch } from "./hooks";

export = (on: Hooks) => {
	const define = (typo: boolean) =>
		setup({ types: { events: {} as { type: Sense } } }).createMachine({
			id: "guard",
			initial: "Patrol",
			states: {
				Patrol: {
					on: { hear: typo ? "Lisen" : "Listen", see: "Chase" },
					entry: () => on.enter("Patrol"),
					exit: () => on.exit("Patrol"),
				},
				Listen: {
					on: { see: "Chase", lose: "Search" },
					entry: () => on.enter("Listen"),
					exit: () => on.exit("Listen"),
				},
				Chase: {
					on: { lose: "Search", give_up: "Patrol" },
					entry: () => on.enter("Chase"),
					exit: () => on.exit("Chase"),
				},
				Search: {
					on: { see: "Chase", give_up: "Patrol" },
					entry: () => on.enter("Search"),
					exit: () => on.exit("Search"),
				},
			},
		});
	let machine: ReturnType<typeof define> | undefined;
	type Guard = ReturnType<typeof createActor<ReturnType<typeof define>>>;
	return {
		make: (typo?: boolean) => {
			const m = typo ? define(true) : (machine ??= define(false));
			return createActor(m).start();
		},
		hear: (g: Guard) => g.send({ type: "hear" }),
		see: (g: Guard) => g.send({ type: "see" }),
		lose: (g: Guard) => g.send({ type: "lose" }),
		give_up: (g: Guard) => g.send({ type: "give_up" }),
		send: (g: Guard, event: string) => g.send({ type: event as Sense }),
		name: (g: Guard) => g.getSnapshot().value as Watch,
		stop: (g: Guard) => g.stop(),
	};
};
