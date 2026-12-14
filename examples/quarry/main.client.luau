--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 658 18 659 19 660 18 661 22 662 23 663 24 664 23 665 25 666 23 667 26 668 23 669 27 670 23 671 28 672 23 673 29 674 23 675 22 676 46 677 47 678 48 679 47 680 49 681 47 682 50 683 47 684 51 685 47 686 52 687 47 688 53 689 47 690 46 691 58 692 59 693 60 694 59 695 61 696 59 697 62 698 59 699 63 700 59 701 64 702 59 703 58 704 69 705 70 708 69 709 74 710 75 711 74 712 122 713 123 714 124 715 125 717 127 718 125 719 135 720 136 721 135 722 196 723 197 724 198 725 199 726 205 727 208 728 209 729 210 730 209 731 211 732 209 733 212 734 209 735 213 736 209 737 214 738 209 739 215 740 209 741 208 742 220 743 221 744 220 745 276 746 277 750 278 751 277 752 349 753 350 754 352 755 353 757 354 758 355 759 356 760 357 761 358 766 352 767 467 768 469 769 470 771 471 772 472 776 469 777 481 778 482 779 483 780 482 781 484 783 485 784 484 785 487 786 484 787 482 788 481 789 491 790 492 791 491 792 495 793 496 794 497 795 496 796 500 797 501 798 502 799 501 800 505 802 506 803 507 810 508 814 509 816 510 820 511 821 512 822 513 823 514 824 515 825 516 826 517 827 518 828 509 830 520 832 521 836 522 837 523 838 524 839 525 840 526 841 527 842 528 843 520 845 530 847 531 848 532 849 533 850 534 851 535 852 536 853 537 854 538 855 530 857 540 858 541 862 542 863 543 864 544 868 545 869 546 870 547 871 548 872 549 878 540 879 551 880 552 882 554 883 555 887 556 891 557 892 558 893 559 894 560 895 561 896 562 897 563 898 564 904 554 905 566 907 567 911 568 915 569 916 570 917 571 918 572 919 573 920 574 921 575 922 566 925 508 926 581 927 582 932 583 950 582 952 586 953 587 958 588 976 587 978 591 979 592 984 593 999 592 1001 597 1005 598 1006 599 1007 600 1009 602 1013 603 1015 604 1017 605 1019 606 1021 607 1023 608 1025 606 1026 604 1031 0", {"rules.rivet", 0, "look.rivet", 193, "quarry.rivet", 228, "miner.rivet", 338, "digging.rivet", 385, "screen.rivet", 474, "main.rivet", 611}, debug.info(1, "l") - 9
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
local function rivet_Rock_ore(i: Instance): any
	local v = i:GetAttribute("ore")
	if v == "Stone" or v == "Copper" or v == "Iron" or v == "Silver" or v == "Gold" or v == "Crystal" then
		return v
	end
	return "Stone"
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
		return type(raw) == "string" and shape.cases[raw] == true, raw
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
			local key = if shape.key == "int" then tonumber(k) else k
			local key_fits = rivet_decode(shape.key, key)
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
		return true, v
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
			out[tostring(k)] = value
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
	{"bag", {key = {cases = {Stone = true, Copper = true, Iron = true, Silver = true, Gold = true, Crystal = true}}, map = "int"}, nil},
	{"mined", "int", nil},
}, rivet_shows[3], rivet_shows[4], rivet_shows[5], rivet_shows[6], rivet_shows[7])
local function ores()
	return {"Stone", "Copper", "Iron", "Silver", "Gold", "Crystal"}
end
local function ore_name(ore: string)
	if ore == "Stone" then
		return "Stone"
	elseif ore == "Copper" then
		return "Copper"
	elseif ore == "Iron" then
		return "Iron"
	elseif ore == "Silver" then
		return "Silver"
	elseif ore == "Gold" then
		return "Gold"
	else
		return "Crystal"
	end
end
local function toughness(ore: string)
	if ore == "Stone" then
		return 3
	elseif ore == "Copper" then
		return 5
	elseif ore == "Iron" then
		return 8
	elseif ore == "Silver" then
		return 12
	elseif ore == "Gold" then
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
	for _, ore: string in ores() do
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
local function ore_color(ore: string)
	if ore == "Stone" then
		return Color3.fromRGB(140, 136, 130)
	elseif ore == "Copper" then
		return Color3.fromRGB(200, 110, 60)
	elseif ore == "Iron" then
		return Color3.fromRGB(170, 150, 140)
	elseif ore == "Silver" then
		return Color3.fromRGB(210, 220, 235)
	elseif ore == "Gold" then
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
		local gui = player:WaitForChild("PlayerGui", 10)
		if gui ~= nil and not gui:IsA("PlayerGui") then
			gui = nil
		end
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
