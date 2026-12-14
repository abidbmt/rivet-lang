--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from entity-defer.rivet at -O1. Edit the Rivet file, not this one.
local rivet_pending = setmetatable({}, { __mode = "k" })

local function rivet_defer(f: () -> ()): () -> ()
	local co = coroutine.running()
	local list = rivet_pending[co]

	if list == nil then
		rivet_pending[co] = { f }
	else
		table.insert(list, f)
	end

	return f
end

local function rivet_done(f: () -> ())
	local list = rivet_pending[coroutine.running()]

	while true do
		local g = table.remove(list)
		g()

		if g == f then
			return
		end
	end
end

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

local Ant = rivet_entity("Ant", {"load", "tired"})
local Ant_load, Ant_tired = Ant.load, Ant.tired

local function rivet_add_Ant(v1, v2)
	local free = Ant[3]
	local s = #free

	if s > 0 then
		local f = free[s]
		free[s] = nil
		s = f
	else
		s = Ant[1] + 1
		Ant[1] = s
	end

	Ant[2] += 1
	local n = (Ant[4][s] or 0) + 1
	Ant[4][s] = n
	local h = s + n * 16777216
	Ant[5][s] = h
	Ant_load[s] = v1
	Ant_tired[s] = v2
	return h
end

for k = 1, 12 do
	rivet_add_Ant(k, k % 3 == 0)
end

local log: number = 0

do
	local _1, Ant_load_, Ant_tired_ = Ant[5], Ant.load, Ant.tired

	for _2 = 1, Ant[1] do
		local ant = _1[_2]

		if ant then
			local _3 = rivet_defer(function()
				log += Ant[2]
			end)

			if Ant_tired_[_2] then
				rivet_remove(Ant, ant)
				rivet_done(_3)
				continue
			end

			Ant_load_[_2] += 1
			rivet_done(_3)
		end
	end
end

print(log)
print(Ant[2])
local carried: number = 0

do
	local _4, Ant_load_ = Ant[5], Ant.load

	for _5 = 1, Ant[1] do
		local ant = _4[_5]

		if ant then
			if Ant_load_[_5] > 8 then
				rivet_remove(Ant, ant)
				continue
			end

			carried = carried + Ant_load_[_5]
		end
	end
end

print(carried)
print(Ant[2])
return nil
