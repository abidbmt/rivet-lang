--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from generic-types.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local Outcome_Waiting = table.freeze({"Waiting"})

local function Signal_connect(self: {any}, call)
	table.insert(self.calls, call)
end

@native local function Signal_fire(self: {any}, value)
	for _, call in self.calls do
		call(value)
	end
end

local function Box_of(value)
	return {value = value, label = "boxed"}
end

local function Box_get(self: {any})
	return self.value
end

local function Queue_add(self: {any}, name: string, done)
	table.insert(self.jobs, {name = name, done = done})
end

@native local function Queue_finish(self: {any}, value)
	for _, job: {any} in self.jobs do
		job.done({"Done", value})
	end

	table.clear(self.jobs)
end

local function first(list: {any})
	if #list == 0 then
		return {"Failed", "empty"}
	end

	return {"Done", list[1] or rivet_past_end(list, 1)}
end

local function show(o: {any})
	local _1 = o[1]

	if _1 == "Done" then
		local v = o[2]
		return `done {v + 1}`
	elseif _1 == "Failed" then
		local why = o[2]
		return `failed: {why}`
	else
		return "waiting"
	end
end

local hits: {any} = {calls = {}}

local function _2(n: number)
	print(`hit {n}`)
end

Signal_connect(hits, _2)

local function _3(n: number)
	print(`twice {n * 2}`)
end

Signal_connect(hits, _3)
Signal_fire(hits, 3)
local names: {any} = {calls = {}}

local function _4(s: string)
	print(`hello {s}`)
end

Signal_connect(names, _4)
Signal_fire(names, "Ana")
local half: {any} = {value = 2.5, label = "half"}
print(`{half.value + 1} {half.label}`)
local word: {any} = Box_of("x")
print(`{Box_get(word)}! {word.label}`)
local boxes: {any} = {Box_of(1), Box_of(2)}
local sum: number = 0

for _, b: {any} in boxes do
	sum = sum + Box_get(b)
end

print(sum)
print(show(first({4, 5})))
local none: {any} = {}
print(show(first(none)))
print(show(Outcome_Waiting))
local later: {any} = Outcome_Waiting
local _5 = later[1]

if _5 == "Waiting" then
	print("still waiting")
else
	print("other")
end

local queue: {any} = {jobs = {}}

local function _6(o: {any})
	print(`a: {show(o)}`)
end

Queue_add(queue, "a", _6)

local function _7(o: {any})
	print(`b: {show(o)}`)
end

Queue_add(queue, "b", _7)
Queue_finish(queue, 41)
print(#queue.jobs)
return nil
