--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 492 23 493 24 494 25 495 24 496 26 497 24 498 23 499 36 500 37 501 38 502 39 504 41 505 42 508 41 509 46 510 47 511 46 512 51 513 52 514 53 515 54 517 56 518 54 519 147 520 148 521 149 522 150 523 151 524 152 525 153 526 156 527 157 528 158 529 157 530 159 531 157 532 156 533 397 534 398 535 400 536 401 538 402 539 403 540 404 541 405 542 406 547 400 548 411 549 412 550 411 551 538 552 540 553 541 555 542 556 543 560 540 561 658 562 659 563 661 564 662 567 661 568 665 569 666 572 665 573 778 574 780 575 781 577 782 578 781 579 783 580 781 581 784 584 785 590 784 591 780 592 789 593 790 595 791 596 790 597 793 598 790 599 789 600 797 601 798 607 797 608 801 609 802 610 803 611 802 612 804 613 802 614 801 615 808 616 809 617 810 618 809 619 811 620 809 621 808 622 816 623 817 628 818 632 819 637 820 644 821 650 820 652 818 653 824 655 825 659 826 660 827 661 828 662 829 663 830 664 824 667 817 668 824 669 835 670 836 671 837 672 836 673 840 674 841 675 842 676 841 677 845 679 846 683 847 690 848 694 850 700 851 705 852 707 853 711 854 712 855 713 856 714 857 723 858 724 859 725 852 727 861 728 862 730 850 731 866 732 867 736 868 737 869 738 870 742 871 743 872 744 873 745 874 746 875 752 866 753 879 755 880 759 881 760 882 761 883 762 884 763 885 764 886 765 887 766 888 767 879 769 892 770 893 771 894 772 895 773 896 777 897 778 898 779 899 780 900 781 901 787 892 788 903 789 904 793 905 794 906 795 907 799 908 800 909 801 910 802 911 803 912 809 903 810 915 812 916 816 917 820 918 821 919 822 920 823 921 824 922 825 923 826 915 828 927 829 928 833 929 834 930 835 931 836 932 837 933 838 934 839 935 840 936 846 927 847 938 848 939 851 941 852 942 856 943 857 944 858 945 859 946 860 947 865 948 867 949 871 950 872 951 873 952 874 953 875 954 876 955 877 956 878 948 880 958 882 959 886 960 887 961 888 962 889 963 890 964 891 965 892 958 894 967 895 968 899 969 900 970 901 971 905 972 906 973 907 974 908 975 909 976 915 967 916 978 917 979 920 941 922 848 923 984 927 985 928 986 929 987 932 990 933 991 934 992 936 994 937 995 939 997 946 0", {"rules.rivet", 0, "look.rivet", 144, "arena.rivet", 180, "fighter.rivet", 386, "orbs.rivet", 439, "round.rivet", 631, "screen.rivet", 771, "main.rivet", 1000}, debug.info(1, "l") - 9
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
	false,
	false,
	rivet_set(), -- note
	rivet_set(), -- dash_ready
	rivet_set(), -- view
	rivet_set(), -- mine
	rivet_set(), -- shop_open
	rivet_set(), -- Fighter.coins
	rivet_set(), -- Fighter.kills
	rivet_set(), -- Fighter.level
	rivet_set(), -- Fighter.wins
}
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_buy = rivet_remotes:WaitForChild("buy")
local remote_fire = rivet_remotes:WaitForChild("fire")
local remote_dash_cooled = rivet_remotes:WaitForChild("dash_cooled")
local remote_dash = rivet_remotes:WaitForChild("dash")
local remote_show_round = rivet_remotes:WaitForChild("show_round")
local remote_show_side = rivet_remotes:WaitForChild("show_side")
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
local Fighter = rivet_mine("Fighter", function()
	return {coins = 0, level = 1, wins = 0, kills = 0}
end, {
	{"coins", "int", nil},
	{"level", "int", nil},
	{"wins", "int", nil},
	{"kills", "int", nil},
}, rivet_shows[8], rivet_shows[9], rivet_shows[10], rivet_shows[11])
local function side_name(side)
	if side == "Red" then
		return "Red"
	else
		return "Blue"
	end
end
local function orb_damage(level, flown)
	local full = 10 + level * 3
	if flown <= 40 then
		return full
	end
	local past = math.min(1, (flown - 40) / 120)
	local _1 = math.floor(full * (1 - past / 2) + 0.5)
	if _1 * 0 ~= 0 then rivet_whole("math.floor") end
	return _1
end
local function fire_wait(level)
	return math.max(0.2, 0.55 - level * 0.05)
end
local function price(level)
	local p = 30
	for _ = 3, level do
		p = p * 3 // 2
	end
	return p
end
local RED = Color3.fromRGB(220, 64, 64)
local BLUE = Color3.fromRGB(64, 128, 235)
local GOLD = Color3.fromRGB(240, 196, 80)
local PANEL = Color3.fromRGB(26, 28, 36)
local GREY = Color3.fromRGB(92, 94, 104)
local GREEN = Color3.fromRGB(70, 170, 100)
local LIGHT = Color3.fromRGB(238, 238, 232)
local function side_color(side)
	if side == "Red" then
		return RED
	else
		return BLUE
	end
end
local note = ""
local notes = 0
local function tell(text)
	note = text
	rivet_show(rivet_shows[3])
	notes += 1
	local this_note = notes
	task.delay(4, rivet_thread("`after` at fighter.rivet:18", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[3])
		end
	end, true))
end
remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local function blaster_says(level)
	return `{orb_damage(level, 0)} damage, a shot every {fire_wait(level)} s`
end
local dash_ready = true
local function dash_cooled(seconds)
	dash_ready = false
	rivet_show(rivet_shows[4])
	task.delay(seconds, rivet_thread("`after` at orbs.rivet:103", function()
		dash_ready = true
		rivet_show(rivet_shows[4])
	end, true))
end
remote_dash_cooled.OnClientEvent:Connect(rivet_thread("remote `dash_cooled`", dash_cooled, true))
local view = {stage = "Waiting", seconds = 0, red = 0, blue = 0, red_kills = 0, blue_kills = 0, winner = nil}
local mine = nil
local function show_round(round)
	view = round
	rivet_show(rivet_shows[5])
end
remote_show_round.OnClientEvent:Connect(rivet_thread("remote `show_round`", show_round, true))
local function show_side(side)
	mine = side
	rivet_show(rivet_shows[6])
end
remote_show_side.OnClientEvent:Connect(rivet_thread("remote `show_side`", show_side, true))
local shop_open = false
local function round_text()
	local _2 = view.stage
	if _2 == "Waiting" then
		return "Waiting for players"
	elseif _2 == "Starting" then
		return `The round starts in {view.seconds}`
	elseif _2 == "Fighting" then
		local view_seconds = view.seconds
		return `{view_seconds // 60}:{if view_seconds % 60 < 10 then "0" else ""}{view_seconds % 60}`
	else
		local side = view.winner
		if side ~= nil then
			return `{side_name(side)} wins!`
		else
			return "A draw"
		end
	end
end
local function side_text()
	local side = mine
	if side ~= nil then
		return `You are {side_name(side)}: break the other beacon`
	else
		return "In the lobby"
	end
end
local function side_bg()
	local side = mine
	if side ~= nil then
		return side_color(side)
	else
		return GREY
	end
end
local function health(side)
	if side == "Red" then
		return view.red
	else
		return view.blue
	end
end
local function kills(side)
	if side == "Red" then
		return view.red_kills
	else
		return view.blue_kills
	end
end
local function beacon_bar(side, x)
	local frame = Instance.new("Frame")
	frame.Position = UDim2.new(x, 12, 0, 46)
	frame.Size = UDim2.new(0.5, -24, 0, 30)
	frame.BackgroundTransparency = 1
	do
		local frame_ = Instance.new("Frame")
		frame_.Size = UDim2.new(1, 0, 0, 14)
		frame_.BackgroundColor3 = GREY
		do
			do
				local _3 = Instance.new("UICorner")
				_3.CornerRadius = UDim.new(0, 7)
				_3.Parent = frame_
			end
			local frame__ = Instance.new("Frame")
			local function _4()
				return UDim2.new(health(side) / 600, 0, 1, 0)
			end
			rivet_follow(frame__, "Size", _4, rivet_shows[5])
			frame__.BackgroundColor3 = side_color(side)
			do
				do
					local _5 = Instance.new("UICorner")
					_5.CornerRadius = UDim.new(0, 7)
					_5.Parent = frame__
				end
			end
			frame__.Parent = frame_
		end
		frame_.Parent = frame
		do
			local _6 = Instance.new("TextLabel")
			local function _7()
				return `{side_name(side)}  {health(side)}    {kills(side)} kills`
			end
			rivet_follow(_6, "Text", _7, rivet_shows[5])
			_6.Position = UDim2.new(0, 0, 0, 16)
			_6.Size = UDim2.new(1, 0, 0, 14)
			_6.BackgroundTransparency = 1
			_6.TextColor3 = LIGHT
			_6.TextScaled = true
			_6.Parent = frame
		end
	end
	return frame
end
local function next_text()
	local level = Fighter.record.level
	return if level >= 8 then "Best blaster" else `Blaster {level + 1}: {price(level + 1)}`
end
local function next_color()
	local level = Fighter.record.level
	return if level < 8 and Fighter.record.coins >= price(level + 1) then GREEN else GREY
end
do
	local function _8()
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
		screengui.Name = "Beacons"
		screengui.ResetOnSpawn = false
		do
			local frame___ = Instance.new("Frame")
			frame___.Position = UDim2.new(0.5, -240, 0, 12)
			frame___.Size = UDim2.new(0, 480, 0, 84)
			frame___.BackgroundColor3 = PANEL
			frame___.BackgroundTransparency = 0.1
			do
				do
					local _9 = Instance.new("UICorner")
					_9.CornerRadius = UDim.new(0, 10)
					_9.Parent = frame___
				end
				do
					local _10 = Instance.new("TextLabel")
					local function _11()
						return round_text()
					end
					rivet_follow(_10, "Text", _11, rivet_shows[5])
					_10.Position = UDim2.new(0, 12, 0, 6)
					_10.Size = UDim2.new(1, -24, 0, 34)
					_10.BackgroundTransparency = 1
					local function _12()
						local side = view.winner
						if side ~= nil then
							return side_color(side)
						else
							return LIGHT
						end
					end
					rivet_follow(_10, "TextColor3", _12, rivet_shows[5])
					_10.TextScaled = true
					_10.Font = Enum.Font.BuilderSansBold
					_10.Parent = frame___
				end
				beacon_bar("Red", 0).Parent = frame___
				beacon_bar("Blue", 0.5).Parent = frame___
			end
			frame___.Parent = screengui
			local textlabel = Instance.new("TextLabel")
			local function _13()
				return side_text()
			end
			rivet_follow(textlabel, "Text", _13, rivet_shows[6])
			textlabel.Position = UDim2.new(0.5, -200, 0, 104)
			textlabel.Size = UDim2.new(0, 400, 0, 28)
			local function _14()
				return side_bg()
			end
			rivet_follow(textlabel, "BackgroundColor3", _14, rivet_shows[6])
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true
			textlabel.Font = Enum.Font.BuilderSansBold
			do
				do
					local _15 = Instance.new("UICorner")
					_15.CornerRadius = UDim.new(0, 8)
					_15.Parent = textlabel
				end
			end
			textlabel.Parent = screengui
			do
				local _16 = Instance.new("TextLabel")
				local function _17()
					return `{Fighter.record.coins} coins    {Fighter.record.wins} wins`
				end
				rivet_follow(_16, "Text", _17, rivet_shows[8], rivet_shows[11])
				_16.Position = UDim2.new(0, 16, 0, 16)
				_16.Size = UDim2.new(0, 300, 0, 32)
				_16.BackgroundTransparency = 1
				_16.TextColor3 = GOLD
				_16.TextStrokeTransparency = 0.4
				_16.TextScaled = true
				_16.TextXAlignment = Enum.TextXAlignment.Left
				_16.Font = Enum.Font.BuilderSansBold
				_16.Parent = screengui
			end
			local textlabel_ = Instance.new("TextLabel")
			textlabel_.Text = "Click: fire"
			textlabel_.Position = UDim2.new(0.5, -230, 1, -84)
			textlabel_.Size = UDim2.new(0, 220, 0, 56)
			local function _18()
				return side_bg()
			end
			rivet_follow(textlabel_, "BackgroundColor3", _18, rivet_shows[6])
			textlabel_.TextColor3 = LIGHT
			textlabel_.TextScaled = true
			textlabel_.Font = Enum.Font.BuilderSansBold
			do
				do
					local _19 = Instance.new("UICorner")
					_19.CornerRadius = UDim.new(0, 10)
					_19.Parent = textlabel_
				end
			end
			textlabel_.Parent = screengui
			local textlabel__ = Instance.new("TextLabel")
			local function _20()
				return if dash_ready then "Q: dash" else "Q: dash, charging"
			end
			rivet_follow(textlabel__, "Text", _20, rivet_shows[4])
			textlabel__.Position = UDim2.new(0.5, 10, 1, -84)
			textlabel__.Size = UDim2.new(0, 220, 0, 56)
			local function _21()
				return if dash_ready then GOLD else GREY
			end
			rivet_follow(textlabel__, "BackgroundColor3", _21, rivet_shows[4])
			textlabel__.TextColor3 = PANEL
			textlabel__.TextScaled = true
			textlabel__.Font = Enum.Font.BuilderSansBold
			do
				do
					local _22 = Instance.new("UICorner")
					_22.CornerRadius = UDim.new(0, 10)
					_22.Parent = textlabel__
				end
			end
			textlabel__.Parent = screengui
			do
				local _23 = Instance.new("TextLabel")
				local function _24()
					return note
				end
				rivet_follow(_23, "Text", _24, rivet_shows[3])
				local function _25()
					return note ~= ""
				end
				rivet_follow(_23, "Visible", _25, rivet_shows[3])
				_23.Position = UDim2.new(0.5, -260, 1, -132)
				_23.Size = UDim2.new(0, 520, 0, 36)
				_23.BackgroundColor3 = PANEL
				_23.BackgroundTransparency = 0.2
				_23.TextColor3 = LIGHT
				_23.TextScaled = true
				_23.Parent = screengui
			end
			local shop_button = Instance.new("TextButton")
			local function _26()
				return if shop_open then "Close (B)" else "Shop (B)"
			end
			rivet_follow(shop_button, "Text", _26, rivet_shows[7])
			shop_button.Position = UDim2.new(1, -152, 0, 16)
			shop_button.Size = UDim2.new(0, 136, 0, 40)
			shop_button.BackgroundColor3 = GOLD
			shop_button.TextColor3 = PANEL
			shop_button.TextScaled = true
			shop_button.Font = Enum.Font.BuilderSansBold
			do
				do
					local _27 = Instance.new("UICorner")
					_27.CornerRadius = UDim.new(0, 8)
					_27.Parent = shop_button
				end
			end
			shop_button.Parent = screengui
			shop_button.Activated:Connect(rivet_thread("`on` at screen.rivet:167", function()
				shop_open = not shop_open
				rivet_show(rivet_shows[7])
			end, true))
			local frame____ = Instance.new("Frame")
			local function _28()
				return shop_open
			end
			rivet_follow(frame____, "Visible", _28, rivet_shows[7])
			frame____.Position = UDim2.new(1, -336, 0, 68)
			frame____.Size = UDim2.new(0, 320, 0, 72)
			frame____.BackgroundColor3 = PANEL
			do
				do
					local _29 = Instance.new("UICorner")
					_29.CornerRadius = UDim.new(0, 8)
					_29.Parent = frame____
				end
				do
					local _30 = Instance.new("TextLabel")
					local function _31()
						return `Blaster {Fighter.record.level}`
					end
					rivet_follow(_30, "Text", _31, rivet_shows[10])
					_30.Position = UDim2.new(0, 12, 0, 6)
					_30.Size = UDim2.new(1, -140, 0, 30)
					_30.BackgroundTransparency = 1
					_30.TextColor3 = LIGHT
					_30.TextScaled = true
					_30.TextXAlignment = Enum.TextXAlignment.Left
					_30.Font = Enum.Font.BuilderSansBold
					_30.Parent = frame____
				end
				do
					local _32 = Instance.new("TextLabel")
					local function _33()
						return blaster_says(Fighter.record.level)
					end
					rivet_follow(_32, "Text", _33, rivet_shows[10])
					_32.Position = UDim2.new(0, 12, 0, 40)
					_32.Size = UDim2.new(1, -140, 0, 22)
					_32.BackgroundTransparency = 1
					_32.TextColor3 = GOLD
					_32.TextScaled = true
					_32.TextXAlignment = Enum.TextXAlignment.Left
					_32.Parent = frame____
				end
				local raise = Instance.new("TextButton")
				local function _34()
					return next_text()
				end
				rivet_follow(raise, "Text", _34, rivet_shows[10])
				raise.Position = UDim2.new(1, -124, 0.5, -22)
				raise.Size = UDim2.new(0, 112, 0, 44)
				local function _35()
					return next_color()
				end
				rivet_follow(raise, "BackgroundColor3", _35, rivet_shows[8], rivet_shows[10])
				raise.TextColor3 = LIGHT
				raise.TextScaled = true
				raise.Font = Enum.Font.BuilderSansBold
				do
					do
						local _36 = Instance.new("UICorner")
						_36.CornerRadius = UDim.new(0, 6)
						_36.Parent = raise
					end
				end
				raise.Parent = frame____
				raise.Activated:Connect(rivet_thread("`on` at screen.rivet:207", function()
					remote_buy:FireServer()
				end, true))
			end
			frame____.Parent = screengui
		end
		screengui.Parent = gui
		local mouse = player:GetMouse()
		if mouse == nil then
			return
		end
		mouse.Button1Down:Connect(rivet_thread("`on` at screen.rivet:214", function()
			if mine ~= nil then
				remote_fire:FireServer(mouse.Hit.Position)
			end
		end, true))
		UserInputService.InputBegan:Connect(rivet_thread("`on` at screen.rivet:219", function(input, typing)
			if typing then
				return
			end
			if input.KeyCode == Enum.KeyCode.Q then
				remote_dash:FireServer()
			elseif input.KeyCode == Enum.KeyCode.B then
				shop_open = not shop_open
				rivet_show(rivet_shows[7])
			end
		end, true))
	end
	_8()
end
return nil
