--!strict
-- Written by Rivet from shared/money.rivet: what Luau code can use of it, typed. Edit the Rivet file, not this one.

local money: {
	short: (n: number) -> string,
} = (require("../main") :: any)["shared/money"]

return money
