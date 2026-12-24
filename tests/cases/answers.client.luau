-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_open_chest = rivet_remotes:WaitForChild("open_chest")
local remote_offers = rivet_remotes:WaitForChild("offers")
local remote_ping = rivet_remotes:WaitForChild("ping")
local remote_buy = rivet_remotes:WaitForChild("buy")
local remote_later = rivet_remotes:WaitForChild("later")
local remote_heard = rivet_remotes:WaitForChild("heard")
local rivet_reply = rivet_remotes:WaitForChild("rivet reply")
local rivet_pack, rivet_unpack = {}, {}

do
	function rivet_pack.ping(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_unpack.heard(b, x)
		local len, at = buffer.len(b), 0
		local c1 = buffer.readu8(b, at)
		at += 1
		local a1

		if c1 == 0 then
			a1 = {"Rewarded"}
		elseif c1 == 1 then
			local v2
			v2, at = readint(b, at, len)
			a1 = {"Wait", v2}
		else
			local n4
			n4, at = readuint(b, at, len)
			local v3 = buffer.readstring(b, at, n4)
			at += n4
			a1 = {"Refused", v3}
		end

		local a2
		a2, at = readint(b, at, len)
		return a1, a2
	end
end

local function heard(opening: {any}, count: number)
	local _1 = opening[1]

	if _1 == "Wait" then
		local seconds = opening[2]
		rivet_logs:Output("heard wait {seconds} and {count}", { seconds = seconds, count = count })
	else
		rivet_logs:Output("heard {count}", { count = count })
	end
end

remote_heard.OnClientEvent:Connect(rivet_thread("remote `heard`", function(...)
	heard(rivet_unpack.heard(...))
end, true))

do
	local _2 = rivet_ask(remote_open_chest, "open_chest", "gold")
	local _3 = _2[1]

	if _3 == "Rewarded" then
		print("rewarded")
	elseif _3 == "Wait" then
		local seconds = _2[2]
		rivet_logs:Output("wait {seconds}", { seconds = seconds })
	else
		local why = _2[2]
		rivet_logs:Output("refused: {why}", { why = why })
	end

	local _4 = rivet_ask(remote_open_chest, "open_chest", "gold")
	local _5 = _4[1]

	if _5 == "Wait" then
		local seconds = _4[2]
		rivet_logs:Output("wait {seconds}", { seconds = seconds })
	else
		print("not a wait")
	end

	local list: {any} = rivet_ask(remote_offers, "offers")
	local list_item: {any} = list[2] or rivet_past_end(list, 2)
	rivet_logs:Output("{list.len()} offers, the last {list[2].item} for {list[2].price}", { ["list.len()"] = #list, ["list[2].item"] = list_item.item, ["list[2].price"] = list_item.price })
	rivet_logs:Output("pinged {await ping(1)}", { ["await ping(1)"] = rivet_ask(remote_ping, "ping", rivet_pack.ping(1)) })
	local bought: boolean, message: string = table.unpack(rivet_ask(remote_buy, "buy", "Speed"), 1, 2)
	rivet_logs:Output("bought {bought}: {message}", { bought = tostring(bought), message = message })
	local refused: boolean, why: string = table.unpack(rivet_ask(remote_buy, "buy", "Jump"), 1, 2)
	rivet_logs:Output("bought {refused}: {why}", { refused = tostring(refused), why = why })
	print(rivet_ask(remote_later, "later", 0.2) or "nothing")
	print(rivet_ask(remote_later, "later", 1.5) or "nothing")
	local broken: {any} = rivet_ask(remote_open_chest, "open_chest", "broken")
	print("never")
end
