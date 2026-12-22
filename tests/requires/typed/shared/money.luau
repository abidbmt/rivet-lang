--!strict
-- Written by Anvil from shared/money.av: what Luau code can use of it, typed. Edit the Anvil file, not this one.

local money: {
	short: (n: number) -> string,
} = (require("../main") :: any)["shared/money"]

return money
