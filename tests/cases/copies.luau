-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local a: {any} = {5, 0, "Walking", false, false, {}}
a[3], a[4], a[5] = "Hitting", 1, 4
local b: {any} = table.clone(a)
b[2] = 3
b[1] = 9
table.insert(b[6], "shared")
print(`{a[2]} {b[2]} {a[1]} {b[1]} {#a[6]}`)
local _1 = b[3]

if _1 == "Walking" then
	print("walking")
else
	local at, power = b[4], b[5]
	print(`{at} {power}`)
end

local xs: {any} = {1, 2, 3}
local ys: {any} = table.clone(xs)
table.insert(ys, 4)
print(`{#xs} {#ys}`)
local m: {any} = {["a"] = 1}
local n: {any} = table.clone(m)
n["b"] = 2
print(`{rivet_map_len(m)} {rivet_map_len(n)}`)
local s: {any} = {[1] = true, [2] = true}
local t: {any} = table.clone(s)
t[3] = true
print(`{rivet_map_len(s)} {rivet_map_len(t)}`)
