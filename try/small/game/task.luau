local rivet_require = require local rivet_s = require("./server") local rivet_sides = require("./players")(rivet_s, { ping = 0.05, loss = 0, pause = 0, most = 8, verbose = false, client = require("./client"), packages = nil }) local game, Instance, workspace, task, os, typeof, type, print, warn, debug, tick, time, Vector3, Vector2, CFrame, Color3, BrickColor, UDim, UDim2, Enum, NumberRange, NumberSequence, NumberSequenceKeypoint, ColorSequence, ColorSequenceKeypoint, TweenInfo, PhysicalProperties, Rect, User, DateTime, InstanceHandle, Random, require, Ray, RaycastParams, OverlapParams, Region3, Region3int16, Vector3int16, Vector2int16, Axes, Faces, Font, Content, SharedTable, CatalogSearchParams, Path2DControlPoint, FloatCurveKey, RotationCurveKey, ValueCurveKey, getfenv, setfenv, settings, UserSettings, stats, wait, delay, spawn, elapsedTime, version, PathWaypoint, DockWidgetPluginGuiInfo, SecurityCapabilities, PluginDrag, CellId, AdReward, printidentity, PluginManager, ypcall, ElapsedTime, Stats, Version, Wait, Delay, Spawn, Game, Workspace, utf8, _G, shared, pcall, xpcall, getmetatable, coroutine = rivet_s.game, rivet_s.Instance, rivet_s.workspace, rivet_s.task, rivet_s.os, rivet_s.typeof, rivet_s.type, rivet_s.print, rivet_s.warn, rivet_s.debug, rivet_s.tick, rivet_s.time, rivet_s.Vector3, rivet_s.Vector2, rivet_s.CFrame, rivet_s.Color3, rivet_s.BrickColor, rivet_s.UDim, rivet_s.UDim2, rivet_s.Enum, rivet_s.NumberRange, rivet_s.NumberSequence, rivet_s.NumberSequenceKeypoint, rivet_s.ColorSequence, rivet_s.ColorSequenceKeypoint, rivet_s.TweenInfo, rivet_s.PhysicalProperties, rivet_s.Rect, rivet_s.User, rivet_s.DateTime, rivet_s.InstanceHandle, rivet_s.Random, rivet_s.require, rivet_s.Ray, rivet_s.RaycastParams, rivet_s.OverlapParams, rivet_s.Region3, rivet_s.Region3int16, rivet_s.Vector3int16, rivet_s.Vector2int16, rivet_s.Axes, rivet_s.Faces, rivet_s.Font, rivet_s.Content, rivet_s.SharedTable, rivet_s.CatalogSearchParams, rivet_s.Path2DControlPoint, rivet_s.FloatCurveKey, rivet_s.RotationCurveKey, rivet_s.ValueCurveKey, rivet_s.getfenv, rivet_s.setfenv, rivet_s.settings, rivet_s.UserSettings, rivet_s.stats, rivet_s.wait, rivet_s.delay, rivet_s.spawn, rivet_s.elapsedTime, rivet_s.version, rivet_s.PathWaypoint, rivet_s.DockWidgetPluginGuiInfo, rivet_s.SecurityCapabilities, rivet_s.PluginDrag, rivet_s.CellId, rivet_s.AdReward, rivet_s.printidentity, rivet_s.PluginManager, rivet_s.ypcall, rivet_s.ElapsedTime, rivet_s.Stats, rivet_s.Version, rivet_s.Wait, rivet_s.Delay, rivet_s.Spawn, rivet_s.Game, rivet_s.Workspace, rivet_s.utf8, rivet_s._G, rivet_s.shared, rivet_s.pcall, rivet_s.xpcall, rivet_s.getmetatable, rivet_s.coroutine return rivet_s.run(function() local rivet_program = function(game, Instance, InstanceHandle, rivet_play) --!nocheck
--!nolint
--!optimize 1
-- Written by Rivet from main.rivet and its tests on Roblox at -O1. Edit the Rivet file, not this one.
local function rivet_shown(v: any, how: string): string
	if string.sub(how, 1, 1) == "R" then
		local bar = string.find(how, "|", 1, true) :: number

		if type(v) == "table" then
			return `Err({rivet_shown(v[2], string.sub(how, bar + 1))})`
		end

		return `Ok({rivet_shown(v, string.sub(how, 2, bar - 1))})`
	elseif how == "u" then
		return ""
	elseif v == nil then
		return "nil"
	elseif string.sub(how, 1, 1) == "e" then
		return "." .. string.split(string.sub(how, 2), ",")[v + 1]
	elseif how == "s" then
		return string.format("%q", v)
	elseif how == "v" then
		return `Vector3({v.X}, {v.Y}, {v.Z})`
	end

	return tostring(v)
end

local function rivet_expect(at: string, what: string, l: any?, r: any?, lhow: string?, rhow: string?): never
	local text = `{at}: {what}`

	if lhow ~= nil then
		text ..= `\n  left:  {rivet_shown(l, lhow)}\n  right: {rivet_shown(r, rhow :: string)}`
	end

	error({ rivet_expect = text }, 0)
end

local Players = game:GetService("Players")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i + 0} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 573 11 574 12 575 13 578 16 579 17 580 18 582 20 583 21 584 22 585 23 590 27 591 29 592 30 593 31 594 32 595 33 601 75 602 76 604 80 605 81 608 84 609 85 615 86 616 85 618 89 619 90 620 89 622 94 623 95 624 94 626 100 627 101 628 102 629 101 631 107 632 108 633 107 635 112 636 113 637 112 639 116 640 117 642 121 643 122 644 123 645 124 646 125 647 124 649 204 650 212 651 213 652 212 653 214 654 212 655 215 656 212 657 216 658 212 659 204 662 222 663 223 664 222 665 224 666 222 667 225 668 222 669 226 670 222 671 204 673 320 674 328 675 329 678 320 679 333 682 341 683 353 684 341 687 357 691 362 692 363 693 364 696 367 697 368 698 367 700 373 701 374 702 375 705 378 706 379 707 380 708 381 710 383 711 384 714 387 715 384 717 391 718 392 719 393 720 394 721 393 723 397 724 407 730 408 731 407 733 413 734 414 735 415 736 416 737 417 738 418 740 420 741 421 742 422 745 423 746 424 749 427 750 428 752 430 753 431 754 432 759 437 764 438 765 439 769 443 770 444 771 443 772 446 773 443 774 439 776 467 777 468 778 469 779 470 780 471 781 472 782 473 784 752 785 753 786 752 788 757 789 758 790 762 791 763 792 764 793 765 794 766 795 767 796 769 800 770 801 771 803 772 808 771 810 769 811 775 815 776 816 775 818 812 819 829 820 812 823 834 824 835 825 836 827 837 830 1471 831 1472 832 1471 834 1707 842 1708 848 1709 853 1710 858 1711 859 1713 863 1714 871 1713 873 1717 874 1718 875 1719 878 0", {"rivet/prelude.rivet", 0, "watched.rivet", 26, "rivet/laws.rivet", 34, "rivet/sound.rivet", 126, "main.rivet", 1683}, debug.info(1, "l") - 48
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

	-- The framework's lines are its own: a stop names the game's.
	local function framework(at: string): boolean
		return string.find(at, "^rivet[/.]") ~= nil
	end

	local function trace(message: any): string
		local out = {}
		local first = nil
		local level = 2

		while true do
			local s, l, name, f = debug.info(level, "slnf")

			if s == nil then
				break
			end

			local at = s == source and place(l)

			if at and not framework(at) then
				first = first or at

				-- Luau wrote a small function into the one that calls it when
				-- the line comes before the function named.
				local how = if l < debug.info(f, "l") then "called in" else "in"
				table.insert(out, if name ~= "" then `  at {at}, {how} {name}` else `  at {at}`)
			end

			level += 1
		end

		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)

			if at and first and framework(at) then
				at = first
			end

			return if at then `{at}: ` else nil
		end)

		-- What Roblox itself refuses comes without a place.
		if first and not string.find(text, "^%S+:%d+: ") then
			text = `{first}: {text}`
		end

		table.insert(out, 1, text)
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

	-- When each was last told of, and how long it had run. Told of again half a minute later, or at once
	-- when it runs twice as long: one of 5 ms would hide one of 80.
	local slow, longest = {}, {}
	local begin, finish = debug.profilebegin, debug.profileend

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

				if took > 0.004 and (t - (slow[started] or -1000) >= 30 or took > 2 * longest[started]) then
					slow[started], longest[started] = t, took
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

local function rivet_run(f: (...any) -> (), ...)
	local ok, message = pcall(f, ...)

	if not ok then
		task.spawn(error, message, 0)
	end
end

local rivet_tied = 0
local rivet_lives = {}
rivet_lives.__index = rivet_lives
local rivet_weak = { __mode = "k" }

local function rivet_untie(item: any)
	if type(item) == "thread" then
		if not pcall(task.cancel, item) then
			task.defer(task.cancel, item)
		end
	elseif type(item) == "function" then
		task.spawn(item)
	else
		item:Disconnect()
	end
end

local function rivet_tie<T>(item: T, life: any): T
	local items = life.items

	if items == true then
		rivet_untie(item)

		if type(item) == "thread" then
			return coroutine.create(function() end) :: any
		end

		return item
	end

	if not items then
		if type(item) ~= "thread" then
			local a = life.a

			if not a then
				life.a = item
				return item
			end

			local b = life.b

			if not b then
				if a ~= item then
					life.b = item
				end

				return item
			elseif b == item then
				return item
			elseif a == item then
				life.a, life.b = b, item
				return item
			end
		end

		items = {}
		life.items = items
		local a, b = life.a, life.b

		if a then
			rivet_tied += 1
			items[a] = rivet_tied
			life.a = false
		end

		if b then
			rivet_tied += 1
			items[b] = rivet_tied
			life.b = false
		end
	end

	rivet_tied += 1

	if type(item) == "thread" then
		local threads = life.threads

		if not threads then
			threads = setmetatable({}, rivet_weak)
			life.threads = threads
		end

		threads[item] = rivet_tied
	else
		items[item] = rivet_tied
	end

	return item
end

local function rivet_loose(life: any, item: any)
	local items = life.items

	if items then
		if items ~= true then
			items[item] = nil
		end
	elseif life.a == item then
		life.a, life.b = life.b, false
	elseif life.b == item then
		life.b = false
	end
end

local function rivet_last_first(x: any, y: any): boolean
	return x[1] > y[1]
end

local function rivet_life_end(life: any)
	local items = life.items

	if items == true then
		return
	end

	life.items = true
	local up = life.up

	if up then
		if getmetatable(up) == rivet_lives then
			rivet_loose(up, life)
		else
			up:Disconnect()
		end
	end

	if not items then
		local a, b = life.a, life.b

		if b then
			if type(b) == "table" then
				b:Disconnect()
			else
				rivet_untie(b)
			end
		end

		if a then
			if type(a) == "table" then
				a:Disconnect()
			else
				rivet_untie(a)
			end
		end

		return
	end

	local ending = {}

	for item, n in items do
		table.insert(ending, { n, item })
	end

	local threads = life.threads

	if threads then
		for thread, n in threads do
			table.insert(ending, { n, thread })
		end
	end

	table.sort(ending, rivet_last_first)

	for _, e in ending do
		rivet_untie(e[2])
	end
end

rivet_lives.Disconnect = rivet_life_end

function rivet_lives.Connect(life: any, f: () -> ()): any
	rivet_tie(f, life)

	return {
		Disconnect = function()
			rivet_loose(life, f)
		end,
	}
end

local function rivet_life(within: any?): any
	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	if within == nil then
		return life
	end

	if getmetatable(within) == rivet_lives then
		life.up = within
		rivet_tie(life, within)
	else
		life.up = within.Destroying:Connect(function()
			rivet_life_end(life)
		end)
	end

	return life
end

local function rivet_template(item: any): Instance
	local t = item.template

	if t == nil and item.of ~= nil then
		-- A model that has only begun to reach a player would be copied in
		-- part. A server that runs one task never counts as loaded.
		if game:GetService("RunService"):IsClient() and not game:IsLoaded() then
			game.Loaded:Wait()
		end

		local all = game:GetService("ReplicatedStorage"):WaitForChild("Rivet")
		t = all:WaitForChild(item.of):WaitForChild(item.name)
		item.template = t
	elseif t == nil then
		t = Instance.new(item.class)
		t.Name = item.name

		if item.class == "Animation" then
			t.AnimationId = item.id
		else
			t.SoundId = item.id

			for k, v in item.props do
				t[k] = v
			end
		end

		item.template = t
	end

	return t
end

local function rivet_animator(x: Instance, ...): Animator
	if x:IsA("Animator") then
		return x
	end

	local holder = x

	if x:IsA("Model") then
		holder = x:FindFirstChildOfClass("Humanoid") or x:FindFirstChildOfClass("AnimationController")

		if holder == nil then
			error(`{x:GetFullName()} has no Humanoid or AnimationController to play an animation`, 3)
		end
	end

	local a = holder:FindFirstChildOfClass("Animator")

	if a == nil then
		if game:GetService("RunService"):IsClient() then
			error(`{holder:GetFullName()} has no Animator yet: the server makes it`, 3)
		end

		a = Instance.new("Animator")
		a.Parent = holder
	end

	return a
end

local rivet_held = setmetatable({}, { __mode = "k" })
local rivet_voices = setmetatable({}, { __mode = "k" })

local function rivet_asset(item: any, x: Instance, ...): any
	local held = rivet_held[x]

	if held == nil then
		held = {}
		rivet_held[x] = held

		x.Destroying:Connect(function()
			rivet_held[x] = nil
		end)
	end

	local v = held[item]

	if v == nil then
		if item.class == "Animation" then
			v = rivet_animator(x):LoadAnimation(rivet_template(item))

			for k, value in item.props do
				v[k] = value
			end
		else
			v = rivet_template(item):Clone()
			v.Parent = x
			rivet_voices[v] = {}
		end

		held[item] = v
	end

	return v
end

local function rivet_sound_play(s: Sound)
	local copies = rivet_voices[s]

	if copies == nil or not s.IsPlaying or s.Looped then
		s:Play()
		return
	end

	local copy = s:Clone()
	copy.TimePosition = 0
	copy.Parent = s.Parent
	copies[copy] = true

	copy.Ended:Once(function()
		copies[copy] = nil
		copy:Destroy()
	end)

	copy:Play()
end

local function rivet_sound_stop(s: Sound)
	s:Stop()
	local copies = rivet_voices[s]

	if copies ~= nil then
		for copy in copies do
			copy:Destroy()
		end

		table.clear(copies)
	end
end

local asset_Sounds = {
	jump = { name = "jump", class = "Sound", id = "rbxasset://sounds/action_jump.mp3", props = {} },
	hum = { name = "hum", class = "Sound", id = "rbxassetid://100000001", props = {} },
}

local world_clock

local function every(seconds: number, turn, life)
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`)
	end

	task.spawn(rivet_tie(coroutine.create(rivet_thread("`spawn` at rivet/prelude.rivet:16", function()
		local start_: number = os.clock()
		local n: number = 1

		while true do
			task.wait(start_ + n * seconds - os.clock())
			rivet_run(turn)
			n = math.max(n + 1, (os.clock() - start_) // seconds + 1)
		end
	end)), life))
end

local function test()
	workspace:SetAttribute("KeepsMoments", true)
	workspace:SetAttribute("Version", "small-1335")
	local ana = rivet_play.join("Ana", nil)
	task.wait(360000)
	local _1, _2 = "\"ScreenGui\" \"UIListLayout\" \"UIGridLayout\" \"UITableLayout\" \"UIPageLayout\" \"UIPadding\" \"UIScale\" \"UISizeConstraint\" \"UITextSizeConstraint\" \"UIAspectRatioConstraint\" \"UIFlexItem\" \"UIStroke\" \"UIGradient\" \"UICorner\" \"TextLabel\" \"TextButton\" \"TextBox\" \"ImageLabel\" \"ImageButton\" \"ScrollingFrame\" \"CanvasGroup\" \"InputActionLabel\" Enum.ApplyStrokeMode Enum.AspectType Enum.AutomaticSize Enum.DominantAxis Enum.FillDirection Enum.Font Enum.FontStyle Enum.FontWeight Enum.HorizontalAlignment Enum.ItemLineAlignment Enum.PreferredTextSize Enum.ScaleType Enum.ScreenInsets Enum.ScrollBarInset Enum.ScrollingDirection Enum.SizeConstraint Enum.SortOrder Enum.StartCorner Enum.TextTruncate Enum.UIFlexAlignment Enum.UIFlexMode Enum.VerticalAlignment Enum.ZIndexBehavior  Enum.UserInputType Enum.UserInputState", ""
	if not (_1 ~= _2) then rivet_expect("watched.rivet:7", "expect(names != \"\")", _1, _2, "s", "s") end
	local _3, _4 = ana.Name, ""
	if not (_3 ~= _4) then rivet_expect("watched.rivet:7", "expect(ana.Name != \"\")", _3, _4, "s", "s") end
end

local usual: {any} = {9.81, 1}
local held = nil

local function laws_are(of)
	held = of
end

local function laws()
	local of = held

	if of == nil then
		return usual
	end

	return of()
end

local function gravity()
	return math.max(laws()[1], 0.001)
end

local function pace()
	return math.clamp(laws()[2], 0.001, 4)
end

local function passes(seconds: number)
	local _: number = world_clock()
	return seconds * pace()
end

local function takes(seconds: number)
	return seconds / pace()
end

local function falls_in(seconds: number)
	return seconds * math.sqrt(9.81 / gravity())
end

local clock: number = 0
local read: number = 0

function world_clock()
	local now: number = os.clock()
	clock = clock + (now - read) * pace()
	read = now
	return clock
end

local function Says_weight(self: number)
	if self == 0 then
		return 0
	elseif self == 1 then
		return 30
	elseif self == 2 then
		return 70
	else
		return 200
	end
end

local function Says_yields(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 0.6
	elseif self == 2 then
		return 0
	else
		return 0
	end
end

local function SteadySound_set(self: {any}, loud: number, speed: number)
	self[3] = loud
	self[4] = speed
end

local function SteadySound_end(self: {any})
	self[5] = true
end

local function game_RivetCue_rings(self: {any})
	return self[2] and self[1][6] == 0
end

local function game_RivetCue_weight(self: {any})
	local self_heard: {any} = self[1]
	return Says_weight(self_heard[6]) + 20 * math.log10(math.max(self_heard[4], 0.0001))
end

local function after_metres(far: number, near: number, carries: number, falls: number)
	if far >= carries then
		return 0
	end

	local left: number = math.clamp((carries - far) / (carries * 0.30000000000000004), 0, 1)
	return 10 ^ (-falls / 20 * math.log(math.max(far / near, 1), 2)) * left
end

local function crack_from(ear: vector, gun: vector, way: vector, flies: number, bullet: number)
	if bullet <= 340.3 then
		return nil
	end

	local to: vector = (ear - gun) / 3.571428571428571
	local along: number = vector.dot(to, way)
	local passes_: number = vector.magnitude(to - way * along)
	local far: number = along - passes_ / math.sqrt((bullet / 340.3) ^ 2 - 1)

	if far <= 0 or far > flies then
		return nil
	end

	return gun + way * (far * 3.571428571428571), passes_
end

local function layers(far: number)
	local near: number = math.clamp((40 - far) / 18, 0, 1)
	local distant: number = math.clamp((far - 130) / 90, 0, 1)
	return math.sqrt(near), math.sqrt((1 - near) * (1 - distant)), math.sqrt(distant)
end

local function game_RivetSlot_weight(self: {any}, now: number)
	local cue: {any} = self[1]

	if cue == nil then
		return -math.huge
	end

	return game_RivetCue_weight(cue) - math.max(now - self[2] - 0.15, 0) * 25
end

local function slot_for(slots: {any}, most: number, cue: {any}, now: number)
	local playing: number = 0
	local least: number = math.huge
	local gives: number = 1
	local soonest: number = math.huge
	local free: number? = nil

	for i: number, slot: {any} in slots do
		if slot[4] or now >= slot[3] then
			local slot_ends: number = slot[3]

			if slot_ends < soonest then
				soonest = slot_ends
				free = i
			end
		else
			playing += 1
			local weight: number = game_RivetSlot_weight(slot, now)

			if weight < least then
				least = weight
				gives = i
			end
		end
	end

	local _5: number? = free

	if _5 ~= nil then
		local free: number? = _5

		if playing < most then
			return free, nil
		end
	end

	if least < game_RivetCue_weight(cue) then
		return free or gives, gives
	else
		return nil
	end
end

local FRONT_MIDDLE: {any} = {-4.48, 0, 2095, 3.13, 7697, 1.925, -14}
local FRONT_NEAR: {any} = {-2.49, 0, 2252, 4.62, 7827, 2.461, -12.29}
local FRONT_FAR: {any} = {-6.29, 0.000305, 3829, -3.56, 7713, 2.387, -14}
local SIDE_NEAR: {any} = {-3.97, 0, 6372, 6.62, 747, 0.6, 4.92}
local SIDE_FAR: {any} = {-8.28, 0.000707, 4709, -12.84, 508, 0.6, 3.73}
local BACK_NEAR: {any} = {-2.52, 0, 11982, 5.36, 7737, 1.407, -14}
local BACK_FAR: {any} = {-6.5, 0.000269, 3918, -7.37, 1064, 2.223, -2.62}

local function walled(closed: number)
	return math.clamp(2 * closed - 0.5, 0, 1)
end

local function ring_shares(inside: number, room: number, yard: number)
	local indoors: number = inside * walled(room)
	local walls: number = math.clamp(4 * yard - 2, 0, 1)
	local more: number = if walls > 0.5 then 1 else 0
	local between: number = walls + (more - walls) * math.min(12 * indoors * (1 - indoors), 1)
	local parts: {any} = {indoors, (1 - indoors) * between, (1 - indoors) * (1 - between)}
	local least: number = math.min(parts[1] or rivet_past_end(parts, 1), parts[2] or rivet_past_end(parts, 2), parts[3] or rivet_past_end(parts, 3))
	local skipped: boolean = false
	local _6 = parts
	local _7 = table.create(#_6)

	for _8, part: number in _6 do
		local out: boolean = part < 0.1 ^ 2 or part == least and not skipped
		skipped = skipped or part == least

		if out then
			_7[_8] = 0
		else
			_7[_8] = part
		end
	end

	parts = _7
	local parts_item: number = parts[1] or rivet_past_end(parts, 1)
	local parts_item_: number = parts[2] or rivet_past_end(parts, 2)
	local parts_item__: number = parts[3] or rivet_past_end(parts, 3)
	local all: number = parts_item + parts_item_ + parts_item__
	return math.sqrt(parts_item / all), math.sqrt(parts_item_ / all), math.sqrt(parts_item__ / all)
end

local function game_RivetVoice_is_quiet(self: {any}, now: number)
	return now >= self[1][3] and now >= self[10]
end

local function game_RivetVoice_leave(self: {any}, at: number, fades: number)
	self[5] = at
	self[6] = fades
	local self_slot: {any} = self[1]
	self_slot[4] = true
	self_slot[3] = math.min(self_slot[3], at + fades)
end

local function left_of(gives: number)
	return if gives < 0.2 then 1 else 10 ^ (-gives / 20)
end

do
	local _9 = Instance.new("Part")
	_9.Name = "Floor"
	_9.Anchored = true
	_9.Size = Vector3.new(100, 1, 100)
	_9.Parent = workspace
end

local lamp = Instance.new("Part")
lamp.Name = "Lamp"
lamp.Anchored = true
lamp.Position = Vector3.new(0, 5, -20)
lamp.Parent = workspace

do
	local _10 = Instance.new("PointLight")
	_10.Parent = lamp
end

do
	local _11 = Instance.new("ParticleEmitter")
	_11.Parent = lamp
end

rivet_sound_play(rivet_asset(asset_Sounds.jump, lamp))
local billboardgui = Instance.new("BillboardGui")
billboardgui.Size = UDim2.fromOffset(100, 40)

do
	do
		local _12 = Instance.new("TextLabel")
		_12.Text = "a sign"
		_12.Size = UDim2.fromScale(1, 1)
		_12.Parent = billboardgui
	end
end

billboardgui.Parent = lamp

Players.PlayerAdded:Connect(rivet_thread("`on` at main.rivet:34", function()
	task.wait(0.5)
	print("from here on")
end))

return {
	{"watched", test},
}
end
local function rivet_where(message: any, thread: thread?, last: any, own: { [any]: any }?): any
	local failed = type(message) == "table" and message.rivet_expect
	local text = failed or message
	if type(text) ~= "string" or string.find(text, "\n  in the ", 1, true) then
		return message
	end
	local out = { text }
	local level = if thread == nil then 3 else 0
	while true do
		local s, l, name, f
		if thread == nil then
			s, l, name, f = debug.info(level, "slnf")
		else
			s, l, name, f = debug.info(thread, level, "slnf")
		end
		if s == nil then
			break
		end
		-- `own` are Rivet's own calls, `rivet_play.join`: a stop in one is the line's that called it.
		local rivets = false
		for _, g in own or {} do
			rivets = rivets or f == g
		end
		if l > 0 and not rivets then
			local how = if l < debug.info(f, "l") then "called in" else "in"
			table.insert(out, if name ~= "" then `  at {s}:{l}, {how} {name}` else `  at {s}:{l}`)
		end
		if f == last then
			break
		end
		level += 1
	end
	local all = table.concat(out, "\n")
	return if failed then { rivet_expect = all } else all
end
local rivet_real_game, rivet_real_instance = game, Instance
local rivet_players_real = game:GetService("Players")
local function rivet_signal()
	local s = { list = {} }
	function s.Connect(_, f)
		local c = { Connected = true, f = f }
		function c.Disconnect(self)
			self.Connected = false
		end
		table.insert(s.list, c)
		return c
	end
	function s.Once(self, f)
		local c
		c = s.Connect(self, function(...)
			c:Disconnect()
			f(...)
		end)
		return c
	end
	function s.Wait()
		local me = coroutine.running()
		s.Once(s, function(...)
			task.spawn(me, ...)
		end)
		return coroutine.yield()
	end
	-- As on Roblox, the one that came last runs first.
	function s.fire(...)
		local list = table.clone(s.list)
		for i = #list, 1, -1 do
			if list[i].Connected then
				task.spawn(list[i].f, ...)
			end
		end
	end
	return s
end
-- The stand-in server's own players and remotes, which are Instances (`standin/people.luau`). On Roblox there are none,
-- and tables stand for them.
local rivet_here = rivet_s.people(debug.info(1, "sl"))
local rivet_list = {}
local rivet_ids = {}
local rivet_used = {}
local rivet_stand = {
	PlayerAdded = rivet_signal(),
	PlayerRemoving = rivet_signal(),
	LocalPlayer = nil,
}
function rivet_stand.GetPlayers()
	return table.clone(rivet_list)
end
function rivet_stand.GetPlayerByUserId(_, id)
	-- Roblox takes a `User` or its number.
	id = if typeof(id) == "User" then id.Id else id
	for _, p in rivet_list do
		if p.UserId == id then
			return p
		end
	end
	return nil
end
function rivet_stand.GetPlayerFromCharacter(_, body)
	for _, p in rivet_list do
		if body ~= nil and p.rivet_held.Character == body then
			return p
		end
	end
	return nil
end
-- A test player's id is no account of Roblox's, so its name is said here.
function rivet_stand.GetNameFromUserIdAsync(_, id)
	task.wait()
	for name, one in rivet_ids do
		if one == id then
			return name
		end
	end
	return rivet_players_real:GetNameFromUserIdAsync(id)
end
setmetatable(rivet_stand, {
	__index = function(_, k)
		local v = rivet_players_real[k]
		if type(v) == "function" then
			return function(_, ...)
				return v(rivet_players_real, ...)
			end
		end
		return v
	end,
})
local rivet_remotes = {}
-- What was sent through a remote, for a test to read.
local function rivet_wire(r)
	return if rivet_here ~= nil then rivet_here.kept(r) else r
end
-- Tells of a player's event, or of the service's.
local function rivet_tell(x, name, ...)
	if rivet_here ~= nil then
		rivet_here.tell(x, name, ...)
	else
		x[name].fire(...)
	end
end
-- A player's character as it is, also where asking for one that isn't there is written down.
local function rivet_body(p)
	return if rivet_here ~= nil then rivet_here.body(p) else p.rivet_held.Character
end
-- A call a remote sent, `to` a player or, `false`, to all. A test reads the
-- newest to each player (`rivet_play_sent`), so the ones before are let go now
-- and then, except while a call waits for its answer.
local function rivet_keep_sent(r, to, values)
	r = rivet_wire(r)
	table.insert(r.sent, { to, values, if false and not to then table.clone(rivet_list) else nil })
	if #r.sent < r.room or r.asks > 0 or false then
		return
	end
	local kept, seen = {}, {}
	for i = #r.sent, 1, -1 do
		local s = r.sent[i]
		if s[1] == false or not seen[s[1]] then
			table.insert(kept, 1, s)
			seen[s[1]] = true
		end
		if s[1] == false then
			break
		end
	end
	r.sent, r.room = kept, math.max(64, #kept * 2)
end
-- The test's player, also where the code gave Roblox's own Instance of them.
local function rivet_whose(p)
	for _, q in rivet_list do
		if q.rivet_root == p then
			return q
		end
	end
	return p
end
local function rivet_remote(class)
	local r = { ClassName = class, Name = class, Parent = nil, handlers = {}, sent = {}, room = 64, asks = 0 }
	table.insert(rivet_remotes, r)
	if rivet_sides ~= nil then
		rivet_sides.remote(r)
	end
	r.OnServerEvent = {
		Connect = function(_, f)
			table.insert(r.handlers, f)
			return { Connected = true, Disconnect = function() end }
		end,
	}
	function r.FireClient(_, p, ...)
		p = rivet_whose(p)
		rivet_keep_sent(r, p, table.pack(...))
		if rivet_sides ~= nil then
			rivet_sides.call(r, p, ...)
		end
	end
	function r.FireAllClients(_, ...)
		rivet_keep_sent(r, false, table.pack(...))
		if rivet_sides ~= nil then
			rivet_sides.call(r, nil, ...)
		end
	end
	function r.IsA(_, c)
		return c == class or c == "Instance"
	end
	return r
end
local rivet_stand_instance = {
	new = function(class, parent)
		if class == "RemoteEvent" or class == "UnreliableRemoteEvent" then
			return rivet_remote(class)
		end
		return rivet_real_instance.new(class, parent)
	end,
	fromExisting = rivet_real_instance.fromExisting,
}
-- A test player and a remote are tables here, whose handle Roblox won't make.
local rivet_real_handle = InstanceHandle
local rivet_stand_handle = {
	new = function(i)
		if type(i) ~= "table" then
			return rivet_real_handle.new(i)
		end
		return {
			rivet_handle = true,
			Get = function()
				return i
			end,
		}
	end,
}
local rivet_stores = rivet_s.stores
local rivet_stand_game = setmetatable({
	GetService = function(_, name)
		if name == "Players" then
			return rivet_stand
		elseif name == "DataStoreService" then
			return rivet_stores.service
		end
		return rivet_real_game:GetService(name)
	end,
}, {
	__index = function(_, k)
		local v = rivet_real_game[k]
		if type(v) == "function" then
			return function(_, ...)
				return v(rivet_real_game, ...)
			end
		end
		return v
	end,
})
local rivet_play = { kinds = {}, game = rivet_real_game }
-- Roblox's own script `Health` in every body, which a game replaces by one of that name: a hundredth of `MaxHealth` comes
-- back each second.
local function rivet_play_heals(body, humanoid)
	local health = body:FindFirstChild("Health")
	if health == nil then
		health = rivet_real_instance.new("Script")
		health.Name = "Health"
		health.Parent = body
		task.spawn(function()
			while health.Parent == body and not health.Disabled do
				if humanoid.Health > 0 and humanoid.Health < humanoid.MaxHealth then
					local dt = task.wait(1)
					if health.Parent == body and not health.Disabled and humanoid.Health > 0 then
						humanoid.Health = math.min(humanoid.Health + dt * humanoid.MaxHealth / 100, humanoid.MaxHealth)
					end
				else
					humanoid.HealthChanged:Wait()
				end
			end
		end)
	end
end
-- A test player's body, standing at `at`: a root, a head and a Humanoid, and what Roblox's server gives every body
-- (as Studio's play mode showed it, 0.751, 2026-12-21).
local function rivet_play_body(p, at)
	-- A game's own body for everybody, as on Roblox.
	local starts = rivet_real_game:GetService("StarterPlayer")
	local own = starts:FindFirstChild("StarterCharacter")
	local body, humanoid
	if own ~= nil then
		body = own:Clone()
		body.Name = p.Name
		body:PivotTo(CFrame.new(at))
		humanoid = body:FindFirstChildOfClass("Humanoid")
	else
		body = rivet_real_instance.new("Model")
		body.Name = p.Name
		local root = rivet_real_instance.new("Part")
		root.Name = "HumanoidRootPart"
		root.Size = Vector3.new(2, 2, 1)
		root.Anchored = true
		root.CanCollide = false
		root.CFrame = CFrame.new(at)
		root.Parent = body
		local head = rivet_real_instance.new("Part")
		head.Name = "Head"
		head.Size = Vector3.new(2, 1, 1)
		head.Anchored = true
		head.CanCollide = false
		head.CFrame = CFrame.new(at + Vector3.new(0, 1.5, 0))
		head.Parent = body
		humanoid = rivet_real_instance.new("Humanoid")
		humanoid.RequiresNeck = false
		humanoid.BreakJointsOnDeath = false
		humanoid.UseJumpPower, humanoid.WalkSpeed = starts.CharacterUseJumpPower, starts.CharacterWalkSpeed
		humanoid.JumpHeight, humanoid.JumpPower = starts.CharacterJumpHeight, starts.CharacterJumpPower
		humanoid.MaxSlopeAngle = starts.CharacterMaxSlopeAngle
		humanoid.Parent = body
		body.PrimaryPart = root
		if rivet_here ~= nil then
			rivet_here.stands(p, root)
			rivet_here.stands(p, head)
		end
	end
	local scripts = starts:FindFirstChildOfClass("StarterCharacterScripts")
	for _, one in if scripts ~= nil then scripts:GetChildren() else {} do
		local copy = one:Clone()
		if copy ~= nil then
			copy.Parent = body
		end
	end
	if humanoid ~= nil then
		humanoid.DisplayName = p.DisplayName
		if humanoid:FindFirstChildOfClass("Animator") == nil then
			rivet_real_instance.new("Animator").Parent = humanoid
		end
		rivet_play_heals(body, humanoid)
	end
	if body:FindFirstChild("Animate") == nil then
		local animate = rivet_real_instance.new("LocalScript")
		animate.Name = "Animate"
		animate.Parent = body
	end
	body.Archivable = false
	return body, own ~= nil
end
-- The players whose character the game read when they had none, for as long as anything knows them.
local rivet_bodiless = setmetatable({}, { __mode = "k" })
-- Where each who joined stands at first. Who joined without a place has none, and no body.
local rivet_place = setmetatable({}, { __mode = "k" })
-- As on Roblox: the old body's `CharacterRemoving`, it leaves the world and is destroyed a second on, then `CharacterAdded`
-- for a new one, which stands where the old one stood, and the first where the test said.
function rivet_play.load(p, at)
	local old = p.Character
	if old ~= nil then
		local root = old:FindFirstChild("HumanoidRootPart")
		if root ~= nil then
			at = at or root.Position
		end
		rivet_tell(p, "CharacterRemoving", old)
		old.Parent = nil
		task.delay(1, function()
			old:Destroy()
		end)
	end
	-- A body, and with it the bag and the screens of a new life.
	local body, own = rivet_play_body(p, at or rivet_place[p] or Vector3.zero)
	if rivet_here ~= nil then
		rivet_here.packs(p)
		rivet_here.set(p, "Character", body, own)
	else
		p.Character = body
	end
	body.Parent = workspace
	rivet_tell(p, "CharacterAdded", body)
end
local function rivet_person(name, id, locale)
	if rivet_here ~= nil then
		return rivet_here.person(name, id, locale)
	end
	local root = rivet_real_instance.new("Folder")
	root.Name = name
	local p = {
		Name = name, DisplayName = name, UserId = id, Parent = nil, Character = nil, Team = nil,
		Neutral = true, AccountAge = 0, ClassName = "Player", rivet_root = root, LocaleId = locale or "en-us",
		Destroying = rivet_signal(), CharacterAdded = rivet_signal(), CharacterRemoving = rivet_signal(),
		Chatted = rivet_signal(), DescendantAdded = root.DescendantAdded, ChildAdded = root.ChildAdded,
		Presence = Enum.PlayerPresence.Loading, rivet_presence = rivet_signal(),
	}
	local pack = rivet_real_instance.new("Backpack")
	pack.Parent = root
	for _, m in { "FindFirstChild", "FindFirstChildOfClass", "FindFirstChildWhichIsA", "WaitForChild",
		"GetChildren", "GetDescendants", "GetAttribute", "SetAttribute", "GetAttributes",
		"GetAttributeChangedSignal" } do
		p[m] = function(_, ...)
			return root[m](root, ...)
		end
	end
	-- What a test player starts without, its character and team, tells when
	-- it is set, as its Presence does.
	local held, told = {}, { Presence = p.rivet_presence }
	p.rivet_held = held
	function p.GetPropertyChangedSignal(_, name)
		told[name] = told[name] or rivet_signal()
		return told[name]
	end
	function p.IsA(_, class)
		return class == "Player" or class == "Instance"
	end
	function p.GetFullName()
		return "Players." .. name
	end
	-- A test player sends nothing over a network, unless `--ping` gives one.
	function p.GetNetworkPing()
		return if rivet_sides ~= nil then rivet_sides.ping() else 0
	end
	function p.IsDescendantOf(_, x)
		return x == rivet_stand or x == rivet_stand_game
	end
	function p.Kick()
		task.spawn(rivet_play.leave, p)
	end
	-- From the head, and 0 without a character, as on Roblox.
	function p.DistanceFromCharacter(_, point)
		local head = p.Character and p.Character:FindFirstChild("Head")
		return if head ~= nil then (head.Position - point).Magnitude else 0
	end
	function p.LoadCharacterAsync()
		rivet_play.load(p)
	end
	return setmetatable(p, {
		__tostring = function()
			return name
		end,
		__index = function(_, key)
			local v = held[key]
			if v == nil and key == "Character" then
				rivet_bodiless[p] = true
			elseif v == nil and key ~= "Team" and key ~= "Parent" and type(key) == "string" and string.sub(key, 1, 6) ~= "rivet_" then
				-- Nil would be an answer, and Roblox's is another. A `Team` of nil is one, and so is the `Parent` of who left.
				error(`a test's player can't say what \`Player.{key}\` is: on Roblox it is no real player, whom only a person makes. Run the test here, without --roblox`, 2)
			end
			return v
		end,
		__newindex = function(_, key, v)
			held[key] = v
			if told[key] ~= nil then
				told[key].fire()
			end
		end,
	})
end
function rivet_play.is_player(v)
	if rivet_here ~= nil then
		return rivet_here.is_player(v)
	end
	return type(v) == "table" and v.rivet_root ~= nil
end
function rivet_play.real(v)
	if type(v) == "table" and v.rivet_root ~= nil then
		return v.rivet_root
	end
	return v
end
-- The test player an Instance stands in for, or the Instance itself.
function rivet_play.player_of(v)
	if rivet_here ~= nil then
		return v
	end
	for _, p in rivet_used do
		if p.rivet_root == v then
			return p
		end
	end
	return v
end
function rivet_play.join(name, at, loading, locale)
	local id = rivet_ids[name]
	if id == nil then
		id = 4000000000 + math.random(1, 999999999)
		rivet_ids[name] = id
	end
	local p = rivet_person(name, id, locale)
	rivet_place[p] = at
	table.insert(rivet_used, p)
	if rivet_here == nil then
		p.Parent = rivet_stand
	end
	table.insert(rivet_list, p)
	rivet_stores.crowd(#rivet_list)
	if rivet_sides ~= nil then
		rivet_sides.join(p, rivet_list)
	end
	if rivet_here ~= nil then
		rivet_here.enter(p)
	else
		rivet_stand.PlayerAdded.fire(p)
	end
	-- As on Roblox, the player can play only after `PlayerAdded`: at once,
	-- or once they have loaded (or their pre-roll ad ended).
	local function connected()
		if p.Parent ~= nil then
			if rivet_here ~= nil then
				rivet_here.set(p, "Presence", Enum.PlayerPresence.Connected)
			else
				p.Presence = Enum.PlayerPresence.Connected
				p.rivet_presence.fire()
			end
		end
	end
	if loading ~= nil and loading > 0 then
		task.delay(loading, connected)
	else
		connected()
	end
	-- The body comes in a later frame than `PlayerAdded`, and also after one that the game loaded itself.
	if at ~= nil then
		task.wait()
		if p.Parent ~= nil and (p.Character == nil or rivet_real_game:GetService("Players").CharacterAutoLoads) then
			rivet_play.load(p, at)
		end
	end
	local started = os.clock()
	for _, kind in rivet_play.kinds do
		while kind.saves[p] == nil and not kind.told[p] do
			if os.clock() - started > 60 then
				error(`{name}'s {kind.name} did not load in 60 s`, 0)
			end
			task.wait()
		end
	end
	while rivet_play.joined ~= nil and table.find(rivet_play.joined, p) == nil do
		if os.clock() - started > 60 then
			error(`{name} did not join in 60 s`, 0)
		end
		task.wait()
	end
	while rivet_sides ~= nil and not rivet_sides.ready(p) do
		task.wait()
	end
	return p
end
function rivet_play.leave(p)
	local i = table.find(rivet_list, p)
	if i == nil then
		return
	end
	table.remove(rivet_list, i)
	rivet_stores.crowd(#rivet_list)
	if rivet_sides ~= nil then
		rivet_sides.leave(p)
	end
	local sessions = {}
	for _, kind in rivet_play.kinds do
		sessions[kind] = kind.sessions[p.UserId]
	end
	rivet_tell(rivet_stand, "PlayerRemoving", p)
	-- The saves are let go once every handler ran (`rivet_saved_start`).
	task.defer(coroutine.running())
	coroutine.yield()
	local started = os.clock()
	for kind, session in sessions do
		-- One held on stays here, and isn't waited for.
		while session.live and not session.refused and kind.sessions[p.UserId] ~= session do
			if os.clock() - started > 60 then
				error(`{p.Name}'s {kind.name} was not saved in 60 s`, 0)
			end
			task.wait()
		end
	end
	while rivet_play.joined ~= nil and table.find(rivet_play.joined, p) ~= nil do
		if os.clock() - started > 60 then
			error(`{p.Name} did not leave in 60 s`, 0)
		end
		task.wait()
	end
	local body = rivet_body(p)
	if body ~= nil then
		rivet_tell(p, "CharacterRemoving", body)
		body:Destroy()
	end
	if rivet_here ~= nil then
		if body ~= nil then
			rivet_here.set(p, "Character", nil)
		end
		p:Destroy()
		return
	end
	p.Character = nil
	p.Destroying.fire()
	p.Parent = nil
	p.rivet_root:Destroy()
end
-- What a test's player sends. Over a network with a delay (`--ping`), the
-- test goes on once the server has heard it, unless told not to wait.
function rivet_play.from(p, r, on)
	return {
		FireServer = function(_, ...)
			if rivet_sides ~= nil and rivet_sides.from(p, r, ...) then
				if not on then
					rivet_sides.heard(p)
				end
				return
			end
			if rivet_here ~= nil then
				rivet_here.tell(r, "OnServerEvent", p, ...)
				return
			end
			for _, f in r.handlers do
				task.spawn(f, p, ...)
			end
		end,
	}
end
local rivet_asks = 0
function rivet_play.ask(p, r, reply, name, ...)
	rivet_asks += 1
	local n = rivet_asks
	reply = rivet_wire(reply)
	local from = #reply.sent
	reply.asks += 1
	rivet_play.from(p, r, true):FireServer(n, ...)
	local started = os.clock()
	while true do
		for i = from + 1, #reply.sent do
			local s = reply.sent[i]
			if s[1] == p and s[2][1] == n then
				reply.asks -= 1
				if rivet_sides ~= nil and rivet_sides.back(p) > 0 then
					task.wait(rivet_sides.back(p))
				end
				if s[2][2] == true then
					return if s[2][4] ~= nil then s[2][3]:Get() else s[2][3]
				elseif s[2][2] == false then
					error(`the server stopped in the remote \`{name}\``, 2)
				end
				error(`the server dropped this call to \`{name}\`: a value it would not take, or a call past its limit`, 2)
			end
		end
		if os.clock() - started > 60 then
			reply.asks -= 1
			error(`the server did not answer \`{name}\` in 60 s`, 2)
		end
		task.wait()
	end
end
-- What a client remote gives back, asked by a test: the player's side runs it once the call has come there. Who comes
-- again is another player with the same UserId, and their new side counts from 1.
local rivet_told_all = {}
function rivet_play.tell(r, told, name, sure, p, ...)
	if rivet_told_all[told] == nil then
		rivet_told_all[told] = {}
		told.OnServerEvent:Connect(function(from, what, n, ok, value)
			local theirs = rivet_told_all[told][from]
			if theirs ~= nil then
				theirs.came[`{what} {n}`] = { ok, value }
			end
		end)
	end
	local theirs = rivet_told_all[told][p] or { asked = {}, came = {} }
	rivet_told_all[told][p] = theirs
	local n = (theirs.asked[name] or 0) + 1
	theirs.asked[name] = n
	r:FireClient(p, ...)
	local started = os.clock()
	while true do
		local came = theirs.came[`{name} {n}`]
		if came ~= nil then
			theirs.came[`{name} {n}`] = nil
			if came[1] ~= true then
				error(`{p.Name}'s side stopped in the remote \`{name}\``, 2)
			elseif sure and came[2] == nil then
				error(`{p.Name}'s side gave back an Instance that the server doesn't have, in \`{name}\``, 2)
			end
			return came[2]
		elseif not rivet_sides.runs(p) then
			error(`{p.Name}'s side doesn't run, so it can't answer \`{name}\``, 2)
		elseif os.clock() - started > 300 then
			error(`{p.Name}'s side did not answer \`{name}\` in 300 s`, 2)
		end
		task.wait()
	end
end
local function rivet_play_sent(r, p)
	local sent = rivet_wire(r).sent
	for i = #sent, 1, -1 do
		local s = sent[i]
		if s[1] == p or s[1] == false then
			return s[2]
		end
	end
	return nil
end
-- A client remote's values as sent, each Instance in its handle's place.
function rivet_play.there(...)
	local values = table.pack(...)
	local sent = values
	if type(values[1]) == "buffer" then
		sent = table.clone(values[2]) -- the call stays as it was sent
		values[2] = sent
	end
	for k, v in sent do
		local t = typeof(v)
		if t == "InstanceHandle" or t == "table" and v.rivet_handle then
			sent[k] = v:Get()
		elseif t == "table" then
			sent[k] = if v[2] then v[1] else v[1]:Get()
		end
	end
	return table.unpack(values, 1, values.n)
end
-- The last call the player heard; for an `@latest` remote, the newer by its
-- number of the last that went unreliably and the last that went reliably.
function rivet_play.last(r, p, unpack, sure)
	local call = rivet_play_sent(r, p)
	if sure ~= nil then
		local other = rivet_play_sent(sure, p)
		if call == nil or (other ~= nil and (buffer.readu16(other[1], 0) - buffer.readu16(call[1], 0)) % 65536 < 32768) then
			call = other
		end
	end
	if call == nil then
		return nil
	elseif unpack ~= nil then
		return (unpack(table.unpack(call, 1, call.n)))
	end
	return call[1]
end
-- A test's keys: what each player holds of each action, part by part, and
-- the action's state worked out from it as Roblox's Input Action System
-- does; a change of state is sent as that player's client sends it, by
-- what the server hears of the action.
local rivet_held = {}
local rivet_states = {}
-- Where a test's press of an `Aim` aims: a point, or a part, at its position.
local function rivet_play_aim(v): (any, any)
	if typeof(v) == "Instance" then
		return v.Position, v
	end
	return v, nil
end
-- A test's heads and hands: where each player's client last had each, and
-- what it sends of them, numbered, as a client does before each press.
local rivet_posed = {}
local rivet_pose_numbers = {}
local function rivet_play_poses(p, heard)
	if heard.sure == nil then
		return
	end
	local mine = rivet_posed[p] and rivet_posed[p][heard] or {}
	local values = {}
	for i, a in heard.tracked do
		values[i] = mine[a[1]] or heard.resting(p, a[4])
	end
	rivet_pose_numbers[p] = (rivet_pose_numbers[p] or 0) + 1
	rivet_play.from(p, heard.sure, true):FireServer(rivet_pose_numbers[p], table.unpack(values, 1, #heard.tracked))
end
local rivet_quiet = setmetatable({}, { __mode = "k" })
-- A key goes down for all its actions, and then up. `IsKeyDown` knows it from before they hear it.
function rivet_play.input(p, verb, moves, value, key)
	for _, one in if verb == "press" then { "hold", "release" } else { verb } do
		if rivet_sides ~= nil and key ~= nil then
			rivet_sides.holds(p, key, one == "hold")
		end
		rivet_play.moved(p, one, moves, value)
	end
	if rivet_sides ~= nil and verb ~= "pose" then
		rivet_sides.heard(p)
	end
end
function rivet_play.moved(p, verb, moves, value)
	if verb == "pose" then
		for _, m in moves do
			local heard, i = m[1], m[2]
			rivet_posed[p] = rivet_posed[p] or {}
			rivet_posed[p][heard] = rivet_posed[p][heard] or {}
			rivet_posed[p][heard][heard.actions[i][1]] = value
			rivet_play_poses(p, heard)
		end
		return
	end
	-- What a menu over the game keeps for itself reaches no action under it, and none that is off hears a key: it is only
	-- down (`IsKeyDown`), and letting go of it tells nothing either.
	local through = nil
	if rivet_sides ~= nil and verb ~= "release" then
		local names = {}
		for k, m in moves do
			names[k] = if type(m[1]) == "string" then m[1] else string.sub(m[1].actions[m[2]][4].Name, 7)
		end
		through = rivet_sides.through(p, names)
	end
	for n, m in moves do
		local heard, i, part = m[1], m[2], m[3]
		-- An action the player's own client alone reads comes as its name
		-- and its kind.
		local own = type(heard) == "string"
		local key = if own then heard else tostring(heard) .. "/" .. i
		rivet_held[p] = rivet_held[p] or {}
		rivet_states[p] = rivet_states[p] or {}
		local held = rivet_held[p][key] or {}
		rivet_held[p][key] = held
		local kind, hears, remote = i, nil, nil
		if not own then
			kind, hears, remote = heard.actions[i][2], heard.actions[i][3], heard.actions[i][4]
		end
		-- A key is pressed or not, and a trigger anything between, also as one
		-- of a pair.
		local function far(k): number
			local v = held[k]
			return if v == true then 1 elseif type(v) == "number" then v else 0
		end
		local function state()
			if kind == "Bool" or kind == "Aim" then
				for k, v in held do
					if v == true or (type(v) == "number" and v >= 0.5) then
						return true
					end
				end
				return false
			elseif kind == "Direction1D" then
				return if far("") ~= 0 then far("") else far("+") - far("-")
			end
			if typeof(held[""]) == "Vector2" and held[""] ~= Vector2.zero then
				return held[""]
			end
			return Vector2.new(far("right") - far("left"), far("up") - far("down"))
		end
		local function send()
			local now = state()
			local was = rivet_states[p][key]
			if was == nil then
				was = if kind == "Bool" or kind == "Aim" then false elseif kind == "Direction1D" then 0 else Vector2.zero
			end
			if now == was then
				return
			end
			rivet_states[p][key] = now
			local quiet = rivet_quiet[held]
			if through ~= nil then
				quiet = not through[n]
				rivet_quiet[held] = quiet
			end
			if rivet_sides ~= nil then
				rivet_sides.input(p, if own then heard else string.sub(remote.Name, 7), now, (rivet_play_aim(value)), quiet)
			end
			if own or quiet then
				return
			end
			if kind == "Bool" or kind == "Aim" then
				rivet_play_poses(p, heard)
			end
			local client = rivet_play.from(p, remote, true)
			if hears == "presses" then
				if now == true and kind == "Aim" then
					client:FireServer(rivet_play_aim(value))
				elseif now == true then
					client:FireServer()
				end
			elseif hears == "releases" then
				if now == false then
					client:FireServer()
				end
			elseif now == true and kind == "Aim" then
				client:FireServer(now, rivet_play_aim(value))
			else
				client:FireServer(now)
			end
		end
		if verb == "tilt" then
			held[part] = value
			send()
		elseif verb == "release" then
			held[part] = nil
			send()
		else
			held[part] = true
			send()
		end
	end
end
function rivet_play.screen(p, words)
	if rivet_sides ~= nil then
		rivet_sides.press(p, words)
		rivet_sides.heard(p)
	end
end
if rivet_here ~= nil then
	rivet_stand = rivet_players_real
	rivet_stand_game, rivet_stand_instance, rivet_stand_handle = rivet_real_game, rivet_real_instance, rivet_real_handle
	-- One a player, or to all of them.
	function rivet_play.send(r, p, ...)
		rivet_keep_sent(r, p or false, table.pack(...))
		if rivet_sides ~= nil then
			rivet_sides.call(r, p, ...)
		end
	end
	rivet_here.begin(rivet_play, rivet_ids, rivet_remotes, rivet_bodiless)
end
local rivet_failed = nil
rivet_real_game:GetService("ScriptContext").Error:Connect(function(message)
	if rivet_failed == nil then
		rivet_failed = message
	end
end)
local rivet_result = nil
local rivet_began = os.clock()
rivet_play.pick = rivet_s.pick
rivet_s.starting = true local rivet_ok, rivet_tests = pcall(rivet_program, rivet_stand_game, rivet_stand_instance, rivet_stand_handle, rivet_play)
rivet_s.starting = false rivet_s.begin() if not rivet_ok then
	rivet_result = "error\nthe game stopped as it started: " .. tostring(rivet_tests)
else
	local test = rivet_tests[rivet_play.pick]
	task.spawn(function()
		local ok, message = xpcall(test[2], function(message)
			return rivet_where(message, nil, test[2], rivet_play)
		end)
		if ok then
			rivet_result = "ok"
		elseif type(message) == "table" and message.rivet_expect then
			rivet_result = "expect\n" .. message.rivet_expect
		else
			rivet_result = "error\n" .. tostring(message)
		end
	end)
	local started = os.clock()
	while rivet_result == nil and rivet_failed == nil and true do
		task.wait()
	end
	if rivet_sides ~= nil then
		rivet_sides.finish()
	end
	if rivet_failed ~= nil and (rivet_result == nil or rivet_result == "ok") then
		rivet_result = "error\n" .. rivet_failed
	elseif rivet_result == nil then
		rivet_result = "error\nthe test still ran after 240 s"
	elseif rivet_result == "ok" and test[5] ~= nil and not test[5][1] then
		-- It ran none of the `expect`s it holds: the first is there.
		rivet_result = "unchecked\n" .. test[4]
	end
	if string.find(rivet_result, "^expect") then
		for _, p in rivet_used do
			if rivet_bodiless[p] and rivet_place[p] == nil then
				local what, came = rivet_result, ""
				local at = string.find(what, "\n  at ", 1, true)
				if at ~= nil then
					what, came = string.sub(what, 1, at - 1), string.sub(what, at)
				end
				rivet_result = `{what}\n  {p.Name} joined without \`at:\`, so their \`Character\` was nil{came}`
			end
		end
	end
end
-- With `rivet test --verbose`: the bytes the server sent each player, weighed
-- by RemotePacketSizeCounter's model (PysephWasntAvailable, MIT, Copyright
-- (c) 2023 PysephRBX), as bench/targets/snapshot ports it: 9 bytes a call,
-- each value by its kind, a buffer whole. A kind it has no size for is
-- counted apart and named. Only for a test a second long or more, since a
-- rate over less says little.
local rivet_lasted = os.clock() - rivet_began
if false and #rivet_used > 0 and rivet_lasted >= 1 then
	local seconds = rivet_lasted
	local fixed = { ["nil"] = 0, boolean = 1, number = 8, Vector3 = 12, vector = 12, EnumItem = 4 }
	local unweighed = {}
	local seen = {}
	local function size(value: any): number
		local kind = typeof(value)
		-- A test's player, or the stand-in's Players, goes as an Instance, and so
		-- does a handle: one takes the bytes of the other.
		if kind == "InstanceHandle" or kind == "table" and (getmetatable(value) ~= nil or rawget(value, "ClassName") ~= nil or rawget(value, "rivet_handle")) then
			kind = "Instance"
		end
		if fixed[kind] then
			return fixed[kind]
		elseif kind == "string" or kind == "buffer" then
			local n = if kind == "string" then #value else buffer.len(value)
			return math.max(math.ceil(math.log(n + 1, 128)), 1) + n
		elseif kind == "table" then
			if seen[value] then
				return 0
			end
			seen[value] = true
			local total, keys, array = 0, 1, value[1] ~= nil
			for key, item in value do
				keys += 1
				if not array then
					total += size(key) + 1
				end
				total += size(item) + 1
			end
			return math.max(math.ceil(math.log(keys + 1, 128)), 1) + total
		end
		unweighed[kind] = (unweighed[kind] or 0) + 1
		return 0
	end
	local bytes, calls, by = {}, {}, {}
	for _, p in rivet_used do
		bytes[p], calls[p] = 0, 0
	end
	for _, r in rivet_remotes do
		local name = tostring(r.Name)
		for _, s in rivet_wire(r).sent do
			local weight = 9
			table.clear(seen)
			for i = 1, s[2].n do
				weight += size(s[2][i]) + 1
			end
			for _, p in (if s[1] then { s[1] } else s[3] or rivet_used) do
				if bytes[p] then
					bytes[p] += weight
					calls[p] += 1
					by[name] = (by[name] or 0) + weight
				end
			end
		end
	end
	local total, most, count = 0, 0, 0
	for _, p in rivet_used do
		total += bytes[p]
		count += calls[p]
		most = math.max(most, bytes[p])
	end
	local n = #rivet_used
	local apart = {}
	for kind, k in unweighed do
		table.insert(apart, `{k} {kind}`)
	end
	table.sort(apart)
	local names = {}
	for name in by do
		table.insert(names, name)
	end
	table.sort(names, function(a, b)
		return by[a] > by[b]
	end)
	local most_sent = {}
	for i = 1, math.min(5, #names) do
		table.insert(most_sent, string.format("%s %d", names[i], by[names[i]] / #rivet_used / seconds))
	end
	print(string.format(
		"sent: %d bytes a second to each of %d players, most %d, in %.1f calls a second, over %.1f s%s",
		total / n / seconds, n, most / seconds, count / n / seconds, seconds,
		if #apart > 0 then "; not weighed: " .. table.concat(apart, ", ") else ""
	))
	print("sent most: " .. table.concat(most_sent, ", "))
end
print("--rivet--\n" .. rivet_result)
rivet_stores.empty()
return nil
end)
