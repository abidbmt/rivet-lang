--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local StarterPack = game:GetService("StarterPack")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local rivet_thread, rivet_heard

do
	local map, files, shift = "1 0 445 4 447 31 448 32 449 33 450 32 451 34 452 32 453 35 454 32 455 31 457 39 458 40 459 41 460 40 461 42 462 40 463 43 464 40 465 44 466 40 467 39 469 48 470 49 471 50 472 49 473 51 474 49 475 52 476 49 477 48 479 57 481 58 482 59 483 60 484 61 485 62 486 63 487 64 488 65 489 57 491 68 492 69 494 71 496 72 497 73 498 74 499 76 500 77 501 78 502 79 503 71 506 83 508 84 509 85 510 86 511 87 512 83 514 91 515 92 519 94 521 95 522 96 523 97 524 98 525 99 526 100 527 101 528 94 530 104 533 107 534 108 535 109 536 117 538 119 539 120 542 121 546 122 549 125 550 126 553 129 554 130 557 133 558 134 561 153 563 155 564 156 570 157 571 158 573 160 574 161 577 164 578 161 580 167 581 168 583 170 584 171 587 172 591 176 595 177 598 178 603 187 604 178 606 190 607 191 610 192 613 195 615 197 616 198 619 201 625 202 631 203 633 204 636 207 637 208 638 209 639 210 640 211 641 212 642 213 643 214 644 215 645 216 646 217 647 218 649 221 650 222 654 227 655 228 657 230 658 231 659 232 660 233 661 234 662 235 663 236 664 239 665 240 666 241 667 242 668 243 669 244 671 247 678 248 683 249 684 250 686 251 696 254 697 255 700 258 701 259 703 261 704 262 707 263 711 267 715 268 716 269 719 272 721 273 722 274 724 276 725 277 727 279 728 280 729 281 733 285 739 286 740 287 741 289 744 290 745 291 747 293 748 294 754 300 755 301 759 302 760 303 763 306 764 307 765 308 767 310 768 311 773 315 799 327 801 329 802 330 804 332 807 333 808 334 811 337 813 339 814 340 818 344 821 347 822 348 823 349 825 351 826 352 829 355 831 357 832 358 833 359 834 360 835 361 836 362 837 363 838 364 839 365 840 366 841 367 843 370 855 379 856 380 858 381 861 384 862 386 868 387 874 388 875 390 878 391 881 394 882 395 884 397 885 398 887 399 889 400 893 385 908 404 909 405 911 407 915 408 917 409 919 411 922 412 923 413 926 416 927 417 928 418 929 419 930 420 934 424 935 425 940 429 966 432 967 433 968 434 969 435 970 436 973 0", {"main.rivet", 0}, debug.info(1, "l") - 11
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

				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end

				error(text, 0)
			end
		end
	end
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

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_cast = Instance.new("RemoteEvent")
remote_cast.Name = "cast"
remote_cast.Parent = rivet_remotes
local remote_cooled = Instance.new("RemoteEvent")
remote_cooled.Name = "cooled"
remote_cooled.Parent = rivet_remotes
local remote_told = Instance.new("RemoteEvent")
remote_told.Name = "told"
remote_told.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local function rivet_limit(per_second: number): (Player) -> boolean
	local most = math.max(per_second, 1)
	local buckets = {}

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		buckets[player] = nil
	end)

	return function(player)
		local now = os.clock()
		local bucket = buckets[player]

		if bucket == nil then
			bucket = { most, now }
			buckets[player] = bucket
		end

		local calls = math.min(most, bucket[1] + (now - bucket[2]) * per_second)
		bucket[2] = now

		if calls < 1 then
			bucket[1] = calls
			return false
		end

		bucket[1] = calls - 1
		return true
	end
end

local remote_cast_limit = rivet_limit(6)
local rivet_pack, rivet_unpack = {}, {}

do
	local out, room = buffer.create(256), 256

	@native local function grow(need: number)
		while room < need do
			room *= 2
		end

		local bigger = buffer.create(room)
		buffer.copy(bigger, 0, out)
		out = bigger
	end

	local function taken(at: number): buffer
		local b = buffer.create(at)
		buffer.copy(b, 0, out, 0, at)
		return b
	end

	-- A count: 7 bits a byte, low first, the high bit on all but the last.
	@native local function uint(b: buffer, at: number, n: number): number
		while n >= 128 do
			buffer.writeu8(b, at, n % 128 + 128)
			n //= 128
			at += 1
		end

		buffer.writeu8(b, at, n)
		return at + 1
	end

	-- The bytes a count takes.
	@native local function uintsize(n: number): number
		local size = 1

		while n >= 128 do
			n //= 128
			size += 1
		end

		return size
	end

	-- An int: zigzag, so a small negative int is small too, then as a count.
	-- Past 2^52 either way, eight bytes no count starts with, then the f64.
	@native local function int(at: number, n: number): number
		if n >= 0 then
			if n < 64 then
				buffer.writeu8(out, at, n + n)
				return at + 1
			elseif n < 4503599627370496 then
				return uint(out, at, n + n)
			end
		elseif n >= -64 then
			buffer.writeu8(out, at, -n - n - 1)
			return at + 1
		elseif n > -4503599627370496 then
			return uint(out, at, -n - n - 1)
		end

		buffer.writeu32(out, at, 0x80808080)
		buffer.writeu32(out, at + 4, 0x80808080)
		buffer.writef64(out, at + 8, n)
		return at + 16
	end

	@native local function str(at: number, s: string): number
		local n = #s

		if at + n + 8 > room then
			grow(at + n + 8)
		end

		at = uint(out, at, n)
		buffer.writestring(out, at, s, n)
		return at + n
	end

	-- A count at `at`, and where the next value starts; nil past the end, or
	-- when all eight bytes go on.
	@native local function readuint(b: buffer, at: number, len: number): (number?, number)
		local n, scale = 0, 1

		for i = at, math.min(at + 7, len - 1) do
			local c = buffer.readu8(b, i)

			if c < 128 then
				return n + c * scale, i + 1
			end

			n += (c - 128) * scale
			scale *= 128
		end

		return nil, at
	end

	@native local function readint(b: buffer, at: number, len: number): (number?, number)
		if at < len then
			local c = buffer.readu8(b, at)

			if c < 128 then
				return if c % 2 == 0 then c // 2 else -(c + 1) // 2, at + 1
			end
		end

		local z, after = readuint(b, at, len)

		if z ~= nil then
			return if z % 2 == 0 then z // 2 else -(z + 1) // 2, after
		end

		if at + 16 <= len and buffer.readu32(b, at) == 0x80808080 and buffer.readu32(b, at + 4) == 0x80808080 then
			local n = buffer.readf64(b, at + 8)

			if n // 1 == n and n * 0 == 0 then
				return n, at + 16
			end
		end

		return nil, at
	end

	local names_Ability = {"Sword", "Fireball", "Heal"}

	function rivet_unpack.cast(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 13 then
			return false
		end

		local at = 0
		local a1 = names_Ability[buffer.readu8(b, at) + 1]

		if a1 == nil then
			return false
		end

		local a2 = vector.create(buffer.readf32(b, at + 1), buffer.readf32(b, at + 5), buffer.readf32(b, at + 9))

		if (a2.X + a2.Y + a2.Z) * 0 ~= 0 then
			return false
		end

		return true, a1, a2
	end

	function rivet_pack.cooled(a1, a2)
		local out, at = buffer.create(9), 0
		buffer.writeu8(out, at, if a1 == "Sword" then 0 elseif a1 == "Fireball" then 1 else 2)
		buffer.writef64(out, at + 1, a2)
		return out
	end
end

local DUMMY_SPOTS: {any} = {Vector3.new(24, 1, 0), Vector3.new(-24, 1, 0), Vector3.new(0, 1, 24), Vector3.new(0, 1, -24)}

local function label(ability: string)
	if ability == "Sword" then
		return "Sword"
	elseif ability == "Fireball" then
		return "Fireball"
	else
		return "Heal"
	end
end

local function ability_named(name: string)
	if name == "Sword" then
		return "Sword"
	elseif name == "Fireball" then
		return "Fireball"
	elseif name == "Heal" then
		return "Heal"
	else
		return nil
	end
end

local function cooldown(ability: string)
	if ability == "Sword" then
		return 0.5
	elseif ability == "Fireball" then
		return 1.5
	else
		return 8
	end
end

do
	local _1 = Instance.new("Part")
	_1.Name = "Arena"
	_1.Shape = Enum.PartType.Cylinder
	_1.Size = Vector3.new(1, 120, 120)
	_1.CFrame = CFrame.new(Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	_1.Color = Color3.fromRGB(90, 90, 110)
	_1.Material = Enum.Material.Slate
	_1.Anchored = true
	_1.Parent = workspace
end

for i = 1, 24 do
	local angle: number = i * math.pi / 12

	do
		local _2 = Instance.new("Part")
		_2.Name = "Wall"
		_2.Size = Vector3.new(2, 6, 60 * math.pi / 12 + 1)
		_2.CFrame = CFrame.new(Vector3.new(math.cos(angle) * 60, 4, math.sin(angle) * 60)) * CFrame.Angles(0, -angle, 0)
		_2.Color = Color3.fromRGB(60, 60, 75)
		_2.Material = Enum.Material.Brick
		_2.Anchored = true
		_2.Parent = workspace
	end
end

do
	local _3 = Instance.new("SpawnLocation")
	_3.Size = Vector3.new(8, 1, 8)
	_3.Position = Vector3.new(0, 1.5, 0)
	_3.Anchored = true
	_3.Parent = workspace
end

local function give(ability: string, handle: Color3)
	local tool = Instance.new("Tool")
	tool.Name = label(ability)
	tool.CanBeDropped = false

	do
		local _4 = Instance.new("Part")
		_4.Name = "Handle"
		_4.Size = Vector3.new(0.6, 0.6, 2)
		_4.Color = handle
		_4.Material = Enum.Material.Neon
		_4.CanCollide = false
		_4.Massless = true
		_4.Parent = tool
	end

	tool.Parent = StarterPack
end

give("Sword", Color3.fromRGB(220, 220, 240))
give("Fireball", Color3.fromRGB(255, 120, 30))
give("Heal", Color3.fromRGB(80, 230, 120))
local fighters: {any} = {}

local function join(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player
	local kills = Instance.new("IntValue")
	kills.Name = "Kills"
	kills.Value = 0
	kills.Parent = stats
	fighters[player] = {kills = kills, ready = {}}
end

Players.PlayerAdded:Connect(rivet_thread("`on` at main.rivet:125", function(player)
	join(player)
end, true))

for _, player in Players:GetPlayers() do
	join(player)
end

Players.PlayerRemoving:Connect(rivet_thread("`on` at main.rivet:133", function(player)
	fighters[player] = nil
end, true))

local dummies = {home = {}, model = {}, humanoid = {}, root = {}, next_swing = {}}

@native local function body_of(player)
	local character = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if character == nil then
		return nil
	end

	local humanoid = rivet_child_sure(character, "Humanoid")
	local root = rivet_child_sure(character, "HumanoidRootPart")

	if humanoid.Health <= 0 then
		return nil
	end

	return {name = player.Name, humanoid = humanoid, root = root, player = player}
end

@native local function bodies()
	local found: {any} = {}

	for _, player in Players:GetPlayers() do
		local body: {any}? = body_of(player)

		if body ~= nil then
			table.insert(found, body)
		end
	end

	do
		local dummies_humanoid: {any}, dummies_root: {any} = dummies.humanoid, dummies.root

		for dummy = 1, #dummies.home do
			local dummy_humanoid = dummies_humanoid[dummy]

			if dummy_humanoid.Health > 0 then
				table.insert(found, {name = "a dummy", humanoid = dummy_humanoid, root = dummies_root[dummy], player = nil})
			end
		end
	end

	return found
end

@native local function hurt(body: {any}, amount: number, by)
	local body_humanoid = body.humanoid

	if body_humanoid.Health <= 0 then
		return
	end

	body_humanoid:TakeDamage(amount)

	if body_humanoid.Health > 0 then
		return
	end

	local killer = by

	if killer == nil then
		return
	end

	local fighter: {any} = fighters[killer]

	if fighter == nil then
		return
	end

	local fighter_kills = fighter.kills
	fighter_kills.Value += 1
	remote_told:FireAllClients(`{killer.Name} defeated {body.name}`)
end

@native local function flash(at: vector, color: Color3, size: number)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(size, size, size)
	part.CFrame = CFrame.new(at)
	part.Color = color
	part.Material = Enum.Material.Neon
	part.Transparency = 0.4
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Parent = workspace

	task.delay(0.15, rivet_thread("`after` at main.rivet:221", function()
		part:Destroy()
	end, true))
end

@native local function spawn_dummy(home: vector)
	local model = Instance.new("Model")
	model.Name = "Dummy"
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 4, 1)
	root.CFrame = CFrame.new(home + Vector3.new(0, 2, 0))
	root.Color = Color3.fromRGB(170, 120, 70)
	root.Anchored = true
	root.Parent = model
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(1.4, 1.4, 1.4)
	head.CFrame = CFrame.new(home + Vector3.new(0, 4.7, 0))
	head.Color = Color3.fromRGB(230, 200, 150)
	head.Parent = model

	do
		local _5 = Instance.new("WeldConstraint")
		_5.Part0 = root
		_5.Part1 = head
		_5.Parent = root
	end

	local humanoid = Instance.new("Humanoid")
	humanoid.MaxHealth = 60
	humanoid.Health = 60
	humanoid.RequiresNeck = false
	humanoid.Parent = model
	model.PrimaryPart = root
	model.Parent = workspace

	do
		local _6 = #dummies.home + 1
		dummies.home[_6] = home
		dummies.model[_6] = model
		dummies.humanoid[_6] = humanoid
		dummies.root[_6] = root
		dummies.next_swing[_6] = 0
	end
end

for _, spot: vector in DUMMY_SPOTS do
	spawn_dummy(spot)
end

@native local function step_dummies(now: number, dt: number)
	local players: {any} = {}

	for _, player in Players:GetPlayers() do
		local body: {any}? = body_of(player)

		if body ~= nil then
			table.insert(players, body)
		end
	end

	do
		local dummies_humanoid: {any}, dummies_root: {any}, dummies_next_swing: {number} = dummies.humanoid, dummies.root, dummies.next_swing

		for dummy = 1, #dummies.home do
			if dummies_humanoid[dummy].Health <= 0 then
				continue
			end

			local dummy_root = dummies_root[dummy]
			local at: vector = dummy_root.Position
			local nearest: {any}? = nil
			local distance: number = 40

			for _, body: {any} in players do
				local d: number = vector.magnitude(body.root.Position - at)

				if d < distance then
					nearest = body
					distance = d
				end
			end

			local target: {any} = nearest

			if target == nil then
				continue
			end

			local offset: vector = target.root.Position - at
			local flat: vector = Vector3.new(offset.X, 0, offset.Z)
			local flat_Magnitude: number = vector.magnitude(flat)

			if flat_Magnitude > 4 then
				local next: vector = at + vector.normalize(flat) * math.min(8 * dt, flat_Magnitude - 4)
				dummy_root.CFrame = CFrame.lookAt(next, next + flat)
			elseif now >= dummies_next_swing[dummy] then
				dummies_next_swing[dummy] = now + 1.5
				hurt(target, 5, nil)
			end
		end
	end
end

@native local function clear_dummies()
	do
		local dummies_home: {vector}, dummies_model: {any}, dummies_humanoid: {any}, dummies_root: {any} = dummies.home, dummies.model, dummies.humanoid, dummies.root

		for dummy = 1, #dummies_home do
			if dummies_humanoid[dummy].Health > 0 then
				continue
			end

			flash(dummies_root[dummy].Position, Color3.fromRGB(120, 120, 120), 5)
			dummies_model[dummy]:Destroy()
			local home: vector = dummies_home[dummy]

			task.delay(6, rivet_thread("`after` at main.rivet:310", function()
				spawn_dummy(home)
			end, true))
		end
	end

	do
		local dummies_home: {vector}, dummies_model: {any}, dummies_humanoid: {any}, dummies_root: {any}, dummies_next_swing: {number} = dummies.home, dummies.model, dummies.humanoid, dummies.root, dummies.next_swing
		local _7 = 0
		local _8 = #dummies_home

		for dummy = 1, _8 do
			if dummies_humanoid[dummy].Health > 0 then
				_7 += 1
				dummies_home[_7] = dummies_home[dummy]
				dummies_model[_7] = dummies_model[dummy]
				dummies_humanoid[_7] = dummies_humanoid[dummy]
				dummies_root[_7] = dummies_root[dummy]
				dummies_next_swing[_7] = dummies_next_swing[dummy]
			end
		end

		for _9 = _8, _7 + 1, -1 do
			dummies_home[_9] = nil
			dummies_model[_9] = nil
			dummies_humanoid[_9] = nil
			dummies_root[_9] = nil
			dummies_next_swing[_9] = nil
		end
	end
end

local fireballs = {part = {}, position = {}, velocity = {}, owner = {}, ends = {}}

@native local function swing(player, body: {any})
	local body_root = body.root
	local front: vector = body_root.CFrame.LookVector
	local body_humanoid_ = body.humanoid

	for _, other: {any} in bodies() do
		if other.humanoid == body_humanoid_ then
			continue
		end

		local offset: vector = other.root.Position - body_root.Position

		if vector.magnitude(offset) <= 8 and vector.dot(vector.normalize(offset), front) > 0.3 then
			hurt(other, 25, player)
		end
	end

	flash(body_root.Position + front * 4, Color3.fromRGB(230, 230, 255), 4)
end

local function throw(player, body: {any}, at: vector)
	local from: vector = body.root.Position + Vector3.new(0, 1, 0)
	local aim: vector = at - from

	if vector.magnitude(aim) < 0.5 then
		return
	end

	local aim_Unit: vector = vector.normalize(aim)
	local start: vector = from + aim_Unit * 3
	local part = Instance.new("Part")
	part.Name = "Fireball"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(1.6, 1.6, 1.6)
	part.CFrame = CFrame.new(start)
	part.Color = Color3.fromRGB(255, 120, 30)
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Parent = workspace

	do
		local _10 = aim_Unit * 70
		local _11 = os.clock() + 1.5
		local _12 = #fireballs.part + 1
		fireballs.part[_12] = part
		fireballs.position[_12] = start
		fireballs.velocity[_12] = _10
		fireballs.owner[_12] = player
		fireballs.ends[_12] = _11
	end
end

local function heal(body: {any})
	local body_humanoid__ = body.humanoid
	body_humanoid__.Health = math.min(body_humanoid__.MaxHealth, body_humanoid__.Health + 35)
	flash(body.root.Position, Color3.fromRGB(80, 230, 120), 6)
end

local function cast(player, ability: string, at: vector)
	local fighter: {any} = fighters[player]

	if fighter == nil then
		return
	end

	local body: {any} = body_of(player)

	if body == nil then
		return
	end

	local now: number = os.clock()
	local fighter_ready: {any} = fighter.ready

	if now < (fighter_ready[ability] or 0) then
		return
	end

	fighter_ready[ability] = now + cooldown(ability)
	remote_cooled:FireClient(player, rivet_pack.cooled(ability, cooldown(ability)))

	if ability == "Sword" then
		swing(player, body)
	elseif ability == "Fireball" then
		throw(player, body, at)
	else
		heal(body)
	end
end

remote_cast.OnServerEvent:Connect(rivet_thread("remote `cast`", function(player, ...)
	if not remote_cast_limit(player) then
		return
	end

	local rivet_ok, ability, at = rivet_unpack.cast(...)

	if not rivet_ok then
		return
	end

	rivet_heard(player, "cast", "ev", ability, at)
	cast(player, ability, at)
end, true))

@native local function step_fireballs(now: number, dt: number)
	local targets: {any} = bodies()

	do
		local fireballs_part: {any}, fireballs_position: {vector}, fireballs_velocity: {vector}, fireballs_owner: {any}, fireballs_ends: {number} = fireballs.part, fireballs.position, fireballs.velocity, fireballs.owner, fireballs.ends

		for ball = 1, #fireballs_part do
			local ball_position: vector = fireballs_position[ball] + fireballs_velocity[ball] * dt
			fireballs_position[ball] = ball_position
			local ball_part = fireballs_part[ball]
			ball_part.CFrame = CFrame.new(ball_position)
			local ball_owner = fireballs_owner[ball]

			for _, body: {any} in targets do
				if body.player == ball_owner then
					continue
				end

				if vector.magnitude(body.root.Position - ball_position) <= 3 then
					hurt(body, 30, ball_owner)
					flash(ball_position, Color3.fromRGB(255, 160, 40), 7)
					fireballs_ends[ball] = 0
					break
				end
			end

			if now >= fireballs_ends[ball] then
				ball_part:Destroy()
			end
		end
	end

	do
		local fireballs_part: {any}, fireballs_position: {vector}, fireballs_velocity: {vector}, fireballs_owner: {any}, fireballs_ends: {number} = fireballs.part, fireballs.position, fireballs.velocity, fireballs.owner, fireballs.ends
		local _13 = 0
		local _14 = #fireballs_part

		for ball = 1, _14 do
			if now < fireballs_ends[ball] then
				_13 += 1
				fireballs_part[_13] = fireballs_part[ball]
				fireballs_position[_13] = fireballs_position[ball]
				fireballs_velocity[_13] = fireballs_velocity[ball]
				fireballs_owner[_13] = fireballs_owner[ball]
				fireballs_ends[_13] = fireballs_ends[ball]
			end
		end

		for _15 = _14, _13 + 1, -1 do
			fireballs_part[_15] = nil
			fireballs_position[_15] = nil
			fireballs_velocity[_15] = nil
			fireballs_owner[_15] = nil
			fireballs_ends[_15] = nil
		end
	end
end

RunService.Heartbeat:Connect(rivet_thread("`on` at main.rivet:432", @native function(dt: number)
	local now: number = os.clock()
	step_dummies(now, dt)
	step_fireballs(now, dt)
	clear_dummies()
end, true))

return nil
