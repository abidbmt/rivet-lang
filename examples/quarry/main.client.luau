--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 1289 421 1298 494 1314 3 1315 25 1316 26 1317 25 1318 27 1319 25 1320 28 1321 25 1322 29 1323 25 1324 30 1325 25 1326 31 1327 25 1328 3 1331 36 1332 3 1334 46 1335 47 1336 48 1337 47 1338 49 1339 47 1340 50 1341 47 1342 51 1343 47 1344 52 1345 47 1346 46 1348 57 1349 58 1352 57 1354 62 1355 63 1356 62 1358 115 1359 116 1361 118 1362 119 1365 122 1366 119 1368 130 1369 131 1370 130 1372 193 1373 194 1374 195 1375 196 1376 202 1378 205 1379 206 1380 207 1381 206 1382 208 1383 206 1384 209 1385 206 1386 210 1387 206 1388 211 1389 206 1390 212 1391 206 1392 205 1394 217 1395 218 1396 217 1398 274 1399 275 1405 276 1406 275 1408 403 1409 404 1411 406 1412 407 1414 408 1415 409 1417 411 1418 412 1419 413 1425 406 1426 567 1428 569 1429 570 1432 572 1433 573 1438 569 1440 583 1441 584 1444 585 1445 584 1446 586 1449 587 1450 586 1451 589 1454 584 1457 593 1458 594 1463 597 1464 598 1465 599 1466 598 1468 602 1469 603 1470 604 1471 603 1473 607 1475 608 1476 609 1482 611 1486 612 1489 613 1494 614 1495 615 1496 616 1497 617 1498 618 1499 619 1500 620 1501 621 1502 612 1505 624 1508 625 1513 626 1514 627 1515 628 1516 629 1517 630 1518 631 1519 632 1520 624 1523 635 1525 636 1526 637 1527 638 1528 639 1529 640 1530 641 1531 642 1532 643 1533 635 1536 646 1538 647 1543 648 1544 649 1546 650 1555 651 1556 652 1557 653 1559 654 1560 655 1567 646 1569 658 1570 659 1573 662 1577 663 1583 664 1588 665 1589 666 1590 667 1591 668 1592 669 1593 670 1595 671 1596 672 1603 662 1605 675 1608 676 1614 677 1619 678 1620 679 1621 680 1622 681 1623 682 1624 683 1625 684 1626 675 1629 611 1631 690 1632 691 1633 692 1634 693 1635 694 1637 696 1638 697 1641 698 1647 699 1656 700 1657 701 1658 702 1659 703 1660 704 1661 697 1665 691 1668 709 1669 710 1670 711 1671 712 1672 713 1674 715 1675 716 1678 717 1684 718 1693 719 1694 720 1695 721 1696 722 1697 723 1698 716 1702 710 1705 728 1706 729 1707 730 1708 731 1709 732 1711 734 1712 735 1715 736 1720 737 1721 738 1722 739 1723 740 1724 741 1725 742 1726 735 1730 729 1737 0", {"rules.rivet", 0, "look.rivet", 190, "quarry.rivet", 225, "rivet/note.rivet", 402, "miner.rivet", 416, "digging.rivet", 451, "screen.rivet", 575, "main.rivet", 746}, debug.info(1, "l") - 9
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

	-- On Roblox, a stop's first line (its Rivet place and message) is the
	-- error, which the Error Report counts by its text; the rest goes just
	-- before it as a structured warning, which the Report counts by its
	-- template. Off Roblox there is no LogService:Warn, and a stop is whole.
	local logs = nil

	pcall(function()
		local service = game:GetService("LogService")

		if service.Warn ~= nil then
			logs = service
		end
	end)

	local slow, begin, finish = {}, debug.profilebegin, debug.profileend

	-- The Developer Console's Luau heap names memory by this category.
	local setcategory, resetcategory = debug.setmemorycategory, debug.resetmemorycategory

	function rivet_thread(
		started: string,
		f: (...any) -> ...any,
		timed: boolean?,
		stopped: ((...any) -> ())?,
		heard: number?
	): (...any) -> ()
		return function(...)
			local t = 0

			if timed then
				if begin then
					begin(started)
				end

				t = os.clock()
			end

			if setcategory then
				setcategory(started)
			end

			local ok, message = xpcall(f, trace, ...)

			if setcategory then
				resetcategory()
			end

			if timed then
				local took = os.clock() - t

				if finish then
					finish()
				end

				if took > 0.004 and t - (slow[started] or -1000) >= 30 then
					slow[started] = t
					local ms = string.format("%.1f", took * 1000)

					if logs == nil or not pcall(logs.Warn, logs, "slow: the " .. started .. " ran {ms} ms in one go (a frame has 16.7 ms)", { ms = ms }) then
						warn(`slow: the {started} ran {ms} ms in one go (a frame has 16.7 ms)`)
					end
				end
			end

			if not ok then
				if stopped then
					-- A remote's client hears that it will get no value.
					pcall(stopped, ...)
				end

				local text = `{message}\n  in the {started}`
				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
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

local rivet_scope: { any }? = nil

type RivetSet = {
	list: { (any?, string?) -> () },
	live: { [(any?, string?) -> ()]: boolean },
	dead: number,
	one: ((any?, string?) -> ())?,
}

local function rivet_set(): RivetSet
	return { list = {}, live = {}, dead = 0, one = nil }
end

local function rivet_show_each(set: RivetSet, item: any?, field: string?)
	local list, live = set.list, set.live

	for j = 1, #list do
		local show = list[j]

		if live[show] then
			show(item, field)
		end
	end
end

-- Small enough that Luau writes it in place at -O2.
local function rivet_show(set: RivetSet, item: any?, field: string?)
	local one = set.one

	if one ~= nil then
		one(item, field)
	else
		rivet_show_each(set, item, field)
	end
end

-- What follows several of the changes runs once.
local function rivet_show_sets(item: any?, field: string?, ...: RivetSet)
	local ran = {}

	for i = 1, select("#", ...) do
		local set = select(i, ...)
		local list, live = set.list, set.live

		for j = 1, #list do
			local show = list[j]

			if live[show] and not ran[show] then
				ran[show] = true
				show(item, field)
			end
		end
	end
end

-- A set with one function runs it alone, with no walk.
local function rivet_join(sets: { RivetSet }, show: (any?, string?) -> ())
	for _, set in sets do
		table.insert(set.list, show)
		set.live[show] = true
		set.one = if #set.list - set.dead == 1 then show else nil
	end
end

local function rivet_leave(sets: { RivetSet }, show: (any?, string?) -> ())
	for _, set in sets do
		if set.live[show] then
			set.live[show] = nil
			set.dead += 1

			if set.dead * 2 > #set.list then
				local list = {}

				for _, f in set.list do
					if set.live[f] then
						table.insert(list, f)
					end
				end

				set.list = list
				set.dead = 0
			end

			set.one = nil

			if #set.list - set.dead == 1 then
				for _, f in set.list do
					if set.live[f] then
						set.one = f
					end
				end
			end
		end
	end
end

local function rivet_follow(instance: Instance, show: () -> (), ...: RivetSet)
	show()
	local sets = { ... }
	rivet_join(sets, show)

	local function stop()
		rivet_leave(sets, show)
	end

	-- A block that takes its Instance away stops it at once: Destroying may
	-- come later, after a change it can no longer read.
	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({ Disconnect = stop }, instance)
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

	rivet_join(sets, show)
	run()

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
local remote_opened = rivet_remotes:WaitForChild("opened")
local remote_input_Pick_swing = rivet_remotes:WaitForChild("input Pick.swing")

local rivet_touch_column: Frame? = nil

local function rivet_touch_button(text: string, binding: InputBinding)
	local column = rivet_touch_column

	if column == nil then
		local input = game:GetService("UserInputService")
		local player = game:GetService("Players").LocalPlayer

		local gui = player and player:WaitForChild("PlayerGui", math.huge)

		if gui == nil then
			return
		end

		local screen = Instance.new("ScreenGui")
		screen.Name = "Rivet touch"
		screen.ResetOnSpawn = false

		screen.Enabled = input.PreferredInput == Enum.PreferredInput.Touch

		input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
			screen.Enabled = input.PreferredInput == Enum.PreferredInput.Touch
		end)

		-- A column at the right, above Roblox's jump button, each button
		-- a seventh of the screen's height across.
		column = Instance.new("Frame")
		column.Name = "Buttons"
		column.AnchorPoint = Vector2.new(1, 1)
		column.Position = UDim2.new(1, -16, 0.6, 0)
		column.Size = UDim2.new(0.15, 0, 0.6, 0)
		column.SizeConstraint = Enum.SizeConstraint.RelativeYY
		column.BackgroundTransparency = 1
		local list = Instance.new("UIListLayout")
		list.VerticalAlignment = Enum.VerticalAlignment.Bottom
		list.HorizontalAlignment = Enum.HorizontalAlignment.Right
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Padding = UDim.new(0.03, 0)
		list.Parent = column
		column.Parent = screen
		screen.Parent = gui
		rivet_touch_column = column
	end

	local button = Instance.new("TextButton")
	button.Name = text
	button.Text = text
	button.LayoutOrder = -#column:GetChildren()
	button.Size = UDim2.new(1, 0, 1, 0)
	button.BackgroundColor3 = Color3.new(0, 0, 0)
	button.BackgroundTransparency = 0.45
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextScaled = true
	button.FontFace = Font.fromEnum(Enum.Font.GothamBold)
	local square = Instance.new("UIAspectRatioConstraint")
	square.Parent = button
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = button
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.15, 0)
	pad.PaddingRight = UDim.new(0.15, 0)
	pad.Parent = button
	button.Parent = column
	binding.UIButton = button
end

local function rivet_input(name: string, actions: { any })
	local context = Instance.new("InputContext")
	context.Name = name

	local out = {}

	for _, a in actions do
		local action = Instance.new("InputAction")
		action.Name = a[1]

		action.Type = Enum.InputActionType[a[2]]

		for _, keys in a[3] do
			local binding = Instance.new("InputBinding")

			for k, v in keys do
				binding[k] = v
			end

			binding.Parent = action
		end

		if a[4] ~= nil then
			local binding = Instance.new("InputBinding")
			binding.Name = "Touch"
			binding.Parent = action
			task.spawn(rivet_touch_button, a[4], binding)
		end

		action.Parent = context
		out[a[1]] = action

		local hears, remote = a[5], a[6]

		if remote ~= nil then
			if hears == "presses" then
				action.Pressed:Connect(function()
					remote:FireServer()
				end)
			elseif hears == "releases" then
				action.Released:Connect(function()
					remote:FireServer()
				end)
			elseif a[2] == "Bool" then
				action.StateChanged:Connect(function(v)
					remote:FireServer(v == true)
				end)
			else
				local last, waiting = -1, false

				local function send()
					waiting = false
					last = os.clock()
					remote:FireServer(action:GetState())
				end

				action.StateChanged:Connect(function()
					if waiting then
						return
					end

					local wait = last + 0.05 - os.clock()

					if wait <= 0 then
						send()
					else
						waiting = true
						task.delay(wait, send)
					end
				end)
			end
		end
	end

	context.Parent = game:GetService("ReplicatedStorage")
	return context, out
end

local rivet_aim_input = game:GetService("UserInputService")
local rivet_aim_taps = {}

local rivet_aim_dotted = false

local function rivet_aim_through(ray: Ray)
	local params = RaycastParams.new()
	local player = game:GetService("Players").LocalPlayer

	local character = player and player.Character

	if character ~= nil then
		params.FilterDescendantsInstances = { character }
	end

	local found = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)

	if found ~= nil then
		return { at = found.Position, part = found.Instance }
	end

	return { at = ray.Origin + ray.Direction * 1000, part = nil }
end

local function rivet_aim_now()
	local camera = workspace.CurrentCamera

	if rivet_aim_input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
		local mouse = rivet_aim_input:GetMouseLocation()
		return rivet_aim_through(camera:ViewportPointToRay(mouse.X, mouse.Y))
	end

	local size = camera.ViewportSize
	return rivet_aim_through(camera:ViewportPointToRay(size.X / 2, size.Y / 2))
end

local function rivet_aim_dot()
	if rivet_aim_dotted then
		return
	end

	rivet_aim_dotted = true
	local player = game:GetService("Players").LocalPlayer

	local gui = player and player:WaitForChild("PlayerGui", math.huge)

	if gui == nil then
		return
	end

	local screen = Instance.new("ScreenGui")
	screen.Name = "Rivet aim"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true

	screen.Enabled = rivet_aim_input.PreferredInput == Enum.PreferredInput.Gamepad

	rivet_aim_input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		screen.Enabled = rivet_aim_input.PreferredInput == Enum.PreferredInput.Gamepad
	end)

	local dot = Instance.new("Frame")
	dot.Name = "Dot"
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.Size = UDim2.fromOffset(8, 8)
	dot.BackgroundColor3 = Color3.new(1, 1, 1)
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = dot
	local edge = Instance.new("UIStroke")
	edge.Thickness = 1.5
	edge.Color = Color3.new(0, 0, 0)
	edge.Parent = dot
	dot.Parent = screen
	screen.Parent = gui
end

local function rivet_aims(context: InputContext, actions: { [string]: InputAction }, defs: { any })
	local out = {}
	local aims = {}

	local picked = nil

	local function shade()
		for _, a in aims do
			if a.button ~= nil then
				a.button.BackgroundTransparency = if a == (picked or aims[1]) then 0.1 else 0.45
			end
		end
	end

	for _, d in defs do
		local action = actions[d[1]]
		local text, hears, remote = d[2], d[3], d[4]
		local list = {}

		local pressed = {}

		function pressed.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })
			return c
		end

		out[d[1]] = pressed
		local tap = Instance.new("InputBinding")
		tap.Name = "Tap"
		tap.Type = Enum.InputBindingType.Scriptable
		tap.Parent = action
		local aim = { action = action, tap = tap }

		table.insert(aims, aim)

		action.Pressed:Connect(function()
			local t = rivet_aim_taps[action]
			rivet_aim_taps[action] = nil

			local where = if t ~= nil and os.clock() - t[2] < 0.5 then t[1] else rivet_aim_now()

			for _, h in table.clone(list) do
				if h[1].Connected then
					task.spawn(h[2], where)
				end
			end
		end)

		if remote ~= nil then
			if hears == "presses" then
				pressed:Connect(function(where)
					remote:FireServer(where.at, where.part)
				end)
			elseif hears == "releases" then
				action.Released:Connect(function()
					remote:FireServer()
				end)
			else
				pressed:Connect(function(where)
					remote:FireServer(true, where.at, where.part)
				end)

				action.Released:Connect(function()
					remote:FireServer(false)
				end)
			end
		end

		if text ~= nil then
			task.spawn(function()
				local holder = {}
				rivet_touch_button(text, holder)

				aim.button = holder.UIButton

				if aim.button ~= nil then
					aim.button.Activated:Connect(function()
						picked = aim
						shade()
					end)

					shade()
				end
			end)
		end
	end

	rivet_aim_input.TouchTapInWorld:Connect(function(position: Vector2, processed: boolean)
		local aim = picked or aims[1]

		if processed or aim == nil or not context.Enabled or not aim.action.Enabled then
			return
		end

		local camera = workspace.CurrentCamera
		rivet_aim_taps[aim.action] = { rivet_aim_through(camera:ScreenPointToRay(position.X, position.Y)), os.clock() }
		aim.tap:Fire(true)
		aim.tap:Fire(false)
	end)

	task.spawn(rivet_aim_dot)
	return out
end

local input_Pick, input_Pick_actions = rivet_input("Pick", {
	{ "swing", "Bool", { { KeyCode = Enum.KeyCode.MouseLeftButton }, { KeyCode = Enum.KeyCode.ButtonR2 } }, nil },
})

local input_Pick_aims = rivet_aims(input_Pick, input_Pick_actions, {
	{ "swing", nil, "presses", remote_input_Pick_swing },
})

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

		rivet_show_sets(nil, nil, table.unpack(shows))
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

local function rivet_show_Ore(value: number)
	if value == 0 then
		return "Stone"
	elseif value == 1 then
		return "Copper"
	elseif value == 2 then
		return "Iron"
	elseif value == 3 then
		return "Silver"
	elseif value == 4 then
		return "Gold"
	else
		return "Crystal"
	end
end

local function Ore_toughness(self: number)
	if self == 0 then
		return 3
	elseif self == 1 then
		return 5
	elseif self == 2 then
		return 8
	elseif self == 3 then
		return 12
	elseif self == 4 then
		return 18
	else
		return 30
	end
end

local function Ore_all()
	return {0, 1, 2, 3, 4, 5}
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

	for _, ore: number in Ore_all() do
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

	task.delay(4, rivet_thread("`after` at rivet/note.rivet:9", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local news: string = ""

local function opened(who: string, label: string)
	news = who .. " opened the " .. label
	rivet_show(rivet_shows[2])

	task.delay(6, rivet_thread("`after` at digging.rivet:121", function()
		news = ""
		rivet_show(rivet_shows[2])
	end, true))
end

remote_opened.OnClientEvent:Connect(rivet_thread("remote `opened`", opened, true))

local function rock_text(rock_)
	local rock_hits: number = rivet_Rock_hits(rock_)

	if rock_hits <= 0 then
		return "growing back"
	else
		local gate_ = shut_by(rock_)

		if gate_ ~= nil then
			return rivet_show_Ore(rivet_Rock_ore(rock_)) .. ", past the " .. rivet_Gate_label(gate_)
		else
			local rock_ore__: number = rivet_Rock_ore(rock_)
			return `{rivet_show_Ore(rock_ore__)}  {rock_hits}/{Ore_toughness(rock_ore__)}`
		end
	end
end

local function gate_text(gate_)
	local gate_paid: number = rivet_Gate_paid(gate_)
	local gate_cost: number = rivet_Gate_cost(gate_)
	return if gate_paid >= gate_cost then rivet_Gate_label(gate_) .. ": open" else `{rivet_Gate_label(gate_)}: {gate_paid} of {gate_cost} coins`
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
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:34")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Quarry"
		screengui.ResetOnSpawn = false

		do
			local _3 = Instance.new("TextLabel")

			local function _4()
				_3.Text = `{short(Miner.record.coins)} coins    {title(Miner.record.mined)}    pick {Miner.record.pick}`
			end

			rivet_follow(_3, _4, rivet_shows[4], rivet_shows[5], rivet_shows[6])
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
				_5.Text = `Bag {bag_count(Miner.record.bag)} of {bag_size(Miner.record.pick)}, a strike takes {power(Miner.record.pick)}`
			end

			rivet_follow(_5, _6, rivet_shows[3], rivet_shows[6], rivet_shows[7])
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
			pick_button.Text = pick_text()
		end

		rivet_follow(pick_button, _8, rivet_shows[6])
		pick_button.Position = UDim2.new(0.5, -110, 1, -76)
		pick_button.Size = UDim2.new(0, 220, 0, 56)

		local function _9()
			if pick_ready() then
				pick_button.BackgroundColor3 = GOLD
			else
				pick_button.BackgroundColor3 = GREY
			end
		end

		rivet_follow(pick_button, _9, rivet_shows[4], rivet_shows[6])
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

		pick_button.Activated:Connect(rivet_thread("`on` at screen.rivet:83", function()
			remote_buy_pick:FireServer()
		end, true))

		local textlabel = Instance.new("TextLabel")
		textlabel.AutoLocalize = false
		textlabel.RichText = true

		local function _11()
			textlabel.Text = note
		end

		rivet_follow(textlabel, _11, rivet_shows[1])

		local function _12()
			textlabel.Visible = note ~= ""
		end

		rivet_follow(textlabel, _12, rivet_shows[1])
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
				_14.Text = news
			end

			rivet_follow(_14, _15, rivet_shows[2])

			local function _16()
				_14.Visible = news ~= ""
			end

			rivet_follow(_14, _16, rivet_shows[2])
			_14.Position = UDim2.new(0.5, -260, 0, 16)
			_14.Size = UDim2.new(0, 520, 0, 40)
			_14.BackgroundTransparency = 1
			_14.TextColor3 = OPEN
			_14.TextStrokeTransparency = 0.3
			_14.TextScaled = true
			_14.Font = Enum.Font.BuilderSansBold
			_14.Parent = screengui
		end

		screengui.Parent = gui

		rivet_tag_signal("Rock", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:115", function(rock_)
			local billboardgui = Instance.new("BillboardGui")
			billboardgui.Size = UDim2.new(0, 150, 0, 30)
			billboardgui.StudsOffset = Vector3.new(0, 4, 0)
			billboardgui.MaxDistance = 70

			do
				do
					local _17 = Instance.new("TextLabel")

					local function _18()
						_17.Text = rock_text(rock_)
					end

					rivet_follow(_17, _18, rivet_shows[8], rivet_shows[9], rivet_shows[10], rivet_shows[11], rivet_shows[12], rivet_shows[13])

					local function _19()
						if rivet_Rock_hits(rock_) > 0 then
							_17.TextColor3 = ore_color(rivet_Rock_ore(rock_))
						else
							_17.TextColor3 = GREY
						end
					end

					rivet_follow(_17, _19, rivet_shows[8], rivet_shows[9])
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

		rivet_tag_signal("Gate", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:134", function(gate_)
			local billboardgui_ = Instance.new("BillboardGui")
			billboardgui_.Size = UDim2.new(0, 260, 0, 36)
			billboardgui_.StudsOffset = Vector3.new(0, 8, 0)
			billboardgui_.MaxDistance = 120

			do
				do
					local _20 = Instance.new("TextLabel")

					local function _21()
						_20.Text = gate_text(gate_)
					end

					rivet_follow(_20, _21, rivet_shows[11], rivet_shows[12], rivet_shows[13])

					local function _22()
						if rivet_Gate_paid(gate_) >= rivet_Gate_cost(gate_) then
							_20.TextColor3 = OPEN
						else
							_20.TextColor3 = GOLD
						end
					end

					rivet_follow(_20, _22, rivet_shows[12], rivet_shows[13])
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

		rivet_tag_signal("Cart", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:153", function(cart_)
			local billboardgui__ = Instance.new("BillboardGui")
			billboardgui__.Size = UDim2.new(0, 220, 0, 32)
			billboardgui__.StudsOffset = Vector3.new(0, 4, 0)
			billboardgui__.MaxDistance = 120

			do
				do
					local _23 = Instance.new("TextLabel")

					local function _24()
						_23.Text = `Sell ore: {rivet_Cart_rate(cart_)}%`
					end

					rivet_follow(_23, _24, rivet_shows[14])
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
	end

	_2()
end

return {
	["rules"] = {
		power = power,
		pick_price = pick_price,
		bag_size = bag_size,
		bag_count = bag_count,
		title = title,
		Ore = {
			Stone = 0,
			Copper = 1,
			Iron = 2,
			Silver = 3,
			Gold = 4,
			Crystal = 5,
			toughness = Ore_toughness,
			all = Ore_all,
		},
	},
	["look"] = {
		ore_color = ore_color,
		short = short,
	},
	["quarry"] = {
		shut_by = shut_by,
	},
}
