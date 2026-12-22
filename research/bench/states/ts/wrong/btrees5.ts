// btrees5: the guard's mistake, written as its types write a tree: a misspelt blackboard key.
import { BehaviorTree5 } from "@rbxts/btrees5";
interface Guard {
	Blackboard: { heard: boolean; seen: boolean; searching: boolean };
}
new BehaviorTree5<Guard>({
	tree: BehaviorTree5.Sequence<Guard>({
		nodes: [BehaviorTree5["Blackboard Query"]<Guard>({ board: "Entity", key: "heerd", value: "true" })], // a misspelt key
	}),
});
