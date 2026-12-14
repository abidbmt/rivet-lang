--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local StarterPack = game:GetService("StarterPack")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said
do
	local map, files, shift = "1 0 371 3 372 29 373 30 374 31 375 30 376 32 377 30 378 33 379 30 380 29 381 37 382 38 383 39 384 38 385 40 386 38 387 41 388 38 389 42 390 38 391 37 392 46 393 47 394 48 395 47 396 49 397 47 398 50 399 47 400 46 401 55 403 56 404 57 405 58 406 59 407 60 408 61 409 62 410 63 411 55 412 65 413 66 414 67 416 68 417 69 418 70 419 72 420 73 421 74 422 75 423 67 425 78 427 79 428 80 429 81 430 82 431 78 432 86 433 87 436 88 438 89 439 90 440 91 441 92 442 93 443 94 444 95 445 88 446 97 448 99 449 100 450 101 451 109 452 111 453 112 456 113 460 114 462 117 463 118 465 120 466 121 468 123 469 124 471 143 472 145 473 146 477 147 478 148 479 149 480 150 482 152 483 150 484 155 485 156 486 157 487 158 489 159 492 162 495 163 497 164 501 167 502 164 503 170 504 171 506 172 508 174 509 175 510 176 512 178 516 179 520 180 522 181 524 184 525 185 526 186 527 187 528 188 529 189 530 190 531 191 532 192 533 193 534 194 535 195 536 197 537 198 540 203 541 204 543 205 544 206 545 207 546 208 547 209 548 210 549 211 550 213 551 214 552 215 553 216 554 217 555 218 556 220 562 221 567 222 568 223 569 224 578 227 579 228 581 231 582 232 583 233 584 234 586 235 589 238 592 239 593 240 595 242 597 243 598 244 599 245 600 246 601 247 602 248 603 249 606 252 610 253 611 254 612 255 614 256 615 257 617 259 618 260 623 266 624 267 627 268 628 269 630 271 631 272 632 273 633 274 634 275 638 278 661 290 662 292 663 293 665 294 667 295 668 296 670 298 671 299 672 300 675 303 677 306 678 307 679 308 680 309 681 310 683 312 685 313 686 314 687 315 688 316 689 317 690 318 691 319 692 320 693 321 694 322 695 323 696 325 707 334 708 335 710 336 712 339 733 341 737 342 741 343 742 344 744 345 746 347 747 348 751 349 752 350 754 351 756 352 759 340 761 356 762 357 763 358 766 359 768 360 770 361 772 362 773 363 775 365 776 366 777 367 778 368 779 369 782 372 783 373 787 376 810 379 811 380 812 381 813 382 814 383 816 0", {"main.rivet", 0}, debug.info(1, "l") - 10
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
	-- The last calls the server heard, for a stop to name. `rivet_stamp` is
	-- the frame's clock in ms times 4096, and a row holds it plus the
	-- remote's number. `rivet_said[n]` is that remote's name, its reader when
	-- its values come packed (or false), then how to write each value: an
	-- enum by its cases' names, an Instance by its place (`i`), a string in
	-- quotes (`s`), a case with values by its name (`c`).
	rivet_said, rivet_stamp = {}, os.clock() * 1000 // 1 * 4096
	do
		local first = table.create(4, false)
		local row = first
		for _ = 2, 12 do
			row[1] = table.create(4, false)
			row = row[1]
		end
		row[1] = first
		rivet_ring = first
	end
	game:GetService("RunService").Heartbeat:Connect(function()
		rivet_stamp = os.clock() * 1000 // 1 * 4096
	end)
	local function said(v: any, how: any): string
		if v == nil then
			return "nil"
		elseif type(how) == "table" then
			return `.{how[v + 1]}`
		elseif how == "i" and typeof(v) == "Instance" then
			return v:GetFullName()
		elseif how == "s" then
			return string.format("%q", v)
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		end
		return if how == "c" then `.{v[1]}(…)` elseif type(v) == "table" then "{…}" else tostring(v)
	end
	-- A call of remote `n` as a stop writes it, from what came with it: the
	-- player, the call's number when `numbered`, then the values.
	local function call_text(n: number, numbered: boolean, player: Player, ...: any): string
		local remote = rivet_said[n]
		local values = if numbered then table.pack(select(2, ...)) else table.pack(...)
		local first = 1
		if remote[2] then
			local read = table.pack(pcall(remote[2], table.unpack(values, 1, values.n)))
			if read[1] and read[2] then
				values, first = read, 3
			end
		end
		local out = {}
		for k = 3, #remote do
			out[k - 2] = said(values[first + k - 3], remote[k])
		end
		return `{player.Name} ({player.UserId}): {remote[1]}({table.concat(out, ", ")})`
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
				if heard then
					text ..= `, sent by {call_text(heard, stopped ~= nil, ...)}`
				end
				local rows, row, now = {}, rivet_ring, os.clock()
				for _ = 1, 12 do
					if row[2] then
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 4))
						local ago = now - row[3] // 4096 / 1000
						table.insert(rows, `\n    {call}, {string.format("%.1f", math.max(ago, 0))} s before`)
					end
					row = row[1]
				end
				if #rows > 0 then
					text ..= "\n  the last calls the server heard, oldest first:" .. table.concat(rows)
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
local rivet_readuint, rivet_readint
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
	rivet_readuint, rivet_readint = readuint, readint
	function rivet_unpack.cast(b, x)
		if type(b) ~= "buffer" then
			return false
		end
		if buffer.len(b) ~= 13 then
			return false
		end
		local at = 0
		local a1 = buffer.readu8(b, at)
		if a1 > 2 then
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
		buffer.writeu8(out, at, a1)
		buffer.writef64(out, at + 1, a2)
		return out
	end
end
local DUMMY_SPOTS: {any} = {Vector3.new(24, 1, 0), Vector3.new(-24, 1, 0), Vector3.new(0, 1, 24), Vector3.new(0, 1, -24)}
local function label(ability: number)
	if ability == 0 then
		return "Sword"
	elseif ability == 1 then
		return "Fireball"
	else
		return "Heal"
	end
end
local function ability_named(name: string)
	if name == "Sword" then
		return 0
	elseif name == "Fireball" then
		return 1
	elseif name == "Heal" then
		return 2
	else
		return nil
	end
end
local function cooldown(ability: number)
	if ability == 0 then
		return 0.5
	elseif ability == 1 then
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
local function give(ability: number, handle: Color3)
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
give(0, Color3.fromRGB(220, 220, 240))
give(1, Color3.fromRGB(255, 120, 30))
give(2, Color3.fromRGB(80, 230, 120))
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
Players.PlayerAdded:Connect(rivet_thread("`on` at main.rivet:117", function(player)
	join(player)
end, true))
for _, player in Players:GetPlayers() do
	join(player)
end
Players.PlayerRemoving:Connect(rivet_thread("`on` at main.rivet:123", function(player)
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
	task.delay(0.15, rivet_thread("`after` at main.rivet:197", function()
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
			task.delay(6, rivet_thread("`after` at main.rivet:274", function()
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
local function cast(player, rivet_b)
	if not remote_cast_limit(player) then
		return
	end
	if type(rivet_b) ~= "buffer" then
		return
	end
	if buffer.len(rivet_b) ~= 13 then
		return
	end
	local rivet_at = 0
	local ability = buffer.readu8(rivet_b, rivet_at)
	if ability > 2 then
		return
	end
	local at = vector.create(buffer.readf32(rivet_b, rivet_at + 1), buffer.readf32(rivet_b, rivet_at + 5), buffer.readf32(rivet_b, rivet_at + 9))
	if (at.X + at.Y + at.Z) * 0 ~= 0 then
		return
	end
	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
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
	local _13 = buffer.create(9)
	buffer.writeu8(_13, 0, ability)
	buffer.writef64(_13, 1, cooldown(ability))
	remote_cooled:FireClient(player, _13)
	if ability == 0 then
		swing(player, body)
	elseif ability == 1 then
		throw(player, body, at)
	else
		heal(body)
	end
end
remote_cast.OnServerEvent:Connect(rivet_thread("remote `cast`", cast, true, nil, 1))
rivet_said[1] = {"cast", rivet_unpack.cast, {"Sword", "Fireball", "Heal"}, "v"}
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
		local _14 = 0
		local _15 = #fireballs_part
		for ball = 1, _15 do
			if now < fireballs_ends[ball] then
				_14 += 1
				fireballs_part[_14] = fireballs_part[ball]
				fireballs_position[_14] = fireballs_position[ball]
				fireballs_velocity[_14] = fireballs_velocity[ball]
				fireballs_owner[_14] = fireballs_owner[ball]
				fireballs_ends[_14] = fireballs_ends[ball]
			end
		end
		for _16 = _15, _14 + 1, -1 do
			fireballs_part[_16] = nil
			fireballs_position[_16] = nil
			fireballs_velocity[_16] = nil
			fireballs_owner[_16] = nil
			fireballs_ends[_16] = nil
		end
	end
end
RunService.Heartbeat:Connect(rivet_thread("`on` at main.rivet:379", @native function(dt: number)
	local now: number = os.clock()
	step_dummies(now, dt)
	step_fireballs(now, dt)
	clear_dummies()
end, true))
return nil
