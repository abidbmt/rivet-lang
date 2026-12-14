--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from optional-tuples.rivet at -O1. Edit the Rivet file, not this one.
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

local function rivet_tuple(n: number, ...): { any }?
	if select("#", ...) < n then
		return nil
	end

	return { ... }
end

local function cell(row: number)
	if row > 0 then
		return row, `row {row}`
	end

	return nil
end

local function pick(n: number)
	if n == 1 then
		return 1, "one"
	elseif n == 2 then
		return cell(5)
	else
		return nil
	end
end

local function kept(row: number)
	local found = rivet_tuple(2, cell(row))
	if found == nil then return nil end
	return found[1], found[2]
end

local function logged(n: number)
	local _1 = rivet_defer(function()
		print(`looked for {n}`)
	end)

	local found = rivet_tuple(2, pick(n))
	local _2 = found
	rivet_done(_1)
	if _2 == nil then return nil end return _2[1], _2[2]
end

local function owner(id: number)
	if id == 0 then
		return nil
	elseif id == 1 then
		return nil, 1
	else
		return "Ana", id
	end
end

local function twice(find, n: number)
	local _3 = rivet_tuple(2, find(n))

	if _3 == nil then
		return nil
	end

	local got: number, _ = _3[1], _3[2]
	return find(got * 2)
end

for _, n: number in {2, 0} do
	local _4 = rivet_tuple(2, cell(n)) or {0, "none"}
	local row: number, label: string = _4[1], _4[2]
	print(`{row} {label}`)
end

for _, n: number in {1, 2, 3} do
	local _5 = rivet_tuple(2, pick(n)) or {0, "none"}
	local row: number, label: string = _5[1], _5[2]
	print(`{row} {label}`)
end

local _6 = rivet_tuple(2, kept(4)) or {0, "none"}
local a: number, b: string = _6[1], _6[2]
print(`{a} {b}`)
local _7 = rivet_tuple(2, kept(-1)) or {0, "none"}
local c: number, d: string = _7[1], _7[2]
print(`{c} {d}`)
local _8 = rivet_tuple(2, logged(1)) or {0, "none"}
local e: number, f: string = _8[1], _8[2]
print(`{e} {f}`)
local _9 = rivet_tuple(2, logged(9)) or {0, "none"}
local g: number, h: string = _9[1], _9[2]
print(`{g} {h}`)

for _, id: number in {0, 1, 7} do
	local _10 = rivet_tuple(2, owner(id)) or {"nobody", 0}
	local name: string?, seat: number = _10[1], _10[2]
	print(`{name or "unnamed"} {seat}`)
end

local function halve(n: number)
	if n % 2 == 1 then
		return nil
	end

	return n // 2, `half of {n}`
end

local _11 = rivet_tuple(2, twice(halve, 8)) or {0, "none"}
local i: number, j: string = _11[1], _11[2]
print(`{i} {j}`)
local _12 = rivet_tuple(2, twice(halve, 6)) or {0, "none"}
local k: number, l: string = _12[1], _12[2]
print(`{k} {l}`)
local _13 = rivet_tuple(2, twice(halve, 3)) or {0, "none"}
local m: number, o: string = _13[1], _13[2]
print(`{m} {o}`)
return nil
