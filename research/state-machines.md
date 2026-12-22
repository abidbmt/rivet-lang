# State machines: every library in the collection for pain 60

Read on 2026-12-15, beside what Rivet has: a case that says where it goes, `Patrol -> Listen | Chase`, and work tied `until` a state ends ([language.md](../language.md); the decisions [a case says where it goes](../decisions/2026-12-15-1201-a-case-says-where-it-goes.md) and [until a state ends with its case](../decisions/2026-12-15-1202-until-a-state-ends-with-its-case.md)). Pain 60: "State machines are written by hand, and nothing checks a move between states" ([plan.md](../plan.md), rank 45 in [pains/ranking.md](pains/ranking.md)). The sort of the projects no pain covered ([pains/new/projects.tsv](pains/new/projects.tsv)) puts 20 under it: 11 state machines, 5 behaviour trees, 3 planners and a list of rules. All 20 are read. The 14 of them with a license that are state machines or behaviour trees run the same guard, 15 versions since Velover's package has both, beside the guard by hand two ways and in Rivet: 18 in all. A move check inside a pathfinding library, which the count below found, is read too.

The answer first:

- **Only Rivet stops a forbidden move before the game runs.** The guard may not go from Chase to Listen. Rivet says `error[goes]` at the line. No library's types say anything of it, in TypeScript or in luau-analyze.
- **While the game runs, no library stops one either.** Five let a game move a guard straight to a state: hfsm, Velover's FSM and Canopy make the forbidden move, and RobloxStateMachine and roblox-state-machine drop it without a word. Rivet stops at the line: `` `guard.watch` can't go from Chase to Listen: Chase goes to Search or Patrol ``. The other ten move only on an event: six through a table of moves, four behaviour trees by running the tree. An event the state has no move for stops the game in two (finite-state-machine, hsm) and does nothing in eight.
- **A misspelt state is caught by most, some only as the game runs.** With "Lisen" for Listen, Rivet doesn't compile. TypeScript catches it in the types of finite-state-machine, fsm and hsm, and luau-analyze in Canopy's, except inside its tree. As the game runs, six stop or warn: roblox-state-machine, hfsm, Velover's FSM, hsm, Canopy and XState. finite-state-machine and fsm move the guard into a state that doesn't exist, as by hand does; the other seven leave the guard where it was, without a word.
- **What it costs, on Roblox.** A move by hand takes 0.025 to 0.037 µs. Rivet's moves where it knows the case cost the same, 0.026; its check as the game runs, 0.086, as much as checking by hand with hooks (0.077). The libraries take 0.34 µs (Velover's FSM, straight) to 35 µs (XState) a move, and 1.6 to 39 µs to make a guard. Nine run every guard every frame, even a guard that waits: 1,000 waiting guards take 137 µs a frame in Canopy and 0.58 to 2.2 ms in the other eight, of a 16.7 ms frame. Rivet, by hand and six libraries run nothing while a guard waits.
- **Two keep every guard they ever ran.** Scyfren's BehaviorTree and btrees5 keep each guard's data in a table keyed by the guard and never clear it: 560 bytes a guard, after the guard is gone.
- **The collection sets its states by hand and checks no move.** 60 state sets in 10 of the 25 games; 35 of them set a state that changes as the game runs, in 7 games, 19 of them Vesteria's trades. No game uses a state machine library, checks a move, or writes a state's enter or exit. None of the 84 sampled bug fixes is a wrong move in a game's own states.
- **Rivet takes one ask: the check as the game runs, written in place.** Today it is a chain of `if`s and a call; the decision said one table read. Two of the decision's lines are corrected beside it. Nothing else: no game writes the hooks, event tables or nested states the libraries have, and `after(n) until` is Canopy's timed state.

How it was measured. The counts come from [scripts/states.py](scripts/states.py), run over the collection's clones (output in `research/out/states.tsv`); it reads code that is not a test, a fixture, a type file or a package folder, with comments taken out. The bug fixes are the 84 that [pains/fixes.py](pains/fixes.py) sampled for pain 60 ([pains/out/fix-samples.json](pains/out/fix-samples.json)), each read.

The job is one guard, written in each version as its README or docs write a machine:

```
Patrol  -> Listen | Chase      hear      Patrol to Listen
Listen  -> Search | Chase      see       Patrol, Listen or Search to Chase
Chase   -> Search | Patrol     lose      Listen or Chase to Search
Search  -> Chase | Patrol      give_up   Chase or Search to Patrol
```

The story is hear, see, lose, see, lose, give_up, and each version must read Listen, Chase, Search, Chase, Search, Patrol after each. Then the mistakes: hear while chasing, which has no move; a move straight from Chase to Listen, which the guard may not make, where the version lets a game move straight to a state; a move straight to "Lisen"; the guard's rules with Patrol's Listen written "Lisen"; and the event "heer", where events are strings. The hooks on entering and leaving a state print, to show when each runs. Then the costs: making a guard, a move by an event (the story, 1,000 guards), a move straight to a state (Chase, Search, Patrol), a frame with 1,000 guards waiting in Patrol, with whatever the version asks the game to call each frame, and the memory each guard holds and keeps once gone.

Each version is a file in [bench/states/](bench/states/) (the roblox-ts ones in [bench/states/ts/src/](bench/states/ts/src/), compiled by roblox-ts 3.0.0), handing [bench/states.luau](bench/states.luau) the library's own calls. Rivet's is [bench/states.rivet](bench/states.rivet), built at -O1 as a game is:

```rivet
enum Watch {
    Patrol -> Listen | Chase
    Listen -> Search | Chase
    Chase -> Search | Patrol
    Search -> Chase | Patrol
}

pub fn hear(guard: Guard) {
    match guard.watch {
        Patrol => guard.watch = .Listen
        Listen | Chase | Search => {}
    }
}

pub fn listen(guard: Guard) {
    guard.watch = .Listen
}
```

[bench/states.sh](bench/states.sh) runs it all ([bench/states.out](bench/states.out)): each checker on the mistakes, then every version off Roblox with Luau 0.750, interpreted and native, then on Roblox, one Luau execution task per version, each beside the guard by hand on the same server, since Roblox's servers for these tasks come in two speeds ([bench/README.md](bench/README.md), "Two server speeds"). On Roblox a frame is timed from the first Heartbeat handler to the last, the first connected before any library loads, so a library's own Heartbeat runs inside it.

## What the collection does

| What | Lines | Projects | In the 25 games | Most |
|---|---|---|---|---|
| A state field set to a name or an enum's value (`state = "Chase"`, `self.Phase = Phases.Round`) | 633 | 104 | 60 in 10 | Scribe 37, zune 35, muster 27, Vesteria 26 |
| The same fields compared with one (`if state == "Chase"`) | 2,332 | 178 | 285 in 16 | luau-run 304, Scribe 137, brickblast 109, Nevermore 107 |
| A move by a call (`:ChangeState("Idle")`, `fsm.transitionTo(...)`, `machine.send(...)`) | 40 | 10 | 0 | path 8, rbxts-react-screenshot-plugin 8, verde 7, roblox-state-machine 4 |
| A function named for a state's start or end (`OnEnter`, `onExit`, `Leave`) | 821 | 128 | 8 in 4, none a state's | Velover 79, Nevermore 34, geode 30, rogen 30 |
| A check that a move is allowed (`CanChangeState`, `validTransitions`) | 30 | 9 | 0 | RobloxStateMachine 10, path 6, fsm 3 |
| A state machine or behaviour tree named (`StateMachine`, `FSM`, `createMachine`, `BehaviorTree`) | 721 | 22 | 0 | Velover 204, its npm copy 75, XState 46, BehaviorTree5TS 43 |

The set count is wide. Of 30 sets drawn at random, 17 set a state that changes as the program runs (a slot's `status = "error"`, a call's `Phase = "Verifying"`, a promise's `"resolved"`); the rest name a mode or a rule's state in a config, a kind in a diff, test data, or an attribute in HTML. The games' 60 were each read: 35 set such a state, in 7 games. Vesteria's trades set `tradeSessionData.state` 19 times, and its monsters and server list 3 more; price-point's round 5, a lifecycle's phase in roblox-game-boilerplate 2, desert-bus-2077's loading screen 2, brickblast's shop panel 2, anomaly-grove's day and night and minershaven's tutorial step one each. The games' 8 functions named for a start or an end are a trigger zone's, `process.exit`, a chat key's and a board tile's.

price-point (GPL-3.0) is the one game with a round written as a machine ([GameStateMachine.lua](https://github.com/Fizzyhex/price-point/blob/bf09aa5fcef4608f1b94cd93cfc71a1f2ec2f6ba/src/Server/GameStateMachine.lua)): each state is a function that runs and returns the next state's name, and a lookup with `assert` finds it. Nothing lists where a state may go. anomaly-grove, which has no license and so is only counted, keeps a monster's lunge in a field typed `"none" | "windup" | "lunge"`, set in several places, and its comment calls it a state machine.

The 84 sampled fixes: 62 are XState's, from the JavaScript project's history its port carries. 9 are the libraries' own (Velover 4, RobloxStateMachine 2, Arch, Scyfren's BehaviorTree, BehaviorTree3TS). 4 are a Humanoid's states: Traitor's swim zones and ladders, Nevermore's getting up and ragdoll. 9 match a word alone: a camera, a page's transition, a tween's, startup phases, a midnight in lighting. None is a game moving its own state where it shouldn't.

## The libraries

| Library | A game writes | Moves | Where it may go | Hooks | Each frame |
|---|---|---|---|---|---|
| by hand | `guard.state = "Listen"` | straight | nowhere | none | nothing |
| checked by hand | `go(guard, "Listen")` | straight | a table of moves; a wrong move stops | enter, exit | nothing |
| **Rivet** | `guard.watch = .Listen` | straight | on the enum's cases, checked before it runs where Rivet knows the case, else as it runs | none: code after the set; `until` ends what belongs to a state | nothing |
| [RobloxStateMachine](https://github.com/prooheckcp/RobloxStateMachine/blob/2f7113a1e7741c4ad55ce59990203c4c54d21392/src/StateMachine/init.lua) 1.1.7 | `machine:ChangeState("Listen")` | straight | each state's `CanChangeState(target)`; a wrong move is dropped ([L469-L476](https://github.com/prooheckcp/RobloxStateMachine/blob/2f7113a1e7741c4ad55ce59990203c4c54d21392/src/StateMachine/init.lua#L469-L476)) | enter later (deferred), leave at once | a Heartbeat for each machine |
| [roblox-state-machine](https://github.com/denispionicul/FiniteStateMachine/blob/1c10e18fd49d0b39d01c4c0f9b6cdef0f3c4b671/src/StateMachine.ts) 1.0.1 | `machine.ChangeState("Listen")` | straight | the same, after an `assert` that the state exists ([L102-L110](https://github.com/denispionicul/FiniteStateMachine/blob/1c10e18fd49d0b39d01c4c0f9b6cdef0f3c4b671/src/StateMachine.ts#L102-L110)) | enter, leave | one Heartbeat for every machine, a thread for each |
| [finite-state-machine](https://github.com/Bytebit-Org/roblox-FiniteStateMachine) 1.0.11 | `machine.handleEvent("hear")` | by event | a map of [state, event] to state; an event with no move throws | a `stateChanged` signal | nothing |
| [fsm](https://github.com/zyrakia/fsm) 1.0.0 | `machine.processEvent("hear")` | by event | moves of `{ event, from, to }`; a wrong one returns false | `onAnyState` | nothing |
| [hsm](https://github.com/R-unic/hierarchal-state-machine) 1.0.1 | `machine.activateTrigger(Trigger.HearOnPatrol)` | by trigger, one move each | `addTransition(from, to, trigger)`; a trigger from another state throws | enter, update, leave | the game calls `update(dt)` |
| [hfsm](https://github.com/shrjrd/rbxts-hfsm) 1.0.2 | `state.trigger("hear")`, whose handler calls `go("Listen")` | by event or straight | nowhere: `go` reaches any state | enter, exit | nothing |
| [Velover's FSM](https://github.com/Velover/state-management-package-rbxts/blob/bf0be6aa6e3dba5807f68a43dd9a9df6e52f1194/src/FSM.ts) 0.4.1 | `fsm.HandleEvent("hear")`, `ForceSetState("Listen")` | by event or straight | `AddEventTransition(from, to, event)`; `ForceSetState` reaches any state | enter, update, exit | the game calls `Update(dt)` |
| [zarch](https://github.com/zarchify/zarch/blob/7cf8ea39105f1b40fd4d26c1682772eb2179a39c/src/machine.luau) 0.1.4 | `machine:send("hear")` | by event | `events = { hear = "Listen" }` on each state; anything else is dropped | entry, exit | nothing |
| [Arch](https://github.com/bohraz/Arch/blob/bdfc45081dad5256b478661ab863a6ab0d572241/src/init.luau) 0.3.8 | `machine:Send("hear")` | by event, queued | the same | entry, exit | a thread for each machine, waiting for events |
| [Canopy](https://github.com/iDemandSky/Canopy) 0.3.0 | `machine:send("hear")`, `machine:goTo("Listen")` | by event or straight | `on = { hear = "Listen" }`; `goTo` reaches any state | enter, exit | the game calls `process(now)` |
| [XState](https://github.com/lisachandra/rbxts-xstate) 5.20.2-rc.2 | `actor.send({ type: "hear" })` | by event | `on: { hear: "Listen" }`; anything else is dropped | entry, exit | nothing |
| [BehaviorTree](https://github.com/Scyfren/BehaviorTree) (Scyfren) | `tree:run(guard)` after an event sets its blackboard | the tree picks each run | none: a tree has no states | none | the game runs the tree |
| [btrees5](https://github.com/draktovus/btrees5) 1.0.0-ts.1 | `tree.run(guard)` | the same | none | none | the game runs the tree |
| [behaviour-tree](https://github.com/SamuZen/rbxts-behaviour-tree) 1.0.3 | `tree.tick()`, a tree for each guard | the same | none | none | the game ticks each tree |
| [Velover's BehaviorTree](https://github.com/Velover/state-management-package-rbxts/blob/bf0be6aa6e3dba5807f68a43dd9a9df6e52f1194/src/BehaviorTree.ts) 0.4.1 | `tree.TickAgent(slot, dt)`, one tree for every guard | the same | none | a leaf's enter and leave | the game ticks the tree |

hsm, hfsm, zarch, Arch, Canopy and XState nest states in states; Canopy also has timed states, cooldowns, history and parallel parts, and XState most of the SCXML standard. The guard needs none of it, and no game in the collection uses a state machine library, so none nests states through one.

## What each did with the mistakes

From [bench/states.out](bench/states.out), the same on Roblox as off it. "Nothing" means the guard stays where it was and nothing is printed; a stop is an error that ends the game's thread.

| Version | Hooks on hear in Patrol | hear while chasing | Straight from Chase to Listen | Straight to "Lisen" | Patrol's Listen written "Lisen", then hear | The event "heer" |
|---|---|---|---|---|---|---|
| by hand | none | nothing | **moves** | **moves to Lisen** | **moves to Lisen** | |
| checked by hand | exit, enter at once | nothing | stops: `can't go from Chase to Listen` | stops | stops | |
| **Rivet** | none | nothing | stops: `` `guard.watch` can't go from Chase to Listen: Chase goes to Search or Patrol `` | doesn't compile | doesn't compile | |
| RobloxStateMachine | exit at once, **enter later** | nothing | nothing | nothing | nothing | |
| roblox-state-machine | exit, enter at once | nothing | nothing | stops: `Tried to change state from table: 0x... to Lisen. But it wasn't valid.` | the same | |
| finite-state-machine | exit, enter at once | stops: `Invalid event 'hear' while in state 'Chase'` | | | **moves to Lisen** | stops |
| fsm | exit, enter at once | nothing | | | **moves to Lisen** | nothing |
| hsm | exit, enter at once | stops: `[@rbxts/hsm]: 0's current substate is not "1"` | | | stops when made: `State "0" does not have a sub-state of type "5" to transition to` | |
| hfsm | exit, enter at once | nothing | **moves** | stops: `Invalid state Lisen` | the same | nothing |
| Velover's FSM | exit, enter at once | nothing | **moves** | stops: `FSM: Cannot force set state to Lisen because it does not exist.` | the same | nothing |
| zarch | exit, enter at once | nothing | | | nothing | nothing |
| Arch | exit, enter at once | nothing | | | nothing | nothing |
| Canopy | exit, enter at once | nothing | **moves** | warns: `Canopy: 'Lisen' is not in the tree, so the machine stays where it is.` | stops when made: `Canopy.tree: the state 'Patrol' goes to 'Lisen' on 'hear', which is not in the tree.` | warns: `Canopy: 'heer' is not one of the events given to setup.` |
| XState | exit, enter at once | nothing | | | stops when made: `Error: Child state 'Lisen' does not exist on 'guard'` | nothing |
| BehaviorTree | none | nothing | | | nothing | |
| btrees5 | none | nothing | | | nothing | |
| behaviour-tree | none | nothing | | | nothing | |
| Velover's BehaviorTree | enter, exit at once | nothing | | | nothing | |

An empty cell is a mistake the version can't be given: it has no straight move, or no events named by strings. hsm's trigger is a const enum, so it has no "heer"; a behaviour tree's "Lisen" is a key in its blackboard, and nothing reads it.

- **"Nothing" is the common answer.** A wrong event is meant to do nothing in a state machine, and hear while chasing does nothing in 13 of the 15 libraries. The trouble is the other columns: a move the guard may not make, made or dropped without a word, and a misspelt state that sends the guard into a state that doesn't exist, or leaves it where it was, without a word.
- **The messages.** roblox-state-machine names the state it leaves as `table: 0x...`; hsm names states by number, since its ids are a const enum. RobloxStateMachine runs a state's enter in a deferred thread, so code right after `ChangeState` runs before it.

## Before it runs

Each checker on the same mistakes ([bench/states/wrong/](bench/states/wrong/), [bench/states/ts/wrong/](bench/states/ts/wrong/), and three copies of states.rivet that `states.sh` makes):

| Checker | A misspelt state | A forbidden move | A misspelt event |
|---|---|---|---|
| **Rivet** | ``error[no-member]: `Watch` has no case `Lisen` ``, help: ``did you mean `Listen`?`` | ``error[goes]: `guard.watch` can't go from Chase to Listen: Chase goes to Search or Patrol`` | no events: a move is a set |
| TypeScript 5.5.3, finite-state-machine, fsm | `Type '"Lisen"' is not assignable to type 'Watch'. Did you mean '"Listen"'?` | nothing | `Argument of type '"heer"' is not assignable to parameter of type 'Sense'.` |
| TypeScript, hsm | `Property 'Lisen' does not exist on type 'typeof Id'. Did you mean 'Listen'?` | nothing | the same, of its trigger |
| TypeScript, XState | nothing: its types name the events, not where a move goes | nothing | `Type '"heer"' is not assignable to type 'Sense'.` |
| TypeScript, btrees5 | no states | nothing | a misspelt key of its blackboard: `Type '"heerd"' is not assignable to type '"heard" \| "seen" \| "searching"'. Did you mean '"heard"'?` |
| TypeScript, roblox-state-machine, hfsm, Velover's FSM, behaviour-tree | nothing | nothing | nothing |
| luau-analyze 0.750, by hand with a string union | `Expected this to be '"Chase" \| "Listen" \| "Patrol" \| "Search"', but got '"Lisen"'` | nothing | |
| luau-analyze, Canopy with `setup<<Context, Event, Name>>` | in `goTo("Lisen")`; not in the tree's `on = { hear = "Lisen" }` | nothing | `Expected this to be '"give_up" \| "hear" \| "lose" \| "see"', but got '"heer"'` |
| luau-analyze, zarch | the new solver: `Code is too complex to typecheck!`; the old: a mismatch with `MachineConfig` | | |

Both of Luau's solvers say the same of by hand and of Canopy. Where a forbidden move is a library's rules, as in Canopy's `Chase = S.state({ on = { hear = "Listen" } })`, the library takes the rules as written: the mistake is in the list, and only a reader sees it. Rivet's list is the enum's cases, and every set of the field is held to it.

## Speed and memory

From [bench/states.out](bench/states.out), on Roblox, each version in a Luau execution task of its own beside the guard by hand. By hand's move took 0.025 to 0.037 µs on the 17 servers, so the times compare. Microseconds; a frame under 1 µs is written 0, since by hand, which runs nothing, measured up to 0.6. The memory is off Roblox, Luau 0.750, after a full collection.

| Version | Make a guard | A move | A move straight to a state | A frame, 1,000 guards waiting | Each guard holds, bytes | Keeps once gone, bytes |
|---|---|---|---|---|---|---|
| by hand (the 17 servers) | 0.12 to 0.16 | 0.025 to 0.037 | 0.019 to 0.025 | 0 | 129 | 1 |
| checked by hand | 0.19 | 0.10 | 0.077 | 0 | 128 | 0 |
| **Rivet** | 0.12 | 0.026 | 0.086 | 0 | 96 | 0 |
| RobloxStateMachine | 19.5 | 6.91 | 6.62 | 1,438 | 6,912 | 0 |
| roblox-state-machine | 12.0 | 4.91 | 5.24 | 2,071 | 1,825 | 49 |
| finite-state-machine | 4.60 | 1.62 | | 0 | 1,959 | 0 |
| fsm | 4.15 | 0.49 | | 0 | 1,280 | 0 |
| hsm | 7.60 | 0.96 | | 614 | 3,391 | 0 |
| hfsm | 7.18 | 1.24 | 0.84 | 0 | 3,808 | 0 |
| Velover's FSM | 6.89 | 0.57 | 0.34 | 734 | 3,888 | 0 |
| zarch | 3.55 | 1.57 | | 0 | 2,400 | 0 |
| Arch | 22.2 | 17.8 | | 0 | 9,088 | 0 |
| Canopy | 1.65 | 1.47 | 1.07 | 137 | 1,055 | 0 |
| XState | 38.8 | 35.3 | | 0 | 5,817 | 0 |
| BehaviorTree | 1.59 | 0.40 | | 592 | 576 | **560** |
| btrees5 | 1.66 | 0.42 | | 581 | 576 | **560** |
| behaviour-tree | 12.0 | 1.23 | | 2,247 | 5,040 | 0 |
| Velover's BehaviorTree | 3.75 | 1.78 | | 876 | 1,395 | 344 |

- **A move.** A move by hand is a field set. Every library calls through its own layers on top: a Heartbeat-driven class (RobloxStateMachine, 6.9 µs), a queue and a thread (Arch, 17.8), an actor and its snapshot (XState, 35.3). The cheapest are the two trees that share one tree among guards (0.40, 0.42), fsm (0.49) and Velover's FSM (0.57), 12 to 22 times by hand beside each.
- **A frame.** RobloxStateMachine connects a Heartbeat for each machine, roblox-state-machine one for all that starts a thread for each machine every frame; hsm and Velover's FSM ask the game to call `update(dt)` on each; the trees are run each frame by the game, as their READMEs run them. Canopy asks for `process(now)` each frame and costs least of them, 0.14 µs a guard. 1,000 waiting guards take 0.58 to 2.2 ms a frame in the eight others.
- **Off Roblox** the order is about the same, interpreted and native ([bench/states.out](bench/states.out)); a move by hand takes 0.047 µs interpreted, Rivet's checked move 0.170 and checking by hand 0.141.

## Rivet

What Rivet writes for the guard, at -O1. A move where Rivet knows the case is a plain set:

```luau
local function hear(guard: {any})
	local guard_watch: number = guard.watch

	if guard_watch == 0 then
		guard.watch = 1
	else
	end
end
```

A move where it doesn't, `guard.watch = .Listen` in a function of its own, is checked as it runs. The case's number is turned into a row by a chain of `if`s, and a function is called with it:

```luau
local function rivet_go(m: any, from: number, to: number, place: string, ...)
	if not m[from][to] then
		error(`{place} can't go from {m.names[from]} to {m.names[to]}: {m.ways[from]}`, 2)
	end
end

local function listen(guard: {any})
	local _1
	local _2 = guard.watch

	if _2 == 0 then
		_1 = 1
	elseif _2 == 1 then
		_1 = 2
	elseif _2 == 2 then
		_1 = 3
	else
		_1 = 4
	end

	rivet_go(rivet_goes_Watch, _1, 2, "guard.watch")
	guard.watch = 1
end
```

On Roblox, `hear`, a set where Rivet knows the case, took 0.026 µs, and by hand 0.025 on the same server. `listen`, checked as it runs, took 0.086, where by hand's plain set took 0.019 and checking by hand, with its hooks, 0.077. Interpreted off Roblox: 0.170, 0.042 and 0.141; native: 0.145, 0.029 and 0.130. A guard holds 96 bytes, by hand's 128, since the case is a number.

## What Rivet takes

1. **The check as the game runs, written in place.** A move where Rivet doesn't know the case turns the stored case into a row with a chain of `if`s and calls `rivet_go`, whose `...` keeps Luau from inlining it: 0.086 µs on Roblox, 4.5 times a plain set beside it (0.019). The decision says "one table read". Asked: rows kept by the number the field holds, so a right move is one read and a test, and the call that builds the message is made only for a wrong one:

   ```luau
   if not rivet_goes_Watch_into[1][guard.watch] then
   	rivet_went(rivet_goes_Watch, guard.watch, 1, "guard.watch")
   end

   guard.watch = 1
   ```

   Here `rivet_goes_Watch_into[1]` holds the cases that may go to Listen, 1, keyed by the number the field holds. Done when a checked move costs within 0.02 µs of a plain set on Roblox in this bench, and the stop's message is the same.
2. **Two of the decision's lines, corrected.** "Enter and leave hooks, which every library has": 10 of the 15 have them; finite-state-machine and fsm have only a signal that the state changed, and three of the four trees none. "elsewhere it is one table read": a chain and a call, until ask 1.

What stays out, with why:

- **Enter and exit hooks.** No game writes one (above). What starts with a state is written after the set, and what belongs to it is tied `until` the place. RobloxStateMachine's hooks show the cost of hooks run later: its enter runs deferred, after the code that follows the move.
- **Events as a table of moves.** A Rivet event is a function, and its `match` is the table, checked case by case. The libraries' tables check only that an event is listed, and six let a misspelt one pass without a word.
- **Nested and parallel states, history.** Six libraries have them; no game uses a library, so none nests states through one. They wait for a game that needs them.
- **Timed states.** Canopy's `duration` and `onTimeUp` are `after(12) until idol.hold { ... }`, which ends when the state does.

## Read, not run

- **Planners**, which pick a plan of actions toward a goal, not a state among states: [goap](https://github.com/rwilliaise/goap) (a port of crashkonijn's GOAP), [goap-solver](https://github.com/shrjrd/goap-solver) and [htn-shop](https://github.com/shrjrd/rbxts-htn-shop). Nothing in them moves between named states, so there is no move to check. Velover's package has a GOAP planner too.
- **[ModularAI](https://github.com/astroguh01-arch/ModularAI)**, a list of rules: each step, the first condition that holds names the state (`{ Condition = isClose, Limit = true, State = "ShortCombo" }`). A state is chosen afresh, never moved to from another, so nothing limits where it goes.
- **[BehaviorTree3TS](https://github.com/TheNickmaster21/BehaviorTree3TS) and [BehaviorTree5TS](https://github.com/tech0tron/BehaviorTree5TS)** have no license, so they are only counted. They are earlier copies of the tree Scyfren's BehaviorTree and btrees5 carry, both run above.
- **[path](https://github.com/danemalloy/path/blob/ffdf232806dd8b9b64fb1f53f7c11d5828204eef/src)** (`@rbxts/path` 1.0.5, MIT), a pathfinding library, keeps its own machine: a map of valid moves, and a `transitionTo` that warns `Invalid state transition from X to Y` and returns false. The library checks its own moves as it runs, the one check of this kind outside a state machine library.
- **[Luanoid](https://github.com/raphtalia/Luanoid)**'s character controller picks its state each step with a function, as ModularAI does; [Matter](https://github.com/matter-ecs/matter)'s docs keep a state as a component; tech0tron's BasicState, rblxstate and stagemanager keep values, not states.

## Reliability

From [scripts/reliability.py](scripts/reliability.py), each at the commit or npm version read. "CI runs tests" is the census's test: "yes" for a workflow that names a test tool, "no" for workflows that name none, "none" for no workflow.

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|
| [RobloxStateMachine](https://github.com/prooheckcp/RobloxStateMachine) | 1,078 | 0 | MIT | 2024-05-12 | 0 | 5 | 18 of 131 | no | |
| [roblox-state-machine](https://github.com/denispionicul/FiniteStateMachine) | 205 | 0 | MIT | 2026-01-23 | 1 | 2 | 2 of 12 | none | 32 |
| [finite-state-machine](https://github.com/Bytebit-Org/roblox-FiniteStateMachine) | 8 | 160 | MIT | 2023-11-03 | 0 | 2 | 5 of 64 | yes | 141 |
| [fsm](https://github.com/zyrakia/fsm) | 7 | 273 | MIT | 2024-06-07 | 0 | 2 | 2 of 5 | none | 36 |
| [hsm](https://github.com/R-unic/hierarchal-state-machine) | 402 | 216 | ISC (package.json) | 2025-04-03 | 0 | 2 | 1 of 3 | yes | 32 |
| [hfsm](https://github.com/shrjrd/rbxts-hfsm) | 343 | 131 | MIT | 2026-02-16 | 1 | 2 | 0 of 23 | none | 222 |
| [Velover state-management](https://github.com/Velover/state-management-package-rbxts) | 5,370 | 35,509 | MIT (package.json) | 2026-10-08 | 32 | 2 | 13 of 72 | none | 263 |
| [zarch](https://github.com/zarchify/zarch) | 349 | 0 | MIT (wally.toml) | 2026-04-01 | 7 | 1 | 2 of 7 | none | |
| [Arch](https://github.com/bohraz/Arch) | 1,054 | 306 | MIT | 2025-02-20 | 0 | 2 | 5 of 15 | none | |
| [Canopy](https://github.com/iDemandSky/Canopy) | 3,590 | 4,262 | MIT | 2026-12-11 | 85 | 2 | 2 of 85 | yes | |
| [XState](https://github.com/lisachandra/rbxts-xstate) | 1,639 | 44,044 | MIT | 2026-10-27 | 1 | 386 | 979 of 5,257 | no | 422 |
| [BehaviorTree](https://github.com/Scyfren/BehaviorTree) | 710 | 0 | GPL-3.0 | 2023-08-07 | 0 | 5 | 6 of 62 | none | 67 |
| [btrees5](https://github.com/draktovus/btrees5) | 654 | 0 | ISC (package.json) | 2025-02-27 | 0 | 1 | 2 of 14 | none | 35 |
| [behaviour-tree](https://github.com/SamuZen/rbxts-behaviour-tree) | 250 | 0 | MIT | 2023-04-30 | 0 | 1 | 0 of 14 | none | 77 |
| [BehaviorTree3TS](https://github.com/TheNickmaster21/BehaviorTree3TS) | 738 | 0 | none | 2021-12-10 | 0 | 5 | 10 of 52 | none | 76 |
| [BehaviorTree5TS](https://github.com/tech0tron/BehaviorTree5TS) | 759 | 0 | none | 2022-05-05 | 0 | 5 | 10 of 60 | none | 24 |
| [goap](https://github.com/rwilliaise/goap) | 654 | 0 | MIT (package.json) | 2024-02-24 | 0 | 3 | 9 of 28 | none | 105 |
| [goap-solver](https://github.com/shrjrd/goap-solver) | 114 | 231 | MIT | 2026-01-07 | 15 | 2 | 1 of 15 | none | 22 |
| [htn-shop](https://github.com/shrjrd/rbxts-htn-shop) | 109 | 124 | MIT (package.json) | 2026-01-10 | 7 | 2 | 0 of 15 | none | 41 |
| [ModularAI](https://github.com/astroguh01-arch/ModularAI) | 289 | 0 | MIT | 2026-11-13 | 8 | 1 | 0 of 8 | none | |
| [path](https://github.com/danemalloy/path) | 737 | 0 | MIT | 2025-07-28 | 0 | 1 | 2 of 33 | none | 57 |

- 11 of the 21 have no tests. The most tested are XState (44,044 lines, mostly the JavaScript project's own, ported), Velover's package (35,509) and Canopy (4,262, run by CI).
- XState's 5,257 commits and 386 authors are the JavaScript project's history, carried in its port; the port itself had one commit in the last year.
- Canopy had 85 commits in the last year, Velover's 32; twelve had none.
- Most used on npm: XState (422 downloads a month), Velover's package (263) and hfsm (222).
- Scyfren's BehaviorTree is GPL-3.0, the only copyleft license here; BehaviorTree3TS and BehaviorTree5TS have none.

## Found on the way

- **Scyfren's BehaviorTree and btrees5 keep every guard they ever ran.** A tree keeps each object's data in `DataLookup[obj]`, made when the object first runs ([BehaviorTree.lua L462-L466](https://github.com/Scyfren/BehaviorTree/blob/f60a49e84d7cd4c9db0ee51ab2d236336c3f98e0/src/BehaviorTree.lua#L462-L466)), in a plain table ([L647](https://github.com/Scyfren/BehaviorTree/blob/f60a49e84d7cd4c9db0ee51ab2d236336c3f98e0/src/BehaviorTree.lua#L647)), never cleared and never weak. A tree shared by every guard, as its README shares one, holds 560 bytes for each guard after the guard is gone. Velover's tree keeps 344 bytes a guard too, but in slots it gives to the next guard.
- **btrees5 passes a warning's argument to `warn`, not to `string.format`:** `warn(string.format("Shared Blackboard %s is not registered, acting as fail"), node.board)` ([BehaviorTree5.luau L609](https://github.com/draktovus/btrees5/blob/c1c0b01d00288817a899accbf42e349ab45f192b/src/BehaviorTree5.luau#L609)), so the format has none, and Luau 0.750 stops there with `missing argument #2`.
- **Canopy's waiting machine costs two to three times its README's figure.** The README says "about 0.05 µs per `process`" ([README.md L44](https://github.com/iDemandSky/Canopy/blob/b5564c8e5ed301aefb10c94e8f7dee6890a01c50/README.md#L44)). Here 1,000 waiting guards took 93 µs off Roblox, 0.09 µs each, interpreted and native alike. On Roblox 137 µs, 0.14 µs each.
- **zarch's types are too much for the new solver.** The machine of three states written as Arch's docs write one gives `Code is too complex to typecheck!` with the new solver, and with the old a mismatch with `MachineConfig`, so a game that types it gets an error, not a check.
- **Arch runs a thread for each machine,** waiting on a signal for events ([init.luau L94](https://github.com/bohraz/Arch/blob/bdfc45081dad5256b478661ab863a6ab0d572241/src/init.luau#L94), [L403](https://github.com/bohraz/Arch/blob/bdfc45081dad5256b478661ab863a6ab0d572241/src/init.luau#L403)), and copies its definition for each: 9,088 bytes a guard, the most here, and 17.8 µs a move on Roblox.

## So

1. Rivet's state machines stay as they are: the moves on the enum's cases, checked before the game runs where Rivet knows the case, and as it runs elsewhere. Nothing else in the collection says anything of a forbidden move before the game runs, and the five libraries that let a game move straight to a state make it or drop it without a word.
2. Ask the compiler's thread for the check written in place: 0.086 µs now on Roblox, 0.019 for a plain set.
3. Correct the decision's two lines: hooks are in 10 of 15 libraries, and the check is a chain and a call until ask 1 lands.
4. Hooks, event tables and nested states stay out until a game needs them: no game in the collection writes a state's enter or exit, or uses a library that has them.
