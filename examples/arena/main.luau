--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local StarterPack = game:GetService("StarterPack")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local rivet_thread
do
	local map, files, shift = "1 0 105 3 106 29 107 30 108 31 109 30 110 32 111 30 112 33 113 30 114 29 115 37 116 38 117 39 118 38 119 40 120 38 121 41 122 38 123 42 124 38 125 37 126 46 127 47 128 48 129 47 130 49 131 47 132 50 133 47 134 46 135 55 137 56 138 57 139 58 140 59 141 60 142 61 143 62 144 63 145 55 146 65 147 66 148 67 150 68 151 69 152 70 153 72 154 73 155 74 156 75 157 67 159 78 161 79 162 80 163 81 164 82 165 78 166 86 167 87 170 88 172 89 173 90 174 91 175 92 176 93 177 94 178 95 179 88 180 97 182 99 183 100 184 101 185 109 186 111 187 112 190 113 194 114 196 117 197 118 199 120 200 121 202 123 203 124 205 143 206 145 207 146 211 147 218 148 222 149 223 150 225 152 226 150 227 155 228 156 229 157 230 158 232 159 235 162 238 163 240 164 244 167 245 164 246 170 247 171 249 172 251 174 252 175 253 176 255 178 259 179 263 180 265 181 267 184 268 185 269 186 270 187 271 188 272 189 273 190 274 191 275 192 276 193 277 194 278 195 279 197 280 198 283 203 284 204 286 205 287 206 288 207 289 208 290 209 291 210 292 211 293 213 294 214 295 215 296 216 297 217 298 218 299 220 305 221 310 222 311 223 312 224 321 227 322 228 324 231 325 232 326 233 327 234 329 235 332 238 335 239 336 240 338 242 340 243 341 244 342 245 343 246 344 247 345 248 346 249 349 252 353 253 354 254 355 255 357 256 358 257 360 259 361 260 366 266 367 267 370 268 371 269 373 271 374 272 375 273 376 274 377 275 381 278 404 290 405 292 406 293 408 294 410 295 411 296 413 298 414 299 415 300 418 303 420 306 421 307 422 308 423 309 424 310 426 312 428 313 429 314 430 315 431 316 432 317 433 318 434 319 435 320 436 321 437 322 438 323 439 325 450 334 451 335 453 336 455 339 456 341 460 342 464 343 465 344 467 345 469 347 470 348 471 349 472 350 474 351 476 352 479 340 491 356 492 357 493 358 496 359 497 360 500 361 502 362 503 363 505 365 506 366 507 367 508 368 509 369 512 372 513 373 517 376 540 379 541 380 542 381 543 382 544 383 546 0", {"main.rivet", 0}, debug.info(1, "l") - 8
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
local DUMMY_SPOTS = {Vector3.new(24, 1, 0), Vector3.new(-24, 1, 0), Vector3.new(0, 1, 24), Vector3.new(0, 1, -24)}
local function label(ability)
	if ability == "Sword" then
		return "Sword"
	elseif ability == "Fireball" then
		return "Fireball"
	else
		return "Heal"
	end
end
local function ability_named(name)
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
local function cooldown(ability)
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
	local angle = i * math.pi / 12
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
local function give(ability, handle)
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
local fighters = {}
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
end))
for _, player in Players:GetPlayers() do
	join(player)
end
Players.PlayerRemoving:Connect(rivet_thread("`on` at main.rivet:123", function(player)
	fighters[player] = nil
end))
local dummies = {home = {}, model = {}, humanoid = {}, root = {}, next_swing = {}}
local function body_of(player)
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
local function bodies()
	local found = {}
	for _, player in Players:GetPlayers() do
		local body = body_of(player)
		if body ~= nil then
			table.insert(found, body)
		end
	end
	do
		local dummies_humanoid, dummies_root = dummies.humanoid, dummies.root
		for dummy = 1, #dummies.home do
			local dummy_humanoid = dummies_humanoid[dummy]
			if dummy_humanoid.Health > 0 then
				table.insert(found, {name = "a dummy", humanoid = dummy_humanoid, root = dummies_root[dummy], player = nil})
			end
		end
	end
	return found
end
local function hurt(body, amount, by)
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
	local fighter = fighters[killer]
	if fighter == nil then
		return
	end
	local fighter_kills = fighter.kills
	fighter_kills.Value += 1
	remote_told:FireAllClients(`{killer.Name} defeated {body.name}`)
end
local function flash(at, color, size)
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
	end))
end
local function spawn_dummy(home)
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
for _, spot in DUMMY_SPOTS do
	spawn_dummy(spot)
end
local function step_dummies(now, dt)
	local players = {}
	for _, player in Players:GetPlayers() do
		local body = body_of(player)
		if body ~= nil then
			table.insert(players, body)
		end
	end
	do
		local dummies_humanoid, dummies_root, dummies_next_swing = dummies.humanoid, dummies.root, dummies.next_swing
		for dummy = 1, #dummies.home do
			if dummies_humanoid[dummy].Health <= 0 then
				continue
			end
			local dummy_root = dummies_root[dummy]
			local at = dummy_root.Position
			local nearest = nil
			local distance = 40
			for _, body in players do
				local d = vector.magnitude(body.root.Position - at)
				if d < distance then
					nearest = body
					distance = d
				end
			end
			local target = nearest
			if target == nil then
				continue
			end
			local offset = target.root.Position - at
			local flat = Vector3.new(offset.X, 0, offset.Z)
			local flat_Magnitude = vector.magnitude(flat)
			if flat_Magnitude > 4 then
				local next = at + vector.normalize(flat) * math.min(8 * dt, flat_Magnitude - 4)
				dummy_root.CFrame = CFrame.lookAt(next, next + flat)
			elseif now >= dummies_next_swing[dummy] then
				dummies_next_swing[dummy] = now + 1.5
				hurt(target, 5, nil)
			end
		end
	end
end
local function clear_dummies()
	do
		local dummies_home, dummies_model, dummies_humanoid, dummies_root = dummies.home, dummies.model, dummies.humanoid, dummies.root
		for dummy = 1, #dummies_home do
			if dummies_humanoid[dummy].Health > 0 then
				continue
			end
			flash(dummies_root[dummy].Position, Color3.fromRGB(120, 120, 120), 5)
			dummies_model[dummy]:Destroy()
			local home = dummies_home[dummy]
			task.delay(6, rivet_thread("`after` at main.rivet:274", function()
				spawn_dummy(home)
			end))
		end
	end
	do
		local dummies_home, dummies_model, dummies_humanoid, dummies_root, dummies_next_swing = dummies.home, dummies.model, dummies.humanoid, dummies.root, dummies.next_swing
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
local function swing(player, body)
	local body_root = body.root
	local front = body_root.CFrame.LookVector
	local body_humanoid_ = body.humanoid
	for _, other in bodies() do
		if other.humanoid == body_humanoid_ then
			continue
		end
		local offset = other.root.Position - body_root.Position
		if vector.magnitude(offset) <= 8 and vector.normalize(offset):Dot(front) > 0.3 then
			hurt(other, 25, player)
		end
	end
	flash(body_root.Position + front * 4, Color3.fromRGB(230, 230, 255), 4)
end
local function throw(player, body, at)
	local from = body.root.Position + Vector3.new(0, 1, 0)
	local aim = at - from
	if vector.magnitude(aim) < 0.5 then
		return
	end
	local aim_Unit = vector.normalize(aim)
	local start = from + aim_Unit * 3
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
local function heal(body)
	local body_humanoid__ = body.humanoid
	body_humanoid__.Health = math.min(body_humanoid__.MaxHealth, body_humanoid__.Health + 35)
	flash(body.root.Position, Color3.fromRGB(80, 230, 120), 6)
end
local function cast(player, ability, at)
	local fighter = fighters[player]
	if fighter == nil then
		return
	end
	local body = body_of(player)
	if body == nil then
		return
	end
	local now = os.clock()
	local fighter_ready = fighter.ready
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
	cast(player, ability, at)
end))
local function step_fireballs(now, dt)
	local targets = bodies()
	do
		local fireballs_part, fireballs_position, fireballs_velocity, fireballs_owner, fireballs_ends = fireballs.part, fireballs.position, fireballs.velocity, fireballs.owner, fireballs.ends
		for ball = 1, #fireballs_part do
			fireballs_position[ball] += fireballs_velocity[ball] * dt
			local ball_part = fireballs_part[ball]
			local ball_position = fireballs_position[ball]
			ball_part.CFrame = CFrame.new(ball_position)
			local ball_owner = fireballs_owner[ball]
			for _, body in targets do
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
		local fireballs_part, fireballs_position, fireballs_velocity, fireballs_owner, fireballs_ends = fireballs.part, fireballs.position, fireballs.velocity, fireballs.owner, fireballs.ends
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
RunService.Heartbeat:Connect(rivet_thread("`on` at main.rivet:379", function(dt)
	local now = os.clock()
	step_dummies(now, dt)
	step_fireballs(now, dt)
	clear_dummies()
end))
return nil
