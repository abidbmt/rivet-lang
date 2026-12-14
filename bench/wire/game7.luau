-- Game 7's round as it is sent four times a second, and its board of eight at a round's end.
local round = { stage = "Fighting", wave = 3, heart = 350, left = 12, seconds = 0 }
local names = { "Ava", "Bo", "Cy", "Wren", "Dmitri", "Kaimana", "Liesl", "Oluwaseun" }
local board = {}
for i, name in names do
	board[i] = { rank = i, name = name, kills = 15 - 2 * i, coins = 150 - 10 * i }
end
board[8].kills, board[8].coins = 0, 0

local function weighed(...)
	rivet_bench_weighed.show = nil
	rivet_bench_weigh(false, ...)
end
local function time(what, f, n)
	local best = math.huge
	for _ = 1, 7 do
		local start = os.clock()
		for _ = 1, n do
			f()
		end
		best = math.min(best, (os.clock() - start) / n)
	end
	print(`{string.format("%.2f", best * 1e6)} µs, {what}`)
end

print("round as a table:")
weighed(round)
print("round packed:")
weighed(server_pack.show_round(round))
print("board as a table:")
weighed(board)
print("board packed:")
weighed(server_pack.show_board(board))
local packed_round, packed_board = server_pack.show_round(round), server_pack.show_board(board)
time("packing the round", function() server_pack.show_round(round) end, 100000)
time("reading the round, on the client", function() client_unpack.show_round(packed_round) end, 100000)
time("packing the board", function() server_pack.show_board(board) end, 20000)
time("reading the board, on the client", function() client_unpack.show_board(packed_board) end, 20000)

-- A client's buy, of a power by its case, as the server reads it with its checks.
local function cast(...)
	rivet_bench_weighed.cast = nil
	rivet_bench_weigh(true, ...)
end
print("a buy as its case's name:")
cast("Haste")
print("a buy packed:")
cast(client_pack.buy("Haste"))
local packed_buy = client_pack.buy("Haste")
time("packing a buy, on the client", function() client_pack.buy("Haste") end, 100000)
time("reading a buy, checked, on the server", function() server_unpack.buy(packed_buy) end, 100000)
