-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Wallet = rivet_saved("Wallet", function()
	return {coins = 0, crates = 0}
end, {
	{"coins", "int", nil},
	{"crates", "int", nil},
}, false)

local function coin_pack(player, wallet: {any})
	wallet.coins += 250
	wallet.crates += 1
end

rivet_saved_start({Wallet}, { [3412341234] = { Wallet, "coin_pack", rivet_thread("product `coin_pack`", coin_pack, true) } })
