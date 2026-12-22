// What the bench hands each version, and what each gives back (states.luau).
export interface Hooks {
	enter: (name: string) => void;
	exit: (name: string) => void;
}
export type Watch = "Patrol" | "Listen" | "Chase" | "Search";
export type Sense = "hear" | "see" | "lose" | "give_up";
