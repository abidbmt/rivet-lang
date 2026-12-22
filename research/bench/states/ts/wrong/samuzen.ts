// behaviour-tree: the guard's mistake, written as its source writes a tree: a misspelt blackboard key.
import { BehaviourTree, Condition, Selector } from "@rbxts/behaviour-tree";
import { Blackboard } from "@rbxts/behaviour-tree/out/Blackboard";
const board = new Blackboard();
board.setVariable("heard", true);
new BehaviourTree(new Selector().addChild(new Condition((bb) => bb.getVariable("heerd") === true)), board); // a misspelt key
