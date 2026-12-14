--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread
do
	local map, files, shift = "1 0 556 18 557 19 558 18 559 22 560 23 561 24 562 23 563 25 564 23 565 26 566 23 567 27 568 23 569 28 570 23 571 29 572 23 573 22 574 46 575 47 576 48 577 47 578 49 579 47 580 50 581 47 582 51 583 47 584 52 585 47 586 53 587 47 588 46 589 58 590 59 591 60 592 59 593 61 594 59 595 62 596 59 597 63 598 59 599 64 600 59 601 58 602 69 603 70 606 69 607 74 608 75 609 74 610 122 611 123 612 124 613 125 615 127 616 125 617 135 618 136 619 135 620 196 621 197 622 198 623 199 624 205 625 208 626 209 627 210 628 209 629 211 630 209 631 212 632 209 633 213 634 209 635 214 636 209 637 215 638 209 639 208 640 220 641 221 642 220 643 352 644 353 645 355 646 356 648 357 649 358 650 359 651 360 652 361 657 355 658 470 659 472 660 473 662 474 663 475 667 472 668 484 669 485 670 484 671 488 672 489 673 488 674 492 675 493 676 494 677 493 678 497 679 498 680 499 681 498 682 502 684 503 685 504 692 505 696 506 698 507 702 508 703 509 704 510 705 511 706 512 707 513 708 514 709 515 710 506 712 517 714 518 718 519 719 520 720 521 721 522 722 523 723 524 724 525 725 517 727 527 729 528 730 529 731 530 732 531 733 532 734 533 735 534 736 535 737 527 739 537 740 538 744 539 745 540 746 541 750 542 751 543 752 544 753 545 754 546 760 537 761 548 762 549 764 551 765 552 769 553 773 554 774 555 775 556 776 557 777 558 778 559 779 560 780 561 786 551 787 563 789 564 793 565 797 566 798 567 799 568 800 569 801 570 802 571 803 572 804 563 807 505 808 578 809 579 814 580 832 579 834 583 835 584 840 585 858 584 860 588 861 589 866 590 881 589 883 594 887 595 888 596 889 597 891 599 895 600 897 601 899 602 901 603 903 604 905 605 907 603 908 601 913 0", {"rules.rivet", 0, "look.rivet", 193, "quarry.rivet", 228, "miner.rivet", 341, "digging.rivet", 388, "screen.rivet", 477, "main.rivet", 608}, debug.info(1, "l") - 7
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
	function rivet_thread(started: string, f: (...any) -> ...any): (...any) -> ()
		return function(...)
			local ok, message = xpcall(f, trace, ...)
			if not ok then
				error(`{message}\n  in the {started}`, 0)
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
	rivet_set(), -- news
	rivet_set(), -- Miner.bag
	rivet_set(), -- Miner.coins
	rivet_set(), -- Miner.mined
	rivet_set(), -- Miner.pick
	rivet_set(), -- the entries of every [Ore: int]
	rivet_set(), -- Rock.ore
	rivet_set(), -- Rock.hits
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
rivet_watch_tag("Gate", "BasePart", "label", rivet_shows[10])
rivet_watch_tag("Gate", "BasePart", "cost", rivet_shows[11])
rivet_watch_tag("Gate", "BasePart", "paid", rivet_shows[12])
rivet_watch_tag("Cart", "BasePart", "rate", rivet_shows[13])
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
local function ore_name(ore)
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
local function toughness(ore)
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
local function power(pick)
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
local function pick_price(pick)
	local _1 = math.round(40 * 3 ^ (pick - 1))
	if _1 * 0 ~= 0 then rivet_whole("math.round") end
	return _1
end
local function bag_size(pick)
	return 10 + pick * 10
end
local function bag_count(bag)
	local n = 0
	for _, ore in ores() do
		n = n + (bag[ore] or 0)
	end
	return n
end
local function title(mined)
	return if mined >= 1000 then "Deepwright" else if mined >= 300 then "Delver" else if mined >= 100 then "Prospector" else if mined >= 25 then "Miner" else "Digger"
end
local PANEL = Color3.fromRGB(28, 26, 32)
local LIGHT = Color3.fromRGB(236, 230, 220)
local GOLD = Color3.fromRGB(246, 196, 84)
local GREY = Color3.fromRGB(96, 98, 108)
local OPEN = Color3.fromRGB(120, 220, 140)
local function ore_color(ore)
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
local function short(n)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end
local note = ""
local notes = 0
local function tell(text)
	note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note = notes
	task.delay(4, rivet_thread("`after` at miner.rivet:18", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end))
end
remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell))
local news = ""
local function opened(who, label)
	news = `{who} opened the {label}`
	rivet_show(rivet_shows[2])
	task.delay(6, rivet_thread("`after` at digging.rivet:86", function()
		news = ""
		rivet_show(rivet_shows[2])
	end))
end
remote_opened.OnClientEvent:Connect(rivet_thread("remote `opened`", opened))
local function rock_text(rock_)
	return if rivet_Rock_hits(rock_) > 0 then `{ore_name(rivet_Rock_ore(rock_))}  {rivet_Rock_hits(rock_)}/{toughness(rivet_Rock_ore(rock_))}` else "growing back"
end
local function gate_text(gate_)
	return if rivet_Gate_paid(gate_) >= rivet_Gate_cost(gate_) then `{rivet_Gate_label(gate_)}: open` else `{rivet_Gate_label(gate_)}: {rivet_Gate_paid(gate_)} of {rivet_Gate_cost(gate_)} coins`
end
local function pick_text()
	local pick = Miner.record.pick
	return if pick >= 5 then "Best pick" else `Better pick: {pick_price(pick)}`
end
local function pick_ready()
	local pick = Miner.record.pick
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
			pick_button.Activated:Connect(rivet_thread("`on` at screen.rivet:71", function()
				remote_buy_pick:FireServer()
			end))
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
		rivet_tag_signal("Rock", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:101", function(rock_)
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
					rivet_follow(_17, "Text", _18, rivet_shows[8], rivet_shows[9])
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
		end))
		rivet_tag_signal("Gate", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:106", function(gate_)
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
					rivet_follow(_20, "Text", _21, rivet_shows[10], rivet_shows[11], rivet_shows[12])
					local function _22()
						return if rivet_Gate_paid(gate_) >= rivet_Gate_cost(gate_) then OPEN else GOLD
					end
					rivet_follow(_20, "TextColor3", _22, rivet_shows[11], rivet_shows[12])
					_20.Size = UDim2.new(1, 0, 1, 0)
					_20.BackgroundTransparency = 1
					_20.TextStrokeTransparency = 0.3
					_20.TextScaled = true
					_20.Font = Enum.Font.BuilderSansBold
					_20.Parent = billboardgui_
				end
			end
			billboardgui_.Parent = gate_
		end))
		rivet_tag_signal("Cart", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:111", function(cart_)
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
					rivet_follow(_23, "Text", _24, rivet_shows[13])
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
		end))
		local mouse = player:GetMouse()
		if mouse == nil then
			return
		end
		UserInputService.InputBegan:Connect(rivet_thread("`on` at screen.rivet:118", function(input, typing)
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
		end))
	end
	_2()
end
return nil
