-- Dice for what Luau clears away while a game runs (`compiler/stand/luau.patch`). A table of the test server's that only names
-- its Instances lets go of each that nothing else holds, and keeps all else, also what is written into it in the middle of a
-- cleaning. `cases.rs` runs it with a seed.
local native = rivet_native
math.randomseed(tonumber(...) or 1)
local dice = math.random
-- So many cleanings in a row pass over what only the world holds.
native.world_rest(dice(0, 3))

local TABLES, WORLDS = 400, 40
local made, wrong = 0, 0
local number_of = native.own_weak(setmetatable({}, { __mode = "k" }))
local held, worlds = {}, {} -- what scripts hold and what the world does, by number
local where = {} -- for each number the table that holds it
local scripts = setmetatable({}, { __mode = "k" }) -- a script's weak table
local names = {} -- the tables in question, and what each should have: an Instance's number, or when a plain value came
local due: { { [string]: { thing: number?, plain: number? } } } = {}
for n = 1, TABLES do
	names[n], due[n] = native.only_names({}), {}
end
for n = 1, WORLDS do
	worlds[n] = native.for_the_world({})
end

local function make(into)
	made += 1
	local thing: any = newproxy(true)
	getmetatable(thing).__type = "Instance"
	number_of[thing] = made
	into[made], where[made] = thing, into
	scripts[thing] = true
end
local function check(n: number)
	for key, one in due[n] do
		local now = names[n][key]
		if one.plain ~= nil then
			wrong += if now ~= nil and now[1] == one.plain and now[2] == tostring(one.plain) then 0 else 1
		elseif where[one.thing] ~= nil then
			wrong += if now == where[one.thing][one.thing] then 0 else 1
		elseif now == nil then
			due[n][key] = nil
		elseif number_of[now] ~= one.thing then
			wrong += 1
		end
	end
end

for step = 1, 250000 do
	local what, n, key = dice(6), dice(TABLES), `k{dice(12)}`
	local thing = dice(math.max(1, made - 600), made + 1)
	if what == 1 then
		make(held)
	elseif what == 2 then
		make(worlds[dice(WORLDS)])
	elseif what == 3 then
		if where[thing] ~= nil then
			where[thing][thing], where[thing] = nil, nil
		end
	elseif what == 4 then
		names[n][key], due[n][key] = { step, tostring(step) }, { plain = step }
	elseif where[thing] ~= nil then
		names[n][key], due[n][key] = where[thing][thing], { thing = thing }
	end
	local _ = table.create(dice(60), step)
	if step % 50 == 0 then
		check(dice(TABLES))
	end
end

collectgarbage("collect")
collectgarbage("collect")
for n = 1, TABLES do
	check(n)
end
local left = 0
for thing, number in number_of do
	left += if where[number] == nil then 1 else 0
end
print(`{wrong} wrong, {left} left over`)
