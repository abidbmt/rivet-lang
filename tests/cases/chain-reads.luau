-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local function Stats_total(self: {any})
	local self_hits: {any} = self[2]
	return (self_hits[1] or rivet_past_end(self_hits, 1)) + (self_hits[2] or rivet_past_end(self_hits, 2))
end

@native local function perks_of(data: {any}?)
	local count: number = 0

	for _, active: boolean in (if data ~= nil then data[2][1] else nil) or {} do
		if active then
			count += 1
		end
	end

	return count
end

local ana: {any} = {"Ana", {{["thorns"] = true, ["idle"] = false}, {3, 5}}, nil}
local nobody: {any}? = nil
local some: {any}? = ana
print(perks_of(ana))
print(perks_of(nil))
print((if some ~= nil then some[2][2][2] or rivet_past_end(some[2][2], 2) else nil) or -1)
print((if nobody ~= nil then nobody[2][2][2] or rivet_past_end(nobody[2][2], 2) else nil) or -1)
print((if some ~= nil then Stats_total(some[2]) else nil) or 0)
print((if nobody ~= nil then Stats_total(nobody[2]) else nil) or 0)
local _2
local it___6: {any}? = if some ~= nil then some[3] else nil

if it___6 ~= nil then
	_2 = #it___6[2]
else
	_2 = nil
end

local _1 = _2

if _1 == nil then
	_1 = -1
end

print(_1)
ana[3] = {{}, {7}}
local _4
local it___8: {any}? = if some ~= nil then some[3] else nil

if it___8 ~= nil then
	_4 = #it___8[2]
else
	_4 = nil
end

local _3 = _4

if _3 == nil then
	_3 = -1
end

print(_3)
print((if some ~= nil then some[1] else nil) or "nobody")
print((if nobody ~= nil then nobody[1] else nil) or "nobody")
