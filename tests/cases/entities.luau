--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from entities.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_entity(name: string, keys: { string }): any
	local e: any = { 0, 0, {}, {}, {}, name, keys }

	for _, k in keys do
		e[k] = {}
	end

	return e
end

local function rivet_remove(e: any, h: number)
	local s = h % 16777216
	local ids = e[5]

	if ids[s] ~= h then
		return
	end

	ids[s] = false
	e[2] -= 1
	local free = e[3]
	free[#free + 1] = s

	for _, k in e[7] do
		e[k][s] = nil
	end
end

local function rivet_has(e: any, h: number): boolean
	return e[5][h % 16777216] == h
end

local function rivet_slot(e: any, h: number, ...): number
	local s = h % 16777216

	if e[5][s] == h then
		return s
	end

	error(`this {e[6]} was removed`, 2)
end

local Spark = rivet_entity("Spark", {"at", "speed", "life", "next"})
local Spark_at, Spark_speed, Spark_life, Spark_next = Spark.at, Spark.speed, Spark.life, Spark.next

local function rivet_add_Spark(v1, v2, v3, v4)
	local free = Spark[3]
	local s = #free

	if s > 0 then
		local f = free[s]
		free[s] = nil
		s = f
	else
		s = Spark[1] + 1
		Spark[1] = s
	end

	Spark[2] += 1
	local n = (Spark[4][s] or 0) + 1
	Spark[4][s] = n
	local h = s + n * 16777216
	Spark[5][s] = h
	Spark_at[s] = v1
	Spark_speed[s] = v2
	Spark_life[s] = v3
	Spark_next[s] = v4
	return h
end

local first = rivet_add_Spark(0, 1, 3)
local second = rivet_add_Spark(10, 2, 3)
local third = rivet_add_Spark(20, 1, 1)
print(Spark[2])
Spark_next[rivet_slot(Spark, second)] = first

@native local function step(dt: number)
	do
		local _1, Spark_at_, Spark_speed_, Spark_life_ = Spark[5], Spark.at, Spark.speed, Spark.life

		for _2 = 1, Spark[1] do
			local spark = _1[_2]

			if spark then
				Spark_life_[_2] -= 1

				if Spark_life_[_2] <= 0 then
					rivet_remove(Spark, spark)
					continue
				end

				Spark_at_[_2] += Spark_speed_[_2] * dt
			end
		end
	end
end

step(1)
print(Spark[2])
print(rivet_has(Spark, third))
print(Spark_at[rivet_slot(Spark, first)] + Spark_at[rivet_slot(Spark, second)])
print(Spark_next[rivet_slot(Spark, second)] == first)

do
	local _3, Spark_at_ = Spark[5], Spark.at

	for _4 = 1, Spark[1] do
		local spark = _3[_4]

		if spark then
			local _ = rivet_add_Spark(Spark_at_[_4] + 100, 1, 3)
		end
	end
end

print(Spark[2])
local seen: number = 0

do
	local _5 = Spark[5]

	for _6 = 1, Spark[1] do
		local spark = _5[_6]

		if spark then
			seen += 1

			if spark == first then
				rivet_remove(Spark, second)
			end
		end
	end
end

print(seen)
print(rivet_has(Spark, second))
local names: {any} = {}
names[first] = "first"
local kept: {any} = {first, third}
print(names[first] or "none")
print(#kept)
local close: number = 0

do
	local _7, Spark_at_ = Spark[5], Spark.at

	for _8 = 1, Spark[1] do
		local a = _7[_8]

		if a then
			do
				local _9, Spark_at_ = Spark[5], Spark.at

				for _10 = 1, Spark[1] do
					local b = _9[_10]

					if b then
						if a ~= b and math.abs(Spark_at_[_8] - Spark_at_[_10]) < 150 then
							close += 1
						end
					end
				end
			end
		end
	end
end

print(close)

local function older(s, s_slot)
	if not s_slot then
		s_slot = s % 16777216

		if Spark[5][s_slot] ~= s then
			s_slot = nil
		end
	end

	return Spark_life[s_slot or rivet_slot(Spark, s)] < 2
end

local old: number = 0

do
	local _11 = Spark[5]

	for _12 = 1, Spark[1] do
		local spark = _11[_12]

		if spark then
			if older(spark, _12) then
				old += 1
			end
		end
	end
end

print(old)

do
	local _13 = Spark[5]

	for _14 = 1, Spark[1] do
		if _13[_14] then
			seen += 1
		end
	end
end

print(seen)
step(1)
step(1)
print(Spark[2])

local function moved(s, s_slot_)
	if not s_slot_ then
		s_slot_ = s % 16777216

		if Spark[5][s_slot_] ~= s then
			s_slot_ = nil
		end
	end

	return Spark_at[s_slot_ or rivet_slot(Spark, s)] + Spark_speed[s_slot_]
end

print(moved(first))
return nil
