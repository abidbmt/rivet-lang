--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from optional-chain.rivet at -O1. Edit the Rivet file, not this one.
local a: {any} = {inner = {n = 2, inner = nil}, n = 1}
local b: {any}? = a.inner
print((if b ~= nil then b.n else nil) or 0)
local _2
local it__: {any}?
local it_: {any}? = a.inner

if it_ ~= nil then
	it__ = it_.inner
else
	it__ = nil
end

if it__ ~= nil then
	_2 = it__.n
else
	_2 = nil
end

local _1 = _2

if _1 == nil then
	_1 = -1
end

print(_1)
local c: {any}? = nil
print((if c ~= nil then c.n else nil) or 7)
local d: number = (b or error("`b` is nil")).n
print(d)

local function boom(x: {any}?)
	return (x or error("`x` is nil")).n
end

print(boom(b))
print(boom(nil))
return nil
