-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_buy = Instance.new("RemoteEvent")
remote_buy.Name = "buy"
remote_buy.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local rivet_readuint, rivet_readint
local rivet_pack, rivet_unpack = {}, {}

do
	rivet_readuint, rivet_readint = readuint, readint

	function rivet_unpack.buy(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)

		if n1 == nil or n1 > 800 or at + n1 > len then
			return false
		end

		local a1 = buffer.readstring(b, at, n1)
		at += n1

		if (utf8.len(a1) or 201) > 200 then
			return false
		end

		local a2
		a2, at = readint(b, at, len)

		if a2 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1, a2
	end
end

@native local function rivet_text_list_string_int(value: {any})
	local parts: {any} = {}

	for item: string, held: number in value do
		table.insert(parts, `{rivet_quote(item)}: {held}`)
	end

	local function _1(a: string, b: string)
		return a < b
	end

	rivet_sort(parts, _1)
	return if rivet_map_len(value) == 0 then "[:]" else "[" .. table.concat(parts, ", ") .. "]"
end

local prices: {any} = {["sword"] = 9, ["shield"] = 4}

local function buy(player, rivet_b)
	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_n1
	rivet_n1, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

	if rivet_n1 == nil or rivet_n1 > 800 or rivet_at + rivet_n1 > rivet_len then
		return
	end

	local item = buffer.readstring(rivet_b, rivet_at, rivet_n1)
	rivet_at += rivet_n1

	if (utf8.len(item) or 201) > 200 then
		return
	end

	local coins
	coins, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if coins == nil then
		return
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
	local price: number = prices[item]

	if price == nil then
		return
	end

	if coins < price then
		rivet_logs:Warn("could not buy {item}: {coins} coins, needs {price}", { item = item, coins = coins, price = price })
		return
	end

	rivet_logs:Output("{player.Name} bought {item} for {price}, {coins - price} left", { ["player.Name"] = player.Name, item = item, price = price, ["coins - price"] = coins - price })
end

remote_buy.OnServerEvent:Connect(rivet_thread("remote `buy`", buy, true, nil, 1))
rivet_said[1] = {"buy", rivet_unpack.buy, "s", "v"}
rivet_watch(remote_buy, "buy", "a text of more than 200 characters", rivet_unpack.buy)

Players.PlayerAdded:Connect(rivet_thread("`on` at logs.rivet:14", function(player)
	rivet_logs:Output("{player.Name} joined", { ["player.Name"] = player.Name })
end, true))

rivet_logs:Warn("could not buy {\"sword\"}: {5} coins, needs {prices[\"sword\"] ?? 0}", { ["\"sword\""] = "sword", ["5"] = 5, ["prices[\"sword\"] ?? 0"] = prices["sword"] or 0 })
rivet_logs:Output("{prices.len()} things on sale: {prices}, open {true}", { ["prices.len()"] = rivet_map_len(prices), prices = rivet_text_list_string_int(prices), ["true"] = tostring(true) })
rivet_logs:Output("braces {{as written}}, a }} alone, and {1 + 2} {1 + 2}", { ["1 + 2"] = 3 })
print("no values")
