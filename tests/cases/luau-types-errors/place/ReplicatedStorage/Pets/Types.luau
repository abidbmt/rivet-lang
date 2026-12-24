export type Mood = "Happy" | "Hungry" | "Asleep"

export type Food = {
	Name: string,
	Bites: number,
	Treat: boolean?,
}

export type Spot = BasePart | Model

export type Pet = {
	Name: string,
	Bites: number,
	Home: Spot?,
	Friends: {Pet},

	GetMood: (Pet) -> Mood,
	Feed: (Pet, food: Food) -> boolean,
	Befriend: (self: Pet, other: Pet) -> (),
}

return nil
