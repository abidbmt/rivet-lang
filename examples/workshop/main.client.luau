--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 487 13 488 14 489 13 490 17 491 18 492 19 493 18 494 20 495 18 496 21 497 18 498 22 499 18 500 17 501 27 502 28 503 29 504 28 505 30 506 28 507 31 508 28 509 32 510 28 511 27 512 36 513 37 514 38 515 37 516 39 517 37 518 40 519 37 520 41 521 37 522 36 523 46 524 47 525 48 526 49 528 51 529 49 530 55 531 56 532 57 533 58 535 60 536 58 537 71 538 72 539 73 541 74 543 76 544 74 545 79 546 80 547 79 548 94 549 95 550 96 551 97 552 98 553 99 554 101 555 102 556 103 557 104 558 106 559 107 562 106 563 110 564 111 566 112 567 113 568 114 569 115 570 116 575 110 576 269 577 270 578 269 579 273 580 274 581 273 582 277 583 278 584 277 585 281 586 282 587 281 588 286 589 287 594 288 599 289 601 290 605 291 606 292 607 293 608 294 609 295 610 296 611 297 612 289 614 299 616 300 617 301 618 302 619 303 620 304 621 305 622 306 623 299 625 308 626 309 630 310 631 311 632 312 636 313 637 314 638 315 639 316 640 317 646 308 647 319 648 320 651 287 652 320 653 325 655 326 659 327 666 328 670 330 671 331 672 332 673 333 674 334 675 335 676 336 681 337 683 338 687 339 688 340 689 341 690 342 691 343 692 344 693 337 695 346 697 347 701 348 702 349 703 350 704 351 705 352 706 346 708 354 713 355 718 356 719 357 723 358 724 359 725 360 731 356 733 354 735 330 736 365 737 366 741 367 742 368 743 369 744 370 745 371 746 372 747 373 748 374 754 365 755 376 756 377 758 380 760 381 764 382 768 383 769 384 770 385 771 386 772 387 773 388 774 380 776 392 781 393 782 394 783 395 784 396 788 397 789 398 790 399 791 400 792 401 798 393 799 403 800 404 803 406 804 407 805 408 806 409 807 410 811 411 812 412 813 413 814 414 815 415 821 406 822 417 823 418 826 421 827 422 831 423 832 424 833 425 834 426 835 427 841 428 843 429 846 431 847 432 851 433 852 434 853 435 857 436 858 437 859 438 860 439 861 440 867 431 868 442 869 443 872 421 873 447 874 448 878 449 879 450 880 451 881 452 882 453 883 454 888 455 894 456 896 457 897 458 899 459 900 460 901 461 902 462 903 463 904 464 905 458 910 467 912 468 914 469 915 470 916 471 917 472 918 473 919 468 925 447 927 392 929 328 930 481 931 482 932 483 938 0", {"main.rivet", 0}, debug.info(1, "l") - 10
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
	rivet_set(), -- tab
	rivet_set(), -- board
	rivet_set(), -- note
	false,
	rivet_set(), -- Workshop.gears
	rivet_set(), -- Workshop.hammer
	rivet_set(), -- Workshop.helpers
	rivet_set(), -- Workshop.made
	rivet_set(), -- the entries of every [Helper: int]
}
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_show_board = rivet_remotes:WaitForChild("show_board")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_strike = rivet_remotes:WaitForChild("strike")
local remote_hire = rivet_remotes:WaitForChild("hire")
local remote_sharpen = rivet_remotes:WaitForChild("sharpen")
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
local Workshop = rivet_mine("Workshop", function()
	return {gears = 0, made = 0, hammer = 1, helpers = {}, seen = 0}
end, {
	{"gears", "int", nil},
	{"made", "int", nil},
	{"hammer", "int", nil},
	{"helpers", {key = {cases = {Apprentice = true, Waterwheel = true, Furnace = true, Engine = true}}, map = "int"}, nil},
	{"seen", "int", nil},
}, rivet_shows[5], rivet_shows[6], rivet_shows[7], rivet_shows[8], rivet_shows[9])
local function helpers()
	return {"Apprentice", "Waterwheel", "Furnace", "Engine"}
end
local function helper_name(helper)
	if helper == "Apprentice" then
		return "Apprentice"
	elseif helper == "Waterwheel" then
		return "Waterwheel"
	elseif helper == "Furnace" then
		return "Furnace"
	else
		return "Steam engine"
	end
end
local function gives(helper)
	if helper == "Apprentice" then
		return 1
	elseif helper == "Waterwheel" then
		return 6
	elseif helper == "Furnace" then
		return 35
	else
		return 180
	end
end
local function first_price(helper)
	if helper == "Apprentice" then
		return 15
	elseif helper == "Waterwheel" then
		return 120
	elseif helper == "Furnace" then
		return 1000
	else
		return 7500
	end
end
local function price(helper, owned)
	local p = first_price(helper)
	for _ = 1, owned do
		p = p * 23 // 20
	end
	return p
end
local function hammer_price(hammer)
	local p = 25
	for _ = 2, hammer do
		p *= 3
	end
	return p
end
local function rate(workshop)
	local sum = 0
	local workshop_helpers = workshop.helpers
	for _, helper in helpers() do
		sum = sum + (workshop_helpers[helper] or 0) * gives(helper)
	end
	return sum
end
local function short(n)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end
local BRASS = Color3.fromRGB(214, 168, 72)
local STONE = Color3.fromRGB(70, 74, 82)
local PANEL = Color3.fromRGB(34, 30, 28)
local GREEN = Color3.fromRGB(70, 160, 90)
local GREY = Color3.fromRGB(90, 90, 96)
local LIGHT = Color3.fromRGB(245, 236, 220)
local tab = "Shop"
local board = {}
local note = ""
local notes = 0
local function show_board(entries)
	board = entries
	rivet_show(rivet_shows[2])
end
remote_show_board.OnClientEvent:Connect(rivet_thread("remote `show_board`", show_board, true))
local function tell(text)
	note = text
	rivet_show(rivet_shows[3])
	notes += 1
	local this_note = notes
	task.delay(4, rivet_thread("`after` at main.rivet:114", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[3])
		end
	end, true))
end
remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local function have(helper)
	return Workshop.record.helpers[helper] or 0
end
local function cost(helper)
	return price(helper, have(helper))
end
local function pay_color(cost_)
	return if Workshop.record.gears >= cost_ then GREEN else GREY
end
local function tab_color(chosen)
	return if chosen then BRASS else GREY
end
local function shop_row(helper)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 64)
	frame.BackgroundColor3 = PANEL
	frame.LayoutOrder = gives(helper)
	do
		do
			local _1 = Instance.new("UICorner")
			_1.CornerRadius = UDim.new(0, 8)
			_1.Parent = frame
		end
		do
			local _2 = Instance.new("TextLabel")
			local function _3()
				return `{helper_name(helper)}  x{have(helper)}`
			end
			rivet_follow(_2, "Text", _3, rivet_shows[7], rivet_shows[9])
			_2.Position = UDim2.new(0, 12, 0, 6)
			_2.Size = UDim2.new(1, -128, 0, 30)
			_2.BackgroundTransparency = 1
			_2.TextColor3 = LIGHT
			_2.TextScaled = true
			_2.TextXAlignment = Enum.TextXAlignment.Left
			_2.Font = Enum.Font.BuilderSansBold
			_2.Parent = frame
		end
		do
			local _4 = Instance.new("TextLabel")
			_4.Text = `+{gives(helper)} gears a second`
			_4.Position = UDim2.new(0, 12, 0, 36)
			_4.Size = UDim2.new(1, -128, 0, 20)
			_4.BackgroundTransparency = 1
			_4.TextColor3 = BRASS
			_4.TextScaled = true
			_4.TextXAlignment = Enum.TextXAlignment.Left
			_4.Parent = frame
		end
		local buy = Instance.new("TextButton")
		local function _5()
			return short(cost(helper))
		end
		rivet_follow(buy, "Text", _5, rivet_shows[7], rivet_shows[9])
		buy.Position = UDim2.new(1, -104, 0.5, -20)
		buy.Size = UDim2.new(0, 92, 0, 40)
		local function _6()
			return pay_color(cost(helper))
		end
		rivet_follow(buy, "BackgroundColor3", _6, rivet_shows[5], rivet_shows[7], rivet_shows[9])
		buy.TextColor3 = LIGHT
		buy.TextScaled = true
		buy.Font = Enum.Font.BuilderSansBold
		do
			do
				local _7 = Instance.new("UICorner")
				_7.CornerRadius = UDim.new(0, 6)
				_7.Parent = buy
			end
		end
		buy.Parent = frame
		buy.Activated:Connect(rivet_thread("`on` at main.rivet:319", function()
			remote_hire:FireServer(helper)
		end, true))
	end
	return frame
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
		screengui.Name = "Workshop"
		screengui.ResetOnSpawn = false
		do
			local frame_ = Instance.new("Frame")
			frame_.Position = UDim2.new(0.5, -180, 0, 12)
			frame_.Size = UDim2.new(0, 360, 0, 104)
			frame_.BackgroundColor3 = PANEL
			frame_.BackgroundTransparency = 0.1
			do
				do
					local _9 = Instance.new("UICorner")
					_9.CornerRadius = UDim.new(0, 10)
					_9.Parent = frame_
				end
				do
					local _10 = Instance.new("TextLabel")
					local function _11()
						return `{short(Workshop.record.gears)} gears`
					end
					rivet_follow(_10, "Text", _11, rivet_shows[5])
					_10.Position = UDim2.new(0, 12, 0, 6)
					_10.Size = UDim2.new(1, -24, 0, 44)
					_10.BackgroundTransparency = 1
					_10.TextColor3 = BRASS
					_10.TextScaled = true
					_10.Font = Enum.Font.BuilderSansBold
					_10.Parent = frame_
				end
				do
					local _12 = Instance.new("TextLabel")
					local function _13()
						return `{short(rate(Workshop.record))} a second    hammer {Workshop.record.hammer}`
					end
					rivet_follow(_12, "Text", _13, rivet_shows[6], rivet_shows[7], rivet_shows[9])
					_12.Position = UDim2.new(0, 12, 0, 52)
					_12.Size = UDim2.new(1, -24, 0, 24)
					_12.BackgroundTransparency = 1
					_12.TextColor3 = LIGHT
					_12.TextScaled = true
					_12.Parent = frame_
				end
				local frame__ = Instance.new("Frame")
				frame__.Position = UDim2.new(0, 12, 1, -20)
				frame__.Size = UDim2.new(1, -24, 0, 10)
				frame__.BackgroundColor3 = STONE
				do
					do
						local _14 = Instance.new("UICorner")
						_14.CornerRadius = UDim.new(0, 5)
						_14.Parent = frame__
					end
					local frame___ = Instance.new("Frame")
					local function _15()
						return UDim2.new(math.min(Workshop.record.gears / hammer_price(Workshop.record.hammer), 1), 0, 1, 0)
					end
					rivet_follow(frame___, "Size", _15, rivet_shows[5], rivet_shows[6])
					frame___.BackgroundColor3 = BRASS
					do
						do
							local _16 = Instance.new("UICorner")
							_16.CornerRadius = UDim.new(0, 5)
							_16.Parent = frame___
						end
					end
					frame___.Parent = frame__
				end
				frame__.Parent = frame_
			end
			frame_.Parent = screengui
			local anvil = Instance.new("TextButton")
			local function _17()
				return `Strike  +{Workshop.record.hammer}`
			end
			rivet_follow(anvil, "Text", _17, rivet_shows[6])
			anvil.Position = UDim2.new(0.5, -110, 1, -120)
			anvil.Size = UDim2.new(0, 220, 0, 72)
			anvil.BackgroundColor3 = BRASS
			anvil.TextColor3 = PANEL
			anvil.TextScaled = true
			anvil.Font = Enum.Font.BuilderSansBold
			do
				do
					local _18 = Instance.new("UICorner")
					_18.CornerRadius = UDim.new(0, 12)
					_18.Parent = anvil
				end
			end
			anvil.Parent = screengui
			anvil.Activated:Connect(rivet_thread("`on` at main.rivet:376", function()
				remote_strike:FireServer()
			end, true))
			do
				local _19 = Instance.new("TextLabel")
				local function _20()
					return note
				end
				rivet_follow(_19, "Text", _20, rivet_shows[3])
				local function _21()
					return note ~= ""
				end
				rivet_follow(_19, "Visible", _21, rivet_shows[3])
				_19.Position = UDim2.new(0.5, -260, 1, -168)
				_19.Size = UDim2.new(0, 520, 0, 36)
				_19.BackgroundColor3 = PANEL
				_19.BackgroundTransparency = 0.2
				_19.TextColor3 = LIGHT
				_19.TextScaled = true
				_19.Parent = screengui
			end
			local frame____ = Instance.new("Frame")
			frame____.Position = UDim2.new(1, -336, 0.5, -210)
			frame____.Size = UDim2.new(0, 320, 0, 420)
			frame____.BackgroundTransparency = 1
			do
				local shop_tab = Instance.new("TextButton")
				shop_tab.Text = "Shop"
				shop_tab.Size = UDim2.new(0.5, -4, 0, 36)
				local function _22()
					return tab_color(tab == "Shop")
				end
				rivet_follow(shop_tab, "BackgroundColor3", _22, rivet_shows[1])
				shop_tab.TextColor3 = LIGHT
				shop_tab.TextScaled = true
				shop_tab.Font = Enum.Font.BuilderSansBold
				do
					do
						local _23 = Instance.new("UICorner")
						_23.CornerRadius = UDim.new(0, 8)
						_23.Parent = shop_tab
					end
				end
				shop_tab.Parent = frame____
				shop_tab.Activated:Connect(rivet_thread("`on` at main.rivet:403", function()
					tab = "Shop"
					rivet_show(rivet_shows[1])
				end, true))
				local board_tab = Instance.new("TextButton")
				board_tab.Text = "Board"
				board_tab.Position = UDim2.new(0.5, 4, 0, 0)
				board_tab.Size = UDim2.new(0.5, -4, 0, 36)
				local function _24()
					return tab_color(tab == "Board")
				end
				rivet_follow(board_tab, "BackgroundColor3", _24, rivet_shows[1])
				board_tab.TextColor3 = LIGHT
				board_tab.TextScaled = true
				board_tab.Font = Enum.Font.BuilderSansBold
				do
					do
						local _25 = Instance.new("UICorner")
						_25.CornerRadius = UDim.new(0, 8)
						_25.Parent = board_tab
					end
				end
				board_tab.Parent = frame____
				board_tab.Activated:Connect(rivet_thread("`on` at main.rivet:417", function()
					tab = "Board"
					rivet_show(rivet_shows[1])
				end, true))
				local frame_____ = Instance.new("Frame")
				local function _26()
					return tab == "Shop"
				end
				rivet_follow(frame_____, "Visible", _26, rivet_shows[1])
				frame_____.Position = UDim2.new(0, 0, 0, 44)
				frame_____.Size = UDim2.new(1, 0, 1, -44)
				frame_____.BackgroundTransparency = 1
				do
					do
						local _27 = Instance.new("UIListLayout")
						_27.Padding = UDim.new(0, 8)
						_27.SortOrder = Enum.SortOrder.LayoutOrder
						_27.Parent = frame_____
					end
					do
						for _, helper in helpers() do
							shop_row(helper).Parent = frame_____
						end
					end
					local sharpen_button = Instance.new("TextButton")
					local function _28()
						return `Sharpen the hammer: {short(hammer_price(Workshop.record.hammer))}`
					end
					rivet_follow(sharpen_button, "Text", _28, rivet_shows[6])
					sharpen_button.Size = UDim2.new(1, 0, 0, 44)
					sharpen_button.LayoutOrder = 1000
					local function _29()
						return pay_color(hammer_price(Workshop.record.hammer))
					end
					rivet_follow(sharpen_button, "BackgroundColor3", _29, rivet_shows[5], rivet_shows[6])
					sharpen_button.TextColor3 = LIGHT
					sharpen_button.TextScaled = true
					sharpen_button.Font = Enum.Font.BuilderSansBold
					do
						do
							local _30 = Instance.new("UICorner")
							_30.CornerRadius = UDim.new(0, 8)
							_30.Parent = sharpen_button
						end
					end
					sharpen_button.Parent = frame_____
					sharpen_button.Activated:Connect(rivet_thread("`on` at main.rivet:442", function()
						remote_sharpen:FireServer()
					end, true))
				end
				frame_____.Parent = frame____
				local frame______ = Instance.new("Frame")
				local function _31()
					return tab == "Board"
				end
				rivet_follow(frame______, "Visible", _31, rivet_shows[1])
				frame______.Position = UDim2.new(0, 0, 0, 44)
				frame______.Size = UDim2.new(1, 0, 1, -44)
				frame______.BackgroundColor3 = PANEL
				frame______.BackgroundTransparency = 0.1
				do
					do
						local _32 = Instance.new("UICorner")
						_32.CornerRadius = UDim.new(0, 8)
						_32.Parent = frame______
					end
					do
						local _33 = Instance.new("UIListLayout")
						_33.Padding = UDim.new(0, 6)
						_33.SortOrder = Enum.SortOrder.LayoutOrder
						_33.Parent = frame______
					end
					local function _34()
						for i = 1, #board do
							local entry = board[i] or rivet_past_end(board, i)
							do
								local _35 = Instance.new("TextLabel")
								_35.Text = `{i}.  {entry.name}    {short(entry.made)}`
								_35.Size = UDim2.new(1, 0, 0, 36)
								_35.LayoutOrder = i
								_35.BackgroundTransparency = 1
								_35.TextColor3 = if i == 1 then BRASS else LIGHT
								_35.TextScaled = true
								_35.Parent = frame______
							end
						end
					end
					rivet_remake(frame______, _34, rivet_shows[2])
					local function _36()
						if #board == 0 then
							do
								local _37 = Instance.new("TextLabel")
								_37.Text = "Nobody has made a gear yet"
								_37.Size = UDim2.new(1, 0, 0, 36)
								_37.BackgroundTransparency = 1
								_37.TextColor3 = LIGHT
								_37.TextScaled = true
								_37.Parent = frame______
							end
						end
					end
					rivet_remake(frame______, _36, rivet_shows[2])
				end
				frame______.Parent = frame____
			end
			frame____.Parent = screengui
		end
		screengui.Parent = gui
		UserInputService.InputBegan:Connect(rivet_thread("`on` at main.rivet:481", function(input, typing)
			if not typing and input.KeyCode == Enum.KeyCode.F then
				remote_strike:FireServer()
			end
		end, true))
	end
	_8()
end
return nil
