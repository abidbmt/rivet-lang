--!strict
-- Written by Rivet from shop.rivet: what Luau code can use of it, typed. Edit the Rivet file, not this one.

export type Bag = {
	coins: number,
	items: { Item },
}

export type Item = { any }

export type Rarity = number

local shop: {
	price: (item: Item) -> number,
	rarity: (item: Item) -> Rarity,
	buy: (bag: Bag, item: Item) -> string,
	last: (bag: Bag) -> Item?,
	counts: (bag: Bag) -> (number, number),
	Bag: {
		spend: (self: Bag, n: number) -> boolean,
		full: () -> Bag,
		["+"]: (self: Bag, other: Bag) -> Bag,
	},
	Rarity: {
		Common: Rarity,
		Rare: Rarity,
	},
} = (require("./main") :: any)["shop"]

return shop
