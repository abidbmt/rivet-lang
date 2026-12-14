--!strict
-- Pain 10's own form: a generic function whose type is written at the call.
local function none<T>(): { T }
	return {}
end
local names = none<<string>>()
table.insert(names, "Ana")
table.insert(names, 5) -- wrong: names holds strings
local function first<T>(items: { T }): T?
	return items[1]
end
local n: number? = first({ "a" }) -- wrong: the first of strings is a string
