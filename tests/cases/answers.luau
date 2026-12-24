-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

local Opening_Rewarded = table.freeze({"Rewarded"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_open_chest = Instance.new("RemoteEvent")
remote_open_chest.Name = "open_chest"
remote_open_chest.Parent = rivet_remotes
local remote_offers = Instance.new("RemoteEvent")
remote_offers.Name = "offers"
remote_offers.Parent = rivet_remotes
local remote_ping = Instance.new("RemoteEvent")
remote_ping.Name = "ping"
remote_ping.Parent = rivet_remotes
local remote_buy = Instance.new("RemoteEvent")
remote_buy.Name = "buy"
remote_buy.Parent = rivet_remotes
local remote_later = Instance.new("RemoteEvent")
remote_later.Name = "later"
remote_later.Parent = rivet_remotes
local remote_heard = Instance.new("RemoteEvent")
remote_heard.Name = "heard"
remote_heard.Parent = rivet_remotes
local rivet_reply = Instance.new("RemoteEvent")
rivet_reply.Name = "rivet reply"
rivet_reply.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local remote_ping_limit = rivet_limit(1)
local rivet_pack, rivet_unpack = {}, {}

do
	function rivet_unpack.ping(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1
	end

	function rivet_pack.heard(a1, a2)
		local at = 0
		local c1 = a1[1]
		buffer.writeu8(out, at, if c1 == "Rewarded" then 0 elseif c1 == "Wait" then 1 else 2)
		at += 1

		if c1 == "Wait" then
			if at + 16 > room then
				grow(at + 16)
			end

			at = int(at, a1[2])
		elseif c1 == "Refused" then
			at = str(at, a1[2])
		end

		if at + 16 > room then
			grow(at + 16)
		end

		at = int(at, a2)
		return taken(at)
	end
end

local opened: number = 0

local function open_chest(player, name: string)
	if name == "locked" then
		return {"Refused", "locked"}
	end

	if name == "broken" then
		local parts: {any} = {}
		print(parts[3] or rivet_past_end(parts, 3))
	end

	opened += 1

	if opened > 1 then
		return {"Wait", 5}
	end

	return Opening_Rewarded
end

remote_open_chest.OnServerEvent:Connect(rivet_thread("remote `open_chest`", function(player, rivet_n, name)
	if type(rivet_n) ~= "number" then
		return
	end

	if not (type(name) == "string" and #name <= 800 and (utf8.len(name) or 201) <= 200) then
		rivet_answer(player, rivet_n)
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, name
	rivet_answer(player, rivet_n, true, open_chest(player, name))
end, true, rivet_unanswered, 1))

rivet_said[1] = {"open_chest", false, "s"}
rivet_watch(remote_open_chest, "open_chest", "a text of more than 200 characters", function(_, name) return (type(name) == "string" and #name <= 800 and (utf8.len(name) or 201) <= 200) end)

local function offers(player)
	remote_heard:FireClient(player, rivet_pack.heard({"Wait", 3}, 2))
	return {{item = "Sword", price = 10}, {item = "Shield", price = 7}}
end

remote_offers.OnServerEvent:Connect(rivet_thread("remote `offers`", function(player, rivet_n)
	if type(rivet_n) ~= "number" then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 2
	rivet_answer(player, rivet_n, true, offers(player))
end, true, rivet_unanswered, 2))

rivet_said[2] = {"offers", false}

local function ping(player, count: number)
	return count + 1
end

remote_ping.OnServerEvent:Connect(rivet_thread("remote `ping`", function(player, rivet_n, rivet_b)
	if type(rivet_n) ~= "number" then
		return
	end

	if not remote_ping_limit(player) then
		rivet_answer(player, rivet_n)
		return
	end

	local rivet_ok, count = rivet_unpack.ping(rivet_b)

	if not rivet_ok then
		rivet_answer(player, rivet_n)
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 3, rivet_b
	rivet_answer(player, rivet_n, true, ping(player, count))
end, true, rivet_unanswered, 3))

rivet_said[3] = {"ping", rivet_unpack.ping, "v"}

local function buy(player, item: string)
	if item == "Speed" then
		return true, "Success!"
	end

	return false, "Need 20 coins!"
end

remote_buy.OnServerEvent:Connect(rivet_thread("remote `buy`", function(player, rivet_n, item)
	if type(rivet_n) ~= "number" then
		return
	end

	if not (type(item) == "string" and #item <= 800 and (utf8.len(item) or 201) <= 200) then
		rivet_answer(player, rivet_n)
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 4, item
	rivet_answer(player, rivet_n, true, {buy(player, item)})
end, true, rivet_unanswered, 4))

rivet_said[4] = {"buy", false, "s"}
rivet_watch(remote_buy, "buy", "a text of more than 200 characters", function(_, item) return (type(item) == "string" and #item <= 800 and (utf8.len(item) or 201) <= 200) end)

local function later(player, seconds: number)
	task.wait(seconds)
	return if seconds > 1 then nil else "waited"
end

remote_later.OnServerEvent:Connect(rivet_thread("remote `later`", function(player, rivet_n, seconds)
	if type(rivet_n) ~= "number" then
		return
	end

	if not (type(seconds) == "number" and seconds * 0 == 0) then
		rivet_answer(player, rivet_n)
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 5, seconds
	rivet_answer(player, rivet_n, true, later(player, seconds))
end, nil, rivet_unanswered, 5))

rivet_said[5] = {"later", false, "v"}
rivet_watch(remote_later, "later", "a number that isn't a real one", function(_, seconds) return (type(seconds) == "number" and seconds * 0 == 0) end)
