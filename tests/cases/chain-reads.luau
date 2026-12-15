--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from chain-reads.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local function Stats_total(self: {any})
	local self_hits: {any} = self.hits
	return (self_hits[1] or rivet_past_end(self_hits, 1)) + (self_hits[2] or rivet_past_end(self_hits, 2))
end

@native local function perks_of(data: {any}?)
	local count: number = 0

	for _, active: boolean in (if data ~= nil then data.stats.perks else nil) or {} do
		if active then
			count += 1
		end
	end

	return count
end

local ana: {any} = {name = "Ana", stats = {perks = {["thorns"] = true, ["idle"] = false}, hits = {3, 5}}, best = nil}
local nobody: {any}? = nil
local some: {any}? = ana
print(perks_of(ana))
print(perks_of(nil))
print((if some ~= nil then some.stats.hits[2] or rivet_past_end(some.stats.hits, 2) else nil) or -1)
print((if nobody ~= nil then nobody.stats.hits[2] or rivet_past_end(nobody.stats.hits, 2) else nil) or -1)
print((if some ~= nil then Stats_total(some.stats) else nil) or 0)
print((if nobody ~= nil then Stats_total(nobody.stats) else nil) or 0)
local _2
local it______: {any}? = if some ~= nil then some.best else nil

if it______ ~= nil then
	_2 = #it______.hits
else
	_2 = nil
end

local _1 = _2

if _1 == nil then
	_1 = -1
end

print(_1)
ana.best = {hits = {7}, perks = {}}
local _4
local it________: {any}? = if some ~= nil then some.best else nil

if it________ ~= nil then
	_4 = #it________.hits
else
	_4 = nil
end

local _3 = _4

if _3 == nil then
	_3 = -1
end

print(_3)
print((if some ~= nil then some.name else nil) or "nobody")
print((if nobody ~= nil then nobody.name else nil) or "nobody")
return nil
