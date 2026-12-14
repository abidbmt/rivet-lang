--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 590 16 591 17 592 16 593 20 594 21 596 22 597 21 598 23 599 21 600 24 601 21 602 26 603 21 604 30 605 31 606 32 607 31 608 33 609 31 610 34 611 31 612 30 613 48 614 49 615 50 616 49 617 51 618 49 619 52 620 49 621 48 622 56 623 57 624 56 625 60 626 61 627 62 628 63 630 65 631 63 632 69 633 70 634 71 635 72 637 74 638 72 639 97 640 98 641 97 642 152 643 153 644 155 645 156 647 157 648 158 649 159 650 160 651 161 656 155 657 174 658 175 659 176 660 177 661 184 662 186 663 187 664 188 665 187 666 189 667 187 668 190 669 187 670 186 671 376 672 378 673 379 676 378 677 532 678 533 679 534 680 535 681 536 683 538 684 539 685 540 686 541 689 544 690 545 691 544 692 549 693 550 694 549 695 554 696 555 709 556 710 557 711 558 712 559 713 560 715 562 728 563 729 564 730 565 731 566 734 569 735 566 736 572 737 573 738 574 742 575 746 576 747 577 748 578 749 579 750 580 751 581 752 582 753 583 754 584 760 586 761 587 762 588 763 589 765 591 767 592 769 594 773 597 774 594 775 600 777 601 778 602 785 603 789 604 791 605 795 606 796 607 797 608 798 609 799 610 800 611 801 612 802 613 803 604 805 615 807 616 811 617 812 618 813 619 814 620 815 621 816 622 817 623 818 615 820 625 822 626 823 627 824 628 825 629 826 630 827 631 828 632 829 633 830 625 832 635 833 636 834 637 835 638 836 639 840 640 841 641 842 642 843 643 844 644 845 645 850 646 852 647 856 648 857 649 858 650 859 651 860 652 861 646 863 654 872 655 878 654 879 657 880 658 882 660 891 661 897 660 898 663 899 664 902 638 903 667 904 668 908 669 912 670 913 671 914 672 915 673 916 674 917 675 918 676 919 677 925 667 927 603 928 682 929 683 934 684 952 683 954 687 955 688 960 689 972 688 974 693 978 694 979 695 980 696 982 698 986 699 988 700 990 701 992 702 994 700 999 0", {"rules.rivet", 0, "grower.rivet", 140, "look.rivet", 171, "orchard.rivet", 192, "picking.rivet", 249, "trading.rivet", 359, "screen.rivet", 524, "main.rivet", 705}, debug.info(1, "l") - 9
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
		return tostring(v)
	end
	local function call_text(call: { any }): string
		local values = {}
		for k = 1, call[5].n do
			table.insert(values, said(call[5][k], string.sub(call[4], k, k)))
		end
		return `{call[2].Name} ({call[2].UserId}): {call[3]}({table.concat(values, ", ")})`
	end
	local slow, begin, finish = {}, debug.profilebegin, debug.profileend
	function rivet_thread(started: string, f: (...any) -> ...any, timed: boolean?): (...any) -> ()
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
local function rivet_nonzero(n: number, op: string, ...): number
	if n == 0 then
		error(`an int {op} by 0`, 2)
	end
	return n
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
	for i = 1, select("#", ...) do
		local set = select(i, ...)
		local list, live = set.list, set.live
		for j = 1, #list do
			local show = list[j]
			if live[show] then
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
	rivet_set(), -- offered
	rivet_set(), -- Grower.basket
	rivet_set(), -- Grower.coins
	rivet_set(), -- Grower.pies
	rivet_set(), -- the entries of every [Fruit: int]
	rivet_set(), -- Tree.fruit
	rivet_set(), -- Tree.ripe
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
rivet_watch_tag("Tree", "BasePart", "fruit", rivet_shows[7])
rivet_watch_tag("Tree", "BasePart", "ripe", rivet_shows[8])
local function rivet_Tree_fruit(i: Instance): any
	local v = i:GetAttribute("fruit")
	if v == "Apple" or v == "Pear" or v == "Plum" then
		return v
	end
	return "Apple"
end
local function rivet_Tree_ripe(i: Instance): any
	local v = i:GetAttribute("ripe")
	if type(v) == "boolean" then
		return v
	end
	return true
end
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_pick = rivet_remotes:WaitForChild("pick")
local remote_sell = rivet_remotes:WaitForChild("sell")
local remote_show_offer = rivet_remotes:WaitForChild("show_offer")
local remote_offer = rivet_remotes:WaitForChild("offer")
local remote_accept = rivet_remotes:WaitForChild("accept")
local remote_decline = rivet_remotes:WaitForChild("decline")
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
local Grower = rivet_mine("Grower", function()
	return {coins = 0, basket = {}, picked = 0, pies = 0, trades = 0}
end, {
	{"coins", "int", nil},
	{"basket", {key = {cases = {Apple = true, Pear = true, Plum = true}}, map = "int"}, nil},
	{"picked", "int", nil},
	{"pies", "int", nil},
	{"trades", "int", nil},
}, rivet_shows[3], rivet_shows[4], rivet_shows[5], rivet_shows[6])
local function fruits()
	return {"Apple", "Pear", "Plum"}
end
@native local function fruit_name(fruit: string, count: number)
	local one: string
	if fruit == "Apple" then
		one = "Apple"
	elseif fruit == "Pear" then
		one = "Pear"
	else
		one = "Plum"
	end
	return if count == 1 then `1 {one}` else `{count} {one}s`
end
@native local function price(fruit: string)
	if fruit == "Apple" then
		return 2
	elseif fruit == "Pear" then
		return 3
	else
		return 5
	end
end
@native local function needs(fruit: string)
	if fruit == "Apple" then
		return 3
	elseif fruit == "Pear" then
		return 2
	else
		return 1
	end
end
@native local function held(basket: {any}, fruit: string)
	return basket[fruit] or 0
end
@native local function basket_count(basket: {any})
	local n: number = 0
	for _, fruit: string in fruits() do
		n = n + held(basket, fruit)
	end
	return n
end
@native local function pies_in(basket: {any})
	local pies: number = 24
	for _, fruit: string in fruits() do
		pies = math.min(pies, held(basket, fruit) // rivet_nonzero(needs(fruit), "//"))
	end
	return pies
end
local function title(pies: number)
	return if pies >= 50 then "Orchard keeper" else if pies >= 20 then "Master baker" else if pies >= 5 then "Baker" else if pies >= 1 then "Picker" else "Newcomer"
end
local note: string = ""
local notes: number = 0
local function tell(text: string)
	note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note: number = notes
	task.delay(4, rivet_thread("`after` at grower.rivet:19", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end
remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local PANEL: Color3 = Color3.fromRGB(34, 30, 26)
local LIGHT: Color3 = Color3.fromRGB(240, 232, 214)
local GOLD: Color3 = Color3.fromRGB(246, 196, 84)
local GREY: Color3 = Color3.fromRGB(110, 106, 100)
local OFFER: Color3 = Color3.fromRGB(120, 200, 140)
local function fruit_color(fruit: string)
	if fruit == "Apple" then
		return Color3.fromRGB(220, 50, 50)
	elseif fruit == "Pear" then
		return Color3.fromRGB(200, 210, 80)
	else
		return Color3.fromRGB(120, 60, 160)
	end
end
local offered: string = ""
local function show_offer(text: string)
	offered = text
	rivet_show(rivet_shows[2])
end
remote_show_offer.OnClientEvent:Connect(rivet_thread("remote `show_offer`", show_offer, true))
@native local function basket_text()
	local basket: {any} = Grower.record.basket
	local count: number = basket_count(basket)
	if count == 0 then
		return `Basket empty, room for {24}`
	end
	local parts: string = ""
	for _, fruit: string in fruits() do
		if held(basket, fruit) > 0 then
			parts = if parts == "" then fruit_name(fruit, held(basket, fruit)) else `{parts}, {fruit_name(fruit, held(basket, fruit))}`
		end
	end
	local pies: number = pies_in(basket)
	return if pies > 0 then `Basket {count}/{24}: {parts}, enough for {pies} pies` else `Basket {count}/{24}: {parts}`
end
local function asking(fruit: string)
	return held(Grower.record.basket, fruit) * (price(fruit) + 1)
end
@native local function nearest(me)
	local mine
	local it_ = me.Character
	if it_ ~= nil then
		mine = it_:FindFirstChild("HumanoidRootPart")
	else
		mine = nil
	end
	if mine ~= nil and not mine:IsA("BasePart") then
		mine = nil
	end
	if mine == nil then
		return nil
	end
	local best = nil
	local best_distance: number = 60
	for _, other in Players:GetPlayers() do
		if other == me then
			continue
		end
		local root
		local it__ = other.Character
		if it__ ~= nil then
			root = it__:FindFirstChild("HumanoidRootPart")
		else
			root = nil
		end
		if root ~= nil and not root:IsA("BasePart") then
			root = nil
		end
		if root == nil then
			continue
		end
		local distance: number = vector.magnitude(root.Position - mine.Position)
		if distance < best_distance then
			best = other
			best_distance = distance
		end
	end
	return best
end
local function offer_button(me, fruit: string, slot: number)
	local button = Instance.new("TextButton")
	local function _1()
		return `Offer {fruit_name(fruit, held(Grower.record.basket, fruit))} for {asking(fruit)}`
	end
	rivet_follow(button, "Text", _1, rivet_shows[3], rivet_shows[6])
	local function _2()
		return held(Grower.record.basket, fruit) > 0
	end
	rivet_follow(button, "Visible", _2, rivet_shows[3], rivet_shows[6])
	button.Position = UDim2.new(0, 16, 1, -60 - slot * 44)
	button.Size = UDim2.new(0, 260, 0, 38)
	button.BackgroundColor3 = fruit_color(fruit)
	button.TextColor3 = LIGHT
	button.TextStrokeTransparency = 0.4
	button.TextScaled = true
	button.Font = Enum.Font.BuilderSansBold
	do
		do
			local _3 = Instance.new("UICorner")
			_3.CornerRadius = UDim.new(0, 8)
			_3.Parent = button
		end
	end
	button.Activated:Connect(rivet_thread("`on` at screen.rivet:62", function()
		local count: number = held(Grower.record.basket, fruit)
		if count == 0 then
			return
		end
		local buyer = nearest(me)
		if buyer ~= nil then
			remote_offer:FireServer(buyer, fruit, count, asking(fruit))
		else
			note = "Walk up to another player to offer them fruit"
			rivet_show(rivet_shows[1])
		end
	end, true))
	return button
end
do
	local function _4()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = me:WaitForChild("PlayerGui", 10)
		if gui ~= nil and not gui:IsA("PlayerGui") then
			gui = nil
		end
		if gui == nil then
			return
		end
		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Orchard"
		screengui.ResetOnSpawn = false
		do
			do
				local _5 = Instance.new("TextLabel")
				local function _6()
					return `{Grower.record.coins} coins    {title(Grower.record.pies)}    {Grower.record.pies} pies baked`
				end
				rivet_follow(_5, "Text", _6, rivet_shows[4], rivet_shows[5])
				_5.Position = UDim2.new(0, 16, 0, 16)
				_5.Size = UDim2.new(0, 460, 0, 32)
				_5.BackgroundTransparency = 1
				_5.TextColor3 = GOLD
				_5.TextStrokeTransparency = 0.4
				_5.TextScaled = true
				_5.TextXAlignment = Enum.TextXAlignment.Left
				_5.Font = Enum.Font.BuilderSansBold
				_5.Parent = screengui
			end
			do
				local _7 = Instance.new("TextLabel")
				local function _8()
					return basket_text()
				end
				rivet_follow(_7, "Text", _8, rivet_shows[3], rivet_shows[6])
				_7.Position = UDim2.new(0, 16, 0, 50)
				_7.Size = UDim2.new(0, 520, 0, 24)
				_7.BackgroundTransparency = 1
				_7.TextColor3 = LIGHT
				_7.TextStrokeTransparency = 0.6
				_7.TextScaled = true
				_7.TextXAlignment = Enum.TextXAlignment.Left
				_7.Parent = screengui
			end
			do
				local _9 = Instance.new("TextLabel")
				_9.Text = `Click a ripe tree to pick it and the stall to sell. A pie is 3 apples, 2 pears and a plum: {40} coins`
				_9.Position = UDim2.new(0, 16, 0, 76)
				_9.Size = UDim2.new(0, 620, 0, 20)
				_9.BackgroundTransparency = 1
				_9.TextColor3 = LIGHT
				_9.TextStrokeTransparency = 0.6
				_9.TextScaled = true
				_9.TextXAlignment = Enum.TextXAlignment.Left
				_9.Parent = screengui
			end
			offer_button(me, "Plum", 0).Parent = screengui
			offer_button(me, "Pear", 1).Parent = screengui
			offer_button(me, "Apple", 2).Parent = screengui
			local frame = Instance.new("Frame")
			local function _10()
				return offered ~= ""
			end
			rivet_follow(frame, "Visible", _10, rivet_shows[2])
			frame.Position = UDim2.new(0.5, -220, 1, -150)
			frame.Size = UDim2.new(0, 440, 0, 96)
			frame.BackgroundColor3 = PANEL
			frame.BackgroundTransparency = 0.15
			do
				do
					local _11 = Instance.new("UICorner")
					_11.CornerRadius = UDim.new(0, 10)
					_11.Parent = frame
				end
				do
					local _12 = Instance.new("TextLabel")
					local function _13()
						return offered
					end
					rivet_follow(_12, "Text", _13, rivet_shows[2])
					_12.Position = UDim2.new(0, 12, 0, 8)
					_12.Size = UDim2.new(1, -24, 0, 36)
					_12.BackgroundTransparency = 1
					_12.TextColor3 = LIGHT
					_12.TextScaled = true
					_12.Parent = frame
				end
				local yes = Instance.new("TextButton")
				yes.Text = "Accept"
				yes.Position = UDim2.new(0, 12, 1, -46)
				yes.Size = UDim2.new(0.5, -18, 0, 38)
				yes.BackgroundColor3 = OFFER
				yes.TextColor3 = PANEL
				yes.TextScaled = true
				yes.Font = Enum.Font.BuilderSansBold
				do
					do
						local _14 = Instance.new("UICorner")
						_14.CornerRadius = UDim.new(0, 8)
						_14.Parent = yes
					end
				end
				yes.Parent = frame
				yes.Activated:Connect(rivet_thread("`on` at screen.rivet:133", function()
					remote_accept:FireServer()
				end, true))
				local no = Instance.new("TextButton")
				no.Text = "Decline"
				no.Position = UDim2.new(0.5, 6, 1, -46)
				no.Size = UDim2.new(0.5, -18, 0, 38)
				no.BackgroundColor3 = GREY
				no.TextColor3 = LIGHT
				no.TextScaled = true
				no.Font = Enum.Font.BuilderSansBold
				do
					do
						local _15 = Instance.new("UICorner")
						_15.CornerRadius = UDim.new(0, 8)
						_15.Parent = no
					end
				end
				no.Parent = frame
				no.Activated:Connect(rivet_thread("`on` at screen.rivet:139", function()
					remote_decline:FireServer()
				end, true))
			end
			frame.Parent = screengui
			local textlabel = Instance.new("TextLabel")
			local function _16()
				return note
			end
			rivet_follow(textlabel, "Text", _16, rivet_shows[1])
			local function _17()
				return note ~= ""
			end
			rivet_follow(textlabel, "Visible", _17, rivet_shows[1])
			textlabel.Position = UDim2.new(0.5, -260, 1, -200)
			textlabel.Size = UDim2.new(0, 520, 0, 36)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.2
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true
			do
				do
					local _18 = Instance.new("UICorner")
					_18.CornerRadius = UDim.new(0, 8)
					_18.Parent = textlabel
				end
			end
			textlabel.Parent = screengui
		end
		screengui.Parent = gui
		rivet_tag_signal("Tree", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:158", function(tree_)
			local billboardgui = Instance.new("BillboardGui")
			billboardgui.Size = UDim2.new(0, 140, 0, 28)
			billboardgui.StudsOffset = Vector3.new(0, 6, 0)
			billboardgui.MaxDistance = 80
			do
				do
					local _19 = Instance.new("TextLabel")
					local function _20()
						return if rivet_Tree_ripe(tree_) then `{fruit_name(rivet_Tree_fruit(tree_), 1)}s, ripe` else "growing"
					end
					rivet_follow(_19, "Text", _20, rivet_shows[7], rivet_shows[8])
					local function _21()
						return if rivet_Tree_ripe(tree_) then fruit_color(rivet_Tree_fruit(tree_)) else GREY
					end
					rivet_follow(_19, "TextColor3", _21, rivet_shows[7], rivet_shows[8])
					_19.Size = UDim2.new(1, 0, 1, 0)
					_19.BackgroundTransparency = 1
					_19.TextStrokeTransparency = 0.3
					_19.TextScaled = true
					_19.Font = Enum.Font.BuilderSansBold
					_19.Parent = billboardgui
				end
			end
			billboardgui.Parent = tree_
		end, true))
		rivet_tag_signal("Stall", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:163", function(stall)
			local billboardgui_ = Instance.new("BillboardGui")
			billboardgui_.Size = UDim2.new(0, 300, 0, 32)
			billboardgui_.StudsOffset = Vector3.new(0, 9, 0)
			billboardgui_.MaxDistance = 140
			do
				do
					local _22 = Instance.new("TextLabel")
					_22.Text = `Pies {40}   Apples {price("Apple")}   Pears {price("Pear")}   Plums {price("Plum")}`
					_22.TextColor3 = GOLD
					_22.Size = UDim2.new(1, 0, 1, 0)
					_22.BackgroundTransparency = 1
					_22.TextStrokeTransparency = 0.3
					_22.TextScaled = true
					_22.Font = Enum.Font.BuilderSansBold
					_22.Parent = billboardgui_
				end
			end
			billboardgui_.Parent = stall
		end, true))
		local mouse = me:GetMouse()
		if mouse == nil then
			return
		end
		UserInputService.InputBegan:Connect(rivet_thread("`on` at screen.rivet:170", function(input, typing: boolean)
			if typing or input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			local target = mouse.Target
			if target == nil then
				return
			end
			local tree_ = rivet_as_tag(target, "Tree", "BasePart")
			if tree_ ~= nil then
				remote_pick:FireServer(tree_)
			else
				local stall = rivet_as_tag(target, "Stall", "BasePart")
				if stall ~= nil then
					remote_sell:FireServer(stall)
				end
			end
		end, true))
	end
	_4()
end
return nil
