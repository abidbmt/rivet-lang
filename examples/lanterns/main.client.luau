--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread
do
	local map, files, shift = "1 0 415 63 416 64 417 65 418 64 419 66 420 64 421 67 422 64 423 68 424 64 425 63 426 72 427 73 428 74 429 73 430 75 431 73 432 76 433 73 434 77 435 73 436 72 437 82 438 83 439 84 440 83 441 85 442 83 443 86 444 83 445 82 446 123 447 124 448 123 449 226 450 227 451 229 452 230 454 231 455 232 456 233 457 234 458 235 463 229 464 264 465 265 466 266 467 267 468 272 469 273 470 274 471 273 472 275 473 273 474 276 475 273 476 277 477 273 478 272 479 497 480 498 481 499 482 500 483 499 484 501 489 502 490 501 491 504 492 501 493 506 494 501 495 499 496 498 497 510 498 511 499 512 503 513 504 514 505 515 506 516 510 517 511 518 512 519 513 520 514 521 520 523 521 524 523 526 524 524 525 529 527 530 528 531 535 532 539 534 541 535 545 536 546 537 547 538 548 539 549 540 550 541 551 542 552 543 553 534 555 545 557 546 558 547 559 548 560 549 561 550 562 551 563 552 564 553 565 545 567 557 573 558 578 559 579 560 580 561 581 562 582 563 583 564 584 565 585 566 586 567 587 568 588 569 594 559 595 571 596 572 597 573 598 574 599 575 603 576 604 577 605 578 606 579 607 580 613 571 614 582 615 583 616 584 618 586 623 587 624 588 625 589 626 590 628 586 630 557 631 594 632 595 636 596 640 597 641 598 642 599 643 600 644 601 645 602 646 603 647 604 653 594 655 532 659 0", {"rules.rivet", 0, "keeper.rivet", 214, "look.rivet", 260, "meadow.rivet", 279, "lanterns.rivet", 347, "screen.rivet", 491, "main.rivet", 607}, debug.info(1, "l") - 6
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
	rivet_set(), -- Keeper.hue
	rivet_set(), -- Keeper.hues
	rivet_set(), -- Keeper.lit
	rivet_set(), -- Keeper.released
	rivet_set(), -- Keeper.sparks
	rivet_set(), -- the entries of every [Hue: bool]
}
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_pick_hue = rivet_remotes:WaitForChild("pick_hue")
local remote_release = rivet_remotes:WaitForChild("release")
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
local Keeper = rivet_mine("Keeper", function()
	return {sparks = 20, hues = {["Gold"] = true}, hue = "Gold", released = 0, lit = 0}
end, {
	{"sparks", "int", nil},
	{"hues", {key = {cases = {Gold = true, Rose = true, Jade = true, Sky = true}}, map = "bool"}, nil},
	{"hue", {cases = {Gold = true, Rose = true, Jade = true, Sky = true}}, nil},
	{"released", "int", nil},
	{"lit", "int", nil},
}, rivet_shows[2], rivet_shows[3], rivet_shows[4], rivet_shows[5], rivet_shows[6], rivet_shows[7])
local function hue_name(hue)
	if hue == "Gold" then
		return "Gold"
	elseif hue == "Rose" then
		return "Rose"
	elseif hue == "Jade" then
		return "Jade"
	else
		return "Sky"
	end
end
local function hue_price(hue)
	if hue == "Gold" then
		return 0
	elseif hue == "Rose" then
		return 20
	elseif hue == "Jade" then
		return 40
	else
		return 80
	end
end
local function hue_needs(hue)
	if hue == "Gold" or hue == "Rose" then
		return 0
	elseif hue == "Jade" then
		return 2
	else
		return 5
	end
end
local function glow_title(lit)
	return if lit < 3 then "Ember" else if lit < 10 then "Glow" else if lit < 30 then "Beacon" else "Star"
end
local note = ""
local notes = 0
local function tell(text)
	note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note = notes
	task.delay(5, rivet_thread("`after` at keeper.rivet:19", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end))
end
remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell))
local PANEL = Color3.fromRGB(24, 26, 44)
local GOLD = Color3.fromRGB(255, 196, 92)
local LIGHT = Color3.fromRGB(240, 236, 226)
local GREY = Color3.fromRGB(86, 88, 104)
local function hue_color(hue)
	if hue == "Gold" then
		return Color3.fromRGB(255, 176, 64)
	elseif hue == "Rose" then
		return Color3.fromRGB(255, 110, 140)
	elseif hue == "Jade" then
		return Color3.fromRGB(90, 220, 150)
	else
		return Color3.fromRGB(110, 170, 255)
	end
end
local function hue_text(hue)
	local keeper = Keeper.record
	if keeper.hue == hue then
		return `{hue_name(hue)} *`
	else
		local _1 = keeper.hues[hue]
		if _1 == nil then
			_1 = false
		end
		if _1 then
			return hue_name(hue)
		elseif keeper.released < hue_needs(hue) then
			return `{hue_name(hue)}: {hue_needs(hue)} lanterns`
		else
			return `{hue_name(hue)}: {hue_price(hue)}`
		end
	end
end
local function hue_button(hue, x)
	local button = Instance.new("TextButton")
	local function _2()
		return hue_text(hue)
	end
	rivet_follow(button, "Text", _2, rivet_shows[2], rivet_shows[3], rivet_shows[5], rivet_shows[7])
	button.Position = UDim2.new(x, 4, 0, 0)
	button.Size = UDim2.new(0.25, -8, 1, 0)
	button.BackgroundColor3 = hue_color(hue)
	local function _3()
		return if Keeper.record.hue == hue then 0 else 0.45
	end
	rivet_follow(button, "BackgroundTransparency", _3, rivet_shows[2])
	button.TextColor3 = PANEL
	button.TextScaled = true
	button.Font = Enum.Font.BuilderSansBold
	do
		do
			local _4 = Instance.new("UICorner")
			_4.CornerRadius = UDim.new(0, 8)
			_4.Parent = button
		end
	end
	button.Activated:Connect(rivet_thread("`on` at screen.rivet:32", function()
		remote_pick_hue:FireServer(hue)
	end))
	return button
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
		screengui.Name = "Lanterns"
		screengui.ResetOnSpawn = false
		do
			do
				local _6 = Instance.new("TextLabel")
				local function _7()
					return `{Keeper.record.sparks} sparks    {glow_title(Keeper.record.lit)}: {Keeper.record.lit} lit`
				end
				rivet_follow(_6, "Text", _7, rivet_shows[4], rivet_shows[6])
				_6.Position = UDim2.new(0, 16, 0, 16)
				_6.Size = UDim2.new(0, 380, 0, 32)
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
				_8.Text = "Walk into sparks to gather them. Click a lantern in the sky to light it"
				_8.Position = UDim2.new(0, 16, 0, 50)
				_8.Size = UDim2.new(0, 480, 0, 22)
				_8.BackgroundTransparency = 1
				_8.TextColor3 = LIGHT
				_8.TextStrokeTransparency = 0.6
				_8.TextScaled = true
				_8.TextXAlignment = Enum.TextXAlignment.Left
				_8.Parent = screengui
			end
			local frame = Instance.new("Frame")
			frame.Position = UDim2.new(0.5, -280, 1, -150)
			frame.Size = UDim2.new(0, 560, 0, 134)
			frame.BackgroundColor3 = PANEL
			frame.BackgroundTransparency = 0.15
			do
				do
					local _9 = Instance.new("UICorner")
					_9.CornerRadius = UDim.new(0, 12)
					_9.Parent = frame
				end
				local wish = Instance.new("TextBox")
				wish.Text = ""
				wish.PlaceholderText = `Write a wish, up to {60} letters`
				wish.ClearTextOnFocus = false
				wish.Position = UDim2.new(0, 12, 0, 12)
				wish.Size = UDim2.new(1, -184, 0, 50)
				wish.BackgroundColor3 = LIGHT
				wish.TextColor3 = PANEL
				wish.TextScaled = true
				do
					do
						local _10 = Instance.new("UICorner")
						_10.CornerRadius = UDim.new(0, 8)
						_10.Parent = wish
					end
				end
				wish.Parent = frame
				local send = Instance.new("TextButton")
				send.Text = `Release: {10}`
				send.Position = UDim2.new(1, -164, 0, 12)
				send.Size = UDim2.new(0, 152, 0, 50)
				local function _11()
					return if Keeper.record.sparks >= 10 then GOLD else GREY
				end
				rivet_follow(send, "BackgroundColor3", _11, rivet_shows[6])
				send.TextColor3 = PANEL
				send.TextScaled = true
				send.Font = Enum.Font.BuilderSansBold
				do
					do
						local _12 = Instance.new("UICorner")
						_12.CornerRadius = UDim.new(0, 8)
						_12.Parent = send
					end
				end
				send.Parent = frame
				send.Activated:Connect(rivet_thread("`on` at screen.rivet:91", function()
					remote_release:FireServer(wish.Text)
					wish.Text = ""
				end))
				local frame_ = Instance.new("Frame")
				frame_.Position = UDim2.new(0, 8, 0, 74)
				frame_.Size = UDim2.new(1, -16, 0, 48)
				frame_.BackgroundTransparency = 1
				do
					hue_button("Gold", 0).Parent = frame_
					hue_button("Rose", 0.25).Parent = frame_
					hue_button("Jade", 0.5).Parent = frame_
					hue_button("Sky", 0.75).Parent = frame_
				end
				frame_.Parent = frame
			end
			frame.Parent = screengui
			local textlabel = Instance.new("TextLabel")
			local function _13()
				return note
			end
			rivet_follow(textlabel, "Text", _13, rivet_shows[1])
			local function _14()
				return note ~= ""
			end
			rivet_follow(textlabel, "Visible", _14, rivet_shows[1])
			textlabel.Position = UDim2.new(0.5, -280, 1, -196)
			textlabel.Size = UDim2.new(0, 560, 0, 36)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.2
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true
			do
				do
					local _15 = Instance.new("UICorner")
					_15.CornerRadius = UDim.new(0, 8)
					_15.Parent = textlabel
				end
			end
			textlabel.Parent = screengui
		end
		screengui.Parent = gui
	end
	_5()
end
return nil
