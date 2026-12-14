--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 744 18 745 19 746 18 747 22 748 23 749 24 750 23 751 25 752 23 753 26 754 23 755 27 756 23 757 28 758 23 759 29 760 23 761 22 762 46 763 47 764 48 765 47 766 49 767 47 768 50 769 47 770 51 771 47 772 52 773 47 774 53 775 47 776 46 777 58 778 59 779 60 780 59 781 61 782 59 783 62 784 59 785 63 786 59 787 64 788 59 789 58 790 69 791 70 794 69 795 74 796 75 797 74 798 122 799 123 800 124 801 125 803 127 804 125 805 135 806 136 807 135 808 196 809 197 810 198 811 199 812 205 813 208 814 209 815 210 816 209 817 211 818 209 819 212 820 209 821 213 822 209 823 214 824 209 825 215 826 209 827 208 828 220 829 221 830 220 831 276 832 277 836 278 837 277 838 349 839 350 840 352 841 353 843 354 844 355 845 356 846 357 847 358 852 352 853 467 854 469 855 470 857 471 858 472 862 469 863 481 864 482 865 483 866 482 867 484 869 485 870 484 871 487 872 484 873 482 874 481 875 491 876 492 877 491 878 495 879 496 880 497 881 496 882 500 883 501 884 502 885 501 886 505 888 506 889 507 893 508 897 509 899 510 903 511 904 512 905 513 906 514 907 515 908 516 909 517 910 518 911 509 913 520 915 521 919 522 920 523 921 524 922 525 923 526 924 527 925 528 926 520 928 530 930 531 931 532 932 533 933 534 934 535 935 536 936 537 937 538 938 530 940 540 941 541 945 542 946 543 947 544 951 545 952 546 953 547 954 548 955 549 961 540 962 551 963 552 965 554 966 555 970 556 974 557 975 558 976 559 977 560 978 561 979 562 980 563 981 564 987 554 988 566 990 567 994 568 998 569 999 570 1000 571 1001 572 1002 573 1003 574 1004 575 1005 566 1008 508 1009 581 1010 582 1015 583 1033 582 1035 586 1036 587 1041 588 1059 587 1061 591 1062 592 1067 593 1082 592 1084 597 1088 598 1089 599 1090 600 1092 602 1096 603 1098 604 1100 605 1102 606 1104 607 1106 608 1108 606 1109 604 1114 0", {"rules.rivet", 0, "look.rivet", 193, "quarry.rivet", 228, "miner.rivet", 338, "digging.rivet", 385, "screen.rivet", 474, "main.rivet", 611}, debug.info(1, "l") - 9
	local source = debug.info(1, "s")
	local starts, lines
	-- The Rivet place, as `file:line`, of one of this module's Luau lines.
	local function place(luau: number): string?
		if starts == nil then
			starts, lines = {}, {}
			for at, line in string.gmatch(map, "(%d+) (%d+)") do
				table.insert(starts, tonumber(at))
				table.insert(lines, tonumber(line))
			end
		end
		local low, high, found = 1, #starts, 0
		while low <= high do
			local mid = (low + high) // 2
			if starts[mid] <= luau - shift then
				found, low = mid, mid + 1
			else
				high = mid - 1
			end
		end
		local line = lines[found]
		if line == nil or line == 0 then
			return nil
		end
		for i = #files - 1, 1, -2 do
			if files[i + 1] < line then
				return `{files[i]}:{line - files[i + 1]}`
			end
		end
		return nil
	end
	local function trace(message: any): string
		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)
			return if at then `{at}: ` else nil
		end)
		local out = { text }
		local level = 2
		while true do
			local s, l, name = debug.info(level, "sln")
			if s == nil then
				break
			end
			local at = s == source and place(l)
			if at then
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end
			level += 1
		end
		return table.concat(out, "\n")
	end
	-- The last remote calls the server heard, for a stop to name: who sent
	-- what, in order. `how` says how to write each value: an Instance by its
	-- place, an enum's case, a string in quotes.
	local heard, at, hearing = {}, 0, setmetatable({}, { __mode = "k" })
	function rivet_heard(player: Player, name: string, how: string, ...: any)
		local call = { os.clock(), player, name, how, table.pack(...) }
		at = at % 12 + 1
		heard[at] = call
		hearing[coroutine.running()] = call
	end
	local function said(v: any, how: string): string
		if v == nil then
			return "nil"
		elseif how == "i" and typeof(v) == "Instance" then
			return v:GetFullName()
		elseif how == "e" then
			return `.{v}`
		elseif how == "s" then
			return string.format("%q", v)
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		end
		return if how == "c" then `.{v[1]}(…)` elseif type(v) == "table" then "{…}" else tostring(v)
	end
	local function call_text(call: { any }): string
		local values = {}
		for k = 1, call[5].n do
			table.insert(values, said(call[5][k], string.sub(call[4], k, k)))
		end
		return `{call[2].Name} ({call[2].UserId}): {call[3]}({table.concat(values, ", ")})`
	end
	local slow, begin, finish = {}, debug.profilebegin, debug.profileend
	function rivet_thread(
		started: string,
		f: (...any) -> ...any,
		timed: boolean?,
		stopped: ((...any) -> ())?
	): (...any) -> ()
		return function(...)
			local t = 0
			if timed then
				if begin then
					begin(started)
				end
				t = os.clock()
			end
			local ok, message = xpcall(f, trace, ...)
			if timed then
				local took = os.clock() - t
				if finish then
					finish()
				end
				if took > 0.004 and t - (slow[started] or -1000) >= 30 then
					slow[started] = t
					warn(`slow: the {started} ran {string.format("%.1f", took * 1000)} ms in one go (a frame has 16.7 ms)`)
				end
			end
			if not ok then
				if stopped then
					-- A remote's client hears that it will get no value.
					pcall(stopped, ...)
				end
				local text = `{message}\n  in the {started}`
				local this = hearing[coroutine.running()]
				if this ~= nil and string.sub(started, 1, 6) == "remote" then
					text ..= `, sent by {call_text(this)}`
				end
				if at > 0 then
					text ..= "\n  the last calls the server heard, oldest first:"
					local now = os.clock()
					for k = 1, 12 do
						local call = heard[(at + k - 1) % 12 + 1]
						if call ~= nil then
							text ..= `\n    {call_text(call)}, {string.format("%.1f", now - call[1])} s before`
						end
					end
				end
				error(text, 0)
			end
		end
	end
end
local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end
local rivet_owned = setmetatable({}, { __mode = "k" })
local function rivet_until<T>(item: T, owner: Instance): T
	local bag = rivet_owned[owner]
	if bag == nil then
		bag = { connections = {}, threads = setmetatable({}, { __mode = "k" }) }
		rivet_owned[owner] = bag
		owner.Destroying:Connect(function()
			rivet_owned[owner] = nil
			for _, connection in bag.connections do
				connection:Disconnect()
			end
			for thread in bag.threads do
				if not pcall(task.cancel, thread) then
					task.defer(task.cancel, thread)
				end
			end
		end)
	end
	if type(item) == "thread" then
		bag.threads[item] = true
	else
		table.insert(bag.connections, item)
	end
	return item
end
local rivet_scope: { () -> () }? = nil
type RivetSet = { list: { () -> () }, live: { [() -> ()]: boolean }, dead: number }
local function rivet_set(): RivetSet
	return { list = {}, live = {}, dead = 0 }
end
local function rivet_show(...: RivetSet)
	local n = select("#", ...)
	if n == 1 then
		local set = ...
		local list, live = set.list, set.live
		for j = 1, #list do
			local show = list[j]
			if live[show] then
				show()
			end
		end
		return
	end
	-- What follows several of the changes runs once.
	local ran = {}
	for i = 1, n do
		local set = select(i, ...)
		local list, live = set.list, set.live
		for j = 1, #list do
			local show = list[j]
			if live[show] and not ran[show] then
				ran[show] = true
				show()
			end
		end
	end
end
local function rivet_join(sets: { RivetSet }, show: () -> ())
	for _, set in sets do
		table.insert(set.list, show)
		set.live[show] = true
	end
end
local function rivet_leave(sets: { RivetSet }, show: () -> ())
	for _, set in sets do
		if set.live[show] then
			set.live[show] = nil
			set.dead += 1
			if set.dead > 16 and set.dead * 2 > #set.list then
				local list = {}
				for _, f in set.list do
					if set.live[f] then
						table.insert(list, f)
					end
				end
				set.list = list
				set.dead = 0
			end
		end
	end
end
local function rivet_follow(instance: Instance, property: string, value: () -> any, ...: RivetSet)
	(instance :: any)[property] = value()
	local function show()
		(instance :: any)[property] = value()
	end
	local sets = { ... }
	rivet_join(sets, show)
	rivet_until({
		Disconnect = function()
			rivet_leave(sets, show)
		end,
	}, instance)
end
local function rivet_remake(owner: Instance, body: () -> (), ...: RivetSet)
	local sets = { ... }
	local made, inner = {}, {}
	local function run()
		local before = {}
		for _, child in owner:GetChildren() do
			before[child] = true
		end
		local outer = rivet_scope
		rivet_scope = inner
		local ok, err = pcall(body)
		rivet_scope = outer
		if not ok then
			error(err, 0)
		end
		for _, child in owner:GetChildren() do
			if not before[child] then
				table.insert(made, child)
			end
		end
	end
	-- What it made goes, with what the blocks inside it made since.
	local function clear()
		for _, stop in inner do
			stop()
		end
		table.clear(inner)
		for _, child in made do
			child:Destroy()
		end
		table.clear(made)
	end
	local function show()
		clear()
		run()
	end
	local function stop()
		rivet_leave(sets, show)
		clear()
	end
	run()
	rivet_join(sets, show)
	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end
	rivet_until({ Disconnect = stop }, owner)
end
local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- news
	rivet_set(), -- Miner.bag
	rivet_set(), -- Miner.coins
	rivet_set(), -- Miner.mined
	rivet_set(), -- Miner.pick
	rivet_set(), -- the entries of every [Ore: int]
	rivet_set(), -- Rock.ore
	rivet_set(), -- Rock.hits
	rivet_set(), -- Rock.behind
	rivet_set(), -- Gate.label
	rivet_set(), -- Gate.cost
	rivet_set(), -- Gate.paid
	rivet_set(), -- Cart.rate
}
local rivet_tags = game:GetService("CollectionService")
local function rivet_tag(i: Instance, tag: string, ...: any): any
	for k = 1, select("#", ...), 2 do
		local name, value = select(k, ...)
		i:SetAttribute(name, value)
	end
	i:AddTag(tag)
	return i
end
local function rivet_as_tag(i: Instance?, tag: string, class: string): any
	if i ~= nil and i:HasTag(tag) and i:IsA(class) then
		return i
	end
	return nil
end
local function rivet_tagged(tag: string, class: string): { any }
	local out = {}
	for _, i in rivet_tags:GetTagged(tag) do
		if i:IsA(class) then
			table.insert(out, i)
		end
	end
	return out
end
local function rivet_tag_signal(tag: string, class: string, added: boolean)
	return {
		Connect = function(_, f)
			if not added then
				return rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
					if i:IsA(class) then
						f(i)
					end
				end)
			end
			local seen = setmetatable({}, { __mode = "k" })
			local function run(i)
				if i:IsA(class) and not seen[i] then
					seen[i] = true
					f(i)
				end
			end
			local gone = rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
				seen[i] = nil
			end)
			local came = rivet_tags:GetInstanceAddedSignal(tag):Connect(run)
			for _, i in rivet_tags:GetTagged(tag) do
				task.spawn(run, i)
			end
			return {
				Disconnect = function()
					came:Disconnect()
					gone:Disconnect()
				end,
			}
		end,
	}
end
local function rivet_watch_tag(tag: string, class: string, attribute: string?, set: any)
	local seen = setmetatable({}, { __mode = "k" })
	local function watch(i: Instance)
		if not i:IsA(class) then
			return
		end
		if attribute == nil then
			rivet_show(set)
		elseif not seen[i] then
			seen[i] = true
			i:GetAttributeChangedSignal(attribute):Connect(function()
				rivet_show(set)
			end)
		end
	end
	rivet_tags:GetInstanceAddedSignal(tag):Connect(watch)
	if attribute == nil then
		rivet_tags:GetInstanceRemovedSignal(tag):Connect(watch)
	else
		for _, i in rivet_tags:GetTagged(tag) do
			watch(i)
		end
	end
end
rivet_watch_tag("Rock", "BasePart", "ore", rivet_shows[8])
rivet_watch_tag("Rock", "BasePart", "hits", rivet_shows[9])
rivet_watch_tag("Rock", "BasePart", "behind", rivet_shows[10])
rivet_watch_tag("Gate", "BasePart", "label", rivet_shows[11])
rivet_watch_tag("Gate", "BasePart", "cost", rivet_shows[12])
rivet_watch_tag("Gate", "BasePart", "paid", rivet_shows[13])
rivet_watch_tag("Cart", "BasePart", "rate", rivet_shows[14])
local rivet_names_Ore = {"Stone", "Copper", "Iron", "Silver", "Gold", "Crystal"}
local function rivet_Rock_ore(i: Instance): any
	local v = i:GetAttribute("ore")
	local c = if type(v) == "string" then table.find(rivet_names_Ore, v) else nil
	if c ~= nil then
		return c - 1
	end
	return 0
end
local function rivet_Rock_hits(i: Instance): any
	local v = i:GetAttribute("hits")
	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end
	return 3
end
local function rivet_Rock_behind(i: Instance): any
	local v = i:GetAttribute("behind")
	if typeof(v) == "InstanceHandle" then
		v = v:Get()
		if v ~= nil and v.Parent ~= nil and v:IsA("BasePart") and v:HasTag("Gate") then
			return v
		end
	end
	return nil
end
local function rivet_Gate_label(i: Instance): any
	local v = i:GetAttribute("label")
	if type(v) == "string" then
		return v
	end
	return "Gate"
end
local function rivet_Gate_cost(i: Instance): any
	local v = i:GetAttribute("cost")
	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end
	return 300
end
local function rivet_Gate_paid(i: Instance): any
	local v = i:GetAttribute("paid")
	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end
	return 0
end
local function rivet_Cart_rate(i: Instance): any
	local v = i:GetAttribute("rate")
	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end
	return 100
end
local function rivet_as_kids(x: Instance?, kids: { any }, class: boolean?): Instance?
	if x == nil or class ~= false and not x:IsA(kids[1]) then
		return nil
	end
	for i = 2, #kids, 2 do
		local c = x:FindFirstChild(kids[i])
		local kind = kids[i + 1]
		if type(kind) == "string" then
			if c == nil or not c:IsA(kind) then
				return nil
			end
		elseif rivet_as_kids(c, kind) == nil then
			return nil
		end
	end
	return x
end
local function rivet_lacks(x: Instance, kind: any): string?
	if type(kind) == "string" then
		return if x:IsA(kind) then nil else `{x:GetFullName()} is not a {kind}`
	end
	if not x:IsA(kind[1]) then
		return `{x:GetFullName()} is not a {kind[1]}`
	end
	for i = 2, #kind, 2 do
		local c = x:FindFirstChild(kind[i])
		if c == nil then
			return `{x:GetFullName()} has no {kind[i]}`
		end
		local m = rivet_lacks(c, kind[i + 1])
		if m ~= nil then
			return m
		end
	end
	return nil
end
local function rivet_wait_kids(x: Instance?, name: string?, kind: any, at: string): Instance?
	if x == nil then
		return nil
	end
	local function look(): Instance?
		local c = if name == nil then x else x:FindFirstChild(name)
		if c == nil then
			return nil
		elseif type(kind) == "string" then
			return if c:IsA(kind) then c else nil
		end
		return rivet_as_kids(c, kind)
	end
	local found = look()
	if found ~= nil then
		return found
	end
	local me, done = coroutine.running(), false
	local function finish(v: Instance?)
		if not done then
			done = true
			if coroutine.status(me) == "suspended" then
				task.spawn(me, v)
			end
		end
	end
	local added = x.DescendantAdded:Connect(function()
		local c = look()
		if c ~= nil then
			finish(c)
		end
	end)
	local gone = x.Destroying:Connect(function()
		finish(nil)
	end)
	task.delay(5, function()
		if not done then
			local c = if name == nil then x else x:FindFirstChild(name)
			local why = if c == nil then `{x:GetFullName()} has no {name}` else rivet_lacks(c, kind)
			warn(`{at}: still waiting after 5 s: {why}`)
		end
	end)
	local v = coroutine.yield()
	added:Disconnect()
	gone:Disconnect()
	return v
end
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_buy_pick = rivet_remotes:WaitForChild("buy_pick")
local remote_strike = rivet_remotes:WaitForChild("strike")
local remote_pay = rivet_remotes:WaitForChild("pay")
local remote_sell = rivet_remotes:WaitForChild("sell")
local remote_opened = rivet_remotes:WaitForChild("opened")
-- How a data store keeps each kind of value: JSON, so a Vector3 is three
-- numbers and an enum's case is its name. A value that does not fit its
-- shape gives false.
local function rivet_decode(shape: any, raw: any): (boolean, any)
	if type(shape) == "string" then
		if shape == "int" then
			return type(raw) == "number" and raw // 1 == raw and raw * 0 == 0, raw
		elseif shape == "number" then
			return type(raw) == "number" and raw * 0 == 0, raw
		elseif shape == "string" then
			return type(raw) == "string" and utf8.len(raw) ~= nil, raw
		elseif shape == "bool" then
			return type(raw) == "boolean", raw
		end
		local count = if shape == "CFrame" then 12 else 3
		if type(raw) ~= "table" or #raw ~= count then
			return false, nil
		end
		for i = 1, count do
			local n = raw[i]
			if type(n) ~= "number" or n * 0 ~= 0 then
				return false, nil
			end
		end
		if shape == "Vector3" then
			return true, Vector3.new(raw[1], raw[2], raw[3])
		elseif shape == "Color3" then
			return true, Color3.new(raw[1], raw[2], raw[3])
		end
		return true, CFrame.new(table.unpack(raw))
	end
	if shape.cases then
		-- A case is kept by its name, and is its place from 0 in Luau.
		local at = if type(raw) == "string" then table.find(shape.cases, raw) else nil
		return at ~= nil, if at then at - 1 else nil
	elseif shape.maybe then
		if raw == nil then
			return true, nil
		end
		return rivet_decode(shape.maybe, raw)
	elseif type(raw) ~= "table" then
		return false, nil
	elseif shape.list then
		-- An item that does not fit is left out.
		local out = {}
		for _, item in ipairs(raw) do
			local fits, value = rivet_decode(shape.list, item)
			if fits and value ~= nil then
				table.insert(out, value)
			end
		end
		return true, out
	elseif shape.map then
		local out = {}
		for k, item in raw do
			local key_fits, key = rivet_decode(shape.key, if shape.key == "int" then tonumber(k) else k)
			local fits, value = rivet_decode(shape.map, item)
			if key_fits and fits and value ~= nil then
				out[key] = value
			end
		end
		return true, out
	end
	-- A struct: a field that does not fit takes its default, and a struct
	-- missing a field with none does not fit.
	local out = {}
	for _, field in shape.fields do
		local v = raw[field[1]]
		if v == nil and field[4] ~= nil then
			v = raw[field[4]]
		end
		local fits, value = rivet_decode(field[2], v)
		if fits then
			out[field[1]] = value
		elseif field[3] ~= nil then
			out[field[1]] = field[3]()
		else
			return false, nil
		end
	end
	return true, out
end
-- The JSON a data store keeps for a value. A number that is NaN or infinite,
-- or a string that is not UTF-8, gives false: the save leaves it out.
local function rivet_encode(shape: any, v: any): (boolean, any)
	if type(shape) == "string" then
		if shape == "int" or shape == "number" then
			return v * 0 == 0, v
		elseif shape == "string" then
			return utf8.len(v) ~= nil, v
		elseif shape == "bool" then
			return true, v
		end
		local out = if shape == "Vector3" then { v.X, v.Y, v.Z }
			elseif shape == "Color3" then { v.R, v.G, v.B }
			else { v:GetComponents() }
		for _, n in out do
			if n * 0 ~= 0 then
				return false, nil
			end
		end
		return true, out
	end
	if shape.cases then
		return true, shape.cases[v + 1]
	elseif shape.maybe then
		if v == nil then
			return true, nil
		end
		return rivet_encode(shape.maybe, v)
	elseif shape.list then
		local out = {}
		for _, item in v do
			local fits, value = rivet_encode(shape.list, item)
			if not fits then
				return false, nil
			end
			table.insert(out, value)
		end
		return true, out
	elseif shape.map then
		local out = {}
		for k, item in v do
			local fits, value = rivet_encode(shape.map, item)
			if not fits or (shape.key == "string" and utf8.len(k) == nil) then
				return false, nil
			end
			out[if type(shape.key) == "table" then shape.key.cases[k + 1] else tostring(k)] = value
		end
		return true, out
	end
	local out = {}
	for _, field in shape.fields do
		local fits, value = rivet_encode(field[2], v[field[1]])
		if not fits then
			return false, nil
		end
		out[field[1]] = value
	end
	return true, out
end
local function rivet_merge(shape: any, old: any, new: any): any
	if type(shape) ~= "table" or shape.cases then
		return new
	elseif shape.maybe then
		if new == nil then
			return nil
		end
		return rivet_merge(shape.maybe, old, new)
	elseif type(old) ~= "table" or type(new) ~= "table" then
		return new
	elseif shape.list then
		local n = #old
		for i, item in new do
			old[i] = rivet_merge(shape.list, old[i], item)
		end
		for i = #new + 1, n do
			old[i] = nil
		end
	elseif shape.map then
		for k in old do
			if new[k] == nil then
				old[k] = nil
			end
		end
		for k, item in new do
			old[k] = rivet_merge(shape.map, old[k], item)
		end
	else
		for _, field in shape.fields do
			old[field[1]] = rivet_merge(field[2], old[field[1]], new[field[1]])
		end
	end
	return old
end
local function rivet_mine(name: string, fresh: () -> any, fields: { any }, ...: RivetSet)
	local shows = { ... }
	local mine = { record = fresh() }
	local remote = game:GetService("ReplicatedStorage"):WaitForChild("RivetSaved"):WaitForChild(name)
	remote.OnClientEvent:Connect(function(raw)
		if type(raw) ~= "table" then
			return
		end
		local record = mine.record
		local gone = raw["-nil"]
		for _, field in fields do
			local v = raw[field[1]]
			if v == nil and type(gone) == "table" and type(field[2]) == "table" and field[2].maybe
				and table.find(gone, field[1]) then
				record[field[1]] = nil
			elseif v ~= nil then
				local fits, value = rivet_decode(field[2], v)
				if fits then
					record[field[1]] = rivet_merge(field[2], record[field[1]], value)
				end
			end
		end
		rivet_show(table.unpack(shows))
	end)
	return mine
end
local Miner = rivet_mine("Miner", function()
	return {coins = 0, pick = 1, bag = {}, mined = 0}
end, {
	{"coins", "int", nil},
	{"pick", "int", nil},
	{"bag", {key = {cases = {"Stone", "Copper", "Iron", "Silver", "Gold", "Crystal"}}, map = "int"}, nil},
	{"mined", "int", nil},
}, rivet_shows[3], rivet_shows[4], rivet_shows[5], rivet_shows[6], rivet_shows[7])
local function ores()
	return {0, 1, 2, 3, 4, 5}
end
local function ore_name(ore: number)
	if ore == 0 then
		return "Stone"
	elseif ore == 1 then
		return "Copper"
	elseif ore == 2 then
		return "Iron"
	elseif ore == 3 then
		return "Silver"
	elseif ore == 4 then
		return "Gold"
	else
		return "Crystal"
	end
end
local function toughness(ore: number)
	if ore == 0 then
		return 3
	elseif ore == 1 then
		return 5
	elseif ore == 2 then
		return 8
	elseif ore == 3 then
		return 12
	elseif ore == 4 then
		return 18
	else
		return 30
	end
end
local function power(pick: number)
	if pick == 1 then
		return 1
	elseif pick == 2 then
		return 2
	elseif pick == 3 then
		return 3
	elseif pick == 4 then
		return 5
	else
		return 8
	end
end
local function pick_price(pick: number)
	local _1 = math.round(40 * 3 ^ (pick - 1))
	if _1 * 0 ~= 0 then rivet_whole("math.round") end
	return _1
end
local function bag_size(pick: number)
	return 10 + pick * 10
end
@native local function bag_count(bag: {any})
	local n: number = 0
	for _, ore: number in ores() do
		n = n + (bag[ore] or 0)
	end
	return n
end
local function title(mined: number)
	return if mined >= 1000 then "Deepwright" else if mined >= 300 then "Delver" else if mined >= 100 then "Prospector" else if mined >= 25 then "Miner" else "Digger"
end
local PANEL: Color3 = Color3.fromRGB(28, 26, 32)
local LIGHT: Color3 = Color3.fromRGB(236, 230, 220)
local GOLD: Color3 = Color3.fromRGB(246, 196, 84)
local GREY: Color3 = Color3.fromRGB(96, 98, 108)
local OPEN: Color3 = Color3.fromRGB(120, 220, 140)
local function ore_color(ore: number)
	if ore == 0 then
		return Color3.fromRGB(140, 136, 130)
	elseif ore == 1 then
		return Color3.fromRGB(200, 110, 60)
	elseif ore == 2 then
		return Color3.fromRGB(170, 150, 140)
	elseif ore == 3 then
		return Color3.fromRGB(210, 220, 235)
	elseif ore == 4 then
		return Color3.fromRGB(250, 200, 60)
	else
		return Color3.fromRGB(150, 110, 255)
	end
end
local function short(n: number)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end
local function shut_by(rock_)
	local gate_ = rivet_Rock_behind(rock_)
	if gate_ == nil then
		return nil
	end
	return if rivet_Gate_paid(gate_) < rivet_Gate_cost(gate_) then gate_ else nil
end
local note: string = ""
local notes: number = 0
local function tell(text: string)
	note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note: number = notes
	task.delay(4, rivet_thread("`after` at miner.rivet:18", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end
remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local news: string = ""
local function opened(who: string, label: string)
	news = `{who} opened the {label}`
	rivet_show(rivet_shows[2])
	task.delay(6, rivet_thread("`after` at digging.rivet:86", function()
		news = ""
		rivet_show(rivet_shows[2])
	end, true))
end
remote_opened.OnClientEvent:Connect(rivet_thread("remote `opened`", opened, true))
local function rock_text(rock_)
	if rivet_Rock_hits(rock_) <= 0 then
		return "growing back"
	else
		local gate_ = shut_by(rock_)
		if gate_ ~= nil then
			return `{ore_name(rivet_Rock_ore(rock_))}, past the {rivet_Gate_label(gate_)}`
		else
			return `{ore_name(rivet_Rock_ore(rock_))}  {rivet_Rock_hits(rock_)}/{toughness(rivet_Rock_ore(rock_))}`
		end
	end
end
local function gate_text(gate_)
	return if rivet_Gate_paid(gate_) >= rivet_Gate_cost(gate_) then `{rivet_Gate_label(gate_)}: open` else `{rivet_Gate_label(gate_)}: {rivet_Gate_paid(gate_)} of {rivet_Gate_cost(gate_)} coins`
end
local function pick_text()
	local pick: number = Miner.record.pick
	return if pick >= 5 then "Best pick" else `Better pick: {pick_price(pick)}`
end
local function pick_ready()
	local pick: number = Miner.record.pick
	return pick < 5 and Miner.record.coins >= pick_price(pick)
end
do
	local function _2()
		local player = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(player, "PlayerGui", "PlayerGui", "screen.rivet:33")
		if gui == nil then
			return
		end
		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Quarry"
		screengui.ResetOnSpawn = false
		do
			do
				local _3 = Instance.new("TextLabel")
				local function _4()
					return `{short(Miner.record.coins)} coins    {title(Miner.record.mined)}    pick {Miner.record.pick}`
				end
				rivet_follow(_3, "Text", _4, rivet_shows[4], rivet_shows[5], rivet_shows[6])
				_3.Position = UDim2.new(0, 16, 0, 16)
				_3.Size = UDim2.new(0, 420, 0, 32)
				_3.BackgroundTransparency = 1
				_3.TextColor3 = GOLD
				_3.TextStrokeTransparency = 0.4
				_3.TextScaled = true
				_3.TextXAlignment = Enum.TextXAlignment.Left
				_3.Font = Enum.Font.BuilderSansBold
				_3.Parent = screengui
			end
			do
				local _5 = Instance.new("TextLabel")
				local function _6()
					return `Bag {bag_count(Miner.record.bag)} of {bag_size(Miner.record.pick)}, a strike takes {power(Miner.record.pick)}`
				end
				rivet_follow(_5, "Text", _6, rivet_shows[3], rivet_shows[6], rivet_shows[7])
				_5.Position = UDim2.new(0, 16, 0, 50)
				_5.Size = UDim2.new(0, 420, 0, 24)
				_5.BackgroundTransparency = 1
				_5.TextColor3 = LIGHT
				_5.TextStrokeTransparency = 0.6
				_5.TextScaled = true
				_5.TextXAlignment = Enum.TextXAlignment.Left
				_5.Parent = screengui
			end
			do
				local _7 = Instance.new("TextLabel")
				_7.Text = "Click a rock to mine it, a cart to sell, a gate to pay toward it"
				_7.Position = UDim2.new(0, 16, 0, 76)
				_7.Size = UDim2.new(0, 520, 0, 20)
				_7.BackgroundTransparency = 1
				_7.TextColor3 = LIGHT
				_7.TextStrokeTransparency = 0.6
				_7.TextScaled = true
				_7.TextXAlignment = Enum.TextXAlignment.Left
				_7.Parent = screengui
			end
			local pick_button = Instance.new("TextButton")
			local function _8()
				return pick_text()
			end
			rivet_follow(pick_button, "Text", _8, rivet_shows[6])
			pick_button.Position = UDim2.new(0.5, -110, 1, -76)
			pick_button.Size = UDim2.new(0, 220, 0, 56)
			local function _9()
				return if pick_ready() then GOLD else GREY
			end
			rivet_follow(pick_button, "BackgroundColor3", _9, rivet_shows[4], rivet_shows[6])
			pick_button.TextColor3 = PANEL
			pick_button.TextScaled = true
			pick_button.Font = Enum.Font.BuilderSansBold
			do
				do
					local _10 = Instance.new("UICorner")
					_10.CornerRadius = UDim.new(0, 8)
					_10.Parent = pick_button
				end
			end
			pick_button.Parent = screengui
			pick_button.Activated:Connect(rivet_thread("`on` at screen.rivet:77", function()
				remote_buy_pick:FireServer()
			end, true))
			local textlabel = Instance.new("TextLabel")
			local function _11()
				return note
			end
			rivet_follow(textlabel, "Text", _11, rivet_shows[1])
			local function _12()
				return note ~= ""
			end
			rivet_follow(textlabel, "Visible", _12, rivet_shows[1])
			textlabel.Position = UDim2.new(0.5, -260, 1, -124)
			textlabel.Size = UDim2.new(0, 520, 0, 36)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.2
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true
			do
				do
					local _13 = Instance.new("UICorner")
					_13.CornerRadius = UDim.new(0, 8)
					_13.Parent = textlabel
				end
			end
			textlabel.Parent = screengui
			do
				local _14 = Instance.new("TextLabel")
				local function _15()
					return news
				end
				rivet_follow(_14, "Text", _15, rivet_shows[2])
				local function _16()
					return news ~= ""
				end
				rivet_follow(_14, "Visible", _16, rivet_shows[2])
				_14.Position = UDim2.new(0.5, -260, 0, 16)
				_14.Size = UDim2.new(0, 520, 0, 40)
				_14.BackgroundTransparency = 1
				_14.TextColor3 = OPEN
				_14.TextStrokeTransparency = 0.3
				_14.TextScaled = true
				_14.Font = Enum.Font.BuilderSansBold
				_14.Parent = screengui
			end
		end
		screengui.Parent = gui
		rivet_tag_signal("Rock", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:107", function(rock_)
			local billboardgui = Instance.new("BillboardGui")
			billboardgui.Size = UDim2.new(0, 150, 0, 30)
			billboardgui.StudsOffset = Vector3.new(0, 4, 0)
			billboardgui.MaxDistance = 70
			do
				do
					local _17 = Instance.new("TextLabel")
					local function _18()
						return rock_text(rock_)
					end
					rivet_follow(_17, "Text", _18, rivet_shows[8], rivet_shows[9], rivet_shows[10], rivet_shows[11], rivet_shows[12], rivet_shows[13])
					local function _19()
						return if rivet_Rock_hits(rock_) > 0 then ore_color(rivet_Rock_ore(rock_)) else GREY
					end
					rivet_follow(_17, "TextColor3", _19, rivet_shows[8], rivet_shows[9])
					_17.Size = UDim2.new(1, 0, 1, 0)
					_17.BackgroundTransparency = 1
					_17.TextStrokeTransparency = 0.3
					_17.TextScaled = true
					_17.Font = Enum.Font.BuilderSansBold
					_17.Parent = billboardgui
				end
			end
			billboardgui.Parent = rock_
		end, true))
		rivet_tag_signal("Gate", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:112", function(gate_)
			local billboardgui_ = Instance.new("BillboardGui")
			billboardgui_.Size = UDim2.new(0, 260, 0, 36)
			billboardgui_.StudsOffset = Vector3.new(0, 8, 0)
			billboardgui_.MaxDistance = 120
			do
				do
					local _20 = Instance.new("TextLabel")
					local function _21()
						return gate_text(gate_)
					end
					rivet_follow(_20, "Text", _21, rivet_shows[11], rivet_shows[12], rivet_shows[13])
					local function _22()
						return if rivet_Gate_paid(gate_) >= rivet_Gate_cost(gate_) then OPEN else GOLD
					end
					rivet_follow(_20, "TextColor3", _22, rivet_shows[12], rivet_shows[13])
					_20.Size = UDim2.new(1, 0, 1, 0)
					_20.BackgroundTransparency = 1
					_20.TextStrokeTransparency = 0.3
					_20.TextScaled = true
					_20.Font = Enum.Font.BuilderSansBold
					_20.Parent = billboardgui_
				end
			end
			billboardgui_.Parent = gate_
		end, true))
		rivet_tag_signal("Cart", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:117", function(cart_)
			local billboardgui__ = Instance.new("BillboardGui")
			billboardgui__.Size = UDim2.new(0, 220, 0, 32)
			billboardgui__.StudsOffset = Vector3.new(0, 4, 0)
			billboardgui__.MaxDistance = 120
			do
				do
					local _23 = Instance.new("TextLabel")
					local function _24()
						return `Sell ore: {rivet_Cart_rate(cart_)}%`
					end
					rivet_follow(_23, "Text", _24, rivet_shows[14])
					_23.TextColor3 = GOLD
					_23.Size = UDim2.new(1, 0, 1, 0)
					_23.BackgroundTransparency = 1
					_23.TextStrokeTransparency = 0.3
					_23.TextScaled = true
					_23.Font = Enum.Font.BuilderSansBold
					_23.Parent = billboardgui__
				end
			end
			billboardgui__.Parent = cart_
		end, true))
		local mouse = player:GetMouse()
		if mouse == nil then
			return
		end
		UserInputService.InputBegan:Connect(rivet_thread("`on` at screen.rivet:124", function(input, typing: boolean)
			if typing or input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			local target = mouse.Target
			if target == nil then
				return
			end
			local rock_ = rivet_as_tag(target, "Rock", "BasePart")
			if rock_ ~= nil then
				remote_strike:FireServer(rock_)
			else
				local gate_ = rivet_as_tag(target, "Gate", "BasePart")
				if gate_ ~= nil then
					remote_pay:FireServer(gate_)
				else
					local cart_ = rivet_as_tag(target, "Cart", "BasePart")
					if cart_ ~= nil then
						remote_sell:FireServer(cart_)
					end
				end
			end
		end, true))
	end
	_2()
end
return nil
