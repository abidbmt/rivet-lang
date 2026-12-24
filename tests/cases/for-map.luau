-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local ages: {any} = {["Ana"] = 31, ["Bo"] = 4}
local total: number = 0
local names: {any} = {}

for name: string, age: number in ages do
	total += age
	table.insert(names, name)
end

print(total)
print(#names)
local count: number = 0

for _, age: number in ages do
	if age > 10 then
		count += 1
	end
end

print(count)
local scores: {any} = {[1] = 10, [2] = 20, [3] = 30}

for id: number, score: number in table.clone(scores) do
	scores[id + 10] = score * 2
	scores[id] = nil
end

local left: number = 0

for id: number, score: number in scores do
	left += id + score
end

print(left)
print(rivet_map_len(scores))
local listeners: {any} = {[1] = {name = "a", heard = 0}, [2] = {name = "b", heard = 0}}

for _, l: {any} in listeners do
	l.heard += 1
end

local heard: number = 0

for _, l: {any} in listeners do
	heard = heard + l.heard
end

print(heard)
