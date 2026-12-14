--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 523 34 524 35 525 34 526 38 527 39 528 40 529 39 530 41 531 39 532 42 533 39 534 43 535 39 536 44 537 39 538 45 539 39 540 46 541 39 542 38 543 148 544 149 545 148 546 153 547 154 548 155 549 156 551 158 552 156 553 161 554 162 555 161 556 193 557 194 558 195 559 196 560 197 561 198 562 199 563 200 566 203 567 200 568 214 569 215 570 216 571 217 572 218 575 221 576 218 577 311 578 312 579 314 580 315 582 316 583 317 584 318 585 319 586 320 591 314 592 350 593 351 594 352 595 353 596 361 597 362 598 363 599 362 600 364 601 362 602 365 603 362 604 366 605 362 606 367 607 362 608 368 609 362 610 369 611 362 612 361 613 374 614 375 615 374 616 651 617 652 624 653 625 652 626 656 627 657 631 658 632 657 633 661 634 662 635 663 636 662 637 666 638 667 639 668 643 669 644 670 645 671 646 672 650 673 651 674 652 667 653 666 654 678 655 679 656 680 657 679 658 683 659 684 660 685 661 684 662 688 664 689 665 690 672 691 676 692 678 693 682 694 683 695 684 696 685 697 686 698 687 699 688 700 689 701 690 692 692 703 694 704 698 705 699 706 700 707 701 708 702 709 703 710 704 711 705 703 707 713 709 714 710 715 711 716 712 717 713 718 714 719 715 720 716 721 717 713 719 725 725 726 730 727 732 728 739 729 740 730 741 731 742 732 743 733 744 734 745 727 747 736 749 737 754 725 755 742 760 743 768 744 774 743 775 746 776 747 778 749 779 750 783 751 784 752 785 753 789 754 790 755 791 756 792 757 793 758 799 749 800 760 801 761 804 742 805 765 806 766 810 767 814 768 815 769 816 770 817 771 818 772 819 773 820 774 821 775 827 765 829 691 830 778 834 779 835 780 836 781 838 783 839 784 845 0", {"rules.rivet", 0, "angler.rivet", 298, "look.rivet", 347, "market.rivet", 382, "fishing.rivet", 461, "harbor.rivet", 569, "screen.rivet", 644, "main.rivet", 787}, debug.info(1, "l") - 12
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
	false,
	false,
	false,
	rivet_set(), -- Catch.fish
	rivet_set(), -- Catch.weight
	rivet_set(), -- Angler.bucket
	rivet_set(), -- Angler.caught
	rivet_set(), -- Angler.coins
	rivet_set(), -- Angler.landed
	rivet_set(), -- Angler.record
	rivet_set(), -- Angler.rod
	rivet_set(), -- the items of every [Catch]
	rivet_set(), -- the entries of every [Fish: int]
}
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_buy_rod = rivet_remotes:WaitForChild("buy_rod")
local remote_sell = rivet_remotes:WaitForChild("sell")
local remote_cast = rivet_remotes:WaitForChild("cast")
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
local rivet_shape_Catch = {}
rivet_shape_Catch.fields = {
	{"fish", {cases = {Sardine = true, Mackerel = true, Cod = true, Salmon = true, Tuna = true, Swordfish = true, Moonfish = true}}, nil},
	{"weight", "number", nil},
}
local Angler = rivet_mine("Angler", function()
	return {coins = 0, rod = 1, bucket = {}, caught = {}, landed = 0, record = nil}
end, {
	{"coins", "int", nil},
	{"rod", "int", nil},
	{"bucket", {list = rivet_shape_Catch}, nil},
	{"caught", {key = {cases = {Sardine = true, Mackerel = true, Cod = true, Salmon = true, Tuna = true, Swordfish = true, Moonfish = true}}, map = "int"}, nil},
	{"landed", "int", nil},
	{"record", {maybe = rivet_shape_Catch}, nil},
}, rivet_shows[5], rivet_shows[6], rivet_shows[7], rivet_shows[8], rivet_shows[9], rivet_shows[10], rivet_shows[11], rivet_shows[12], rivet_shows[13], rivet_shows[14])
local function fishes()
	return {"Sardine", "Mackerel", "Cod", "Salmon", "Tuna", "Swordfish", "Moonfish"}
end
local function fish_name(fish: string)
	if fish == "Sardine" then
		return "Sardine"
	elseif fish == "Mackerel" then
		return "Mackerel"
	elseif fish == "Cod" then
		return "Cod"
	elseif fish == "Salmon" then
		return "Salmon"
	elseif fish == "Tuna" then
		return "Tuna"
	elseif fish == "Swordfish" then
		return "Swordfish"
	else
		return "Moonfish"
	end
end
local function bucket_size(rod: number)
	return 6 + rod * 2
end
@native local function rod_price(rod: number)
	local p: number = 60
	for _ = 3, rod do
		p = p * 5 // 2
	end
	return p
end
local function title(caught: number)
	return if caught >= 200 then "Harbor master" else if caught >= 60 then "Skipper" else if caught >= 15 then "Angler" else "Deckhand"
end
@native local function best(items: {any}, score)
	local top = nil
	local high: number = 0
	for _, item in items do
		local s: number = score(item)
		if top == nil or s > high then
			top = item
			high = s
		end
	end
	return top
end
@native local function count(items: {any}, keep)
	local n: number = 0
	for _, item in items do
		if keep(item) then
			n += 1
		end
	end
	return n
end
local note: string = ""
local notes: number = 0
@native local function tell(text: string)
	note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note: number = notes
	task.delay(5, rivet_thread("`after` at angler.rivet:20", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end
remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local PANEL: Color3 = Color3.fromRGB(22, 30, 42)
local LIGHT: Color3 = Color3.fromRGB(238, 234, 222)
local GOLD: Color3 = Color3.fromRGB(246, 196, 84)
local GREY: Color3 = Color3.fromRGB(96, 100, 112)
local function fish_color(fish: string)
	if fish == "Sardine" then
		return Color3.fromRGB(170, 190, 210)
	elseif fish == "Mackerel" then
		return Color3.fromRGB(80, 150, 140)
	elseif fish == "Cod" then
		return Color3.fromRGB(170, 150, 110)
	elseif fish == "Salmon" then
		return Color3.fromRGB(240, 130, 110)
	elseif fish == "Tuna" then
		return Color3.fromRGB(70, 90, 150)
	elseif fish == "Swordfish" then
		return Color3.fromRGB(120, 120, 200)
	else
		return Color3.fromRGB(250, 240, 160)
	end
end
local function short(n: number)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end
local function heaviest()
	local function _1(c: {any})
		return c.weight
	end
	local top: {any} = best(Angler.record.bucket, _1)
	if top == nil then
		return "nothing yet"
	end
	return `{top.weight} kg {fish_name(top.fish)}`
end
local function record()
	local r: {any} = Angler.record.record
	if r == nil then
		return "none yet"
	end
	return `{r.weight} kg {fish_name(r.fish)}`
end
local function journal_text(fish: string)
	local seen: number = Angler.record.caught[fish] or 0
	return if seen > 0 then `{fish_name(fish)}   {seen}` else "???"
end
local function journal_row(fish: string, i: number)
	local _2 = Instance.new("TextLabel")
	local function _3()
		return journal_text(fish)
	end
	rivet_follow(_2, "Text", _3, rivet_shows[8], rivet_shows[14])
	_2.Position = UDim2.new(0, 10, 0, 34 + i * 26)
	_2.Size = UDim2.new(1, -20, 0, 24)
	_2.BackgroundTransparency = 1
	local function _4()
		return if (Angler.record.caught[fish] or 0) > 0 then fish_color(fish) else GREY
	end
	rivet_follow(_2, "TextColor3", _4, rivet_shows[8], rivet_shows[14])
	_2.TextScaled = true
	_2.TextXAlignment = Enum.TextXAlignment.Left
	return _2
end
local function rod_text()
	local rod: number = Angler.record.rod
	return if rod >= 5 then "Best rod" else `Better rod: {rod_price(rod + 1)}`
end
local function rod_ready()
	local rod: number = Angler.record.rod
	return rod < 5 and Angler.record.coins >= rod_price(rod + 1)
end
do
	local function _5()
		local player = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = player:WaitForChild("PlayerGui", 10)
		if gui ~= nil and not gui:IsA("PlayerGui") then
			gui = nil
		end
		if gui == nil then
			return
		end
		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Harbor"
		screengui.ResetOnSpawn = false
		do
			do
				local _6 = Instance.new("TextLabel")
				local function _7()
					return `{short(Angler.record.coins)} coins    {title(Angler.record.landed)}    rod {Angler.record.rod}`
				end
				rivet_follow(_6, "Text", _7, rivet_shows[9], rivet_shows[10], rivet_shows[12])
				_6.Position = UDim2.new(0, 16, 0, 16)
				_6.Size = UDim2.new(0, 420, 0, 32)
				_6.BackgroundTransparency = 1
				_6.TextColor3 = GOLD
				_6.TextStrokeTransparency = 0.4
				_6.TextScaled = true
				_6.TextXAlignment = Enum.TextXAlignment.Left
				_6.Font = Enum.Font.BuilderSansBold
				_6.Parent = screengui
			end
			do
				local _8 = Instance.new("TextLabel")
				local function _9()
					return `Bucket {#Angler.record.bucket} of {bucket_size(Angler.record.rod)}, heaviest {heaviest()}. Best ever: {record()}`
				end
				rivet_follow(_8, "Text", _9, rivet_shows[5], rivet_shows[6], rivet_shows[7], rivet_shows[11], rivet_shows[12], rivet_shows[13])
				_8.Position = UDim2.new(0, 16, 0, 50)
				_8.Size = UDim2.new(0, 520, 0, 24)
				_8.BackgroundTransparency = 1
				_8.TextColor3 = LIGHT
				_8.TextStrokeTransparency = 0.6
				_8.TextScaled = true
				_8.TextXAlignment = Enum.TextXAlignment.Left
				_8.Parent = screengui
			end
			do
				local _10 = Instance.new("TextLabel")
				_10.Text = "Click the sea to cast, and click again when the float dips. Sell at the stall on the beach"
				_10.Position = UDim2.new(0, 16, 0, 76)
				_10.Size = UDim2.new(0, 560, 0, 20)
				_10.BackgroundTransparency = 1
				_10.TextColor3 = LIGHT
				_10.TextStrokeTransparency = 0.6
				_10.TextScaled = true
				_10.TextXAlignment = Enum.TextXAlignment.Left
				_10.Parent = screengui
			end
			local frame = Instance.new("Frame")
			frame.Position = UDim2.new(1, -220, 0, 16)
			frame.Size = UDim2.new(0, 204, 0, 230)
			frame.BackgroundColor3 = PANEL
			frame.BackgroundTransparency = 0.2
			do
				do
					local _11 = Instance.new("UICorner")
					_11.CornerRadius = UDim.new(0, 10)
					_11.Parent = frame
				end
				do
					local _12 = Instance.new("TextLabel")
					local function _13()
						local function _14(f: string)
							return (Angler.record.caught[f] or 0) > 0
						end
						return `Journal: {count(fishes(), _14)} of {#fishes()}`
					end
					rivet_follow(_12, "Text", _13, rivet_shows[8], rivet_shows[14])
					_12.Position = UDim2.new(0, 10, 0, 6)
					_12.Size = UDim2.new(1, -20, 0, 26)
					_12.BackgroundTransparency = 1
					_12.TextColor3 = GOLD
					_12.TextScaled = true
					_12.Font = Enum.Font.BuilderSansBold
					_12.Parent = frame
				end
				do
					for i = 1, #fishes() do
						local _15 = fishes()
						journal_row(_15[i] or rivet_past_end(_15, i), i).Parent = frame
					end
				end
			end
			frame.Parent = screengui
			local frame_ = Instance.new("Frame")
			frame_.Position = UDim2.new(0.5, -200, 1, -76)
			frame_.Size = UDim2.new(0, 400, 0, 56)
			frame_.BackgroundTransparency = 1
			do
				local sell_button = Instance.new("TextButton")
				sell_button.Text = "Sell bucket"
				sell_button.Size = UDim2.new(0.5, -8, 1, 0)
				sell_button.BackgroundColor3 = GOLD
				sell_button.TextColor3 = PANEL
				sell_button.TextScaled = true
				sell_button.Font = Enum.Font.BuilderSansBold
				do
					do
						local _16 = Instance.new("UICorner")
						_16.CornerRadius = UDim.new(0, 8)
						_16.Parent = sell_button
					end
				end
				sell_button.Parent = frame_
				sell_button.Activated:Connect(rivet_thread("`on` at screen.rivet:102", function()
					remote_sell:FireServer()
				end, true))
				local rod_button = Instance.new("TextButton")
				local function _17()
					return rod_text()
				end
				rivet_follow(rod_button, "Text", _17, rivet_shows[12])
				rod_button.Position = UDim2.new(0.5, 4, 0, 0)
				rod_button.Size = UDim2.new(0.5, -8, 1, 0)
				local function _18()
					return if rod_ready() then GOLD else GREY
				end
				rivet_follow(rod_button, "BackgroundColor3", _18, rivet_shows[9], rivet_shows[12])
				rod_button.TextColor3 = PANEL
				rod_button.TextScaled = true
				rod_button.Font = Enum.Font.BuilderSansBold
				do
					do
						local _19 = Instance.new("UICorner")
						_19.CornerRadius = UDim.new(0, 8)
						_19.Parent = rod_button
					end
				end
				rod_button.Parent = frame_
				rod_button.Activated:Connect(rivet_thread("`on` at screen.rivet:116", function()
					remote_buy_rod:FireServer()
				end, true))
			end
			frame_.Parent = screengui
			local textlabel = Instance.new("TextLabel")
			local function _20()
				return note
			end
			rivet_follow(textlabel, "Text", _20, rivet_shows[1])
			local function _21()
				return note ~= ""
			end
			rivet_follow(textlabel, "Visible", _21, rivet_shows[1])
			textlabel.Position = UDim2.new(0.5, -260, 1, -124)
			textlabel.Size = UDim2.new(0, 520, 0, 36)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.2
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true
			do
				do
					local _22 = Instance.new("UICorner")
					_22.CornerRadius = UDim.new(0, 8)
					_22.Parent = textlabel
				end
			end
			textlabel.Parent = screengui
		end
		screengui.Parent = gui
		local mouse = player:GetMouse()
		if mouse == nil then
			return
		end
		UserInputService.InputBegan:Connect(rivet_thread("`on` at screen.rivet:135", function(input, typing: boolean)
			if typing then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.E then
				remote_cast:FireServer(mouse.Hit.Position)
			end
		end, true))
	end
	_5()
end
return nil
