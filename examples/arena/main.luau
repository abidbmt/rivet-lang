--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local StarterPack = game:GetService("StarterPack")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 171 3 172 29 173 30 174 31 175 30 176 32 177 30 178 33 179 30 180 29 181 37 182 38 183 39 184 38 185 40 186 38 187 41 188 38 189 42 190 38 191 37 192 46 193 47 194 48 195 47 196 49 197 47 198 50 199 47 200 46 201 55 203 56 204 57 205 58 206 59 207 60 208 61 209 62 210 63 211 55 212 65 213 66 214 67 216 68 217 69 218 70 219 72 220 73 221 74 222 75 223 67 225 78 227 79 228 80 229 81 230 82 231 78 232 86 233 87 236 88 238 89 239 90 240 91 241 92 242 93 243 94 244 95 245 88 246 97 248 99 249 100 250 101 251 109 252 111 253 112 256 113 260 114 262 117 263 118 265 120 266 121 268 123 269 124 271 143 272 145 273 146 277 147 284 148 288 149 289 150 291 152 292 150 293 155 294 156 295 157 296 158 298 159 301 162 304 163 306 164 310 167 311 164 312 170 313 171 315 172 317 174 318 175 319 176 321 178 325 179 329 180 331 181 333 184 334 185 335 186 336 187 337 188 338 189 339 190 340 191 341 192 342 193 343 194 344 195 345 197 346 198 349 203 350 204 352 205 353 206 354 207 355 208 356 209 357 210 358 211 359 213 360 214 361 215 362 216 363 217 364 218 365 220 371 221 376 222 377 223 378 224 387 227 388 228 390 231 391 232 392 233 393 234 395 235 398 238 401 239 402 240 404 242 406 243 407 244 408 245 409 246 410 247 411 248 412 249 415 252 419 253 420 254 421 255 423 256 424 257 426 259 427 260 432 266 433 267 436 268 437 269 439 271 440 272 441 273 442 274 443 275 447 278 470 290 471 292 472 293 474 294 476 295 477 296 479 298 480 299 481 300 484 303 486 306 487 307 488 308 489 309 490 310 492 312 494 313 495 314 496 315 497 316 498 317 499 318 500 319 501 320 502 321 503 322 504 323 505 325 516 334 517 335 519 336 521 339 522 341 526 342 530 343 531 344 533 345 535 347 536 348 537 349 538 350 540 351 542 352 545 340 558 356 559 357 560 358 563 359 565 360 567 361 569 362 570 363 572 365 573 366 574 367 575 368 576 369 579 372 580 373 584 376 607 379 608 380 609 381 610 382 611 383 613 0", {"main.rivet", 0}, debug.info(1, "l") - 10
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
	local character = player.Character
	if character == nil then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid ~= nil and not humanoid:IsA("Humanoid") then
		humanoid = nil
	end
	if humanoid == nil then
		return nil
	end
	local root = humanoid.RootPart
	if root == nil then
		return nil
	end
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
	remote_cooled:FireClient(player, ability, cooldown(ability))
	if ability == "Sword" then
		swing(player, body)
	elseif ability == "Fireball" then
		throw(player, body, at)
	else
		heal(body)
	end
end
remote_cast.OnServerEvent:Connect(rivet_thread("remote `cast`", function(player, ability, at)
	if not remote_cast_limit(player) then
		return
	end
	if not (ability == "Sword" or ability == "Fireball" or ability == "Heal") then
		return
	end
	if not (typeof(at) == "Vector3" and (at.X + at.Y + at.Z) * 0 == 0) then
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
RunService.Heartbeat:Connect(rivet_thread("`on` at main.rivet:379", @native function(dt: number)
	local now: number = os.clock()
	step_dummies(now, dt)
	step_fireballs(now, dt)
	clear_dummies()
end, true))
return nil
