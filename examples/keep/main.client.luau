--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread
do
	local map, files, shift = "1 0 531 1 532 2 533 3 534 5 535 6 536 7 537 8 538 9 539 12 540 13 541 12 542 49 543 50 544 49 545 53 546 54 547 55 548 54 549 56 550 54 551 57 552 54 553 53 554 61 555 62 556 63 557 62 558 64 559 62 560 65 561 62 562 61 563 69 564 70 565 69 566 73 567 74 568 73 569 81 570 82 571 81 572 86 573 87 575 88 576 87 577 89 578 87 579 90 580 87 581 92 582 93 584 95 585 93 586 106 587 107 588 106 589 110 590 111 591 113 592 114 594 115 595 116 596 117 597 118 598 119 603 113 604 375 605 377 606 378 608 379 609 380 613 377 614 467 615 468 616 470 617 471 620 470 621 474 622 475 625 474 626 627 627 629 628 630 630 631 631 630 632 632 633 630 634 633 635 630 636 634 637 630 638 635 639 630 640 636 641 630 642 629 643 640 644 641 645 640 646 644 647 645 648 644 649 649 650 650 654 651 659 652 661 653 665 654 666 655 667 656 668 657 669 658 670 659 671 660 672 652 674 662 676 663 680 664 681 665 682 666 683 667 684 668 685 669 686 662 688 671 689 672 693 673 694 674 695 675 699 676 700 677 701 678 702 679 703 680 709 671 710 682 711 683 714 650 715 683 716 689 717 690 719 691 720 692 721 693 722 694 723 695 724 696 725 690 727 700 729 701 733 702 740 703 744 705 750 706 755 707 757 708 761 709 762 710 763 711 764 712 765 713 766 714 767 707 769 716 774 717 779 718 780 719 784 720 788 721 789 722 795 718 797 716 799 705 800 728 802 729 806 730 807 731 808 732 809 733 810 734 811 735 812 736 813 737 814 728 816 741 817 742 818 743 819 744 820 745 821 746 822 747 823 748 824 749 825 750 831 741 832 752 833 753 837 754 838 755 839 756 843 757 844 758 845 759 846 760 847 761 853 752 854 764 856 765 860 766 864 767 865 768 866 769 867 770 868 771 869 772 870 764 872 776 873 777 877 778 878 779 879 780 880 781 881 782 882 783 883 784 884 785 890 776 891 787 892 788 895 790 896 791 900 792 901 793 902 794 903 795 904 796 909 797 911 798 915 790 916 803 917 804 921 805 922 806 923 807 924 808 925 809 926 810 931 811 938 812 944 813 947 814 953 803 955 703 956 819 960 820 961 821 963 823 964 824 965 825 967 827 968 828 970 830 977 0", {"look.rivet", 0, "hero.rivet", 39, "monsters.rivet", 143, "powers.rivet", 318, "round.rivet", 432, "screen.rivet", 620, "main.rivet", 833}, debug.info(1, "l") - 7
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
local function rivet_same(a: any, b: any): boolean
	if a == b then
		return true
	elseif type(a) ~= "table" or type(b) ~= "table" then
		return false
	end
	for k, v in a do
		if not rivet_same(v, b[k]) then
			return false
		end
	end
	for k in b do
		if a[k] == nil then
			return false
		end
	end
	return true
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
local function rivet_copy(v: any, depth: number): any
	if type(v) ~= "table" then
		return v
	elseif depth > 32 then
		return {}
	end
	local out = {}
	for k, x in v do
		out[k] = rivet_copy(x, depth + 1)
	end
	return out
end
local rivet_row: (any, () -> ()) -> () = nil :: any
local function rivet_rows(owner: Instance, body: () -> (), ...: RivetSet)
	local sets = { ... }
	local rows = {}
	local function clear(r)
		for _, stop in r.inner do
			stop()
		end
		for _, child in r.made do
			child:Destroy()
		end
	end
	local function run()
		local old, new, taken, known = rows, {}, {}, {}
		for _, child in owner:GetChildren() do
			known[child] = true
		end
		local function row(item: any, make: () -> ())
			local at = #new + 1
			local r = old[at]
			if r ~= nil and not taken[at] and rivet_same(r.item, item) then
				taken[at] = true
				table.insert(new, r)
				return
			end
			for i, r in old do
				if not taken[i] and rivet_same(r.item, item) then
					taken[i] = true
					table.insert(new, r)
					return
				end
			end
			r = { item = rivet_copy(item, 0), made = {}, inner = {} }
			local outer = rivet_scope
			rivet_scope = r.inner
			local ok, err = pcall(make)
			rivet_scope = outer
			if not ok then
				error(err, 0)
			end
			for _, child in owner:GetChildren() do
				if not known[child] then
					known[child] = true
					table.insert(r.made, child)
				end
			end
			table.insert(new, r)
		end
		local outer = rivet_row
		rivet_row = row
		local ok, err = pcall(body)
		rivet_row = outer
		rows = new
		for i, r in old do
			if not taken[i] then
				clear(r)
			end
		end
		if not ok then
			error(err, 0)
		end
	end
	local function stop()
		rivet_leave(sets, run)
		for _, r in rows do
			clear(r)
		end
		table.clear(rows)
	end
	run()
	rivet_join(sets, run)
	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end
	rivet_until({ Disconnect = stop }, owner)
end
local rivet_shows = {
	rivet_set(), -- note
	false,
	rivet_set(), -- nova_ready
	rivet_set(), -- view
	rivet_set(), -- board
	rivet_set(), -- shop_open
	rivet_set(), -- Hero.best_wave
	rivet_set(), -- Hero.coins
	rivet_set(), -- Hero.levels
	rivet_set(), -- Hero.wins
	rivet_set(), -- the entries of every [Power: int]
}
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_buy = rivet_remotes:WaitForChild("buy")
local remote_nova_cooled = rivet_remotes:WaitForChild("nova_cooled")
local remote_bolt = rivet_remotes:WaitForChild("bolt")
local remote_nova = rivet_remotes:WaitForChild("nova")
local remote_show_round = rivet_remotes:WaitForChild("show_round")
local remote_show_board = rivet_remotes:WaitForChild("show_board")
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
local Hero = rivet_mine("Hero", function()
	return {coins = 0, levels = {}, best_wave = 0, wins = 0, kills = 0}
end, {
	{"coins", "int", nil},
	{"levels", {key = {cases = {Bolt = true, Nova = true, Haste = true}}, map = "int"}, nil},
	{"best_wave", "int", nil},
	{"wins", "int", nil},
	{"kills", "int", nil},
}, rivet_shows[7], rivet_shows[8], rivet_shows[9], rivet_shows[10], rivet_shows[11])
local bolt_damage, nova_radius, bolt_wait
local GOLD = Color3.fromRGB(240, 196, 80)
local EMBER = Color3.fromRGB(255, 110, 50)
local FROST = Color3.fromRGB(120, 200, 255)
local PANEL = Color3.fromRGB(28, 26, 34)
local GREEN = Color3.fromRGB(70, 170, 100)
local GREY = Color3.fromRGB(92, 92, 100)
local RED = Color3.fromRGB(200, 60, 60)
local LIGHT = Color3.fromRGB(240, 236, 228)
local function short(n)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end
local function powers()
	return {"Bolt", "Nova", "Haste"}
end
local function power_name(power)
	if power == "Bolt" then
		return "Bolt"
	elseif power == "Nova" then
		return "Nova"
	else
		return "Haste"
	end
end
local function power_says(power, level_)
	if power == "Bolt" then
		return `{bolt_damage(level_)} damage a click`
	elseif power == "Nova" then
		return `{nova_radius(level_)} studs around you, Q`
	else
		return `bolt every {bolt_wait(level_)} s`
	end
end
function bolt_damage(level_)
	return 6 + level_ * 4
end
function nova_radius(level_)
	return 10 + level_ * 2
end
function bolt_wait(level_)
	return math.max(0.15, 0.6 - level_ * 0.05)
end
local function price(power, level_)
	local p
	if power == "Bolt" then
		p = 20
	elseif power == "Nova" then
		p = 30
	else
		p = 25
	end
	for _ = 3, level_ do
		p = p * 3 // 2
	end
	return p
end
local function level(hero, power)
	return hero.levels[power] or 1
end
local note = ""
local notes = 0
local function tell(text)
	note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note = notes
	task.delay(4, rivet_thread("`after` at hero.rivet:78", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end))
end
remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell))
local nova_ready = true
local function nova_cooled(seconds)
	nova_ready = false
	rivet_show(rivet_shows[3])
	task.delay(seconds, rivet_thread("`after` at powers.rivet:61", function()
		nova_ready = true
		rivet_show(rivet_shows[3])
	end))
end
remote_nova_cooled.OnClientEvent:Connect(rivet_thread("remote `nova_cooled`", nova_cooled))
local view = {stage = "Waiting", wave = 0, heart = 0, left = 0, seconds = 0}
local board = {}
local function show_round(round)
	view = round
	rivet_show(rivet_shows[4])
end
remote_show_round.OnClientEvent:Connect(rivet_thread("remote `show_round`", show_round))
local function show_board(lines_)
	board = lines_
	rivet_show(rivet_shows[5])
end
remote_show_board.OnClientEvent:Connect(rivet_thread("remote `show_board`", show_board))
local shop_open = false
local function round_text()
	local _1 = view.stage
	if _1 == "Waiting" then
		return "Waiting for players"
	elseif _1 == "Starting" then
		return `The round starts in {view.seconds}`
	elseif _1 == "Fighting" then
		return `Wave {view.wave} of {10}: {view.left} monsters`
	elseif _1 == "Resting" then
		return `Wave {view.wave + 1} comes in {view.seconds}`
	elseif _1 == "Won" then
		return "The heart held!"
	else
		return `The heart fell on wave {view.wave}`
	end
end
local function pay_color(cost)
	return if Hero.record.coins >= cost then GREEN else GREY
end
local function next_price(power)
	return price(power, level(Hero.record, power) + 1)
end
local function shop_row(power)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 64)
	frame.BackgroundColor3 = PANEL
	do
		do
			local _2 = Instance.new("UICorner")
			_2.CornerRadius = UDim.new(0, 8)
			_2.Parent = frame
		end
		do
			local _3 = Instance.new("TextLabel")
			local function _4()
				return `{power_name(power)}  {level(Hero.record, power)}`
			end
			rivet_follow(_3, "Text", _4, rivet_shows[9], rivet_shows[11])
			_3.Position = UDim2.new(0, 12, 0, 6)
			_3.Size = UDim2.new(1, -128, 0, 30)
			_3.BackgroundTransparency = 1
			_3.TextColor3 = LIGHT
			_3.TextScaled = true
			_3.TextXAlignment = Enum.TextXAlignment.Left
			_3.Font = Enum.Font.BuilderSansBold
			_3.Parent = frame
		end
		do
			local _5 = Instance.new("TextLabel")
			local function _6()
				return power_says(power, level(Hero.record, power))
			end
			rivet_follow(_5, "Text", _6, rivet_shows[9], rivet_shows[11])
			_5.Position = UDim2.new(0, 12, 0, 36)
			_5.Size = UDim2.new(1, -128, 0, 20)
			_5.BackgroundTransparency = 1
			_5.TextColor3 = GOLD
			_5.TextScaled = true
			_5.TextXAlignment = Enum.TextXAlignment.Left
			_5.Parent = frame
		end
		local raise = Instance.new("TextButton")
		local function _7()
			return short(next_price(power))
		end
		rivet_follow(raise, "Text", _7, rivet_shows[9], rivet_shows[11])
		raise.Position = UDim2.new(1, -104, 0.5, -20)
		raise.Size = UDim2.new(0, 92, 0, 40)
		local function _8()
			return pay_color(next_price(power))
		end
		rivet_follow(raise, "BackgroundColor3", _8, rivet_shows[8], rivet_shows[9], rivet_shows[11])
		raise.TextColor3 = LIGHT
		raise.TextScaled = true
		raise.Font = Enum.Font.BuilderSansBold
		do
			do
				local _9 = Instance.new("UICorner")
				_9.CornerRadius = UDim.new(0, 6)
				_9.Parent = raise
			end
		end
		raise.Parent = frame
		raise.Activated:Connect(rivet_thread("`on` at screen.rivet:62", function()
			remote_buy:FireServer(power)
		end))
	end
	return frame
end
local function board_row(line)
	local line_rank = line.rank
	local _10 = Instance.new("TextLabel")
	_10.Text = `{line_rank}.  {line.name}    {line.kills} kills    +{line.coins}`
	_10.Size = UDim2.new(1, 0, 0, 34)
	_10.LayoutOrder = line_rank
	_10.BackgroundTransparency = 1
	_10.TextColor3 = if line_rank == 1 then GOLD else LIGHT
	_10.TextScaled = true
	return _10
end
do
	local function _11()
		local player = Players.LocalPlayer
		if player == nil then
			return
		end
		local gui = player:WaitForChild("PlayerGui", 10)
		if gui ~= nil and not gui:IsA("PlayerGui") then
			gui = nil
		end
		if gui == nil then
			return
		end
		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Keep"
		screengui.ResetOnSpawn = false
		do
			local frame_ = Instance.new("Frame")
			frame_.Position = UDim2.new(0.5, -220, 0, 12)
			frame_.Size = UDim2.new(0, 440, 0, 76)
			frame_.BackgroundColor3 = PANEL
			frame_.BackgroundTransparency = 0.1
			do
				do
					local _12 = Instance.new("UICorner")
					_12.CornerRadius = UDim.new(0, 10)
					_12.Parent = frame_
				end
				do
					local _13 = Instance.new("TextLabel")
					local function _14()
						return round_text()
					end
					rivet_follow(_13, "Text", _14, rivet_shows[4])
					_13.Position = UDim2.new(0, 12, 0, 6)
					_13.Size = UDim2.new(1, -24, 0, 34)
					_13.BackgroundTransparency = 1
					_13.TextColor3 = LIGHT
					_13.TextScaled = true
					_13.Font = Enum.Font.BuilderSansBold
					_13.Parent = frame_
				end
				local frame__ = Instance.new("Frame")
				frame__.Position = UDim2.new(0, 12, 1, -26)
				frame__.Size = UDim2.new(1, -24, 0, 14)
				frame__.BackgroundColor3 = GREY
				do
					do
						local _15 = Instance.new("UICorner")
						_15.CornerRadius = UDim.new(0, 7)
						_15.Parent = frame__
					end
					local frame___ = Instance.new("Frame")
					local function _16()
						return UDim2.new(view.heart / 400, 0, 1, 0)
					end
					rivet_follow(frame___, "Size", _16, rivet_shows[4])
					local function _17()
						return if view.heart * 4 > 400 then FROST else RED
					end
					rivet_follow(frame___, "BackgroundColor3", _17, rivet_shows[4])
					do
						do
							local _18 = Instance.new("UICorner")
							_18.CornerRadius = UDim.new(0, 7)
							_18.Parent = frame___
						end
					end
					frame___.Parent = frame__
				end
				frame__.Parent = frame_
			end
			frame_.Parent = screengui
			do
				local _19 = Instance.new("TextLabel")
				local function _20()
					return `{short(Hero.record.coins)} coins    best wave {Hero.record.best_wave}`
				end
				rivet_follow(_19, "Text", _20, rivet_shows[7], rivet_shows[8])
				_19.Position = UDim2.new(0, 16, 0, 16)
				_19.Size = UDim2.new(0, 300, 0, 32)
				_19.BackgroundTransparency = 1
				_19.TextColor3 = GOLD
				_19.TextStrokeTransparency = 0.4
				_19.TextScaled = true
				_19.TextXAlignment = Enum.TextXAlignment.Left
				_19.Font = Enum.Font.BuilderSansBold
				_19.Parent = screengui
			end
			local textlabel = Instance.new("TextLabel")
			textlabel.Text = "Click: bolt"
			textlabel.Position = UDim2.new(0.5, -230, 1, -84)
			textlabel.Size = UDim2.new(0, 220, 0, 56)
			textlabel.BackgroundColor3 = FROST
			textlabel.TextColor3 = PANEL
			textlabel.TextScaled = true
			textlabel.Font = Enum.Font.BuilderSansBold
			do
				do
					local _21 = Instance.new("UICorner")
					_21.CornerRadius = UDim.new(0, 10)
					_21.Parent = textlabel
				end
			end
			textlabel.Parent = screengui
			local textlabel_ = Instance.new("TextLabel")
			local function _22()
				return if nova_ready then "Q: nova" else "Q: nova, charging"
			end
			rivet_follow(textlabel_, "Text", _22, rivet_shows[3])
			textlabel_.Position = UDim2.new(0.5, 10, 1, -84)
			textlabel_.Size = UDim2.new(0, 220, 0, 56)
			local function _23()
				return if nova_ready then EMBER else GREY
			end
			rivet_follow(textlabel_, "BackgroundColor3", _23, rivet_shows[3])
			textlabel_.TextColor3 = PANEL
			textlabel_.TextScaled = true
			textlabel_.Font = Enum.Font.BuilderSansBold
			do
				do
					local _24 = Instance.new("UICorner")
					_24.CornerRadius = UDim.new(0, 10)
					_24.Parent = textlabel_
				end
			end
			textlabel_.Parent = screengui
			do
				local _25 = Instance.new("TextLabel")
				local function _26()
					return note
				end
				rivet_follow(_25, "Text", _26, rivet_shows[1])
				local function _27()
					return note ~= ""
				end
				rivet_follow(_25, "Visible", _27, rivet_shows[1])
				_25.Position = UDim2.new(0.5, -260, 1, -132)
				_25.Size = UDim2.new(0, 520, 0, 36)
				_25.BackgroundColor3 = PANEL
				_25.BackgroundTransparency = 0.2
				_25.TextColor3 = LIGHT
				_25.TextScaled = true
				_25.Parent = screengui
			end
			local shop_button = Instance.new("TextButton")
			local function _28()
				return if shop_open then "Close (B)" else "Shop (B)"
			end
			rivet_follow(shop_button, "Text", _28, rivet_shows[6])
			shop_button.Position = UDim2.new(1, -152, 0, 16)
			shop_button.Size = UDim2.new(0, 136, 0, 40)
			shop_button.BackgroundColor3 = GOLD
			shop_button.TextColor3 = PANEL
			shop_button.TextScaled = true
			shop_button.Font = Enum.Font.BuilderSansBold
			do
				do
					local _29 = Instance.new("UICorner")
					_29.CornerRadius = UDim.new(0, 8)
					_29.Parent = shop_button
				end
			end
			shop_button.Parent = screengui
			shop_button.Activated:Connect(rivet_thread("`on` at screen.rivet:167", function()
				shop_open = not shop_open
				rivet_show(rivet_shows[6])
			end))
			local frame____ = Instance.new("Frame")
			local function _30()
				return shop_open
			end
			rivet_follow(frame____, "Visible", _30, rivet_shows[6])
			frame____.Position = UDim2.new(1, -336, 0, 68)
			frame____.Size = UDim2.new(0, 320, 0, 220)
			frame____.BackgroundTransparency = 1
			do
				do
					local _31 = Instance.new("UIListLayout")
					_31.Padding = UDim.new(0, 8)
					_31.Parent = frame____
				end
				do
					for _, power in powers() do
						shop_row(power).Parent = frame____
					end
				end
			end
			frame____.Parent = screengui
			local frame_____ = Instance.new("Frame")
			local function _32()
				return #board > 0
			end
			rivet_follow(frame_____, "Visible", _32, rivet_shows[5])
			frame_____.Position = UDim2.new(0.5, -200, 0.5, -150)
			frame_____.Size = UDim2.new(0, 400, 0, 300)
			frame_____.BackgroundColor3 = PANEL
			frame_____.BackgroundTransparency = 0.1
			do
				do
					local _33 = Instance.new("UICorner")
					_33.CornerRadius = UDim.new(0, 10)
					_33.Parent = frame_____
				end
				do
					local _34 = Instance.new("UIPadding")
					_34.PaddingTop = UDim.new(0, 12)
					_34.PaddingLeft = UDim.new(0, 12)
					_34.PaddingRight = UDim.new(0, 12)
					_34.Parent = frame_____
				end
				do
					local _35 = Instance.new("UIListLayout")
					_35.Padding = UDim.new(0, 6)
					_35.SortOrder = Enum.SortOrder.LayoutOrder
					_35.Parent = frame_____
				end
				local function _36()
					for _, line in board do
						rivet_row(line, function()
							board_row(line).Parent = frame_____
						end)
					end
				end
				rivet_rows(frame_____, _36, rivet_shows[5])
			end
			frame_____.Parent = screengui
		end
		screengui.Parent = gui
		local mouse = player:GetMouse()
		if mouse == nil then
			return
		end
		mouse.Button1Down:Connect(rivet_thread("`on` at screen.rivet:200", function()
			remote_bolt:FireServer(mouse.Hit.Position)
		end))
		UserInputService.InputBegan:Connect(rivet_thread("`on` at screen.rivet:203", function(input, typing)
			if typing then
				return
			end
			if input.KeyCode == Enum.KeyCode.Q then
				remote_nova:FireServer()
			elseif input.KeyCode == Enum.KeyCode.B then
				shop_open = not shop_open
				rivet_show(rivet_shows[6])
			end
		end))
	end
	_11()
end
return nil
