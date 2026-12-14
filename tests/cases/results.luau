--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from results.rivet at -O1. Edit the Rivet file, not this one.
local rivet_err = table.freeze({})

local function rivet_result_eq(a: any, b: any): boolean
	local err = type(a) == "table" and a[1] == rivet_err

	if err ~= (type(b) == "table" and b[1] == rivet_err) then
		return false
	end

	if err then
		return a[2] == b[2]
	end

	return a == b
end

local function check_wish(text: string, sparks: number)
	if text == "" then
		return {rivet_err, "Empty"}
	end

	if string.len(text) > 12 then
		return {rivet_err, "TooLong"}
	end

	if sparks < 10 then
		return {rivet_err, "TooPoor"}
	end

	return text
end

local function why(e: string)
	if e == "Empty" then
		return "write a wish first"
	elseif e == "TooLong" then
		return `at most {12} letters`
	else
		return "a lantern costs 10 sparks"
	end
end

local function launch(text: string, sparks: number)
	local wish: string = check_wish(text, sparks)
	if type(wish) == "table" then return wish end
	return {wish = wish, height = 0}
end

local function release(text: string)
	local lantern: {any} = launch(text, 50)
	if type(lantern) == "table" and lantern[1] == rivet_err then return lantern end
	lantern.height += 1
	return nil
end

for _, text: string in {"", "a very long wish indeed", "rain", "sun"} do
	local _1 = launch(text, if text == "sun" then 5 else 20)

	if not (type(_1) == "table" and _1[1] == rivet_err) then
		local l = _1
		print(`up goes {l.wish}`)
	else
		local e = _1[2]
		print(why(e))
	end
end

local fallback: string = check_wish("", 50)

if type(fallback) == "table" then
	fallback = "nothing"
end

print(fallback)
print(rivet_result_eq(check_wish("hi", 50), "hi"))
print(rivet_result_eq(check_wish("", 50), {rivet_err, "Empty"}))
print(not rivet_result_eq(check_wish("", 50), {rivet_err, "TooPoor"}))

local function first_ok()
	local w: string = check_wish("stars", 50)

	if type(w) == "table" then
		return "none"
	end

	return w .. "!"
end

print(first_ok())
local _2 = release("")

if type(_2) ~= "table" then
	print("released")
else
	local e = _2[2]
	print(why(e))
end

local _3 = release("moon")

if type(_3) ~= "table" then
	print("released")
else
	print("no")
end

return nil
