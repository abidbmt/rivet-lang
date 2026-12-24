-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local function between(at: number, by: number)
	if -1e-9 < by and by < 1e-9 then
		if at > 1 then
			return 1, 0
		else
			return 0, 1
		end
	end

	local one: number = -at / by

	if by > 0 then
		return one, at
	else
		return at, one
	end
end

@native local function found(all: {any}, name: string)
	for i: number, one: string in all do
		if one == name then
			return i, one
		end
	end

	if name == "last" then
		return #all, all[1] or rivet_past_end(all, 1)
	else
		return nil
	end
end

local function place(all: {any}, name: string)
	local at: number, _ = found(all, name)

	if at == nil then
		return -1
	end

	return at
end

local function word(all: {any}, name: string)
	local _1, word_: string = found(all, name)

	if _1 == nil then
		return "none"
	end

	return word_
end

local function has(all: {any}, name: string)
	return found(all, name) ~= nil
end

local function lacks(all: {any}, name: string)
	return found(all, name) == nil and not has(all, name)
end

local function kind(n: number)
	if n == 1 then
		return "one", 1
	elseif n == 2 then
		return "two", 2
	else
		return "many", n
	end
end

local function sure(all: {any}, name: string)
	local at: number, word_: string = found(all, name)

	if at == nil then
		error("`found(all, name)` is nil")
	end

	return if word_ == name then at * 10 else at
end

local all: {any} = {"a", "b", "c"}
local low: number, high: number = between(3, 2)
local low_2: number, high_2: number = between(3, -2)
local low_3: number, high_3: number = between(2, 0)
local low_4: number, high_4: number = between(0.5, 0)
print(`{low} {high} {low_2} {high_2} {low_3} {high_3} {low_4} {high_4}`)
print(`{place(all, "b")} {place(all, "z")} {word(all, "c")} {word(all, "z")} {word(all, "last")}`)
print(`{has(all, "a")} {has(all, "z")} {lacks(all, "a")} {lacks(all, "z")}`)
local many: string, n: number = kind(7)
print(`{many} {n} {sure(all, "b")}`)
