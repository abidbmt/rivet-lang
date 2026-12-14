--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from entity-groups.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end
local Bug = {rest = {n = 0, at = {}, speed = {}, health = {}}, burning = {n = 0, at = {}, speed = {}, health = {}, burning = {}}, frozen = {n = 0, at = {}, speed = {}, health = {}}, burning_frozen = {n = 0, at = {}, speed = {}, health = {}, burning = {}}, asleep = {n = 0, at = {}, speed = {}, health = {}}, burning_asleep = {n = 0, at = {}, speed = {}, health = {}, burning = {}}, frozen_asleep = {n = 0, at = {}, speed = {}, health = {}}, burning_frozen_asleep = {n = 0, at = {}, speed = {}, health = {}, burning = {}}}
local function spawn(k: number)
	local burning: number? = if k % 3 == 0 then k / 3 else nil
	do
		local _1 = 1 + k % 5
		local _2 = k % 4 == 1
		local _3 = if burning ~= nil then if _2 then Bug.burning_frozen else Bug.burning else if _2 then Bug.frozen else Bug.rest
		local _4 = _3.n + 1
		_3.n = _4
		_3.at[_4] = k
		_3.speed[_4] = 1
		_3.health[_4] = _1
		if burning ~= nil then _3.burning[_4] = burning end
	end
end
for k = 1, 40 do
	spawn(k)
end
do
	local _5 = Bug.frozen_asleep
	local _6 = _5.n + 1
	_5.n = _6
	_5.at[_6] = 100
	_5.speed[_6] = 1
	_5.health[_6] = 3
end
do
	local _7 = Bug.burning
	local _8 = _7.n + 1
	_7.n = _8
	_7.at[_8] = 200
	_7.speed[_8] = 1
	_7.health[_8] = 3
	_7.burning[_8] = 2
end
print(Bug.rest.n + Bug.burning.n + Bug.frozen.n + Bug.burning_frozen.n + Bug.asleep.n + Bug.burning_asleep.n + Bug.frozen_asleep.n + Bug.burning_frozen_asleep.n)
@native local function total()
	local sum: number = 0
	do
		local _9: {any}, _10: {any}, _11: {any}, _12: {any}, _13: {any}, _14: {any}, _15: {any}, _16: {any} = Bug.rest, Bug.burning, Bug.frozen, Bug.burning_frozen, Bug.asleep, Bug.burning_asleep, Bug.frozen_asleep, Bug.burning_frozen_asleep
		local _17: number, _18: number, _19: number, _20: number, _21: number, _22: number, _23: number, _24: number = _9.n, _10.n, _11.n, _12.n, _13.n, _14.n, _15.n, _16.n
		do
			local Bug_at: {number}, Bug_health: {number} = _9.at, _9.health
			for bug = _17, 1, -1 do
				sum = sum + (Bug_at[bug] + Bug_health[bug])
			end
		end
		do
			local Bug_at: {number}, Bug_health: {number}, Bug_burning: {number} = _10.at, _10.health, _10.burning
			for bug = _18, 1, -1 do
				sum = sum + (Bug_at[bug] + Bug_health[bug])
				do
					local b: number = Bug_burning[bug]
					sum += b
				end
			end
		end
		do
			local Bug_at: {number}, Bug_health: {number} = _11.at, _11.health
			for bug = _19, 1, -1 do
				sum = sum + (Bug_at[bug] + Bug_health[bug])
				do
					sum += 1000
				end
			end
		end
		do
			local Bug_at: {number}, Bug_health: {number}, Bug_burning: {number} = _12.at, _12.health, _12.burning
			for bug = _20, 1, -1 do
				sum = sum + (Bug_at[bug] + Bug_health[bug])
				do
					local b: number = Bug_burning[bug]
					sum += b
				end
				do
					sum += 1000
				end
			end
		end
		do
			local Bug_at: {number}, Bug_health: {number} = _13.at, _13.health
			for bug = _21, 1, -1 do
				sum = sum + (Bug_at[bug] + Bug_health[bug])
				do
					sum += 10000
				end
			end
		end
		do
			local Bug_at: {number}, Bug_health: {number}, Bug_burning: {number} = _14.at, _14.health, _14.burning
			for bug = _22, 1, -1 do
				sum = sum + (Bug_at[bug] + Bug_health[bug])
				do
					local b: number = Bug_burning[bug]
					sum += b
				end
				do
					sum += 10000
				end
			end
		end
		do
			local Bug_at: {number}, Bug_health: {number} = _15.at, _15.health
			for bug = _23, 1, -1 do
				sum = sum + (Bug_at[bug] + Bug_health[bug])
				do
					sum += 1000
				end
				do
					sum += 10000
				end
			end
		end
		do
			local Bug_at: {number}, Bug_health: {number}, Bug_burning: {number} = _16.at, _16.health, _16.burning
			for bug = _24, 1, -1 do
				sum = sum + (Bug_at[bug] + Bug_health[bug])
				do
					local b: number = Bug_burning[bug]
					sum += b
				end
				do
					sum += 1000
				end
				do
					sum += 10000
				end
			end
		end
	end
	return sum
end
@native local function count_burning()
	local n: number = 0
	do
		local _25: {any}, _26: {any}, _27: {any}, _28: {any}, _29: {any}, _30: {any}, _31: {any}, _32: {any} = Bug.rest, Bug.burning, Bug.frozen, Bug.burning_frozen, Bug.asleep, Bug.burning_asleep, Bug.frozen_asleep, Bug.burning_frozen_asleep
		local _33: number, _34: number, _35: number, _36: number, _37: number, _38: number, _39: number, _40: number = _25.n, _26.n, _27.n, _28.n, _29.n, _30.n, _31.n, _32.n
		do
			local Bug_burning: {number} = _26.burning
			for bug = _34, 1, -1 do
				do
					n += 1
				end
			end
		end
		do
			local Bug_burning: {number} = _28.burning
			for bug = _36, 1, -1 do
				do
					n += 1
				end
			end
		end
		do
			local Bug_burning: {number} = _30.burning
			for bug = _38, 1, -1 do
				do
					n += 1
				end
			end
		end
		do
			local Bug_burning: {number} = _32.burning
			for bug = _40, 1, -1 do
				do
					n += 1
				end
			end
		end
	end
	return n
end
print(total())
print(count_burning())
local dead: number = 0
@native local function step(now: number)
	do
		local _41: {any}, _42: {any}, _43: {any}, _44: {any}, _45: {any}, _46: {any}, _47: {any}, _48: {any} = Bug.rest, Bug.burning, Bug.frozen, Bug.burning_frozen, Bug.asleep, Bug.burning_asleep, Bug.frozen_asleep, Bug.burning_frozen_asleep
		local _49: number, _50: number, _51: number, _52: number, _53: number, _54: number, _55: number, _56: number = _41.n, _42.n, _43.n, _44.n, _45.n, _46.n, _47.n, _48.n
		do
			local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number} = _41.at, _41.speed, _41.health
			for bug = _49, 1, -1 do
				do
					Bug_at[bug] += Bug_speed[bug]
				end
			end
		end
		do
			local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _42.at, _42.speed, _42.health, _42.burning
			for bug = _50, 1, -1 do
				do
					Bug_at[bug] += Bug_speed[bug]
				end
				do
					local ends: number = Bug_burning[bug]
					local bug_health_: number = Bug_health[bug] - 1
					Bug_health[bug] = bug_health_
					if bug_health_ <= 0 then
						dead += 1
						local rivet_last = _42.n
						Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
						Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
						_42.n = rivet_last - 1
					elseif now >= ends then
						local rivet_to = Bug.rest
						local rivet_at = rivet_to.n + 1
						rivet_to.n = rivet_at
						rivet_to.at[rivet_at], rivet_to.speed[rivet_at], rivet_to.health[rivet_at] = Bug_at[bug], Bug_speed[bug], Bug_health[bug]
						local rivet_last = _42.n
						Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
						Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
						_42.n = rivet_last - 1
					end
				end
			end
		end
		do
			local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _44.at, _44.speed, _44.health, _44.burning
			for bug = _52, 1, -1 do
				do
					local ends: number = Bug_burning[bug]
					local bug_health_: number = Bug_health[bug] - 1
					Bug_health[bug] = bug_health_
					if bug_health_ <= 0 then
						dead += 1
						local rivet_last = _44.n
						Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
						Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
						_44.n = rivet_last - 1
					elseif now >= ends then
						local rivet_to = Bug.frozen
						local rivet_at = rivet_to.n + 1
						rivet_to.n = rivet_at
						rivet_to.at[rivet_at], rivet_to.speed[rivet_at], rivet_to.health[rivet_at] = Bug_at[bug], Bug_speed[bug], Bug_health[bug]
						local rivet_last = _44.n
						Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
						Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
						_44.n = rivet_last - 1
					end
				end
			end
		end
		do
			local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number} = _45.at, _45.speed, _45.health
			for bug = _53, 1, -1 do
				do
					Bug_at[bug] += Bug_speed[bug]
				end
			end
		end
		do
			local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _46.at, _46.speed, _46.health, _46.burning
			for bug = _54, 1, -1 do
				do
					Bug_at[bug] += Bug_speed[bug]
				end
				do
					local ends: number = Bug_burning[bug]
					local bug_health_: number = Bug_health[bug] - 1
					Bug_health[bug] = bug_health_
					if bug_health_ <= 0 then
						dead += 1
						local rivet_last = _46.n
						Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
						Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
						_46.n = rivet_last - 1
					elseif now >= ends then
						local rivet_to = Bug.asleep
						local rivet_at = rivet_to.n + 1
						rivet_to.n = rivet_at
						rivet_to.at[rivet_at], rivet_to.speed[rivet_at], rivet_to.health[rivet_at] = Bug_at[bug], Bug_speed[bug], Bug_health[bug]
						local rivet_last = _46.n
						Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
						Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
						_46.n = rivet_last - 1
					end
				end
			end
		end
		do
			local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _48.at, _48.speed, _48.health, _48.burning
			for bug = _56, 1, -1 do
				do
					local ends: number = Bug_burning[bug]
					local bug_health_: number = Bug_health[bug] - 1
					Bug_health[bug] = bug_health_
					if bug_health_ <= 0 then
						dead += 1
						local rivet_last = _48.n
						Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
						Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
						_48.n = rivet_last - 1
					elseif now >= ends then
						local rivet_to = Bug.frozen_asleep
						local rivet_at = rivet_to.n + 1
						rivet_to.n = rivet_at
						rivet_to.at[rivet_at], rivet_to.speed[rivet_at], rivet_to.health[rivet_at] = Bug_at[bug], Bug_speed[bug], Bug_health[bug]
						local rivet_last = _48.n
						Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
						Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
						_48.n = rivet_last - 1
					end
				end
			end
		end
	end
end
for t = 1, 4 do
	step(t)
end
print(Bug.rest.n + Bug.burning.n + Bug.frozen.n + Bug.burning_frozen.n + Bug.asleep.n + Bug.burning_asleep.n + Bug.frozen_asleep.n + Bug.burning_frozen_asleep.n)
print(dead)
print(total())
print(count_burning())
do
	local _57: {any}, _58: {any}, _59: {any}, _60: {any}, _61: {any}, _62: {any}, _63: {any}, _64: {any} = Bug.rest, Bug.burning, Bug.frozen, Bug.burning_frozen, Bug.asleep, Bug.burning_asleep, Bug.frozen_asleep, Bug.burning_frozen_asleep
	local _65: number, _66: number, _67: number, _68: number, _69: number, _70: number, _71: number, _72: number = _57.n, _58.n, _59.n, _60.n, _61.n, _62.n, _63.n, _64.n
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number} = _57.at, _57.speed, _57.health
		for bug = _65, 1, -1 do
			local _73 = nil
			local _74: boolean = false
			_74 = Bug_health[bug] > 2
			local bug_at: number = Bug_at[bug]
			if bug_at > 30 then
				local _75 = bug_at // 10
				if _75 * 0 ~= 0 then rivet_whole("math.floor") end
				_73 = _75
			end
			if _73 ~= nil or _74 then
				local rivet_to = if _73 ~= nil then if _74 then Bug.burning_frozen else Bug.burning else if _74 then Bug.frozen else Bug.rest
				local rivet_at = rivet_to.n + 1
				rivet_to.n = rivet_at
				rivet_to.at[rivet_at], rivet_to.speed[rivet_at], rivet_to.health[rivet_at] = Bug_at[bug], Bug_speed[bug], Bug_health[bug]
				if _73 ~= nil then rivet_to.burning[rivet_at] = _73 end
				local rivet_last = _57.n
				Bug_at[bug], Bug_speed[bug], Bug_health[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last]
				Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last] = nil, nil, nil
				_57.n = rivet_last - 1
			end
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _58.at, _58.speed, _58.health, _58.burning
		for bug = _66, 1, -1 do
			local _76 = Bug_burning[bug]
			local _77: boolean = false
			_77 = Bug_health[bug] > 2
			local bug_at: number = Bug_at[bug]
			if bug_at > 30 then
				local _78 = bug_at // 10
				if _78 * 0 ~= 0 then rivet_whole("math.floor") end
				_76 = _78
			end
			if _76 == nil or _77 then
				local rivet_to = if _76 ~= nil then if _77 then Bug.burning_frozen else Bug.burning else if _77 then Bug.frozen else Bug.rest
				local rivet_at = rivet_to.n + 1
				rivet_to.n = rivet_at
				rivet_to.at[rivet_at], rivet_to.speed[rivet_at], rivet_to.health[rivet_at] = Bug_at[bug], Bug_speed[bug], Bug_health[bug]
				if _76 ~= nil then rivet_to.burning[rivet_at] = _76 end
				local rivet_last = _58.n
				Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
				Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
				_58.n = rivet_last - 1
			else
				Bug_burning[bug] = _76
			end
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number} = _59.at, _59.speed, _59.health
		for bug = _67, 1, -1 do
			local _79 = nil
			local _80: boolean = true
			_80 = Bug_health[bug] > 2
			local bug_at: number = Bug_at[bug]
			if bug_at > 30 then
				local _81 = bug_at // 10
				if _81 * 0 ~= 0 then rivet_whole("math.floor") end
				_79 = _81
			end
			if _79 ~= nil or not _80 then
				local rivet_to = if _79 ~= nil then if _80 then Bug.burning_frozen else Bug.burning else if _80 then Bug.frozen else Bug.rest
				local rivet_at = rivet_to.n + 1
				rivet_to.n = rivet_at
				rivet_to.at[rivet_at], rivet_to.speed[rivet_at], rivet_to.health[rivet_at] = Bug_at[bug], Bug_speed[bug], Bug_health[bug]
				if _79 ~= nil then rivet_to.burning[rivet_at] = _79 end
				local rivet_last = _59.n
				Bug_at[bug], Bug_speed[bug], Bug_health[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last]
				Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last] = nil, nil, nil
				_59.n = rivet_last - 1
			end
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _60.at, _60.speed, _60.health, _60.burning
		for bug = _68, 1, -1 do
			local _82 = Bug_burning[bug]
			local _83: boolean = true
			_83 = Bug_health[bug] > 2
			local bug_at: number = Bug_at[bug]
			if bug_at > 30 then
				local _84 = bug_at // 10
				if _84 * 0 ~= 0 then rivet_whole("math.floor") end
				_82 = _84
			end
			if _82 == nil or not _83 then
				local rivet_to = if _82 ~= nil then if _83 then Bug.burning_frozen else Bug.burning else if _83 then Bug.frozen else Bug.rest
				local rivet_at = rivet_to.n + 1
				rivet_to.n = rivet_at
				rivet_to.at[rivet_at], rivet_to.speed[rivet_at], rivet_to.health[rivet_at] = Bug_at[bug], Bug_speed[bug], Bug_health[bug]
				if _82 ~= nil then rivet_to.burning[rivet_at] = _82 end
				local rivet_last = _60.n
				Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
				Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
				_60.n = rivet_last - 1
			else
				Bug_burning[bug] = _82
			end
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number} = _61.at, _61.speed, _61.health
		for bug = _69, 1, -1 do
			local _85 = nil
			local _86: boolean = false
			_86 = Bug_health[bug] > 2
			local bug_at: number = Bug_at[bug]
			if bug_at > 30 then
				local _87 = bug_at // 10
				if _87 * 0 ~= 0 then rivet_whole("math.floor") end
				_85 = _87
			end
			if _85 ~= nil or _86 then
				local rivet_to = if _85 ~= nil then if _86 then Bug.burning_frozen_asleep else Bug.burning_asleep else if _86 then Bug.frozen_asleep else Bug.asleep
				local rivet_at = rivet_to.n + 1
				rivet_to.n = rivet_at
				rivet_to.at[rivet_at], rivet_to.speed[rivet_at], rivet_to.health[rivet_at] = Bug_at[bug], Bug_speed[bug], Bug_health[bug]
				if _85 ~= nil then rivet_to.burning[rivet_at] = _85 end
				local rivet_last = _61.n
				Bug_at[bug], Bug_speed[bug], Bug_health[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last]
				Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last] = nil, nil, nil
				_61.n = rivet_last - 1
			end
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _62.at, _62.speed, _62.health, _62.burning
		for bug = _70, 1, -1 do
			local _88 = Bug_burning[bug]
			local _89: boolean = false
			_89 = Bug_health[bug] > 2
			local bug_at: number = Bug_at[bug]
			if bug_at > 30 then
				local _90 = bug_at // 10
				if _90 * 0 ~= 0 then rivet_whole("math.floor") end
				_88 = _90
			end
			if _88 == nil or _89 then
				local rivet_to = if _88 ~= nil then if _89 then Bug.burning_frozen_asleep else Bug.burning_asleep else if _89 then Bug.frozen_asleep else Bug.asleep
				local rivet_at = rivet_to.n + 1
				rivet_to.n = rivet_at
				rivet_to.at[rivet_at], rivet_to.speed[rivet_at], rivet_to.health[rivet_at] = Bug_at[bug], Bug_speed[bug], Bug_health[bug]
				if _88 ~= nil then rivet_to.burning[rivet_at] = _88 end
				local rivet_last = _62.n
				Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
				Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
				_62.n = rivet_last - 1
			else
				Bug_burning[bug] = _88
			end
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number} = _63.at, _63.speed, _63.health
		for bug = _71, 1, -1 do
			local _91 = nil
			local _92: boolean = true
			_92 = Bug_health[bug] > 2
			local bug_at: number = Bug_at[bug]
			if bug_at > 30 then
				local _93 = bug_at // 10
				if _93 * 0 ~= 0 then rivet_whole("math.floor") end
				_91 = _93
			end
			if _91 ~= nil or not _92 then
				local rivet_to = if _91 ~= nil then if _92 then Bug.burning_frozen_asleep else Bug.burning_asleep else if _92 then Bug.frozen_asleep else Bug.asleep
				local rivet_at = rivet_to.n + 1
				rivet_to.n = rivet_at
				rivet_to.at[rivet_at], rivet_to.speed[rivet_at], rivet_to.health[rivet_at] = Bug_at[bug], Bug_speed[bug], Bug_health[bug]
				if _91 ~= nil then rivet_to.burning[rivet_at] = _91 end
				local rivet_last = _63.n
				Bug_at[bug], Bug_speed[bug], Bug_health[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last]
				Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last] = nil, nil, nil
				_63.n = rivet_last - 1
			end
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _64.at, _64.speed, _64.health, _64.burning
		for bug = _72, 1, -1 do
			local _94 = Bug_burning[bug]
			local _95: boolean = true
			_95 = Bug_health[bug] > 2
			local bug_at: number = Bug_at[bug]
			if bug_at > 30 then
				local _96 = bug_at // 10
				if _96 * 0 ~= 0 then rivet_whole("math.floor") end
				_94 = _96
			end
			if _94 == nil or not _95 then
				local rivet_to = if _94 ~= nil then if _95 then Bug.burning_frozen_asleep else Bug.burning_asleep else if _95 then Bug.frozen_asleep else Bug.asleep
				local rivet_at = rivet_to.n + 1
				rivet_to.n = rivet_at
				rivet_to.at[rivet_at], rivet_to.speed[rivet_at], rivet_to.health[rivet_at] = Bug_at[bug], Bug_speed[bug], Bug_health[bug]
				if _94 ~= nil then rivet_to.burning[rivet_at] = _94 end
				local rivet_last = _64.n
				Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
				Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
				_64.n = rivet_last - 1
			else
				Bug_burning[bug] = _94
			end
		end
	end
end
print(total())
print(count_burning())
local kept: number = 0
do
	local _97: {any}, _98: {any}, _99: {any}, _100: {any}, _101: {any}, _102: {any}, _103: {any}, _104: {any} = Bug.rest, Bug.burning, Bug.frozen, Bug.burning_frozen, Bug.asleep, Bug.burning_asleep, Bug.frozen_asleep, Bug.burning_frozen_asleep
	local _105: number, _106: number, _107: number, _108: number, _109: number, _110: number, _111: number, _112: number = _97.n, _98.n, _99.n, _100.n, _101.n, _102.n, _103.n, _104.n
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number} = _97.at, _97.speed, _97.health
		for bug = _105, 1, -1 do
			if Bug_health[bug] == 1 then
				do
					local rivet_last = _97.n
					Bug_at[bug], Bug_speed[bug], Bug_health[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last]
					Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last] = nil, nil, nil
					_97.n = rivet_last - 1
					continue
				end
			end
			kept += 1
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _98.at, _98.speed, _98.health, _98.burning
		for bug = _106, 1, -1 do
			if Bug_health[bug] == 1 then
				do
					local rivet_last = _98.n
					Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
					Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
					_98.n = rivet_last - 1
					continue
				end
			end
			kept += 1
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number} = _99.at, _99.speed, _99.health
		for bug = _107, 1, -1 do
			if Bug_health[bug] == 1 then
				do
					local rivet_last = _99.n
					Bug_at[bug], Bug_speed[bug], Bug_health[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last]
					Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last] = nil, nil, nil
					_99.n = rivet_last - 1
					continue
				end
			end
			kept += 1
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _100.at, _100.speed, _100.health, _100.burning
		for bug = _108, 1, -1 do
			if Bug_health[bug] == 1 then
				do
					local rivet_last = _100.n
					Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
					Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
					_100.n = rivet_last - 1
					continue
				end
			end
			kept += 1
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number} = _101.at, _101.speed, _101.health
		for bug = _109, 1, -1 do
			if Bug_health[bug] == 1 then
				do
					local rivet_last = _101.n
					Bug_at[bug], Bug_speed[bug], Bug_health[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last]
					Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last] = nil, nil, nil
					_101.n = rivet_last - 1
					continue
				end
			end
			kept += 1
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _102.at, _102.speed, _102.health, _102.burning
		for bug = _110, 1, -1 do
			if Bug_health[bug] == 1 then
				do
					local rivet_last = _102.n
					Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
					Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
					_102.n = rivet_last - 1
					continue
				end
			end
			kept += 1
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number} = _103.at, _103.speed, _103.health
		for bug = _111, 1, -1 do
			if Bug_health[bug] == 1 then
				do
					local rivet_last = _103.n
					Bug_at[bug], Bug_speed[bug], Bug_health[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last]
					Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last] = nil, nil, nil
					_103.n = rivet_last - 1
					continue
				end
			end
			kept += 1
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _104.at, _104.speed, _104.health, _104.burning
		for bug = _112, 1, -1 do
			if Bug_health[bug] == 1 then
				do
					local rivet_last = _104.n
					Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
					Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
					_104.n = rivet_last - 1
					continue
				end
			end
			kept += 1
		end
	end
end
print(kept)
print(Bug.rest.n + Bug.burning.n + Bug.frozen.n + Bug.burning_frozen.n + Bug.asleep.n + Bug.burning_asleep.n + Bug.frozen_asleep.n + Bug.burning_frozen_asleep.n)
do
	local _113: {any}, _114: {any}, _115: {any}, _116: {any}, _117: {any}, _118: {any}, _119: {any}, _120: {any} = Bug.rest, Bug.burning, Bug.frozen, Bug.burning_frozen, Bug.asleep, Bug.burning_asleep, Bug.frozen_asleep, Bug.burning_frozen_asleep
	local _121: number, _122: number, _123: number, _124: number, _125: number, _126: number, _127: number, _128: number = _113.n, _114.n, _115.n, _116.n, _117.n, _118.n, _119.n, _120.n
	do
		local Bug_at: {number} = _115.at
		for bug = _123, 1, -1 do
			do
				do
					local _129 = Bug_at[bug] + 1000
					local _130 = Bug.rest
					local _131 = _130.n + 1
					_130.n = _131
					_130.at[_131] = _129
					_130.speed[_131] = 1
					_130.health[_131] = 3
				end
			end
		end
	end
	do
		local Bug_at: {number} = _116.at
		for bug = _124, 1, -1 do
			do
				do
					local _132 = Bug_at[bug] + 1000
					local _133 = Bug.rest
					local _134 = _133.n + 1
					_133.n = _134
					_133.at[_134] = _132
					_133.speed[_134] = 1
					_133.health[_134] = 3
				end
			end
		end
	end
	do
		local Bug_at: {number} = _119.at
		for bug = _127, 1, -1 do
			do
				do
					local _135 = Bug_at[bug] + 1000
					local _136 = Bug.rest
					local _137 = _136.n + 1
					_136.n = _137
					_136.at[_137] = _135
					_136.speed[_137] = 1
					_136.health[_137] = 3
				end
			end
		end
	end
	do
		local Bug_at: {number} = _120.at
		for bug = _128, 1, -1 do
			do
				do
					local _138 = Bug_at[bug] + 1000
					local _139 = Bug.rest
					local _140 = _139.n + 1
					_139.n = _140
					_139.at[_140] = _138
					_139.speed[_140] = 1
					_139.health[_140] = 3
				end
			end
		end
	end
end
print(Bug.rest.n + Bug.burning.n + Bug.frozen.n + Bug.burning_frozen.n + Bug.asleep.n + Bug.burning_asleep.n + Bug.frozen_asleep.n + Bug.burning_frozen_asleep.n)
print(total())
local walked: number = 0
do
	local _142: {any}, _143: {any}, _144: {any}, _145: {any}, _146: {any}, _147: {any}, _148: {any}, _149: {any} = Bug.rest, Bug.burning, Bug.frozen, Bug.burning_frozen, Bug.asleep, Bug.burning_asleep, Bug.frozen_asleep, Bug.burning_frozen_asleep
	local _150: number, _151: number, _152: number, _153: number, _154: number, _155: number, _156: number, _157: number = _142.n, _143.n, _144.n, _145.n, _146.n, _147.n, _148.n, _149.n
	local _141 = false
	repeat
		do
			for bug = _150, 1, -1 do
				walked += 1
				if walked == 5 then
					do
						_141 = true
						break
					end
				end
			end
		end
		if _141 then break end
		do
			for bug = _151, 1, -1 do
				walked += 1
				if walked == 5 then
					do
						_141 = true
						break
					end
				end
			end
		end
		if _141 then break end
		do
			for bug = _152, 1, -1 do
				walked += 1
				if walked == 5 then
					do
						_141 = true
						break
					end
				end
			end
		end
		if _141 then break end
		do
			for bug = _153, 1, -1 do
				walked += 1
				if walked == 5 then
					do
						_141 = true
						break
					end
				end
			end
		end
		if _141 then break end
		do
			for bug = _154, 1, -1 do
				walked += 1
				if walked == 5 then
					do
						_141 = true
						break
					end
				end
			end
		end
		if _141 then break end
		do
			for bug = _155, 1, -1 do
				walked += 1
				if walked == 5 then
					do
						_141 = true
						break
					end
				end
			end
		end
		if _141 then break end
		do
			for bug = _156, 1, -1 do
				walked += 1
				if walked == 5 then
					do
						_141 = true
						break
					end
				end
			end
		end
		if _141 then break end
		do
			for bug = _157, 1, -1 do
				walked += 1
				if walked == 5 then
					do
						_141 = true
						break
					end
				end
			end
		end
	until true
end
print(walked)
local inner: number = 0
do
	local _158: {any}, _159: {any}, _160: {any}, _161: {any}, _162: {any}, _163: {any}, _164: {any}, _165: {any} = Bug.rest, Bug.burning, Bug.frozen, Bug.burning_frozen, Bug.asleep, Bug.burning_asleep, Bug.frozen_asleep, Bug.burning_frozen_asleep
	local _166: number, _167: number, _168: number, _169: number, _170: number, _171: number, _172: number, _173: number = _158.n, _159.n, _160.n, _161.n, _162.n, _163.n, _164.n, _165.n
	do
		local Bug_health: {number} = _158.health
		for bug = _166, 1, -1 do
			local bug_health: number = Bug_health[bug]
			for i = 1, 3 do
				if i > bug_health then
					break
				end
				inner += 1
			end
		end
	end
	do
		local Bug_health: {number} = _159.health
		for bug = _167, 1, -1 do
			local bug_health: number = Bug_health[bug]
			for i = 1, 3 do
				if i > bug_health then
					break
				end
				inner += 1
			end
		end
	end
	do
		local Bug_health: {number} = _160.health
		for bug = _168, 1, -1 do
			local bug_health: number = Bug_health[bug]
			for i = 1, 3 do
				if i > bug_health then
					break
				end
				inner += 1
			end
		end
	end
	do
		local Bug_health: {number} = _161.health
		for bug = _169, 1, -1 do
			local bug_health: number = Bug_health[bug]
			for i = 1, 3 do
				if i > bug_health then
					break
				end
				inner += 1
			end
		end
	end
	do
		local Bug_health: {number} = _162.health
		for bug = _170, 1, -1 do
			local bug_health: number = Bug_health[bug]
			for i = 1, 3 do
				if i > bug_health then
					break
				end
				inner += 1
			end
		end
	end
	do
		local Bug_health: {number} = _163.health
		for bug = _171, 1, -1 do
			local bug_health: number = Bug_health[bug]
			for i = 1, 3 do
				if i > bug_health then
					break
				end
				inner += 1
			end
		end
	end
	do
		local Bug_health: {number} = _164.health
		for bug = _172, 1, -1 do
			local bug_health: number = Bug_health[bug]
			for i = 1, 3 do
				if i > bug_health then
					break
				end
				inner += 1
			end
		end
	end
	do
		local Bug_health: {number} = _165.health
		for bug = _173, 1, -1 do
			local bug_health: number = Bug_health[bug]
			for i = 1, 3 do
				if i > bug_health then
					break
				end
				inner += 1
			end
		end
	end
end
print(inner)
@native local function first_asleep()
	do
		local _174: {any}, _175: {any}, _176: {any}, _177: {any}, _178: {any}, _179: {any}, _180: {any}, _181: {any} = Bug.rest, Bug.burning, Bug.frozen, Bug.burning_frozen, Bug.asleep, Bug.burning_asleep, Bug.frozen_asleep, Bug.burning_frozen_asleep
		local _182: number, _183: number, _184: number, _185: number, _186: number, _187: number, _188: number, _189: number = _174.n, _175.n, _176.n, _177.n, _178.n, _179.n, _180.n, _181.n
		do
			local Bug_at: {number} = _178.at
			for bug = _186, 1, -1 do
				do
					return Bug_at[bug]
				end
			end
		end
		do
			local Bug_at: {number} = _179.at
			for bug = _187, 1, -1 do
				do
					return Bug_at[bug]
				end
			end
		end
		do
			local Bug_at: {number} = _180.at
			for bug = _188, 1, -1 do
				do
					return Bug_at[bug]
				end
			end
		end
		do
			local Bug_at: {number} = _181.at
			for bug = _189, 1, -1 do
				do
					return Bug_at[bug]
				end
			end
		end
	end
	return -1
end
print(first_asleep())
local thawed: number = 0
do
	local _190: {any}, _191: {any}, _192: {any}, _193: {any}, _194: {any}, _195: {any}, _196: {any}, _197: {any} = Bug.rest, Bug.burning, Bug.frozen, Bug.burning_frozen, Bug.asleep, Bug.burning_asleep, Bug.frozen_asleep, Bug.burning_frozen_asleep
	local _198: number, _199: number, _200: number, _201: number, _202: number, _203: number, _204: number, _205: number = _190.n, _191.n, _192.n, _193.n, _194.n, _195.n, _196.n, _197.n
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number} = _192.at, _192.speed, _192.health
		for bug = _200, 1, -1 do
			do
				thawed += 1
				local rivet_to = Bug.rest
				local rivet_at = rivet_to.n + 1
				rivet_to.n = rivet_at
				rivet_to.at[rivet_at], rivet_to.speed[rivet_at], rivet_to.health[rivet_at] = Bug_at[bug], Bug_speed[bug], Bug_health[bug]
				local rivet_last = _192.n
				Bug_at[bug], Bug_speed[bug], Bug_health[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last]
				Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last] = nil, nil, nil
				_192.n = rivet_last - 1
			end
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _193.at, _193.speed, _193.health, _193.burning
		for bug = _201, 1, -1 do
			do
				thawed += 1
				local rivet_to = Bug.burning
				local rivet_at = rivet_to.n + 1
				rivet_to.n = rivet_at
				rivet_to.at[rivet_at], rivet_to.speed[rivet_at], rivet_to.health[rivet_at] = Bug_at[bug], Bug_speed[bug], Bug_health[bug]
				rivet_to.burning[rivet_at] = Bug_burning[bug]
				local rivet_last = _193.n
				Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
				Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
				_193.n = rivet_last - 1
			end
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number} = _196.at, _196.speed, _196.health
		for bug = _204, 1, -1 do
			do
				thawed += 1
				local rivet_to = Bug.asleep
				local rivet_at = rivet_to.n + 1
				rivet_to.n = rivet_at
				rivet_to.at[rivet_at], rivet_to.speed[rivet_at], rivet_to.health[rivet_at] = Bug_at[bug], Bug_speed[bug], Bug_health[bug]
				local rivet_last = _196.n
				Bug_at[bug], Bug_speed[bug], Bug_health[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last]
				Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last] = nil, nil, nil
				_196.n = rivet_last - 1
			end
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _197.at, _197.speed, _197.health, _197.burning
		for bug = _205, 1, -1 do
			do
				thawed += 1
				local rivet_to = Bug.burning_asleep
				local rivet_at = rivet_to.n + 1
				rivet_to.n = rivet_at
				rivet_to.at[rivet_at], rivet_to.speed[rivet_at], rivet_to.health[rivet_at] = Bug_at[bug], Bug_speed[bug], Bug_health[bug]
				rivet_to.burning[rivet_at] = Bug_burning[bug]
				local rivet_last = _197.n
				Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
				Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
				_197.n = rivet_last - 1
			end
		end
	end
end
print(thawed)
print(total())
do
	local _206: {any}, _207: {any}, _208: {any}, _209: {any}, _210: {any}, _211: {any}, _212: {any}, _213: {any} = Bug.rest, Bug.burning, Bug.frozen, Bug.burning_frozen, Bug.asleep, Bug.burning_asleep, Bug.frozen_asleep, Bug.burning_frozen_asleep
	local _214: number, _215: number, _216: number, _217: number, _218: number, _219: number, _220: number, _221: number = _206.n, _207.n, _208.n, _209.n, _210.n, _211.n, _212.n, _213.n
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number} = _206.at, _206.speed, _206.health
		for bug = _214, 1, -1 do
			local rivet_last = _206.n
			Bug_at[bug], Bug_speed[bug], Bug_health[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last]
			Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last] = nil, nil, nil
			_206.n = rivet_last - 1
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _207.at, _207.speed, _207.health, _207.burning
		for bug = _215, 1, -1 do
			local rivet_last = _207.n
			Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
			Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
			_207.n = rivet_last - 1
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number} = _208.at, _208.speed, _208.health
		for bug = _216, 1, -1 do
			local rivet_last = _208.n
			Bug_at[bug], Bug_speed[bug], Bug_health[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last]
			Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last] = nil, nil, nil
			_208.n = rivet_last - 1
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _209.at, _209.speed, _209.health, _209.burning
		for bug = _217, 1, -1 do
			local rivet_last = _209.n
			Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
			Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
			_209.n = rivet_last - 1
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number} = _210.at, _210.speed, _210.health
		for bug = _218, 1, -1 do
			local rivet_last = _210.n
			Bug_at[bug], Bug_speed[bug], Bug_health[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last]
			Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last] = nil, nil, nil
			_210.n = rivet_last - 1
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _211.at, _211.speed, _211.health, _211.burning
		for bug = _219, 1, -1 do
			local rivet_last = _211.n
			Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
			Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
			_211.n = rivet_last - 1
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number} = _212.at, _212.speed, _212.health
		for bug = _220, 1, -1 do
			local rivet_last = _212.n
			Bug_at[bug], Bug_speed[bug], Bug_health[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last]
			Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last] = nil, nil, nil
			_212.n = rivet_last - 1
		end
	end
	do
		local Bug_at: {number}, Bug_speed: {number}, Bug_health: {number}, Bug_burning: {number} = _213.at, _213.speed, _213.health, _213.burning
		for bug = _221, 1, -1 do
			local rivet_last = _213.n
			Bug_at[bug], Bug_speed[bug], Bug_health[bug], Bug_burning[bug] = Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last]
			Bug_at[rivet_last], Bug_speed[rivet_last], Bug_health[rivet_last], Bug_burning[rivet_last] = nil, nil, nil, nil
			_213.n = rivet_last - 1
		end
	end
end
print(Bug.rest.n + Bug.burning.n + Bug.frozen.n + Bug.burning_frozen.n + Bug.asleep.n + Bug.burning_asleep.n + Bug.frozen_asleep.n + Bug.burning_frozen_asleep.n)
print(total())
return nil
